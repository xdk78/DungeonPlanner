# Dungeon Planner 0.3.0

A feature release of Dungeon Planner for **World of Warcraft: Forever**: a "You are here" marker inside dungeons, your
group's dots on the map room by room, bosses already dead when you join a run, instance resets, the enemies you fought
named in recorded runs, and updated routes. The full list of changes is in [CHANGELOG.md](../CHANGELOG.md).

## What's new

- **You are here, roughly.** Inside a dungeon, the map and run mode's mini map ring the area the game says you are in;
  the tooltip names it. The game gives addons no position there, only an area's name, so the ring sits in the middle of
  the area, on the floor it belongs to. It covers 30 recommended plans (dungeons and raids), among them Hall of Thanes, Ruins of Lordaeron
  and Blackmaw Hold. "Show where you are on dungeon maps (approx.)" in the settings turns it off.
- **Your group, room by room.** In a group (party, raid or group finder) inside such a dungeon or raid, members who also use
  Dungeon Planner show as dots in their class colour in the area they are in. Each addon sends the group two IDs (the
  instance and the area), at once when they change, again every minute while you stay, and once when you leave.
  "Share my room with my group" stops sending your room (the one question on entering still goes out); "Show where
  your group is on dungeon maps (approx.)" hides the dots. Older versions ignore the message.
- **Bosses already dead, and resets.** On entering an instance (or when the game updates its lock, for example after you join
  a group inside), the bosses the game's instance lock lists as dead count as killed ("killed before you joined"), and run mode moves past their steps. When
  the instance is reset, or a boss the game reported killed more than half a minute ago starts again, the run's kills
  clear, run mode goes back to the first step and a new run is recorded.
- **Enemies you fought, and your group's kills.** A recorded pull can name the enemies you fought (from the game's kill
  messages and the target of your casts) and shows how many enemies your group killed.
- **Routes from Forever Dungeon Routes 1.5.6** for the 41 recommended plans that follow it, among them Blackrock Spire,
  Blackrock Depths, the three Dire Maul wings, Razorfen Kraul and Maraudon.
- **`/dp scan` and `/dp debug`** record and list more of what your client provides (restrictions, the instance lock, the
  kill messages, the reset message, the area functions).
- **Fixed**: "Track boss kills and runs" in the settings takes effect at once: listening to the instance lock, boss
  starts and reset messages stops when it is off, and starts when it is turned on.

## Upgrade notes

- **Restart the game after updating**, not just `/reload`: 0.3.0 adds six files to the addon (`Data/SubzoneData.lua`,
  `Data/Subzones.lua`, `UI/MapHere.lua`, `Share/Rooms.lua`, `UI/GroupRooms.lua` and `UI/MapGroup.lua`), and WoW reads an
  addon's file list only when the client starts. Until then the "You are here" marker and the group's dots are missing,
  nothing errors, and `/dp debug` lists the missing files with "restart the game after updating".
- **Your data carries over.** The saved data stays at schema 6; nothing is migrated.
- **Going back to 0.2.2** keeps your plans and runs: the saved data has the same schema, and 0.2.2 does not use the new
  settings or what 0.3.0 added to recorded runs (kill counts, enemy names). A boss that 0.3.0 found dead by the
  instance lock stays marked killed in 0.2.2's run.
- **Sharing between 0.2.x and 0.3.0 works**: the in-game protocol (2) and export strings (`!DP2!`) are unchanged. The
  new room message is ignored by older versions, which show no dots for members who send it.

## Known limitations on WoW: Forever

- **No position inside instances.** The "You are here" marker and the group's dots show an area, not a point, and
  only in the dungeons whose areas the addon knows (30 recommended plans). Elsewhere nothing is drawn.
