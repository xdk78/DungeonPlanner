-- The views tests/ui_dump.lua dumps (wow-ui-harness, wowui.runner): the window's home (every tab), the instance
-- picker and other dropdown lists, every section of a Forever dungeon on Santiago Reyes' bundled map (Share with Advanced open),
-- a raid's party, a party filled from the group, a classic dungeon and a raid on the game's old map tiles, an own plan with the drawing tools and
-- drawings (also at the window's minimum size, 880 x 560, and a large one), run mode at its first, a middle and its
-- last step and with group sync (following, leading, a plan the member lacks), the /dp debug dialog and a
-- confirmation. The client is set up the way WoW: Forever is: an empty Adventure Guide, the recommended plans, and
-- (made-up data in their real shapes) the provider addons.
--
-- Not here: the Settings panel (the game's own Settings frame with AceConfig's widgets, which the mock cannot build).
-- `/dp shots` takes it in game.

local V = {}

local mock -- set by prepare
local ns = {}

local function page()
	return _G.DungeonPlannerMainFrame.instancePage
end

local function window()
	return _G.DungeonPlannerMainFrame
end

local function closeAll()
	if ns.Widgets and ns.Widgets.ClosePopup then
		ns.Widgets.ClosePopup()
	end
	local d = rawget(_G, "DungeonPlannerDialog")
	if d then
		d:Hide()
	end
	if ns.RunMode and ns.RunMode.IsShown() then
		ns.RunMode.Hide()
	end
end

-- The views show the new dungeons on Santiago Reyes' bundled maps (Data/ReyesMaps.lua; the provider addons installed
-- below add their boss pins and routes); map-minimap shows the game's own minimap pictures (Data/MinimapArt.lua), as
-- players who switch "Prefer drawn maps" off see them.
local function openPlan(id, section, minimap)
	closeAll()
	ns.db.settings.preferProviderMaps = not minimap
	ns.MinimapArt.Reset()
	ns.UI.SelectPlan(ns.Bundled.PREFIX .. id)
	ns.UI.SelectTab(section or "map")
	ns.UI.RefreshPage()
end

local function sectionView(section)
	return {
		name = "section-" .. section,
		setup = function()
			openPlan("hall-of-thanes", section)
		end,
		window = window,
	}
end

-- The steps list with a step selected (its row highlight over the two text lines).
local function stepsView()
	return {
		name = "steps-selected",
		setup = function()
			openPlan("hall-of-thanes", "map")
			ns.UI.FocusStep(7)
		end,
		window = window,
	}
end

-- A control's click, as the game runs it.
local function click(b)
	assert(mock.Click(b), "the click did not reach the button (hidden or disabled)")
end

-- The window at a size (the minimum, 880 x 560, or a large one); views after it get the default back.
local DEFAULT_W, DEFAULT_H
local function resize(w, h)
	local f = window()
	DEFAULT_W, DEFAULT_H = DEFAULT_W or f:GetWidth(), DEFAULT_H or f:GetHeight()
	f:SetSize(w or DEFAULT_W, h or DEFAULT_H)
end

-- An editable copy of Hall of Thanes with drawings of every kind, tied to no step, a pull and a boss.
local own
local function ownPlan()
	if not own then
		closeAll()
		ns.UI.SelectPlan(ns.Bundled.PREFIX .. "hall-of-thanes")
		own = ns.UI.CopyPlan(ns.UI.ctx:Plan())
		local D = ns.Drawing
		D.Add(own, 1, "arrow", { 0.40, 0.80, 0.47, 0.62 }, { color = 3, width = 3 })
		D.Add(own, 1, "circle", { 0.60, 0.42, 0.78, 0.58 }, { color = 1, width = 2, pull = own.pulls[1].id })
		D.Add(own, 1, "rect", { 0.20, 0.30, 0.34, 0.44 }, { color = 6, width = 1 })
		D.Add(own, 1, "line", { 0.36, 0.20, 0.56, 0.20 }, { color = 2, width = 2 })
		D.Add(own, 1, "pen", { 0.22, 0.70, 0.25, 0.66, 0.29, 0.65, 0.33, 0.68, 0.36, 0.64 }, { color = 5, width = 2 })
		D.Add(own, 1, "text", { 0.24, 0.52 }, { color = 7, width = 2, text = "Wait here" })
	end
	return own
end

local function openOwn(section, tool)
	closeAll()
	ns.UI.SelectPlan(ownPlan().id)
	ns.UI.ctx.tool = tool or "select"
	ns.UI.SelectTab(section or "map")
	ns.UI.RefreshPage()
end

-- Prep (UI/Panels/PrepPanel.lua) as it reads in a party outdoors: an Alliance player at level 18 with two quests done
-- or in the log, a party of three (one too low), standing in Westfall, TomTom and Polestar installed; an own copy so the
-- prep notes are editable. The made-up world (tests/wowmock.lua) gives the distance.
local prepGlobals = {}
local function prepWorld(on)
	local names = { "UnitGroupRolesAssigned", "TomTom", "Polestar" }
	if on then
		for _, n in ipairs(names) do
			prepGlobals[n] = rawget(_G, n)
		end
		mock.inGroup = true
		mock.units = {
			player = { level = 18 },
			party1 = { name = "Aldra", level = 19 },
			party2 = { name = "Tamsin", level = 13 },
		}
		local roles = { player = "TANK", party1 = "HEALER", party2 = "DAMAGER" }
		_G.UnitGroupRolesAssigned = function(unit)
			return roles[unit] or "NONE"
		end
		mock.questsDone, mock.questLog = { [166] = true }, { [214] = true }
		mock.loadedAddons = { TomTom = true }
		_G.TomTom = { AddWaypoint = function()
			return 1
		end }
		_G.Polestar = { Nav = { API = { version = 1, Navigate = function()
			return true
		end, Estimate = function()
			return 340
		end } } }
	else
		for _, n in ipairs(names) do
			_G[n] = prepGlobals[n]
		end
		mock.inGroup, mock.units = false, {}
		mock.questsDone, mock.questLog, mock.loadedAddons, mock.playerPos = {}, {}, nil, nil
	end
	ns.Providers.Reset()
	ns.Travel.Reset()
end

-- The player outdoors, a little north-east of the instance's entrance on its map.
local function standNear(slug)
	local ent = ns.Travel.Entrance(ns.Travel.For(ns.Bundled.Get(ns.Bundled.PREFIX .. slug)))
	local function clamp(v)
		return math.max(0.05, math.min(0.95, v))
	end
	mock.playerPos = ent and ent.uiMapID and { map = ent.uiMapID, x = clamp(ent.x + 0.3), y = clamp(ent.y - 0.25) } or nil
end

