-- Offers that end without an answer, wait out a lockdown or reach a player who cannot be whispered (Share/Comm.lua,
-- UI/Prompts.lua), and group sync after leaving the group (UI/RunSync.lua).
local T = ...
local ns, mock = T.ns, T.mock
local Comm, Transfer = ns.Comm, ns.Transfer

local REFUSED_CODE = 9 -- any send result but 0 is a refusal

-- Runs fn(sent) in a group with Anna and Bob; sent = the addon messages that went out.
local function scenario(fn)
	if not _G.DungeonPlannerDB then
		mock.FireEvent("ADDON_LOADED", "DungeonPlanner")
		mock.loggedIn = true
		mock.FireEvent("PLAYER_LOGIN")
		mock.FireEvent("PLAYER_ENTERING_WORLD", true, false)
	end
	T.quietComm()
	local sent, realSend, acceptFrom = {}, ns.addon.SendCommMessage, ns.db.settings.share.acceptFrom
	ns.addon.SendCommMessage = function(_, _, text, channel, target, _, callback)
		sent[#sent + 1] = { text = text, channel = channel, target = target, callback = callback }
	end
	mock.inGroup = true
	mock.units = { party1 = { name = "Anna" }, party2 = { name = "Bob" } }
	local plan = ns.DB.AddPlan(ns.Validate.Plan({ name = "Offered", instance = { name = "Test Keep", kind = "dungeon" } }))
	local ok, err = pcall(fn, sent, plan)
	ns.DB.DeletePlan(plan.id)
	ns.addon.SendCommMessage, ns.db.settings.share.acceptFrom = realSend, acceptFrom
	UIParent:Show()
	T.quietComm()
	T.ok(ok, err)
end

local function offer(tid, over)
	local msg = { type = "offer", proto = ns.PROTOCOL_VERSION, tid = tid, bytes = 100, sum = "00000001", kind = "plan", name = "Plan " .. tid }
	for k, v in pairs(over or {}) do
		msg[k] = v
	end
	Comm.OnMessage(ns.prefix, Transfer.Encode(msg), "PARTY", "Anna")
end

local function shownText()
	local d = _G.DungeonPlannerDialog
	return d and d:IsShown() and d.text:GetText() or ""
end

T.case("Offers: a cancelled one takes its question away, on screen or still queued", function()
	scenario(function(sent)
		offer("one1")
		offer("two2")
		offer("thr3")
		T.ok(shownText():find("Plan one1", 1, true))
		Comm.OnMessage(ns.prefix, "X^two2", "PARTY", "Anna")
		T.ok(shownText():find("Plan one1", 1, true), "the queued one goes, the shown one stays")
		Comm.OnMessage(ns.prefix, "X^one1", "PARTY", "Anna")
		T.ok(shownText():find("Plan thr3", 1, true), "the next that still stands")
		mock.Advance(Transfer.OFFER_TIMEOUT + 2, 1)
		T.eq(shownText(), "", "too old")
		for _, m in ipairs(sent) do
			T.ok(m.text:sub(1, 1) ~= "A", "nothing was accepted")
		end
	end)
end)

T.case("Offers: the time to answer starts when a lockdown lets the offer out", function()
	scenario(function(sent, plan)
		mock.lockdown = true
		local transfer = assert(Comm.SharePlan(plan, "GROUP"))
		mock.Advance(Transfer.OFFER_TIMEOUT + 10, 1)
		T.eq(transfer.state, "offering")
		T.eq(#sent, 0)
		mock.lockdown = false
		mock.Advance(2, 1)
		T.eq(#sent, 1)
		Comm.OnMessage(ns.prefix, "A^" .. transfer.tid, "WHISPER", "Anna")
		mock.Advance(15, 1)
		T.eq(transfer.state, "sending")
		T.eq(#sent, 2)
	end)
end)

T.case("Offers: one player's refused whisper does not fail the group's transfer", function()
	scenario(function(sent, plan)
		local transfer = assert(Comm.SharePlan(plan, "GROUP"))
		Comm.OnMessage(ns.prefix, "A^" .. transfer.tid, "WHISPER", "Anna")
		mock.Advance(15, 1)
		Comm.OnMessage(ns.prefix, "A^" .. transfer.tid, "WHISPER", "Bob") -- late: his copy is whispered
		local last = sent[#sent]
		T.eq(last.target, "Bob")
		last.callback(nil, 10, 10, REFUSED_CODE)
		T.eq(transfer.state, "sending")
	end)
end)

T.case("Offers: a player whose offers are not accepted cannot write to the chat with another version's", function()
	scenario(function()
		ns.db.settings.share.acceptFrom = "nobody"
		local before = #mock.printed
		offer("zz1", { proto = 99 })
		T.eq(#mock.printed, before)
		ns.db.settings.share.acceptFrom = "group"
		offer("zz2", { proto = 99 })
		T.eq(#mock.printed, before + 1)
	end)
end)

T.case("Group sync: what was to be said to the group is not sent after leaving it", function()
	scenario(function(sent)
		ns.RunMode.Show()
		mock.FireEvent("GROUP_ROSTER_UPDATE")
		mock.inGroup, mock.units = false, {}
		mock.FireEvent("GROUP_ROSTER_UPDATE")
		mock.Advance(10, 0.1)
		ns.RunMode.Hide()
		for _, m in ipairs(sent) do
			T.ok(m.channel ~= "GROUP", m.text)
		end
	end)
end)

T.case("Offers: an offer still queued has its whole time to be answered ahead of it", function()
	local out = assert(Transfer.NewOutgoing("!DP1!x", "plan", "Queued", "PARTY", nil, 0))
	T.eq(#Transfer.StepOutgoing(out, { type = "queued" }, 50), 0)
	T.eq(out.deadline, 50 + Transfer.OFFER_TIMEOUT)
	Transfer.StepOutgoing(out, { type = "tick" }, Transfer.OFFER_TIMEOUT + 1)
	T.eq(out.state, "offering")
end)

T.case("Dialogs: one taken back is dismissed once, with the whole UI hidden too", function()
	scenario(function()
		local W = ns.Widgets
		local dismissals = 0
		local function spec(text)
			return { title = "Question", text = text, buttons = { { "OK", function() end } },
				onDismiss = function()
					dismissals = dismissals + 1
				end }
		end
		local one, two, three = spec("one"), spec("two"), spec("three")
		W.ShowDialog(one)
		W.ShowDialog(two)
		W.ShowDialog(three)
		local d = _G.DungeonPlannerDialog
		-- As in the client; the mock answers IsShown without layout.
		d.IsVisible = function(self)
			return self:IsShown() and UIParent:IsShown()
		end
		W.CloseDialog(one)
		T.eq(dismissals, 1)
		T.eq(shownText(), "two")
		UIParent:Hide()
		W.CloseDialog(two)
		UIParent:Show()
		T.eq(dismissals, 2)
		T.eq(shownText(), "three")
		local hide = d.Hide
		d.Hide = function(self) -- no OnHide while the UI is hidden, as in the client
			self._shown = false
		end
		UIParent:Hide()
		W.CloseDialog(three)
		UIParent:Show()
		d.Hide, d.IsVisible = hide, nil
		T.eq(dismissals, 3)
		T.eq(shownText(), "")
		T.eq(ns.Util.IndexOf(W.EscapeOrder(), d), nil, "Escape does not look for it any more")
	end)
end)
