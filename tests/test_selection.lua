-- What belongs to the selected plan, floor, marker or drawing, when another one is selected (UI/MainFrame.lua, the panels,
-- run mode, the Notes window, dialogs).
local T = ...
local ns, mock = T.ns, T.mock
local UI, ctx, Drawing = ns.UI, ns.UI.ctx, ns.Drawing

local function newPlan(id, over)
	local t = {
		id = id,
		name = "Plan " .. id,
		instance = { name = "Keep " .. id, kind = "dungeon" },
		floors = { { name = "Upper" }, { name = "Lower" } },
		pulls = { { id = "u1", name = "Gate pack" }, { id = "u2", name = "Hall pack" } },
		encounters = { { id = "e1", name = "First of " .. id }, { id = "e2", name = "Second of " .. id } },
		markers = {
			{ id = "m1", floor = 1, x = 0.3, y = 0.5, kind = "pack", pull = "u1" },
			{ id = "m2", floor = 1, x = 0.6, y = 0.4, kind = "boss", encounter = "e1", pull = "u2" },
			{ id = "m3", floor = 2, x = 0.5, y = 0.5, kind = "boss", encounter = "e2" },
		},
	}
	for k, v in pairs(over or {}) do
		t[k] = v
	end
	return assert(ns.Validate.Plan(t))
end

local function draw(plan, floor)
	return assert(Drawing.Add(plan, floor, "arrow", { 0.1, 0.1, 0.4, 0.4 }, { color = 1, width = 1 }))
end

local function login()
	mock.FireEvent("ADDON_LOADED", "DungeonPlanner")
	mock.loggedIn = true
	mock.FireEvent("PLAYER_LOGIN")
	mock.FireEvent("PLAYER_ENTERING_WORLD", true, false)
end

T.case("Undo after a login takes back the first edit of the plan left open", function()
	if _G.DungeonPlannerDB then
		-- This run has logged in already: a run of this file alone does it with the saved data below.
		local out, exited = T.runLua("tests/run.lua --file selection \"Undo after a login\"")
		T.ok(exited, out)
		return
	end
	local plan = newPlan("a")
	draw(plan, 1)
	_G.DungeonPlannerDB = { global = { schema = ns.DB.SCHEMA, plans = { a = plan } }, profiles = { Default = { ui = { selectedPlan = "a" } } } }
	login()
	T.eq(ctx:Plan() and ctx:Plan().name, "Plan a")
	Drawing.Clear(ctx:Plan())
	ctx:Changed("drawings")
	T.ok(ctx:CanUndo())
	ctx:Undo()
	T.eq(Drawing.Count(ctx:Plan()), 1)
end)

local function page()
	return _G.DungeonPlannerMainFrame.instancePage
end

local function dialog()
	return _G.DungeonPlannerDialog
end

-- Runs fn(a, b) with two own plans, the window open on a's map.
local function scenario(fn)
	if not _G.DungeonPlannerDB then
		login()
	end
	mock.Advance(0.1)
	local shown, selected, tab = UI.IsShown(), ns.db.ui.selectedPlan, ns.db.ui.tab
	local a, b = ns.DB.AddPlan(newPlan("sela")), ns.DB.AddPlan(newPlan("selb"))
	if not shown then
		UI.Toggle()
	end
	UI.SelectPlan(a.id)
	UI.SelectTab("map")
	local ok, err = pcall(fn, a, b)
	for _ = 1, 10 do
		if dialog() and dialog():IsShown() then
			dialog():Hide()
		end
	end
	ns.RunMode.Hide()
	ns.NotesFrame.Close()
	ctx.tool, ctx.currentPull = "select", nil
	ns.DB.DeletePlan(a.id)
	ns.DB.DeletePlan(b.id)
	UI.SelectPlan(selected, true)
	UI.SelectTab(tab)
	if not shown then
		UI.Toggle()
	end
	T.ok(ok, err)
end

