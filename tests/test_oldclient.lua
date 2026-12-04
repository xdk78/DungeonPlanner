-- An update installed over a running game: the client reads an addon's file list only when it starts, so after a
-- /reload every file the update added is missing at once while the files it changed are the new ones
-- (docs/COMPATIBILITY.md section 7, Compat.FILES). Here that is the files since 0.2.2; the features they hold stay off
-- and nothing raises.
--
-- The case needs an addon loaded without those files, which only a fresh process gives: in a normal run it starts one
-- (`lua tests/run.lua --without <files> --file oldclient`), and in that run the same file holds the cases that
-- exercise the loaded addon.
local T = ...
local ns, mock = T.ns, T.mock

local WITHOUT = { "Data/SubzoneData.lua", "Data/Subzones.lua", "UI/MapHere.lua", "Share/Rooms.lua", "UI/GroupRooms.lua",
	"UI/MapGroup.lua" }
local MODULES = { "SubzoneData", "Subzones", "MapHere", "Rooms", "GroupRooms", "MapGroup" }

if ns.Subzones then
	T.case("Update without a restart: a client that lacks every new file loads and plays on without an error", function()
		local listed = {}
		for _, file in ipairs(ns.Compat.FILES) do
			listed[file[1]] = true
		end
		for _, file in ipairs(WITHOUT) do
			T.ok(listed[file], file .. " is in Compat.FILES, so /dp debug reports it")
		end
		local pipe = assert(io.popen("lua tests/run.lua --without " .. table.concat(WITHOUT, ",") .. " --file oldclient 2>&1"))
		local out = pipe:read("*a")
		pipe:close()
		local passed, failed = out:match("(%d+) passed, (%d+) failed")
		T.ok(passed and tonumber(passed) >= 1 and tonumber(failed) == 0, "the client without the files:\n" .. out)
	end)
	return
end

for _, name in ipairs(MODULES) do
	assert(ns[name] == nil, name .. " was loaded: the run should leave its file out")
end

local function noErrors(what)
	T.eq(#ns.Errors.list, 0, what .. ": " .. tostring(ns.Errors.list[1] and ns.Errors.list[1].text or ns.Errors.list[1]))
end

T.case("Update without a restart: the addon loads and reports every missing file", function()
	ns.Errors.Clear()
	mock.FireEvent("ADDON_LOADED", "DungeonPlanner")
	mock.loggedIn = true
	mock.FireEvent("PLAYER_LOGIN")
	mock.FireEvent("PLAYER_ENTERING_WORLD", true, false)
	noErrors("loading and logging in")
	local missing = 0
	for _, row in ipairs(ns.Compat.Report()) do
		if row.path == "(file)" then
			for _, file in ipairs(WITHOUT) do
				if row.name == "Addon file " .. file then
					T.ok(not row.ok, file .. " reported missing")
					missing = missing + 1
				end
			end
		end
	end
	T.eq(missing, #WITHOUT, "every file is a row of /dp debug")
end)

T.case("Update without a restart: a room message, the map with its hover, zone changes and a reset raise nothing", function()
	local plan = assert(ns.Bundled.Get("b:ruins-of-lordaeron"))
	local iid = assert(ns.Instances.InstanceMapID(plan))
	local savedInfo = _G.GetInstanceInfo
	local function client(inside)
		_G.GetInstanceInfo = function()
			if not inside then
				return "Somewhere", "none", 0, "", 0, 0, false, 0
			end
			return "Ruins of Lordaeron", "party", 1, "Normal", 5, 0, false, iid
		end
	end
	ns.Errors.Clear()
	mock.inGroup = true
	mock.units = { party1 = { name = "Ann" }, party2 = { name = "Bob" } }
	mock.FireEvent("GROUP_ROSTER_UPDATE")
	local ok, err = pcall(function()
		-- A message of the new kind from a group member: parsed, and dropped for want of a listener.
		T.eq(ns.Transfer.Parse("L^2^48^a1^0").area, "a1", "parsed without Share/Rooms.lua")
		ns.Comm.OnMessage(ns.prefix, "L^" .. ns.PROTOCOL_VERSION .. "^48^a1^1", "PARTY", "Ann")
		noErrors("a room message")
		-- The map: drawn and hovered, with no marker and no group dots.
		client(true)
		mock.FireEvent("PLAYER_ENTERING_WORLD", false, false)
		ns.UI.Show()
		ns.UI.SelectPlan(plan.id)
		ns.UI.SelectTab("map")
		ns.UI.RefreshPage()
		local view = _G.DungeonPlannerMainFrame.instancePage.panels.map.canvas
		view:DrawContent()
		T.eq(rawget(view, "here"), nil, "no marker")
		T.eq(rawget(view, "PlaceGroup"), nil, "no group dots")
		view.canvas.GetLeft = function()
			return view:GetLeft() + view.ox
		end
		view.canvas.GetTop = function()
			return view:GetTop() - view.oy
		end
		local scale = view.canvas:GetEffectiveScale()
		mock.SetCursor((view.canvas:GetLeft() + 40) * scale, (view.canvas:GetTop() + 40) * scale)
		mock.Hover(view)
		mock.Advance(0.1)
		mock.Leave(view)
		view:DrawContent()
		noErrors("the map and its hover")
		-- Zone changes in and out of the instance, in a group.
		for _, inside in ipairs({ false, true, false }) do
			client(inside)
			for _, event in ipairs({ "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD",
				"GROUP_ROSTER_UPDATE" }) do
				mock.FireEvent(event)
			end
			mock.Advance(5, 0.5)
		end
		noErrors("zoning in and out")
		-- A run in the instance, then the instance's reset: run mode goes back to the start.
		client(true)
		mock.FireEvent("PLAYER_ENTERING_WORLD", false, false)
		T.ok(ns.char.progress.run, "a run")
		ns.UI.FocusStep(2, { stay = true })
		_G.INSTANCE_RESET_SUCCESS = "%s has been reset."
		ns.Tracker.ResetPatterns()
		client(false)
		mock.FireEvent("PLAYER_ENTERING_WORLD", false, false)
		mock.FireEvent("CHAT_MSG_SYSTEM", "Ruins of Lordaeron has been reset.")
		T.eq(ns.char.progress.run, nil, "the run of the old copy is over")
		T.eq(ns.db.ui.step, nil, "run mode is back at the start")
		noErrors("a reset")
		view:Hide()
	end)
	_G.GetInstanceInfo = savedInfo
	mock.inGroup, mock.units = false, {}
	T.ok(ok, tostring(err))
end)
