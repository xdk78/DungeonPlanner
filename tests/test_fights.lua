-- Kills and fights as they come from the game (Tracker/Tracker.lua, Tracker/Recorder.lua): a boss mod's report beside the
-- game's own, a run left for a day, a disconnect or a switched off recorder in a fight, and a reset with tracking off.
local T = ...
local ns, mock = T.ns, T.mock
local Progress, RunLog, Tracker, R = ns.Progress, ns.RunLog, ns.Tracker, ns.Recorder

local INSIDE = function()
	return "Test Dungeon", "party", 1, "Normal", 5, 0, false, 9001
end
local OUTSIDE = function()
	return "Elwynn Forest", "none", 0, "", 0, 0, false, 0
end

local function zone(where)
	_G.GetInstanceInfo = where
	mock.FireEvent("PLAYER_ENTERING_WORLD", false, false)
end

-- Runs fn(go) inside the mock's instance with the recorder on and an enemy in sight; go(s) moves every clock.
local function scenario(fn)
	if not _G.DungeonPlannerDB then
		mock.FireEvent("ADDON_LOADED", "DungeonPlanner")
		mock.loggedIn = true
		mock.FireEvent("PLAYER_LOGIN")
	end
	local saved = { progress = ns.char.progress, info = _G.GetInstanceInfo, now = ns.Now, recorder = ns.db.settings.recorder.enabled,
		tracker = ns.db.settings.tracker.enabled, reset = rawget(_G, "INSTANCE_RESET_SUCCESS"), units = mock.units, plates = mock.plates }
	ns.char.progress = Progress.NewStore()
	_G.INSTANCE_RESET_SUCCESS = "%s has been reset."
	Tracker.ResetPatterns()
	mock.units = { nameplate1 = { level = 14, class = "elite", name = "Ghost", hostile = true, combat = true } }
	mock.plates = { "nameplate1" }
	local clock = 1794700000
	ns.Now = function()
		return clock
	end
	local function go(s)
		clock = clock + s
		mock.Advance(s)
	end
	R.SetEnabled(false)
	R.ClearHistory()
	R.SetEnabled(true)
	zone(INSIDE)
	local ok, err = pcall(fn, go)
	mock.inCombat = false
	R.SetEnabled(false)
	R.ClearHistory()
	ns.db.settings.recorder.enabled, ns.db.settings.tracker.enabled = saved.recorder, saved.tracker
	ns.Now, _G.GetInstanceInfo, _G.INSTANCE_RESET_SUCCESS = saved.now, saved.info, saved.reset
	Tracker.ResetPatterns()
	mock.units, mock.plates = saved.units, saved.plates
	ns.char.progress = saved.progress
	Tracker.EndRun()
	T.ok(ok, err)
end

