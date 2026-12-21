-- Edits that touch more than the thing edited: stop numbers across routes, raid groups, objective ticks, imported
-- packs, and a setting changed in the first session.
local T = ...
local ns = T.ns
local Plan, Steps, Progress, DB, Codec = ns.Plan, ns.Steps, ns.Progress, ns.DB, ns.Codec

-- The run's order, without what renumbering may change.
local function order(plan)
	local out = {}
	for i, s in ipairs(Steps.Build(plan)) do
		out[i] = s.kind .. ":" .. tostring(s.pull or s.encounter or s.marker or s.objective or "")
	end
	return table.concat(out, " ")
end

local function stops(plan)
	local out = {}
	for _, route in ipairs(plan.routes) do
		for _, point in ipairs(route.points) do
			out[#out + 1] = point.step and tostring(point.step) or "-"
		end
	end
	return table.concat(out, " ")
end

T.case("Route stops: one count over a route per floor, whichever route is edited", function()
	local plan = Plan.New({ name = "Two floors", instance = { name = "Z", kind = "dungeon" } })
	Plan.SetFloors(plan, { { name = "First" }, { name = "Second" } })
	local first, second = Plan.AddRoute(plan, 1, "One"), Plan.AddRoute(plan, 2, "Two")
	local function stop(route, x)
		Plan.AddRoutePoint(plan, route.id, x, 0.5)
		Plan.SetRouteStop(plan, route.id, #route.points, true)
	end
	stop(first, 0.1)
	stop(first, 0.2)
	stop(second, 0.1)
	stop(second, 0.2)
	T.eq(stops(plan), "1 2 3 4")
	stop(first, 0.3)
	T.eq(stops(plan), "1 2 3 4 5", "a stop added on the first floor moves the second floor's on")
	Plan.SetRouteStop(plan, second.id, 1, false)
	T.eq(stops(plan), "1 2 3 - 4")
	Plan.SetRouteStop(plan, second.id, 1, true)
	T.eq(stops(plan), "1 2 3 4 5")
end)

T.case("Route stops: renumbering a copy of any recommended plan keeps its order of steps", function()
	local several = 0
	for _, bundled in ipairs(ns.Bundled.All()) do
		if #bundled.routes > 1 then
			several = several + 1
			local copy = Plan.Duplicate(bundled)
			Plan.RenumberStops(copy)
			T.eq(order(copy), order(bundled), bundled.name)
		end
	end
	T.ok(several > 0)
end)

T.case("Plan.SetGroup: a full group refuses a player without taking them out of their own", function()
	local plan = Plan.New({})
	Plan.SetGroup(plan, "Mover", 1)
	for i = 1, 5 do
		Plan.SetGroup(plan, "P" .. i, 2)
	end
	local ok, err = Plan.SetGroup(plan, "Mover", 2)
	T.eq(ok, nil)
	T.eq(err, "limit")
	T.eq(plan.groups[1][1], "Mover")
	T.ok(Plan.SetGroup(plan, "P1", 2), "already in the full group")
	T.eq(#plan.groups[2], 5)
end)

local function withSavedData(fn)
	local saved, adb, db, info, char, fresh = _G.DungeonPlannerDB, ns.adb, ns.db, ns.dbInfo, ns.char, ns.freshInstall
	_G.DungeonPlannerDB = nil
	DB.Init()
	local ok, err = pcall(fn)
	_G.DungeonPlannerDB = saved
	ns.adb, ns.db, ns.dbInfo, ns.char, ns.freshInstall = adb, db, info, char, fresh
	T.ok(ok, err)
end

T.case("Prefer drawn maps: switched off in the first session, it stays off in the next", function()
	withSavedData(function()
		ns.db.settings.preferProviderMaps = false
		_G.DungeonPlannerDB = ns.Util.DeepCopy(_G.DungeonPlannerDB)
		DB.Init()
		T.eq(ns.db.settings.preferProviderMaps, false)
	end)
end)

T.case("Import with replace: two plans of a pack with one name both arrive; ticks stay with unchanged objectives", function()
	withSavedData(function()
		local instance = { name = "Z", kind = "dungeon" }
		local mine = Plan.New({ name = "Same", instance = instance })
		local kept, changed = Plan.AddObjective(mine, "Bring the key"), Plan.AddObjective(mine, "Kill the rare")
		DB.AddPlan(mine)
		local a = ns.Util.DeepCopy(mine)
		a.objectives[2].text = "Skip the rare"
		local b = Plan.New({ name = "Same", instance = instance })
		local store = ns.char.progress
		Progress.SetObjective(store, mine.id, kept.id, true)
		Progress.SetObjective(store, mine.id, changed.id, true)
		local ok, _, added, replaced = DB.ImportString(assert(Codec.ExportPack("Pack", "", { a, b })), nil, { replace = true })
		T.ok(ok)
		T.eq(#added, 2)
		T.eq(#replaced, 1)
		T.eq(#DB.Plans(), 2)
		T.eq(DB.GetPlan(mine.id).objectives[2].text, "Skip the rare")
		T.ok(Progress.IsObjectiveDone(store, mine.id, kept.id))
		T.ok(not Progress.IsObjectiveDone(store, mine.id, changed.id), "another objective under the same ID")
	end)
end)

local function named(name)
	return Plan.New({ name = name, instance = { name = "Z", kind = "dungeon" } })
end

local function importReplacing(plans)
	local ok, _, added, replaced = DB.ImportString(assert(Codec.ExportPack("Pack", "", plans)), nil, { replace = true })
	T.ok(ok)
	return #added, #replaced, #DB.Plans()
end

T.case("Import with replace: a plan the pack has just added is not replaced by the next one", function()
	withSavedData(function()
		DB.AddPlan(named("Other"))
		local added, replaced, saved = importReplacing({ named("Other"), named("Y"), named("Y") })
		T.eq(added, 3)
		T.eq(replaced, 1)
		T.eq(saved, 3)
	end)
end)

T.case("Import with replace: same-named plans replace each saved one once, the rest are added", function()
	withSavedData(function()
		DB.AddPlan(named("Same"))
		local added, replaced, saved = importReplacing({ named("Same"), named("Same"), named("Same") })
		T.eq(added, 3)
		T.eq(replaced, 1)
		T.eq(saved, 3)
		local _, again, savedAgain = importReplacing({ named("Same"), named("Same"), named("Same") })
		T.eq(again, 3, "every saved plan of that name is found")
		T.eq(savedAgain, 3)
	end)
end)

T.case("Undo: an objective added after an undo is not ticked by the undone one", function()
	withSavedData(function()
		local ctx = ns.UI.ctx
		local plan = DB.AddPlan(Plan.New({ name = "Undo", instance = { name = "Z", kind = "dungeon" } }))
		local selected = ns.db.ui.selectedPlan
		ns.db.ui.selectedPlan = plan.id
		ns.UI.ResetUndo(plan)
		local undone = Plan.AddObjective(plan, "Bring the key")
		ctx:Changed("objectives")
		Progress.SetObjective(ns.char.progress, plan.id, undone.id, true)
		ctx:Undo()
		T.eq(#plan.objectives, 0)
		local new = Plan.AddObjective(plan, "Kill the rare")
		T.ok(not Progress.IsObjectiveDone(ns.char.progress, plan.id, new.id))
		ns.db.ui.selectedPlan = selected
		ns.UI.ResetUndo(nil)
	end)
end)