- **Not verified in game**: whether the instance lock functions (`GetInstanceLockTimeRemaining` and its encounter
  call) answer inside Forever's instances with plain boss names and killed flags; whether `PARTY_KILL` fires for the
  group's kills; the exact wording of the reset system message ("... has been reset"); whether the chat kill messages
  and the sub-zone text are plain values and not secret ones there; and the room messages between two clients. Each
  falls back to doing nothing, so a missing answer shows as no mark, no count or no dot. The list is in
  [UI.md](UI.md#needs-a-look-in-game); `/dp scan` inside an instance records the game's answers, `/dp debug` lists what
  your client provides. Please attach their output and `/dp report` to bug reports.
- **A boss is matched to the plan's by its name** as the game gives it, and only when the name belongs to exactly one
  boss of the plan; otherwise it is not marked.
- The other limits listed for 0.2.0 and 0.2.1 still apply
  ([RELEASE-NOTES-0.2.0.md](RELEASE-NOTES-0.2.0.md#known-limitations-on-wow-forever),
  [RELEASE-NOTES-0.2.1.md](RELEASE-NOTES-0.2.1.md#known-limitations-on-wow-forever)).

## Test checklist

Out of combat unless the step says otherwise. Each line: what to do, then what to look for.

1. **Restart.** Update, then `/reload` only: `/dp debug` lists the six new files as missing, "restart the game after
   updating", and nothing errors. After a game restart they are present.
2. **You are here.** Enter Hall of Thanes (then Ruins of Lordaeron, Blackmaw Hold and the Deadmines) and open its plan:
   a soft ring marks the area you stand in and moves when you walk into another named area; its tooltip names the area;
   it hides between named areas and on another floor. Check run mode's mini map too, and that the setting "Show where
   you are on dungeon maps (approx.)" turns it off. In a German or French client the ring still appears.
3. **Group rooms, two clients in a party.** Both inside Hall of Thanes with Dungeon Planner: each sees the other's dot
   in their class colour within a few seconds of a room change, around the marker when in the same room, on the mini
   map too; the dot goes when the other leaves the instance or the group. Repeat in a raid group. Turn "Share my room
   with my group" off on one side: the other drops that dot.
4. **Group rooms, quiet.** Outside a group and outside an instance, `/dp debug`'s addon message line counts no new
   messages. In a boss fight the rooms are held and sent after it. A group member on 0.2.2 sees no error.
5. **Bosses already dead.** Kill a boss, leave, and enter again, then `/dp scan` inside: do the lock answers show
   plain boss names and killed flags? The Bosses and Progress sections say "killed before you joined" for exactly those
   bosses, and run mode's step moves past them (not while following a leader). Then join a group inside an instance
   that has killed some bosses: the marks appear once the game updates its lock (they may need a moment, or a zone
   change).
6. **Reset.** Reset the instance: the Progress kills clear, run mode shows "Start" again and a new run is recorded.
   Wipe and pull the same boss again: nothing clears. Kill a boss, reset, pull it again: a new run starts.
7. **Hand mark and lock mark.** Mark a boss with the "Mark the next boss killed" key and pull it: only its mark goes.
   With a boss found dead by the lock, pull it: the lock's marks go and the run stays.
8. **Group kills and enemy names.** With "Record my runs" on, run a dungeon with a group: the Runs section shows "N
   killed" per pull and for the run (compare with what the group killed), and a pull names enemies you fought.
9. **Tracking switch.** Turn "Track boss kills and runs" off inside an instance: no marks, resets or kills are noted;
   turn it on: the run starts and the lock is read at once.
10. **Routes.** Open Blackrock Depths, a Dire Maul wing and Razorfen Kraul: the routes follow the corridors and the
    plan's steps keep their order.
11. **Reports.** `/dp debug` lists the kill message texts, the lock functions, the reset message and the area functions
    as present or missing; `/dp scan` inside an instance saves the restrictions and the lock answers (written on
    `/reload`).
12. **What's new.** Update from 0.2.2, restart and log in outside an instance: the 0.3.0 card shows once, with four
    highlights; `/dp new` shows it again.