local function combat(on)
	mock.inCombat = on
	mock.FireEvent(on and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
end

local function fight(go, seconds)
	combat(true)
	go(seconds)
	combat(false)
end

T.case("Boss mods: their report counts only where the game's does not come, with the game's ID and name", function()
	if _G.DungeonPlannerDB then
		-- Boss mods are looked for at login: a run of this file alone logs in with one.
		local out, exited = T.runLua("tests/run.lua --file fights \"Boss mods\"")
		T.ok(exited, out)
		return
	end
	local bossMod
	_G.DBM = { RegisterCallback = function(_, _, fn)
		bossMod = fn
	end }
	scenario(function(go)
		local kills, listener = {}, {}
		ns:On("BOSS_KILLED", listener, function(id, name)
			kills[#kills + 1] = id .. ":" .. tostring(name)
		end)
		local function heard()
			local text = table.concat(kills, " ")
			kills = {}
			return text
		end
		go(60)
		bossMod("DBM_Kill", { encounterId = 9901 }) -- first, and with another client's ID
		mock.FireEvent("ENCOUNTER_END", 601, "Gilnid", 1, 5, 1)
		go(20)
		T.eq(heard(), "601:Gilnid", "before the game's")
		mock.FireEvent("ENCOUNTER_END", 602, "Sneed", 1, 5, 1)
		bossMod("DBM_Kill", { encounterId = 9902 })
		go(20)
		T.eq(heard(), "602:Sneed", "after the game's")
		bossMod("DBM_Kill", { encounterId = 603 })
		go(20)
		ns:Off("BOSS_KILLED", listener)
		T.eq(heard(), "603:nil", "alone")
	end)
end)

T.case("Recorder: a run left yesterday does not go on; one left a moment ago does", function()
	scenario(function(go)
		local run = R.Current()
		fight(go, 20)
		mock.FireEvent("PLAYER_LEAVING_WORLD")
		zone(OUTSIDE)
		go(RunLog.RESUME - 60)
		zone(INSIDE)
		T.ok(R.Current() == run, "back within the time")
		mock.FireEvent("PLAYER_LEAVING_WORLD")
		zone(OUTSIDE)
		go(86000)
		zone(OUTSIDE) -- the next login, still outdoors
		zone(INSIDE)
		T.ok(R.Current() ~= run, "the next day")
	end)
end)

T.case("Recorder: a stay without fights counts as being there", function()
	scenario(function(go)
		local run = R.Current()
		fight(go, 20)
		go(RunLog.RESUME + 60)
		mock.FireEvent("PLAYER_LEAVING_WORLD")
		zone(INSIDE)
		T.ok(R.Current() == run)
	end)
end)

T.case("Recorder: a pull left open by a disconnect or by switching off in a fight does not take in the next one", function()
	scenario(function(go)
		-- A disconnect: the saved run holds an open pull, and nothing of the session that opened it runs.
		local run = R.Current()
		RunLog.PullStart(run, ns.Now())
		run.p[1].c, run.seen = 1, ns.Now() + 10
		go(300)
		zone(INSIDE)
		T.eq(run.p[1].u, 10, "ended when the run was last seen")
		fight(go, 15)
		T.eq(#run.p, 2)
		T.eq(run.p[2].u, 15)
		combat(true)
		go(10)
		R.SetEnabled(false)
		combat(false)
		go(600)
		R.SetEnabled(true)
		fight(go, 15)
		T.eq(#run.p, 4)
		T.eq(run.p[3].u, 10, "until it was switched off")
		T.eq(run.p[4].u, 15)
	end)
end)

T.case("Recorder: a run ended in a fight keeps that fight's time", function()
	scenario(function(go)
		local run = R.Current()
		combat(true)
		go(45)
		R.FinishRun()
		T.eq(run.p[1].u, 45)
	end)
end)

T.case("Recorder: with tracking off, a reset of the instance still ends the recorded run", function()
	scenario(function(go)
		local run = R.Current()
		fight(go, 20)
		ns.db.settings.tracker.enabled = false
		mock.FireEvent("PLAYER_LEAVING_WORLD")
		zone(OUTSIDE)
		mock.FireEvent("CHAT_MSG_SYSTEM", "Test Dungeon has been reset.")
		zone(INSIDE)
		T.ok(R.Current() ~= run)
	end)
end)

-- The game's state after a /reload in a fight: the player is in combat and no ticker runs.
local function reloadedInFight(run)
	RunLog.PullStart(run, ns.Now())
	run.p[1].c = 1
	mock.inCombat = true
	mock.units.player = { combat = true }
end

T.case("Recorder: a run ended after a /reload in a fight keeps that fight's time", function()
	scenario(function(go)
		local run = R.Current()
		reloadedInFight(run)
		go(45)
		R.FinishRun()
		T.eq(run.p[1].u, 45)
	end)
end)

T.case("Recorder: a /reload in a fight keeps the pull open", function()
	scenario(function(go)
		local run = R.Current()
		reloadedInFight(run)
		go(45)
		zone(INSIDE)
		T.ok(R.Current() == run)
		T.ok(RunLog.OpenPull(run))
	end)
end)

T.case("Recorder: with tracking on but no tracker run, a reset still ends the recorded run", function()
	scenario(function(go)
		ns.db.settings.tracker.enabled = true
		local run = R.Current()
		fight(go, 20)
		mock.FireEvent("PLAYER_LEAVING_WORLD")
		zone(OUTSIDE)
		Tracker.EndRun()
		mock.FireEvent("CHAT_MSG_SYSTEM", "Test Dungeon has been reset.")
		zone(INSIDE)
		T.ok(R.Current() ~= run)
	end)
end)

T.case("Recorder: an encounter that fails outdoors is not this run's wipe", function()
	scenario(function(go)
		local run = R.Current()
		fight(go, 20)
		mock.FireEvent("PLAYER_LEAVING_WORLD")
		zone(OUTSIDE)
		mock.FireEvent("ENCOUNTER_END", 700, "World boss", 1, 40, 0)
		T.eq(run.w or 0, 0)
	end)
end)

T.case("Mark a boss as killed: without a run nothing is marked; inside, a run ended by hand starts again", function()
	scenario(function()
		local plan = ns.Plan.New({ name = "Marks", instance = { name = "Test Dungeon", kind = "dungeon", instanceMapID = 9001 } })
		ns.Plan.AddEncounter(plan, { name = "Boss A", dungeonEncounterID = 501 })
		ns.Plan.AddEncounter(plan, { name = "Boss B", dungeonEncounterID = 502 })
		ns.DB.AddPlan(plan)
		local selected = ns.db.ui.selectedPlan
		ns.db.ui.selectedPlan = plan.id
		Tracker.EndRun()
		_G.GetInstanceInfo = OUTSIDE
		local marked, why = Tracker.MarkNextBossKilled()
		local kills = Progress.KillsOf(ns.char.progress, 501)
		_G.GetInstanceInfo = INSIDE
		local first, second = Tracker.MarkNextBossKilled(), Tracker.MarkNextBossKilled()
		ns.db.settings.tracker.enabled = false
		local off, offWhy = Tracker.MarkNextBossKilled()
		ns.DB.DeletePlan(plan.id)
		ns.db.ui.selectedPlan = selected
		T.eq(marked, nil)
		T.eq(why, "no run")
		T.eq(kills, 0)
		T.eq(first.name, "Boss A")
		T.eq(second.name, "Boss B")
		T.eq(off, nil)
		T.eq(offWhy, "off")
	end)
end)