T.case("Profile change: the floor, the history and run mode follow the new profile's plan", function()
	scenario(function(a, b)
		ns.RunMode.Show()
		UI.GoToFloor(2)
		ns.db.ui.selectedPlan = b.id
		ns:Fire("PROFILE_CHANGED")
		T.eq(ctx.floor, 1)
		T.eq(UI.history.key, b.id)
		T.ok(_G.DungeonPlannerRunFrame.planName:GetText():find(b.name, 1, true))
		T.ok(a)
	end)
end)

T.case("Pull tool: a second click takes the marker out of the pull; so does its menu", function()
	scenario(function(a)
		local canvas = page().panels.map.canvas
		ctx.tool, ctx.currentPull = "pull", "u2"
		canvas.cb.onSelectMarker("m1")
		T.eq(a.markers[1].pull, "u2")
		canvas.cb.onSelectMarker("m1")
		T.eq(a.markers[1].pull, nil)
		canvas.cb.onMarkerMenu("m2", canvas)
		mock.lastMenu:Click("Remove from current pull")
		T.eq(a.markers[2].pull, nil)
	end)
end)

T.case("Dialogs: an answer given after another plan or floor came up does not touch that one", function()
	scenario(function(a, b)
		draw(a, 1)
		draw(a, 2)
		draw(b, 1)
		local bar = page().panels.map.drawBar
		bar:ClearFloor()
		UI.GoToFloor(2)
		mock.Click(dialog().buttons[1])
		T.eq(Drawing.Count(a, 1), 0, "the floor it asked about")
		T.eq(Drawing.Count(a, 2), 1)
		bar:ClearAll()
		UI.SelectPlan(b.id)
		mock.Click(dialog().buttons[1])
		T.eq(Drawing.Count(b), 1)
		T.eq(Drawing.Count(a), 1, "nothing is done unseen")
	end)
end)

T.case("Name dialogs: Enter confirms, and a rename is a step of the history", function()
	scenario(function(a)
		UI.PlanMenu(a, page())
		mock.lastMenu:Click("Rename")
		local edit = dialog().input.edit
		edit:SetText("New name")
		mock.FireScript(edit, "OnEnterPressed")
		T.ok(not dialog():IsShown())
		T.eq(a.name, "New name")
		ns.Plan.AddPull(a)
		ctx:Changed("pulls")
		ctx:Undo()
		T.eq(a.name, "New name")
		ctx:Undo()
		T.eq(a.name, "Plan sela")
	end)
end)

T.case("Share: another plan's texts leave the boxes, and a refresh leaves the keyboard alone", function()
	scenario(function(_, b)
		ns.db.ui.shareAdvanced = true
		UI.SelectTab("share")
		local c = page().panels.share.inner.content
		mock.Click(c.exportPlan)
		mock.Click(c.discordMake)
		T.ok(c.discordBox:GetValue():find("Plan sela", 1, true))
		local focused = 0
		local real = c.discordBox.edit.SetFocus
		c.discordBox.edit.SetFocus = function(...)
			focused = focused + 1
			return real(...)
		end
		ns:Fire("PROGRESS_CHANGED")
		T.eq(focused, 0)
		T.ok(c.discordBox:GetValue() ~= "", "the text stays")
		UI.SelectPlan(b.id)
		UI.SelectTab("share")
		c.discordBox.edit.SetFocus = real
		ns.db.ui.shareAdvanced = nil
		T.eq(c.discordBox:GetValue(), "")
		T.eq(c.exportBox:GetValue(), "")
	end)
end)

T.case("Gear: the boss filter does not carry over to another plan's boss with the same ID", function()
	scenario(function(_, b)
		UI.SelectTab("gear")
		local filter = page().panels.gear.inner.encounter
		mock.Click(filter)
		local list = ns.Widgets.ActivePopup()
		for _, row in ipairs(list.pools[list.poolKey].item) do
			if row:IsShown() and row.label:GetText() == "First of sela" then
				mock.Click(row)
				break
			end
		end
		T.eq(filter.label:GetText(), "First of sela")
		UI.SelectPlan(b.id)
		UI.SelectTab("gear")
		T.eq(filter.label:GetText(), "Whole instance")
	end)
end)

