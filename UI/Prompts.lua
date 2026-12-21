-- The accept / decline prompt for plans other players offer. Shown out of combat only (Comm defers it), one at a time
-- (Widgets' dialog queue). Closing the dialog with Escape declines. An offer that ends unanswered (cancelled by its
-- sender, or too old) takes its dialog with it.

local _, ns = ...
local W, L = ns.Widgets, ns.L

local Prompts = ns:NewModule("Prompts")

local dialogByTransfer = {} -- an offer's dialog spec, until it is answered

function Prompts.Init()
	ns:On("SHARE_PROMPT", Prompts, function(t)
		local size = string.format("%.1f KB", t.bytes / 1024)
		local function answer(accept)
			dialogByTransfer[t] = nil
			ns.Comm.Respond(t, accept)
		end
		local function decline()
			answer(false)
		end
		dialogByTransfer[t] = {
			title = L["Plan offered"],
			text = string.format(L["%s wants to send you the plan \"%s\" (%s). Accepted plans are added as new plans; nothing is overwritten."],
				t.sender, t.name ~= "" and t.name or "?", size),
			buttons = {
				{
					L["Accept"],
					function()
						answer(true)
					end,
					true,
				},
				{ L["Decline"], decline },
			},
			onDismiss = decline,
		}
		W.ShowDialog(dialogByTransfer[t])
	end)
	ns:On("SHARE_PROMPT_CLOSED", Prompts, function(t)
		if dialogByTransfer[t] then
			W.CloseDialog(dialogByTransfer[t])
			dialogByTransfer[t] = nil
		end
	end)
end