local function prepView(name, slug, copyIt)
	return {
		name = name,
		setup = function()
			prepWorld(true)
			closeAll()
			ns.UI.SelectPlan(ns.Bundled.PREFIX .. slug)
			if copyIt then
				local copy = ns.UI.CopyPlan(ns.UI.ctx:Plan())
				ns.Plan.SetField(copy, "prep", "Flasks and food for everyone\nRepair before the run")
				ns.UI.SelectPlan(copy.id)
			end
			standNear(slug)
			ns.UI.SelectTab("prep")
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			prepWorld(false)
		end,
	}
end

-- The Getting there window, opened from the home preview (no plan needed).
local function travelWindow()
	return {
		name = "travel-window",
		setup = function()
			prepWorld(true)
			closeAll()
			ns.UI.GoHome("dungeons")
			standNear("the-deadmines")
			-- The live map needs the zone's art: the made-up world's maps get the test map's tiles.
			local layers, textures = _G.C_Map.GetMapArtLayers, _G.C_Map.GetMapArtLayerTextures
			prepGlobals.art = { layers, textures }
			_G.C_Map.GetMapArtLayers = function(id)
				if id >= 1000 then
					return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } }
				end
				return layers(id)
			end
			_G.C_Map.GetMapArtLayerTextures = function(id, layer)
				if id >= 1000 then
					local t = {}
					for i = 1, 12 do
						t[i] = 5000 + i
					end
					return t
				end
				return textures(id, layer)
			end
			ns.GettingThere.Open({ name = "The Deadmines", kind = "dungeon" })
		end,
		window = function()
			return rawget(_G, "DungeonPlannerTravelFrame")
		end,
		teardown = function()
			local w = rawget(_G, "DungeonPlannerTravelFrame")
			if w then
				w:Hide()
			end
			_G.C_Map.GetMapArtLayers, _G.C_Map.GetMapArtLayerTextures = prepGlobals.art[1], prepGlobals.art[2]
			prepWorld(false)
		end,
	}