T.case("Run mode: an edit, a plan without steps and a deleted plan show at once", function()
	scenario(function(a)
		ns.RunMode.Show()
		local run = _G.DungeonPlannerRunFrame
		UI.FocusStep(1, { stay = true })
		local count = #ctx:Steps()
		table.remove(a.pulls, 1)
		a.markers[1].pull = nil
		ns.DB.Changed(a, "pulls")
		T.ok(#ctx:Steps() < count)
		T.ok(run.counter:GetText():find(tostring(#ctx:Steps()) .. "$"), run.counter:GetText())
		UI.SelectPlan(ns.Bundled.PREFIX .. "hall-of-thanes", true)
		T.ok(run.mapCredit:GetText() ~= "")
		local empty = ns.DB.AddPlan(newPlan("selc", { pulls = {}, encounters = {}, markers = {} }))
		UI.SelectPlan(empty.id, true)
		T.eq(run.mapCredit:GetText(), "")
		for _, f in ipairs(mock.frames) do
			T.ok(not (rawget(f, "spellID") and f:IsVisible() and f:GetParent() == run.boss), "no ability icons")
		end
		ns.DB.DeletePlan(empty.id)
		T.ok(not run.planName:GetText():find("Plan selc", 1, true))
	end)
end)

T.case("Notes window: another plan's pages come with it", function()
	scenario(function(a, b)
		local first = ns.Pages.Add(a, "Page of A")
		ns.Pages.Add(b, "Page of B")
		ns.NotesFrame.Open(first)
		T.eq(_G.DungeonPlannerNotesFrame.pageTitle:GetText(), "Page of A")
		UI.SelectPlan(b.id)
		T.eq(_G.DungeonPlannerNotesFrame.pageTitle:GetText(), "Page of B")
	end)
end)

T.case("Another floor: the selected drawing is let go", function()
	scenario(function(a)
		local shape = draw(a, 1)
		ctx.tool = "draw"
		ctx.selectedShape = shape.id
		UI.GoToFloor(2)
		T.eq(ctx.selectedShape, nil)
		ctx.floor, ctx.selectedShape = 1, shape.id
		for i, step in ipairs(ctx:Steps()) do
			if step.floor == 2 then
				UI.FocusStep(i, { stay = true })
				break
			end
		end
		T.eq(ctx.floor, 2)
		T.eq(ctx.selectedShape, nil)
	end)
end)

-- Keyboard focus as the client has it, for one edit box: the mock's has none.
local function giveFocus(edit)
	local focused = false
	edit.HasFocus = function()
		return focused
	end
	edit.SetFocus = function(self)
		focused = true
		mock.FireScript(self, "OnEditFocusGained")
	end
	edit.ClearFocus = function(self)
		if focused then
			focused = false
			mock.FireScript(self, "OnEditFocusLost")
		end
	end
	edit:SetFocus()
end

T.case("Marker editor: text being typed is kept when the step moves by itself", function()
	scenario(function(a)
		ctx.selectedMarker = "m1"
		page().panels.map:Refresh()
		local editor
		for _, f in ipairs(mock.frames) do
			if rawget(f, "headTip") and rawget(f, "form") then
				editor = f
			end
		end
		local edit = editor.label.edit
		giveFocus(edit)
		edit:SetText("Caster pack")
		UI.FocusStep(2, { stay = true })
		edit:ClearFocus() -- the client does this when the field hides
		edit.HasFocus, edit.SetFocus, edit.ClearFocus = nil, nil, nil
		T.eq(a.markers[1].label, "Caster pack")
		T.eq(ctx.selectedMarker, nil)
	end)
end)

T.case("Boss menu: clicked after another plan came up, it deletes no boss", function()
	scenario(function(a, b)
		UI.SelectTab("encounters")
		for _, f in ipairs(mock.frames) do
			local title = rawget(f, "portrait") and rawget(f, "title")
			if title and f:IsVisible() and title:GetText() == "First of sela" then
				mock.Click(f, "RightButton")
				break
			end
		end
		UI.SelectPlan(b.id)
		mock.lastMenu:Click("Delete boss")
		T.eq(#a.encounters, 2)
		T.eq(#b.encounters, 2)
	end)
end)