end
-- An editable copy of the Deadmines with one route clicked stop by stop with "Snap to corridors" (UI/RouteSnap.lua):
-- the recommended route's first, middle and last stops on floor 1; the Route tool on.
local snapCopy
local function snapView()
	closeAll()
	ns.db.ui.snapRoutes = true
	if not snapCopy then
		ns.UI.SelectPlan(ns.Bundled.PREFIX .. "the-deadmines")
		local bundled = ns.UI.ctx:Plan()
		snapCopy = ns.UI.CopyPlan(bundled)
		snapCopy.routes = {}
		ns.UI.ctx.tool, ns.UI.ctx.floor, ns.UI.ctx.activeRoute = "route", 1, nil
		ns.UI.SelectTab("map")
		ns.UI.RefreshPage()
		local stops = {}
		for _, r in ipairs(bundled.routes) do
			for _, p in ipairs(r.floor == 1 and r.points or {}) do
				if p.step then
					stops[#stops + 1] = p
				end
			end
		end
		local cb = page().panels.map.canvas.cb
		for _, p in ipairs({ stops[1], stops[math.ceil(#stops / 2)], stops[#stops] }) do
			cb.onRoutePoint(p[1], p[2], false)
		end
	end
	ns.UI.SelectPlan(snapCopy.id)
	ns.UI.ctx.tool, ns.UI.ctx.floor, ns.UI.ctx.activeRoute = "route", 1, snapCopy.routes[1] and snapCopy.routes[1].id
	ns.UI.SelectTab("map")
	ns.UI.RefreshPage()
end

-- Run mode at step `which` ("first", "middle", "last") of Hall of Thanes.
local function runMode(which)
	return {
		name = "runmode-" .. which,
		setup = function()
			openPlan("hall-of-thanes", "map")
			local n = #ns.UI.ctx:Steps()
			local index = which == "first" and 1 or which == "last" and n or math.floor((n + 1) / 2)
			ns.UI.FocusStep(index, { stay = true })
			ns.RunMode.Show()
			ns.RunMode.Refresh()
			window():Hide() -- run mode is used with the planner closed
		end,
		window = function()
			return rawget(_G, "DungeonPlannerRunFrame")
		end,
		teardown = function()
			closeAll()
			window():Show()
		end,
	}
end

-- Two recorded runs of Hall of Thanes (made up, in the recorder's real shape): the newer one took an extra pull before
-- Magmatus and skipped the last planned pull; the older one wiped once on Plunder.
local function recordRuns()
	local R, RunLog = ns.Recorder, ns.RunLog
	R.ClearHistory()
	local plan = ns.UI.ctx:Plan()
	local key = R.KeyForPlan(plan) or "3065"
	local store = R.Store()
	local function run(t0, script)
		local r = RunLog.Enter(store, key, "Hall of Thanes", 1, t0)
		local now = t0
		for _, item in ipairs(script) do
			now = now + 40
			RunLog.PullStart(r, now, "Anvilmar's Rest")
			if item == "t" then
				RunLog.Observe(r, { { level = 15, class = "elite" }, { level = 14, class = "normal" }, { level = 14, class = "normal" } })
			else
				RunLog.Observe(r, { { level = -1, class = "worldboss" } })
			end
			if item == "w" then
				RunLog.PullEnd(r, now + 50, 5, true)
			else
				if item ~= "t" then
					RunLog.BossKill(r, 9000 + #r.b, item, now + 45)
				end
				RunLog.PullEnd(r, now + (item == "t" and 35 or 50), 0, false)
			end
			now = now + 50
		end
		RunLog.Finish(store, now + 10)
	end
	run(1763300000, { "Faldrim Anvilmar", "t", "Magmatus", "w", "Plunder", "t", "Durgen Dirgehammer" })
	run(1763390000, { "Faldrim Anvilmar", "t", "t", "Magmatus", "Plunder", "Durgen Dirgehammer" })
end

local function runsView(name, show)
	return {
		name = name,
		setup = function()
			openPlan("hall-of-thanes", "map")
			recordRuns()
			ns.UI.SelectTab("runs")
			ns.UI.RefreshPage()
			local panel = page().panels.runs.inner
			local runs = ns.RunLog.Runs(ns.Recorder.Store(), ns.Recorder.KeyForPlan(ns.UI.ctx:Plan()) or "3065")
			if show == "compare" then
				panel.compareWith(runs[2])
			else
				panel.showView(show)
			end
		end,
		window = window,
		teardown = function()
			ns.Recorder.ClearHistory()
		end,
	}
end

-- An editable copy of Molten Core with raid groups and two raid pages, and a party whose classes the client knows
-- (made-up names), so the Notes window shows class colours, icons and the player's own line.
local raidOwn
local PARTY = { { "Aldra", "MAGE" }, { "Bram", "WARRIOR" }, { "Corin", "PRIEST" }, { "Dessa", "ROGUE" } }
local function raidPlan()
	if not raidOwn then
		closeAll()
		ns.UI.SelectPlan(ns.Bundled.PREFIX .. "molten-core")
		raidOwn = ns.UI.CopyPlan(ns.UI.ctx:Plan())
		raidOwn.groups[1] = { "Bram", "Dessa", "Tester", "Ivo", "Juna" }
		raidOwn.groups[2] = { "Corin", "Aldra", "Kell", "Lio", "Mara" }
		local P = ns.Pages
		local pg = P.Add(raidOwn, "Lucifron", "e1")
		P.Update(raidOwn, pg.id, { text = "{skull} Lucifron: {tank} Bram, adds on {star} and {circle}.\n"
			.. "{healer} {group 2} keeps the tanks up.\nDecurse: {mage} Aldra and Tester.\nInterrupts: {rogue} Dessa." })
		pg = P.Add(raidOwn, "Ragnaros: sons", "e10")
		P.Update(raidOwn, pg.id, { text = "Group 1 stays on the boss.\nSons of Flame: {group 2}, then everyone.\n"
			.. "Melee out on Wrath of Ragnaros." })
	end
	return raidOwn
end

local savedUnitClass
local function party(on)
	if on then
		savedUnitClass = savedUnitClass or _G.UnitClass
		mock.inGroup = true
		mock.units = {}
		for i, m in ipairs(PARTY) do
			mock.units["party" .. i] = { name = m[1], cls = m[2] }
		end
		_G.UnitClass = function(unit)
			local u = unit == "player" and { cls = "MAGE" } or mock.units[unit]
			return u and u.cls, u and u.cls, 1
		end
	else
		mock.inGroup = false
		mock.units = {}
		_G.UnitClass = savedUnitClass or _G.UnitClass
	end
end

-- A party of WoW: Forever characters (first name and surname, made up) filling a recommended plan's open seats
-- (UI/PartySeats.lua): the healer and two damage dealers set their roles, a warrior without one is guessed into the
-- tank seat, one member is offline, one has a long first name, and a sixth (a raid of six on a dungeon plan, raid1
-- being the player) has no seat.
local liveSaved
local LIVE = {
	raid1 = { name = "Tess", surname = "Tester", cls = "MAGE", role = "DAMAGER", level = 18 },
	raid2 = { name = "Aldra", surname = "Vey", cls = "PRIEST", role = "HEALER", level = 19 },
	raid3 = { name = "Bram", surname = "Holt", cls = "WARRIOR", level = 18 },
	raid4 = { name = "Thorvaldurinn", surname = "Stone", cls = "ROGUE", role = "DAMAGER", level = 20 },
	raid5 = { name = "Dessa", surname = "Moor", cls = "MAGE", role = "DAMAGER", level = 17, offline = true },
	raid6 = { name = "Ivo", surname = "Lark", cls = "MAGE", role = "DAMAGER", level = 18 },
}
local LIVE_GROUP = { 1, 1, 1, 1, 1, 2 }
local LIVE_SPECS = { WARRIOR = { "TANK", "DAMAGER" }, PRIEST = { "HEALER", "DAMAGER" }, ROGUE = { "DAMAGER" },
	MAGE = { "DAMAGER" } }
local LIVE_IDS = { WARRIOR = 1, PRIEST = 5, ROGUE = 4, MAGE = 8 }
local LIVE_CLASSES = {}
for token, id in pairs(LIVE_IDS) do
	LIVE_CLASSES[id] = token
end
local LIVE_GLOBALS = { "UnitName", "UnitClass", "UnitGroupRolesAssigned", "UnitIsConnected", "UnitIsUnit", "IsInRaid",
	"GetRaidRosterInfo", "GetNumGroupMembers", "GetNumSpecializationsForClassID", "GetSpecializationInfoForClassID",
	"RAID_CLASS_COLORS" }
local function liveParty(on)
	if not on then
		for n, v in pairs(liveSaved or {}) do
			_G[n] = v or nil
		end
		mock.inGroup, mock.units = false, {}
		mock.FireEvent("GROUP_ROSTER_UPDATE")
		return
	end
	liveSaved = {}
	for _, n in ipairs(LIVE_GLOBALS) do
		liveSaved[n] = rawget(_G, n) or false
	end
	mock.inGroup = true
	mock.units = { player = LIVE.raid1 }
	for unit, u in pairs(LIVE) do
		mock.units[unit] = u
	end
	_G.IsInRaid = function()
		return true
	end
	_G.GetNumGroupMembers = function()
		return #LIVE_GROUP
	end
	_G.GetRaidRosterInfo = function(i)
		local u = LIVE["raid" .. i]
		return u and u.name, 0, LIVE_GROUP[i]
	end
	_G.UnitIsUnit = function(a, b)
		return a == b or (b == "player" and a == "raid1")
	end
	_G.UnitName = function(unit)
		local u = mock.units[unit]
		return u and u.name, u and u.surname
	end
	_G.UnitClass = function(unit)
		local u = mock.units[unit]
		return u and u.cls, u and u.cls, u and LIVE_IDS[u.cls]
	end
	_G.UnitGroupRolesAssigned = function(unit)
		local u = mock.units[unit]
		return u and u.role or "NONE"
	end
	_G.UnitIsConnected = function(unit)
		local u = mock.units[unit]
		return not (u and u.offline)
	end
	_G.GetNumSpecializationsForClassID = function(id)
		return LIVE_CLASSES[id] and #LIVE_SPECS[LIVE_CLASSES[id]] or 0
	end
	_G.GetSpecializationInfoForClassID = function(id, i)
		return id * 10 + i, "Spec", "", 0, LIVE_SPECS[LIVE_CLASSES[id]][i]
	end
	_G.RAID_CLASS_COLORS = { WARRIOR = { r = 0.78, g = 0.61, b = 0.43 }, PRIEST = { r = 1, g = 1, b = 1 },
		ROGUE = { r = 1, g = 0.96, b = 0.41 }, MAGE = { r = 0.25, g = 0.78, b = 0.92 } }
	mock.FireEvent("GROUP_ROSTER_UPDATE") -- the strip reads the new roster
end

local function liveView(name, section)
	return {
		name = name,
		setup = function()
			liveParty(true)
			openPlan("hall-of-thanes", section)
		end,
		window = window,
		teardown = function()
			liveParty(false)
		end,
	}
end

local function pagesView(name, w, h)
	return {
		name = name,
		setup = function()
			if w then
				resize(w, h)
			end
			closeAll()
			ns.UI.SelectPlan(raidPlan().id)
			ns.db.ui.partyMode = "pages"
			ns.UI.SelectTab("assignments")
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			ns.db.ui.partyMode = "assignments"
			if w then
				resize()
			end
		end,
	}
end

-- Share with a group of four: two imported the plan (one has an older version), one runs the addon and has not, one
-- cannot answer. "share-sync": the same while leading its run (UI/RunSync.lua), Aldra following.
local function shareTracking(leading)
	return {
		name = leading and "share-sync" or "share-tracking",
		setup = function()
			party(true)
			ns.Comm.peers.Corin = { version = "dev", proto = 2, seen = 0 }
			local plan = ownPlan()
			local store = ns.Comm.AcksStore()
			ns.Acks.Record(store, plan.id, "Aldra", plan.updated, 1)
			ns.Acks.Record(store, plan.id, "Bram", plan.updated - 60, 1)
			if leading then
				local s = ns.Sync.New()
				ns.RunSync.state = s
				ns.Sync.Step(s, { type = "lead", rank = { inGroup = true, leader = true }, session = "v1", plan = plan.id,
					version = ns.RunSync.Signature(plan), step = 1, pull = 1 }, 0)
				ns.Sync.Step(s, { type = "report", from = "Aldra", rank = { inGroup = true }, session = "v1", status = "f" }, 1)
			end
			openOwn("share", "select")
		end,
		window = window,
		teardown = function()
			ns.RunSync.state = ns.Sync.New()
			ns.Comm.peers.Corin = nil
			ns.Comm.AcksStore().plans = {}
			party(false)
		end,
	}
end

local function notesWindow()
	return {
		name = "notes-window",
		setup = function()
			party(true)
			closeAll()
			ns.UI.SelectPlan(raidPlan().id)
			ns.NotesFrame.Open(ns.Pages.List(raidPlan())[1])
			window():Hide()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerNotesFrame")
		end,
		teardown = function()
			ns.NotesFrame.Close()
			party(false)
			window():Show()
		end,
	}
end

-- The Notes window with nothing to show: the page label "No pages" between the arrows, both disabled.
local function notesEmpty()
	return {
		name = "notes-empty",
		setup = function()
			closeAll()
			ns.UI.SelectPlan(ns.Bundled.PREFIX .. "hall-of-thanes")
			ns.NotesFrame.Open()
			window():Hide()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerNotesFrame")
		end,
		teardown = function()
			ns.NotesFrame.Close()
			window():Show()
		end,
	}
end

-- Run mode while recording: Faldrim down, two trash pulls before Magmatus where the plan has one (the drift warning).
local function runModeDrift()
	return {
		name = "runmode-drift",
		setup = function()
			openPlan("hall-of-thanes", "map")
			local R, RunLog = ns.Recorder, ns.RunLog
			R.ClearHistory()
			ns.db.settings.recorder.enabled = true
			local run = RunLog.Enter(R.Store(), R.KeyForPlan(ns.UI.ctx:Plan()) or "3065", "Hall of Thanes", 1, 1763300000)
			local t = 1763300000
			for i, item in ipairs({ "Faldrim Anvilmar", "t", "t" }) do
				t = t + 60 * i
				RunLog.PullStart(run, t)
				RunLog.Observe(run, { { level = item == "t" and 15 or -1, class = item == "t" and "elite" or "worldboss" } })
				if item ~= "t" then
					RunLog.BossKill(run, 9000, item, t + 30)
				end
				RunLog.PullEnd(run, t + 40, 0, false)
			end
			ns.UI.FocusStep(4, { stay = true })
			ns.RunMode.Show()
			ns.RunMode.Refresh()
			window():Hide()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerRunFrame")
		end,
		teardown = function()
			ns.Recorder.ClearHistory()
			ns.db.settings.recorder.enabled = false
			closeAll()
			window():Show()
		end,
	}
end

-- Run mode with group sync (UI/RunSync.lua) in a party of four, driven through the state machine (no messages leave):
-- "follow" follows Aldra, "lead" leads with two following and one without the plan, "ask" is on a plan it lacks.
local LEADER_RANK = { inGroup = true, leader = true }
local function runModeSync(which)
	return {
		name = "runmode-" .. which,
		setup = function()
			party(true)
			openPlan("hall-of-thanes", "map")
			local plan = ns.UI.ctx:Plan()
			local Sync, s = ns.Sync, ns.Sync.New()
			ns.RunSync.state = s
			ns.UI.FocusStep(5, { stay = true })
			if which == "lead" then
				Sync.Step(s, { type = "lead", rank = LEADER_RANK, session = "v1", plan = plan.id, version = ns.RunSync.Signature(plan),
					step = 5, pull = 3 }, 0)
				for name, status in pairs({ Bram = "f", Corin = "f", Dessa = "m" }) do
					Sync.Step(s, { type = "report", from = name, rank = { inGroup = true }, session = "v1", status = status }, 1)
				end
			else
				local msg = { type = "run", proto = ns.PROTOCOL_VERSION, session = "v1", seq = 1, plan = plan.id,
					version = ns.RunSync.Signature(plan), step = 5, pull = 3 }
				local match = which == "ask" and { status = "missing" } or { status = "ok", id = plan.id }
				Sync.Step(s, { type = "run", from = "Aldra", rank = LEADER_RANK, msg = msg, match = match }, 0)
			end
			ns.RunMode.Show()
			ns.RunMode.Refresh()
			window():Hide()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerRunFrame")
		end,
		teardown = function()
			ns.RunSync.state = ns.Sync.New()
			party(false)
			closeAll()
			window():Show()
		end,
	}
end

local function homeView(tab)
	return {
		name = tab == "dungeons" and "home" or "home-" .. tab,
		setup = function()
			closeAll()
			ns.UI.GoHome(tab)
		end,
		window = window,
	}
end

V.views = {
	homeView("dungeons"),
	homeView("raids"),
	{
		name = "picker",
		setup = function()
			openPlan("hall-of-thanes", "map")
			ns.InstancePicker.Open(page().instancePick, ns.UI.ctx:Instance())
		end,
		window = function()
			return rawget(_G, "DungeonPlannerPopup")
		end,
		teardown = closeAll,
	},
	{
		name = "plan-dropdown",
		setup = function()
			openPlan("hall-of-thanes", "map")
			click(page().planPick)
		end,
		window = function()
			return rawget(_G, "DungeonPlannerPopup")
		end,
		teardown = closeAll,
	},
	sectionView("map"),
	stepsView(),
	sectionView("encounters"),
	sectionView("pulls"),
	sectionView("assignments"),
	sectionView("gear"),
	sectionView("runs"),
	sectionView("share"),
	sectionView("plan"),
	sectionView("prep"),
	prepView("prep-party", "the-deadmines", true),
	prepView("prep-keys", "upper-blackrock-spire", false),
	travelWindow(),
	runsView("runs-plan", "plan"),
	runsView("runs-compare", "compare"),
	-- Recording on, no run of this instance yet: the Run column says the next run will appear.
	{
		name = "runs-recording",
		setup = function()
			ns.Recorder.ClearHistory()
			ns.Recorder.SetEnabled(true)
			openPlan("hall-of-thanes", "runs")
		end,
		window = window,
		teardown = function()
			ns.Recorder.SetEnabled(false)
			ns.Recorder.ClearHistory()
		end,
	},
	{
		name = "section-share-advanced",
		setup = function()
			ns.db.ui.shareAdvanced = true
			openPlan("hall-of-thanes", "share")
		end,
		window = window,
		teardown = function()
			ns.db.ui.shareAdvanced = nil
		end,
	},
	{
		name = "party-raid",
		setup = function()
			openPlan("molten-core", "assignments")
		end,
		window = window,
	},
	-- The group fills the recommended plan's open seats: the side panel's strip and the Party section's card.
	liveView("party-live", "map"),
	liveView("party-live-card", "assignments"),
	-- An own dungeon plan's party: three seats taken, two assignments, the first selected (its editor under the list).
	{
		name = "party-own",
		setup = function()
			local plan = ownPlan()
			plan.groups[1] = { "Bram" }
			plan.groups[2] = { "Corin" }
			plan.groups[3] = { "Aldra" }
			if #plan.assignments == 0 then
				ns.Plan.AddAssignment(plan, "role:TANK", "Pull Magmatus away from the group", plan.encounters[2].id)
				ns.Plan.AddAssignment(plan, "Aldra", "Interrupt the Summoner", nil)
			end
			openOwn("assignments", "select")
			local list = page().panels.assignments.inner.list
			assert(list.rows[1], "an assignment row")
			click(list.rows[1])
			ns.UI.RefreshPage()
		end,
		window = window,
	},
	-- An own raid plan's assignments beside its groups.
	{
		name = "party-raid-own",
		setup = function()
			closeAll()
			ns.UI.SelectPlan(raidPlan().id)
			ns.db.ui.partyMode = "assignments"
			ns.UI.SelectTab("assignments")
			ns.UI.RefreshPage()
		end,
		window = window,
	},
	{
		name = "gear-dropdown",
		setup = function()
			openPlan("hall-of-thanes", "gear")
			click(page().panels.gear.inner.slot)
		end,
		window = function()
			return rawget(_G, "DungeonPlannerPopup")
		end,
		teardown = closeAll,
	},
	{
		-- A boss marker selected on a provider's map: the details pane with the boss header, level and drops.
		name = "boss-detail",
		setup = function()
			openPlan("hall-of-thanes", "map")
			page().panels.map.canvas:ResetView() -- the whole map (not where an earlier view left it)
			local plan = ns.UI.ctx:Plan()
			for _, m in ipairs(plan.markers) do
				if m.kind == "boss" and m.label == "Magmatus" then
					ns.UI.ctx.selectedMarker = m.id
				end
			end
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			ns.UI.ctx.selectedMarker = nil
		end,
	},
	{
		-- The bundled facts alone (no provider): a Deadmines boss with its level, abilities (spell icon, tags, note) and drops.
		name = "boss-detail-bundled",
		setup = function()
			openPlan("the-deadmines", "map")
			local plan = ns.UI.ctx:Plan()
			for _, m in ipairs(plan.markers) do
				if m.kind == "boss" and m.label == "Mr. Smite" then
					ns.UI.ctx.selectedMarker = m.id
				end
			end
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			ns.UI.ctx.selectedMarker = nil
		end,
	},
	-- A pack with a long name selected: the details pane's title stops before its close button, cut after a word.
	{
		name = "pack-detail",
		setup = function()
			openPlan("wailing-caverns", "map")
			ns.UI.ctx.selectedMarker = "m12"
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			ns.UI.ctx.selectedMarker = nil
		end,
	},
	{
		name = "map-classic",
		setup = function()
			openPlan("the-deadmines", "map")
		end,
		window = window,
	},
	-- A plan made through New plan inside the Deadmines on a German client (the instance's name in German, its map ID):
	-- the same map tiles, enemies and floors as the English plan (Data/InstanceIdentity.lua).
	{
		name = "map-localized",
		setup = function()
			closeAll()
			V.saved = { info = _G.GetInstanceInfo, best = _G.C_Map.GetBestMapForUnit }
			_G.GetInstanceInfo = function()
				return "Die Todesminen", "party", 1, "Normal", 5, 0, false, ns.TravelData.instances["The Deadmines"].iid
			end
			_G.C_Map.GetBestMapForUnit = function()
				return nil
			end
			ns.db.settings.preferProviderMaps = true
			ns.MinimapArt.Reset()
			V.localized = ns.Home.CreatePlan("blank", "Neuer Plan", nil)
			ns.UI.SelectTab("map")
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			_G.GetInstanceInfo, _G.C_Map.GetBestMapForUnit = V.saved.info, V.saved.best
			ns.DB.DeletePlan(V.localized.id)
			V.localized = nil
		end,
	},
	{
		name = "map-minimap",
		setup = function()
			openPlan("hall-of-thanes", "map", true)
		end,
		window = window,
	},
	-- The same in the game's own minimap colours (settings.mapColors "game"): the route on dark art.
	{
		name = "map-minimap-dark",
		setup = function()
			ns.db.settings.mapColors = "game"
			openPlan("hall-of-thanes", "map", true)
		end,
		window = window,
		teardown = function()
			ns.db.settings.mapColors = "parchment"
		end,
	},
	-- Santiago Reyes' bundled map (Data/ReyesMaps.lua) with no other addon installed: the map, the plan on it and the
	-- "Map by Santiago Reyes" chip.
	{
		name = "map-reyes",
		setup = function()
			mock.RemoveProviders()
			ns.Providers.Reset()
			ns.Providers.ResetCaches()
			ns.ReyesMaps.Reset()
			openPlan("hall-of-thanes", "map")
		end,
		window = window,
		teardown = function()
			V.installProviders()
			ns.ReyesMaps.Reset()
		end,
	},
	-- Ruins of Lordaeron on Santiago Reyes' map with the player in one of its areas (the mock names an area "Area <ID>"):
	-- the "You are here (approx.)" marker (UI/MapHere.lua) at the middle of that area.
	{
		name = "map-subzone",
		setup = function()
			mock.RemoveProviders()
			ns.Providers.Reset()
			ns.Providers.ResetCaches()
			ns.ReyesMaps.Reset()
			local data = ns.SubzoneData.ruinsoflordaeron
			V.savedHere = { info = _G.GetInstanceInfo, zone = rawget(_G, "GetZoneText"), sub = mock.subzone }
			_G.GetInstanceInfo = function()
				return "Ruins of Lordaeron", "party", 1, "Normal", 5, 0, false, data.iid
			end
			_G.GetZoneText = function()
				return "Ruins of Lordaeron"
			end
			mock.subzone = "Area " .. data[1].a
			ns.Subzones.Reset()
			mock.FireEvent("ZONE_CHANGED")
			openPlan("ruins-of-lordaeron", "map")
		end,
		window = window,
		teardown = function()
			_G.GetInstanceInfo, _G.GetZoneText, mock.subzone = V.savedHere.info, V.savedHere.zone, V.savedHere.sub
			mock.FireEvent("ZONE_CHANGED")
			V.installProviders()
			ns.ReyesMaps.Reset()
		end,
	},
	-- The same with the group's rooms (UI/MapGroup.lua): two members in one area, one alone, one in the player's area
	-- on the edge of the marker, each a dot in their class colour with their initial.
	{
		name = "map-group-rooms",
		setup = function()
			mock.RemoveProviders()
			ns.Providers.Reset()
			ns.Providers.ResetCaches()
			ns.ReyesMaps.Reset()
			local data = ns.SubzoneData.ruinsoflordaeron
			V.savedHere = { info = _G.GetInstanceInfo, zone = rawget(_G, "GetZoneText"), sub = mock.subzone }
			_G.GetInstanceInfo = function()
				return "Ruins of Lordaeron", "party", 1, "Normal", 5, 0, false, data.iid
			end
			_G.GetZoneText = function()
				return "Ruins of Lordaeron"
			end
			mock.subzone = "Area " .. data[1].a
			ns.Subzones.Reset()
			party(true)
			mock.FireEvent("GROUP_ROSTER_UPDATE")
			local key = ns.Subzones.Key
			ns.GroupRooms.state = ns.Rooms.New()
			ns.GroupRooms.state.members = { Aldra = { iid = data.iid, area = key(data[4]), at = 0 },
				Bram = { iid = data.iid, area = key(data[4]), at = 0 }, Corin = { iid = data.iid, area = key(data[1]), at = 0 },
				Dessa = { iid = data.iid, area = key(data[2]), at = 0 } }
			mock.FireEvent("ZONE_CHANGED")
			openPlan("ruins-of-lordaeron", "map")
		end,
		window = window,
		teardown = function()
			_G.GetInstanceInfo, _G.GetZoneText, mock.subzone = V.savedHere.info, V.savedHere.zone, V.savedHere.sub
			party(false)
			mock.FireEvent("GROUP_ROSTER_UPDATE")
			ns.GroupRooms.state = ns.Rooms.New()
			mock.FireEvent("ZONE_CHANGED")
			V.installProviders()
			ns.ReyesMaps.Reset()
		end,
	},
	-- One map family: a classic dungeon on its old tiles (Ragefire Chasm: every kind of step in the side panel, a label
	-- at the map's edge), an outdoor minimap floor (Ruins of Lordaeron) and a building floor (Blackmaw Hold, floor 2).
	{
		name = "map-ragefire",
		setup = function()
			openPlan("ragefire-chasm", "map")
		end,
		window = window,
	},
	-- Wailing Caverns' recommended plan: a long route that bends, doubles back and crosses itself (the loops around
	-- Lord Pythas and Lord Serpentis), at the default and the smallest window size, and on run mode's mini map.
	{
		name = "map-wailing",
		setup = function()
			openPlan("wailing-caverns", "map")
		end,
		window = window,
	},
	-- The same with the pointer over a leg of the route (the longest, Kresh to Verdan the Everliving, walked out and
	-- back): that leg drawn above the rest, brighter and wider, with its arrows; the rest dimmed (UI/MapRoutes.lua
	-- SetRouteHover).
	{
		name = "map-wailing-hover",
		setup = function()
			openPlan("wailing-caverns", "map")
			local best
			for _, s in ipairs(ns.UI.ctx:Steps()) do
				if s.stop and s.route and (not best or s.to - s.from > best.to - best.from) then
					best = s
				end
			end
			page().panels.map.canvas:SetRouteHover({ route = best.route, from = best.from, to = best.to }, "map")
		end,
		window = window,
		teardown = function()
			page().panels.map.canvas:SetRouteHover(nil)
		end,
	},
	{
		name = "map-wailing-min",
		setup = function()
			resize(880, 560)
			openPlan("wailing-caverns", "map")
		end,
		window = window,
		teardown = function()
			resize()
		end,
	},
	{
		name = "runmode-wailing",
		setup = function()
			openPlan("wailing-caverns", "map")
			ns.UI.FocusStep(math.floor((#ns.UI.ctx:Steps() + 1) / 2), { stay = true })
			ns.RunMode.Show()
			ns.RunMode.Refresh()
			window():Hide()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerRunFrame")
		end,
		teardown = function()
			closeAll()
			window():Show()
		end,
	},
	{
		name = "map-outdoor",
		setup = function()
			openPlan("ruins-of-lordaeron", "map", true)
		end,
		window = window,
	},
	{
		name = "map-building",
		setup = function()
			openPlan("blackmaw-hold", "map", true)
			ns.UI.ctx.floor = 2
			ns.UI.RefreshPage()
		end,
		window = window,
	},
	-- Floors (Data/Floors.lua, UI/Panels/FloorBar.lua): Shaper's Terrace has three, one of them only on Santiago Reyes'
	-- map (the Prismatic Talus, in no plan): the tabs, that floor shown. Lower Blackrock Spire has six: the name between
	-- arrows, and the toolbar's list.
	{
		name = "map-floors-3",
		setup = function()
			openPlan("shapers-terrace", "map")
			ns.UI.GoToFloor(3)
		end,
		window = window,
	},
	{
		name = "map-floors-6",
		setup = function()
			openPlan("lower-blackrock-spire", "map")
			ns.UI.GoToFloor(4)
		end,
		window = window,
	},
	{
		name = "map-raid",
		setup = function()
			openPlan("molten-core", "map")
		end,
		window = window,
	},
	-- The legend folded to its title: Molten Core's painted title in that corner shows.
	{
		name = "map-raid-folded",
		setup = function()
			ns.db.ui.legendFolded = true
			openPlan("molten-core", "map")
		end,
		window = window,
		teardown = function()
			ns.db.ui.legendFolded = nil
		end,
	},
	-- The legend opened by the player (untouched it folds over the map): the Party positions row's focus hint.
	{
		name = "map-legend-open",
		setup = function()
			ns.db.ui.legendFolded = false
			openPlan("hall-of-thanes", "map")
		end,
		window = window,
		teardown = function()
			ns.db.ui.legendFolded = nil
		end,
	},
	{
		name = "map-draw",
		setup = function()
			openOwn("map", "draw")
		end,
		window = window,
	},
	{
		name = "map-snap",
		setup = snapView,
		window = window,
		teardown = function()
			ns.UI.ctx.tool, ns.UI.ctx.activeRoute = "select", nil
		end,
	},
	{
		name = "map-min",
		setup = function()
			resize(880, 560)
			openOwn("map", "draw")
		end,
		window = window,
		teardown = function()
			resize()
		end,
	},
	{
		name = "map-large",
		setup = function()
			resize(1500, 940)
			openOwn("map", "select")
		end,
		window = window,
		teardown = function()
			resize()
		end,
	},
	{
		name = "notes-min",
		setup = function()
			resize(880, 560)
			openPlan("hall-of-thanes", "plan")
		end,
		window = window,
		teardown = function()
			resize()
		end,
	},
	{
		name = "notes-own",
		setup = function()
			openOwn("plan", "select")
		end,
		window = window,
	},
	homeView("plans"),
	homeView("shared"),
	runMode("first"),
	runMode("middle"),
	runMode("last"),
	runModeDrift(),
	runModeSync("follow"),
	runModeSync("lead"),
	runModeSync("ask"),
	pagesView("party-pages"),
	pagesView("party-pages-min", 880, 560),
	-- Forever's raids on the game's minimap pictures: Hyjal Summit's outdoor floor, The Barrow Deeps' caves, run mode on
	-- a boss and the raid pages of a copy.
	{
		name = "map-hyjal-summit",
		setup = function()
			openPlan("hyjal-summit", "map")
		end,
		window = window,
	},
	{
		name = "map-barrow-deeps",
		setup = function()
			openPlan("barrow-deeps", "map")
		end,
		window = window,
	},
	{
		name = "runmode-barrow-deeps",
		setup = function()
			openPlan("barrow-deeps", "map")
			ns.UI.FocusStep(3, { stay = true })
			ns.RunMode.Show()
			ns.RunMode.Refresh()
			window():Hide()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerRunFrame")
		end,
		teardown = function()
			closeAll()
			window():Show()
		end,
	},
	{
		name = "party-pages-barrow-deeps",
		setup = function()
			closeAll()
			ns.UI.SelectPlan(ns.Bundled.PREFIX .. "barrow-deeps")
			local copy = ns.UI.CopyPlan(ns.UI.ctx:Plan())
			ns.Pages.Add(copy, "Chillhowl", "e1")
			ns.UI.SelectPlan(copy.id)
			ns.db.ui.partyMode = "pages"
			ns.UI.SelectTab("assignments")
			ns.UI.RefreshPage()
		end,
		window = window,
		teardown = function()
			ns.db.ui.partyMode = "assignments"
		end,
	},
	notesWindow(),
	notesEmpty(),
	shareTracking(),
	shareTracking(true),
	{
		name = "debug",
		setup = function()
			closeAll()
			ns.Slash.Debug()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerDialog")
		end,
		teardown = closeAll,
	},
	{
		name = "report",
		setup = function()
			openPlan("hall-of-thanes", "map")
			ns.Errors.Clear()
			ns.Errors.Record("Interface\\AddOns\\DungeonPlanner\\UI\\MapCanvas.lua:612: attempt to index field 'floor' (a nil value)")
			ns.Errors.Record("Interface\\AddOns\\DungeonPlanner\\UI\\MapCanvas.lua:612: attempt to index field 'floor' (a nil value)")
			ns.ReportFrame.Show()
			local f = ns.ReportFrame.Frame()
			f.what:SetValue("The map stays empty after I switch floors in Blackmaw Hold.")
			ns.ReportFrame.Update()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerReportFrame")
		end,
		teardown = function()
			ns.Errors.Clear()
			ns.ReportFrame.Frame():Hide()
		end,
	},
	{
		name = "news-welcome",
		setup = function()
			closeAll()
			ns.NewsFrame.Show("welcome")
		end,
		window = function()
			return rawget(_G, "DungeonPlannerNewsFrame")
		end,
		teardown = function()
			ns.NewsFrame.Frame():Hide()
		end,
	},
	{
		name = "news-update",
		setup = function()
			closeAll()
			ns.NewsFrame.Show("news", ns.WhatsNew.Versions()[1]) -- the newest card, the one players see next
		end,
		window = function()
			return rawget(_G, "DungeonPlannerNewsFrame")
		end,
		teardown = function()
			ns.NewsFrame.Frame():Hide()
		end,
	},
	{
		name = "confirm",
		setup = function()
			openOwn("map", "draw")
			page().panels.map.drawBar:ClearAll()
		end,
		window = function()
			return rawget(_G, "DungeonPlannerDialog")
		end,
		teardown = closeAll,
	},
}

-- Sequences (wowui.views): one interaction as several frames (`seq-<name>-NN`), each frame the state after the next
-- step, for `wowui gif` (AGENTS.md, "Seeing the UI"). A step does what the click does (UI.FocusStep, RunMode.Step, the
-- model's route functions followed by DB.Changed); `finish` runs after the last frame. The captions, crops and timing
-- are in tools/gif_sequences.json.
local Views = require("wowui.views")
local function sequence(name, steps, windowFn, finish)
	return Views.Sequence(name, steps, { window = windowFn or window, finish = finish })
end

-- The plan the sequences show: a classic dungeon on the game's old map tiles, with few enough steps that the list needs no
-- scroll bar (the renderer does not draw one). Not one of Santiago Reyes' maps (docs/media/README.md).
local SEQ_PLAN = "scarlet-monastery-library"

-- Clicking steps in the list: the map follows (floor, route segment, pull or boss, centred view).
local function stepsSequence()
	local steps = {}
	for i, index in ipairs({ 1, 2, 3, 4, 5 }) do
		steps[i] = function()
			if i == 1 then
				openPlan(SEQ_PLAN, "map")
			end
			ns.UI.FocusStep(index)
		end
	end
	return sequence("steps", steps, window, closeAll)
end

-- Run mode, Next, Next: the small window and the map behind it follow.
local function runModeSequence()
	local realAbilities
	local steps = {
		function()
			-- The next boss's ability icons are spell pictures this machine has not downloaded: the renderer would draw red
			-- question marks. For these frames the boss has no listed abilities (the text under the title stays).
			realAbilities = ns.BossInfo.KeyAbilities
			ns.BossInfo.KeyAbilities = function()
				return {}
			end
			openPlan(SEQ_PLAN, "map")
			ns.UI.FocusStep(2, { stay = true })
			ns.RunMode.Show()
			ns.RunMode.Refresh()
		end,
	}
	for i = 2, 3 do
		steps[i] = function()
			ns.RunMode.Step(1)
		end
	end
	return sequence("runmode", steps, window, function()
		ns.BossInfo.KeyAbilities = realAbilities
		closeAll()
	end)
end

-- Drawing a route: an own copy of the sequences' plan without its routes, the Route tool, a bend per click, the last click on
-- a boss as a numbered stop (Shift-click), then right-click ends it.
local routePlan
local function routeSequence()
	local spots = { { 0.13, 0.25 }, { 0.20, 0.27 }, { 0.20, 0.65 }, { 0.29, 0.67 }, { 0.29, 0.80 } }
	local steps = {}
	local function add(i)
		local plan, route = routePlan, routePlan.routes[1]
		ns.Plan.AddRoutePoint(plan, route.id, spots[i][1], spots[i][2])
		if i == 1 or i == #spots then
			ns.Plan.SetRouteStop(plan, route.id, #route.points, true)
		end
		ns.DB.Changed(plan, "routes")
	end
	for i = 0, #spots do
		steps[i + 1] = function()
			if i == 0 then
				closeAll()
				ns.UI.SelectPlan(ns.Bundled.PREFIX .. SEQ_PLAN)
				routePlan = ns.UI.CopyPlan(ns.UI.ctx:Plan())
				routePlan.routes = {}
				ns.Plan.AddRoute(routePlan, 1, "", 2)
				ns.DB.Changed(routePlan, "routes")
				ns.UI.SelectPlan(routePlan.id)
				ns.UI.ctx.tool = "route"
				ns.UI.SelectTab("map")
				ns.UI.ctx.activeRoute = routePlan.routes[1].id
			else
				add(i)
			end
			if i == #spots then
				ns.UI.ctx.activeRoute = nil -- right-click: the route is finished
			end
			ns.UI.RefreshPage()
		end
	end
	return sequence("route", steps, window, function()
		ns.UI.ctx.tool = "select"
		if routePlan then
			ns.DB.DeletePlan(routePlan.id)
			routePlan = nil
		end
		closeAll()
	end)
end

-- The instance picker's search: every row, then fewer as the words grow.
local function pickerSequence()
	local queries = { "forever", "bl", "blackmaw" }
	local steps = {}
	local realFileID
	for i, query in ipairs(queries) do
		steps[i] = function()
			if i == 1 then
				realFileID = _G.GetFileIDFromPath
				-- The loading screens of the classic dungeons (the rows' pictures) are in the client but not on this
				-- machine, so the renderer draws a grey placeholder: for these frames the client "lacks" them and the rows
				-- show their parchment icons instead.
				_G.GetFileIDFromPath = function(path)
					if type(path) == "string" and path:find("LoadingScreens", 1, true) then
						return nil
					end
					return realFileID(path)
				end
				ns.GameFiles.Reset()
				openPlan(SEQ_PLAN, "map")
				ns.InstancePicker.Open(page().instancePick, ns.UI.ctx:Instance())
			end
			local edit = rawget(_G, "DungeonPlannerPopup").search.edit
			edit:SetText(query)
			mock.FireScript(edit, "OnTextChanged", true)
		end
	end
	return sequence("picker", steps, function()
		return rawget(_G, "DungeonPlannerPopup")
	end, function()
		_G.GetFileIDFromPath = realFileID
		ns.GameFiles.Reset()
		closeAll()
	end)
end

for _, make in ipairs({ stepsSequence, runModeSequence, routeSequence, pickerSequence }) do
	for _, view in ipairs(make()) do
		V.views[#V.views + 1] = view
	end
end

-- The client: the mock's API, set up like WoW: Forever.
-- The made-up installed addons (tests/wowmock.lua), with the provider's real picture path (the made-up data's is not a
-- usable one).
function V.installProviders()
	mock.InstallProviders()
	local maps = _G.ForeverDungeonJournal_NS.DUNGEON_MAPS
	maps["Hall of Thanes"].floors[1].texture = "Interface\\AddOns\\ForeverDungeonJournal\\Media\\HallOfThanesMap"
	if ns.Providers then
		ns.Providers.Reset()
		ns.Providers.ResetCaches()
	end
end

function V.install(ctx)
	mock = ctx.mock
	local locale = "enUS"
	for i, a in ipairs(ctx.args.rest) do
		if a == "--locale" then
			locale = ctx.args.rest[i + 1] or locale
		end
	end
	mock.locale = locale
	mock.Install()
	-- WoW: Forever: the Adventure Guide has no instances (docs/COMPATIBILITY.md section 9).
	mock.journal.tiers = {}
	mock.gameRules = { [77] = true }
	V.installProviders()
	-- Made-up item names for the made-up drops (the mock's own are "Item <id>").
	local names = { [900101] = "Test Choker", [900102] = "Test Boots", [900103] = "Test Blade", [900150] = "Test Summoning Stone",
		[14540] = "Taragaman the Hungerer's Heart" } -- Ragefire Chasm's quest item, by its plan's label
	_G.C_Item.GetItemNameByID = function(id)
		return names[id] or ("Item " .. id)
	end
	-- Map names: the client's own (unknown here: the plans' names show, as for instances the client does not list).
	_G.C_Map.GetMapInfo = function(id)
		return { mapID = id }
	end
	-- Class colours and icons as the client has them (a few classes; their real shape).
	_G.RAID_CLASS_COLORS = {
		MAGE = { r = 0.25, g = 0.78, b = 0.92, colorStr = "ff3fc7eb" },
		WARRIOR = { r = 0.78, g = 0.61, b = 0.43, colorStr = "ffc69b6d" },
		PRIEST = { r = 1, g = 1, b = 1, colorStr = "ffffffff" },
		ROGUE = { r = 1, g = 0.96, b = 0.41, colorStr = "fffff468" },
	}
	_G.CLASS_ICON_TCOORDS = {
		WARRIOR = { 0, 0.25, 0, 0.25 },
		MAGE = { 0.25, 0.49609375, 0, 0.25 },
		ROGUE = { 0.49609375, 0.7421875, 0, 0.25 },
		PRIEST = { 0.49609375, 0.7421875, 0.25, 0.5 },
	}
	_G.GetNumClasses = function()
		return 4
	end
	_G.GetClassInfo = function(i)
		local list = { { "Warrior", "WARRIOR" }, { "Mage", "MAGE" }, { "Rogue", "ROGUE" }, { "Priest", "PRIEST" } }
		return list[i][1], list[i][2], i
	end
	-- Classic dungeon floors have no C_Map art on this client; the old tiles (Data/GameFiles.lua) are used by name.
	_G.C_Map.GetMapArtLayers = function()
		return {}
	end
	_G.C_Map.GetMapArtLayerTextures = function()
		return {}
	end
end

-- Before the views (layout is on now): the addon, a login, the window.
function V.prepare()
	_G.DungeonPlannerDB = nil
	mock.LoadAddon(".", "DungeonPlanner.toc", "DungeonPlanner", ns)
	mock.KnowArt(ns)
	mock.FireEvent("ADDON_LOADED", "DungeonPlanner")
	mock.loggedIn = true
	mock.FireEvent("PLAYER_LOGIN")
	mock.FireEvent("PLAYER_ENTERING_WORLD", true, false)
	ns.UI.Toggle()
end

V.meta = function(_, view)
	return { addon = "DungeonPlanner", view = view.name, locale = mock and mock.locale }
end

V.baseline = "tests/ui_lint_baseline.txt"
-- By design: the window template's portrait sits over its top-left corner.
V.lintIgnore = { "^outside%-window | [%w_.]*PortraitContainer" }
-- The game face is not in the repository: without a font folder (CI), text is measured with the bundled Alegreya
-- Sans, widened by 1.22: Friz Quadrata's advances over Alegreya's, summed over the UI's English strings.
V.fallbackFont = "Media/Fonts/AlegreyaSans-Medium.ttf"
V.fallbackScale = 1.22
V.fontRoots = { { "Interface\\AddOns\\DungeonPlanner\\", "." } }
-- The game's answers the layout depends on, recorded from a local install (file IDs and sizes only, no pixels; AGENTS.md
-- "Seeing the UI"): which files the client has (GetFileIDFromPath), atlas sizes, and the size a texture given none takes.
-- CI has no game, so with these the dump takes the branches it takes in game.
V.sizes = "tests/ui-sizes.json"

return V
