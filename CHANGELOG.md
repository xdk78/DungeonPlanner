# Changelog

All notable changes to Dungeon Planner. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions
follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.7] - 2027-01-01

No new files: a `/reload` is enough after updating from 0.3.6.

### Fixed
With Dungeon Journal installed:
- **Stratholme** (both sides): its boss descriptions now show in the recommended plans.
- **Hazzas and Weaver** in the Temple of Atal'Hakkar: the journal lists each together with another dragon, and that
  shared entry now shows for them too. Hazzas gets the loot it lists for the pair.

## [0.3.6] - 2026-12-23

No new files: a `/reload` is enough after updating from 0.3.5.

### Changed
The data of the "You are here (approx.)" marker is updated to game build 1.60.1.71619:
- **Hyjal Summit**: the marker now has the Verdant Labyrinth, the Southern Peaks and the Undergrove.
- **The Barrow Deeps**: nine rooms are now also recognised by the area names this build adds. Some differ from the old
  room names, for example on a German client.

## [0.3.5] - 2026-12-22

No new files: a `/reload` is enough after updating from 0.3.4.

### Changed
- **City of Dalaran**: one estimated tank position moved slightly (0.1% of the map's width). It is now computed from
  the map pictures of Dungeon Journal 3.0.14. Nothing else changes in the game.

## [0.3.4] - 2026-12-21

No new files: a `/reload` is enough after updating from 0.3.3.

### Fixed
- **Run mode with DBM or BigWigs**: when the boss mod reported a kill before the game did, run mode could move past the
  wrong boss and the kill could count for two bosses. The boss mod's report now counts only when the game's own does not
  come.
- **Undo after a login**: the first change to the plan left open (also Clear all drawings, or replacing it on import)
  can be undone. A rename is an undo step of its own; before, the next Undo took the new name back with another change.
- **Pull tool**: a second click on a marker, and "Remove from current pull" in its menu, take it out of the pull again.
- **Route stops** of an own plan with a route per floor are numbered once over all its routes; editing one mixed up the
  order of the steps.
- **Run recorder**: a run left yesterday no longer goes on today; a disconnect in a fight, or recording switched off in
  one, no longer joins that fight with the next; ending a run in a fight keeps that fight's time; resetting the instance
  ends the run also when progress tracking is off.
- **Shared plans**: the "Plan offered" question closes when its sender cancels or it gets too old; an offer that waits
  for an encounter to end gets its full time to be answered; one player who cannot be whispered no longer fails the
  share for the whole group; players whose offers you do not accept can no longer write to your chat with offers from
  another version.
- **Importing**: a pack with two plans of the same name keeps both when replacing yours, and objective ticks stay only
  with objectives that did not change.
- **Share**: the export and Discord boxes are emptied when you select another plan, and the Discord box no longer takes
  the keyboard when the page refreshes.
- **The Barrow Deeps and Hyjal Summit** with Dungeon Journal or Forever Dungeon Routes installed: the bosses and the
  route no longer lie beside the rooms they belong to. A floor where the plan does not line up with the other addon's
  map is drawn on the game's minimap pictures.
- **Gear**: the boss filter starts over with each plan.
- **Run mode and the Notes window** show edits, a deleted plan and another plan's pages at once.
- **Questions such as "Clear floor"** act only on the plan and floor they were asked about, and so does a boss's
  right-click menu.
- **"Boss killed" key**: outside an instance it says that no run is in progress instead of marking the first boss again
  with every press.
- Enter confirms a name (rename, map text, add player). Moving a player to a full raid group leaves them where they
  were. An objective added after an Undo is not ticked already. Text typed for a marker is kept when the step moves by
  itself. "Prefer drawn maps" switched off in the first session stays off.

## [0.3.3] - 2026-12-12

No new files: a `/reload` is enough after updating from 0.3.2.

### Changed
- **Questie's quests**: Dungeon Planner now asks QuestieDB for its data the way QuestieDB 1.1.12 and later expects
  (`GetLibQuestieDB`), so a later QuestieDB will not print a chat warning naming Dungeon Planner. Nothing changes in
  the quest lists; an older QuestieDB still works.

## [0.3.2] - 2026-12-11

**Restart the game after updating** (a `/reload` is not enough): this version adds four files that WoW loads only when
the client starts (The Barrow Deeps' plan and boss facts, and both new raids' bosses in the map's Enemies layer); until
then The Barrow Deeps is missing from the Raids list and the Enemies layer shows nothing in the two raids.

### Added
- **The Barrow Deeps**: a recommended plan for Forever's 10-player raid, which opened on 9 December: the boss order, the
  door to the last three bosses and the Brooch of the Wardens that opens it, tactics for the first five bosses, the
  three ways in, and boss facts (abilities, drops, the brooch as a key).
- **Maps of Forever's raids**, drawn from the game's own minimap pictures: The Barrow Deeps' caves and prison, and
  Hyjal Summit on four floors (the summit with its three wings, the Undergrove, the Emerald Antechamber beneath the
  Rootspire, the Dreambound Pinnacle). Every boss but the Wild King is on the map, each spot an estimate (marked "~"):
  some read off the pictures and the rooms the game names, others only guesses from the boss order where nothing in
  the pictures shows the fight. Check them in game. The Barrow Deeps' route follows its caves, "Snap to corridors" works on its floor and on
  Hyjal's indoor floors, and the "You are here (approx.)" marker knows the rooms of both raids (on Hyjal's summit
  only the Rootspire).
- **Bosses of Forever's raids found dead on joining**: entering The Barrow Deeps or Hyjal Summit marks the bosses the
  raid's lock lists dead, and kills count for the plan's bosses, through the game's encounter IDs. The lock also knows
  encounters by the game's own names ("Priestess of the Eclipse" for Anara Chillwind, "The Restoration of Ala'ro" for
  Elder Minderel, "Sylvestris and Stormwraith", "Bandalar, Summit Guardian"); those match on an English client, and
  in other languages once you have killed that boss in an earlier run. Ravus and Darlissa has no encounter ID yet.
- **Kills of the last wing bosses count**: Bloodmage Thalnos, Pusillin and Isalien, Stratholme's Malor the Zealous,
  Cannon Master Willey, Archivist Galford, Baron Rivendare and Postmaster Malown, and Upper Blackrock Spire's Pyroguard
  Emberseer, Warchief Rend Blackhand, The Beast and General Drakkisath now carry the game's encounter IDs: a kill marks
  them in the plan and run mode, and a run in Scarlet Monastery, Dire Maul, Stratholme or Blackrock Spire learns its
  wing from them. Solakar Flamewreath and Gyth have no encounter in the game, so they still count only when marked by
  hand.

### Changed
- **Hyjal Summit**: the plan follows the live raid: Bandalar first, then three wings of three bosses in any order, then
  the Council of Thorns, Nythus the Dreambound and the Wild King. It has tactics for six bosses, boss facts (NPC IDs,
  abilities, drops), the entrance at the top of Mount Hyjal and the raid's instance ID, so walking in is noticed.
- **Onyxia's Lair**: the plan has her three phases, the Onyxian Warders in the tunnel and the whelp caves (estimates),
  both attunement chains as Forever has them, and her two new Forever drops.
- **Upper Blackrock Spire**: its top floor (Rend's arena, the Beast, Drakkisath) uses the game's old map of it, which
  is in the game's files (not yet checked in game; where the client lacks it, the floor keeps its grid), with
  Goraluk Anvilcrack, Jed Runewatcher, Rend, the Beast and Drakkisath on it (estimates) and the route through it from
  Forever Dungeon Routes, with Lord Valthalak as an optional stop. Gyth has no spot of his own yet.
- **Stratholme**: Postmaster Malown moves to the live (Main Gate) plan, where the postboxes that summon him are.
  Baron Rivendare's tactic now covers his shadow aura, his skeletons and the 45-minute timed run for Ysida Harmon.
- **Dire Maul East**: Pusillin's tactic describes the chase: talk to him each time he stops until he fights.

## [0.3.1] - 2026-12-04

No new files: a `/reload` is enough after updating from 0.3.0.

### Fixed
- The Forever Dungeon Routes layer on the map now shows Upper Blackrock Spire's upper floors (it missed them since
  Forever Dungeon Routes 1.5.2).

## [0.3.0] - 2026-12-04

Upgrade notes, known limitations and the in-game test checklist: `docs/RELEASE-NOTES-0.3.0.md`.

**Restart the game after updating** (a `/reload` is not enough): this version adds six files that WoW loads only when
the client starts. Until then the "You are here" marker and the group's dots on the map are missing, and `/dp debug`
says to restart.

### Added
- **Bosses already dead when you join, and instance resets**: when you enter an instance (or the game updates its
  lock, for example after you join a group inside), the
  bosses the game's instance lock lists as dead count as killed in the run: the Bosses and Progress sections say "killed
  before you joined", and run mode moves past their steps (not while following a leader). A boss is matched to the
  plan's by its name as the game gives it, and only when that name belongs to exactly one boss; otherwise nothing is
  marked. When the game says an instance was reset ("... has been reset"), or a boss starts that the game reported
  killed in your run more than half a minute ago, the run's kills are cleared, run mode goes back to the first step and
  the recorder starts a new run. Two cases keep the run: a boss you marked by hand with the "Mark the next boss killed"
  key loses only that mark when it starts, and a boss that only the instance lock called dead, when it starts, takes
  back the marks the lock gave. Resets are recognised while "Track boss kills and runs" is on in the settings (it is by
  default). A group follows the leader's step, so a reset needs no message of its own. The game's answers are not
  verified on Forever yet.
- **Enemies your group killed, per pull**: with "Record my runs" on, the Runs section shows "12 killed" for a pull and
  for the whole run, counted from the game's group kill event. It is a count of its own, apart from the enemies the
  nameplates saw at once.
- **Names of enemies you fought in recorded runs**: with "Record my runs" on, a pull in the Runs section and in a
  drafted plan can now name the enemies you fought. The game hides enemy names on nameplates inside instances, so the
  names come from its kill messages in chat and from the target of your casts; they are listed beside what the
  nameplates found, at most four per pull, and only while a run is being recorded. Runs recorded before keep working
  as they are.
- **You are here, roughly**: inside a dungeon, the map and run mode's mini map ring the area the game says you are in
  ("You are here (approx.)"; its tooltip names the area). The game gives addons no position inside dungeons, only the
  area's name, so the ring sits in the middle of that area, on the floor the area is on. It covers 30 recommended
  plans (dungeons and raids), among them Hall of Thanes, Ruins of Lordaeron and Blackmaw Hold. Turn it off with "Show where you are on
  dungeon maps (approx.)" in the settings.
- **Your group, room by room**: inside a dungeon or raid the marker covers, when you are in a group (party, raid or
  group finder), the map and run mode's mini map show group members who also use Dungeon Planner as small dots in their class colour, with their initial, in the
  area the game says each of them is in. Several in one area sit around its middle; those in your own area sit on the
  edge of your marker. Hover a dot to see who is there. Your Dungeon Planner tells the group two IDs, the instance and
  the area, never a name. A change goes out at once (at most one message every few seconds, held during a boss fight
  and sent after it), a member who stays put repeats it every minute, and a last message goes out when you leave the
  instance. When you enter, your addon also asks the group where they are; that question goes out even when sharing is
  off (it then says you are nowhere). Nothing is sent outside a group or outside those instances. "Share my room with my
  group" (Sharing) stops sending your room (the one question on entering still goes out); "Show where your group is on
  dungeon maps (approx.)" hides the dots. Older versions ignore the new message.
- **`/dp scan` and `/dp debug` report more**: `/dp scan` now also records what the game says is restricted (its
  secrets functions, the addon restriction state, the distance to a party member) and, when run inside an instance,
  what the instance lock says about its bosses. `/dp debug` lists whether your client has the kill message texts, the
  instance lock functions, the reset message, the area and sub-zone functions and the events the new features listen
  to. Please attach their output to bug reports.

### Changed
- **Routes updated from Forever Dungeon Routes 1.5.6**: the 41 recommended plans whose routes come from Forever
  Dungeon Routes now follow its version 1.5.6 (they followed 1.2.4), with the route fixes it made since. Among them:
  Blackrock Spire, Blackrock Depths (Phalanx and the Vault as stops), the three Dire Maul wings, Razorfen Kraul after
  its change in WoW: Forever, Maraudon, and The Drowned City, whose route stays on land. Some estimated boss positions
  moved to its places, and a few stops were added (Lord Hel'nurath in Dire Maul: West, optional). The order of the steps
  is still the plan's own.

### Fixed
- **"Track boss kills and runs" takes effect at once**: turning it off in the settings now stops the game's
  instance lock, boss start and reset messages from being listened to, and turning it on starts the run and reads the
  lock without waiting for the next zone change. Before, the setting was saved but the listening did not follow.

## [0.2.2] - 2026-11-23

No new files: a `/reload` after updating is enough.

### Fixed
- **Lists open at the top for another plan**: the steps, Gear and other lists and texts no longer keep the previous
  plan's scroll position (nor boss, floor or filter); a refresh keeps your place, and the steps list scrolls to the
  current step only when the plan or the step changes.
- **Text you are typing is kept**: a note, boss or page field you are editing is no longer overwritten when the window
  refreshes (a group event, a kill); leaving the field saves what you typed, and Escape goes back to the saved text.

## [0.2.1] - 2026-11-23

Upgrade notes, known limitations and the in-game test checklist: `docs/RELEASE-NOTES-0.2.1.md`.

**Restart the game after updating** (a `/reload` is not enough): this version adds files that WoW loads only when the
client starts; until then run mode shows no recorder, drift or prep line, refused addon messages are not reported, and
`/dp debug` says to restart.

### Added
- **Addon message status in `/dp debug` and `/dp report`**: whether the game holds or restricts addon messages right
  now, and how many messages were sent and refused per channel.

### Changed
- **Recorded runs are kept per wing** in Scarlet Monastery, Dire Maul, Stratholme and Blackrock Spire. Before, a
  wing's Runs section listed the runs of every wing (the Library's plan showed Armory runs). A run takes its wing when
  the game tells which one it is: the map names the wing, or you kill a boss only that wing has; a run in which you
  kill bosses of two wings goes back to "wing unknown". A wing's best time, boss splits and "previous run" come from
  its own runs and those without a known wing. Runs recorded before this version, and runs whose wing is not known,
  show in every wing's Runs section, marked "wing unknown". Clear history on a wing removes only that wing's runs,
  unless you tick "Also clear runs without a known wing".
- **Santiago Reyes' map credit**: the tooltip of "Map by Santiago Reyes" and the credit in the map settings name him
  and his site only. Blizzard's UI Add-On Development Policy does not allow donation requests in the game; the link to
  support him is on the addon's README and CurseForge page.

### Fixed
- **Bosses on another addon's map**: on Shaper's Terrace with Dungeon Journal 2.1.2 or later, the map showed Dungeon
  Journal's boss pins in place of the plan's bosses, some well away from the route's stops. Where another addon's pins
  do not line up with the plan, the plan's bosses now stay at the route's stops; that addon's pins show only for
  bosses the plan does not place.
- **Sharing and group sync no longer fail silently when the game blocks or refuses addon messages.** During a boss
  fight's lockdown, the Share section and run mode's group sync line say "Addon messages are blocked by the game right
  now", and the messages go out when it ends. When the game refuses several in a row they say so too, and a plan offer
  the game refused shows "failed: the game refused the message" instead of waiting for answers that cannot come.
  Refused messages are not sent again.
- **Addon messages are no longer held outside a boss fight.** When the game only reports outgoing addon messages as
  restricted (WoW: Forever 1.60.1 was reported to do so outside encounters), Dungeon Planner held every message
  indefinitely. It now sends them, and says so if the game refuses them.
- **Run history of many instances**: once runs were kept for 60 instances (each known wing counts as one), a run in a
  new one was not kept. Now the one played longest ago makes room.
- **Boss kills outside the run's instance** (an outdoor boss after leaving a dungeon) were added to the dungeon's run.
  Only kills inside its instance count now.
- **"Open in NeedRoll" for plans saved in another game language** passed the instance's name in that language. It now
  passes the English name first and falls back to the plan's own name, without opening NeedRoll twice.

## [0.2.0] - 2026-11-22

Highlights, upgrade notes, known limitations and the in-game test checklist: `docs/RELEASE-NOTES-0.2.0.md` in the
source repository.

**Restart the game after updating** (a `/reload` is not enough): this version adds files that WoW loads only when the
client starts; until then the map draws no routes, and `/dp debug` says to restart.

### Added
- **The interface in German, Spanish, French and Russian**, besides English and Polish. "Automatic" follows your
  game's language when Dungeon Planner has it (Spanish serves both Spain and Latin America; other client languages stay
  English), and the language menu and Settings list all six. The new languages are a machine-assisted first pass using
  the official WoW terms; corrections from native speakers are welcome (`Locales/README.md`, a "Translation" issue or
  a pull request). Each has its own plural rules, and a Russian interface uses the game's Cyrillic font, or the
  bundled Alegreya Sans when the client has none.
- **Group sync for run mode.** The group's leader (in a raid also an assistant) clicks "Lead this run"; members with
  the same plan see "Following <leader>", and their run mode follows the leader's step, next pull and boss. Prev or
  Next (or "Unfollow") steps on your own; "Rejoin" snaps back. A member without the plan, or with another version of
  it, sees "Leader is on a plan you don't have: ask for it", and one click asks the leader for it. The leader sees who
  follows and who is out of sync, in run mode and in the Share section's "Has this plan" line. Messages are small and
  sent only on a change; during a boss fight they wait until addons may talk again, and a boss kill your own tracker
  saw is not undone by the leader's older step. Older versions of Dungeon Planner ignore them.
- **Every floor on the map**, not only the plan's: Atal'Byzal, the Maximum Security Unit and the Prismatic Talus are
  there now. A recommended plan shows such a floor as the map alone; in your own plan, putting something on it adds it
  to the plan. The home table's Floors count agrees.
- **Floor switcher** in the map's bottom-right corner: a tab per floor for up to four floors, the floor's name between
  arrows for more. Each floor's tooltip counts its markers, and Shift + mouse wheel over the map changes floor. Stairs
  and portals say "to <floor>" on the map and in the steps; in a recommended plan a click on one, or a second click on
  its step, goes there. Run mode's mini map names its floor.
- **The map follows you to another floor** inside an instance where the game says which floor you are on (not yet
  confirmed on WoW: Forever).
- **Prep**, a new section for before you go in: the instance's quests (to pick up, in your log, too low, done; the
  other faction's hidden; who gives each and where, with Questie installed), the keys and attunements it needs and
  whether you have them (Onyxia's Drakefire Amulet, the Seal of Ascension, the Dalaran Sewer Key, Scholomance's keys
  and more), your group's levels against the level range and the roles still missing, and your own prep notes in an
  editable copy. Run mode shows "Prep: 3 quests to pick up" before the first step; a click opens Prep.
- **Getting there**, in Prep and from the home table's "Getting there" button (no plan needed): the zone and area of
  the entrance and whose territory it is, its coordinates, the nearest flight master for each faction and the way from
  it, your faction's boats and zeppelins from another continent, Forever's summoning stones, and outdoors your distance
  and direction. "Show on world map" sets the game's map pin; "Navigate" hands the entrance to Polestar, Shortest Path
  Forever or TomTom, the first one installed (each can be switched off in Settings), else to the game's own pin. "Pop
  out" keeps it in a small window.
- **A live map in the Getting there window**, outdoors: the entrance's zone map with the entrance, the nearest flight
  masters and a summoning stone, and your position as an arrow turned the way you face. Walking into that instance with
  the window open opens its plan and run mode.
- **Learned entrances**: the spot you stood on before a loading screen into an instance replaces the bundled entrance
  when it lies within 400 yards of it, so the directions get better as you play. A summon, portal or hearthstone from
  farther away teaches nothing. `/dp entrances reset`, or "Forget learned entrances" under Troubleshooting in Settings,
  forgets them.
- **Show location** in the window's header, after the instance's name: a click shows the entrance on the world map, a
  right-click or Shift-click opens Getting there. It is greyed out in combat, while dead and for instances without
  travel data.
- **Snap to corridors** in the route tool (on by default): a click adds a numbered stop, and the line from the stop
  before follows the dungeon's corridors instead of cutting through walls. Shift-click for a straight line. It works on
  every classic floor and Forever's caves and buildings; open outdoor maps keep straight lines. Snapped routes are
  ordinary route points, so shared plans still work with older versions.
- **Follow a route by pointing at it**: the leg under the pointer stands out with its arrows while the rest of the
  route dims to a greyer, still readable tone, and its tooltip names the two steps it joins. Pointing at a step in the
  steps list does the same for the leg that leads to it, and run mode highlights its current leg.
- **Two lanes for out-and-back corridors**: where a route goes down a corridor and comes back the same way, the two
  directions are drawn slightly apart, each with its own arrows, and the way back is dashed.
- **Routes settings**: a new Routes group in Settings sets the line width, opacity, outline and colour (each route's
  own, or one for all), "Colour along the route", the arrows' density, size and arrowheads at stops, arrows only on the
  focused step's leg, and the highlight under the pointer. Changes show at once on the map and in run mode.
- **The party strip fills from your group.** The side panel's party seats and the Party section's card show the people
  you are grouped with wherever the plan names nobody: each by the role chosen in the group finder, otherwise by class,
  marked as a guess when a class could fill more than one role. Names are in class colour with the level; offline and
  dead members are dimmed; members past the five seats show as "+1". A raid plan that sets no groups shows the raid's
  groups as they stand. Nothing is saved until you click "Fill from my party".
- **Whole names** (first name and surname on WoW: Forever) are stored by "Fill from my party", "Fill from my raid" and
  the assignments; the Party section, the assignments and the Notes window show the short name. Names stored before
  still match a member when only one has that first name.
- **Out-of-date notice on recommended plans**: a plan researched more than 90 days before the game build you run says
  "may be out of date", and its Notes give the data's date, the build's date and the source. Your copies of a
  recommended plan say the same.
- **Import conflict notice**: importing a plan named like one of yours that was last changed before yours warns who it
  is from and gives both dates, since replacing would undo your newer changes.
- **Report a problem**: `/dp report`, the `!` button in the window's title bar, or Settings > Troubleshooting opens a
  text to paste into a GitHub issue: versions, language, the plan, other addons, the `/dp debug` summary and recent
  Dungeon Planner errors. Character, realm, guild, group and plan names are replaced with `<name>`, and chat is never
  included. "Short for Discord" fits it in one message.
- **What's new**: a card with the highlights, shown once after an update at a quiet moment (out of combat and outside
  instances); a first install gets a short welcome instead. `/dp new` shows it again.
- **`/dp perf`**: an opt-in probe that times the addon's events and redraws and reports its memory use. Nothing runs
  until `/dp perf start`; `/dp perf stop` turns it off.
- The home table's preview names the instance's zone, in your game's language.
- **The plan on OpenMap's dungeon map (experimental, off by default).** "Show plan on OpenMap's dungeon map
  (experimental)", in OpenMap's menu and in Settings > Data from other addons, draws the route lines, numbered stops
  and markers of your plan for the dungeon OpenMap shows (the selected plan, else the one you last chose there) on
  OpenMap's own dungeon map, as the main map draws them, and follows its zoom, panning and floor switching. A floor is
  drawn only where the plan lines up with it: the game's own map of that floor, or OpenMap's boss positions to align
  the plan with. It reads parts of OpenMap that are not public (written for OpenMap 0.8.12, also checked against 0.8.13), so an OpenMap update may
  switch it off; `/dp debug` says why when nothing is drawn.

### Changed
- **Map toolbar with icons**: the map tools show the game's pictures beside their names; on a narrow window only the
  pictures show, and the names stay in the tooltips. The drawing tools, colours and line widths fit one line of square
  buttons, and Clear floor and Clear all share one menu button at its end.
- **Routes that read in order**: lines are thinner, over a dark casing, and their colour shifts along the route from
  its own colour to a partner colour (red runs through magenta to blue), so the earlier and later parts of a route that
  doubles back read apart; numbered stops, the steps list's stop badges and the arrows take the colour at their place,
  and the legend's swatch shows the colour the map draws. "Colour along the route" in the Routes settings turns the
  shift off.
- **Clearer route arrows**: smaller solid arrowheads in a lighter tone of the line with a thin dark edge, spaced
  evenly along the route, and a larger arrowhead into each numbered stop and the route's end. Arrows keep clear of
  stops, sharp bends, pins, labels and each other, so loops and paths that double back (Wailing Caverns) stay readable.
- **Gear** uses the page's width: items stand side by side (up to three a line) under each boss.
- **Notes**: the objectives follow right under the bosses; they stand side by side only when that does not fit. The
  pull list of a recommended plan is as tall as its pulls.
- **Home**: the preview's Open plan follows its content, a plan's preview lists its bosses in order, and My plans
  explains double-click and the right-click menu under a short list.
- Map labels keep clear of the "No map art" note and of the coordinate readout.
- Saved data moves to schema 6 (it remembers which plan each received copy came from, for group sync, and keeps the
  plans' prep notes). An older version of Dungeon Planner opens it read-only instead of losing either on its next save.

### Fixed
- **Gear filters**: choosing a class or slot now changes the drop list. A class shows the items it can wear and wield
  by the current game rules (armour up to its heaviest type, the weapons and shields it can use; rings, cloaks and
  trinkets for everyone); the level at which mail or plate becomes wearable is not taken into account. Items the game
  has not loaded yet join the list when they arrive, and a one-hand weapon is listed under the off hand too. On a
  recommended plan without its own gear entries the role filter is switched off, and its tooltip says why.
- **Gamepad interface style**: with it on, Dungeon Planner registers no slash command and leaves the game's Escape list
  alone (both can freeze the client or get its windows closed by the gamepad menus). Open it from the minimap button,
  the Addon Compartment or a key binding; `/dp debug` says when this is in effect, and Settings > Troubleshooting >
  "Gamepad interface style" overrides the detection (after `/reload`).
- **Share, Advanced, recorded run**: before the first run of an instance it no longer asks you to turn on "Record my
  runs" when recording is already on.
- **Bosses**: an ability with a short note no longer leaves empty lines under it.
- **Map details panel**: a marker's long title no longer runs under the close button; it is cut after a word, with the
  whole title in a tooltip. While a route is edited, a bend's handle under a pin or stop gives way to it.
- **Map labels** no longer cover the map's painted names on Hall of Thanes ("Reliquary of Kings", "Dark Iron Ingress",
  "Anvilmar's Rest"), and their dark plates are denser.
- **Russian**: the separators between items showed as a box in the game's Cyrillic font; they are a bullet now, in every
  language.
- **Own plans' floors**: a new plan for a classic dungeon (Wailing Caverns, the Deadmines, Shadowfang Keep and others)
  no longer shows a bogus "Outside" floor followed by the same cave again as an extra floor. New plans start with the
  recommended plan's floors (also when started inside the instance in another game language). Plans already saved
  that way keep every marker, route and drawing where it was: the first floor shows the cave and its name, and if
  something was put on the extra copy, that copy stays as a second, numbered floor ("The Deadmines (2)").
- **Font test** (`/dp debug`): a font whose addon is not installed or is switched off (WoW Po Polsku's) is listed as
  "not installed" instead of being drawn as boxes.
- **Plans made in another game language**: a plan saved under the instance's German, Spanish, French or Russian name
  ("Die Todesminen") now gets the same map, enemies, boss facts, prep and Getting there facts, route snapping and
  recommended plan as an English one, on every client. New plans store the instance's ID, which is the same in every
  language; plans saved earlier are matched by their floors or the client's own names. A wing of Scarlet Monastery,
  Dire Maul, Stratholme or Blackrock Spire is never guessed: when nothing tells which wing a plan is, it keeps the
  parchment, and `/dp debug` lists such plans.
- **Map zoom no longer lags**: while the mouse wheel turns, the routes are drawn plain (no dashes or arrows) and their
  full look comes once the zoom settles, a moment after the last tick; each tick costs about a fifth of what it did on
  long routes such as Wailing Caverns'. The point under the pointer stays where it is.

### For contributors
- `/dp scan` also records the client's floor and position answers inside an instance (`position.bestMap`,
  `mapGroup`), to confirm floor detection on WoW: Forever.
- Bug reports use a GitHub issue form; translations have their own issue template.
- The README's clips are rendered offline (`tools/make_gifs.py`, `tools/gif_sequences.json`).
- Travel facts are generated from `data-src/travel/` (`tools/gen_travel.lua`, `--check` in CI); route snapping uses
  walk grids from `tools/walk_grids.py`.
- The UI dump and layout lint run for all six languages in CI; `tools/locale_keys.lua --all` checks every locale, and
  `tests/test_fonts.lua` checks that the bundled font has every character a locale uses.

## [0.1.0] - 2026-11-16

The first public version, for WoW: Forever. Highlights, known limitations and the test checklist:
`docs/RELEASE-NOTES-0.1.0.md` in the source repository.

### Added
- **Santiago Reyes' maps of Forever's new dungeons come with the addon**, with his permission: hand-drawn parchment
  maps of every floor he has drawn (The Hall of Thanes, Ruins of Lordaeron, Excavation Site, City of Dalaran and its
  Underbelly, The Drowned City and Atal'Byzal, Krol'dok Stronghold, both units of Alcaz Prison, all six levels of
  Blackmaw Hold, Shaper's Terrace and the Prismatic Talus), shown as he drew them, signature included. They are the
  first map for those floors, no other addon needed; the recommended routes and markers sit on them exactly as on
  Dungeon Journal's map, and Dungeon Journal's boss pins and Forever Dungeon Routes' route layer show on them when
  installed. Each map says "Map by Santiago Reyes" in its corner; hover it for his site and his donation page. The maps
  are his, not under the MIT licence (docs/licenses/SantiagoReyes-maps.md). "Prefer drawn maps" now chooses between
  drawn maps and the game's minimap pictures, and "Map colours" applies only to the minimap pictures.
- **Settings, "Data from other addons"** lists the supported addons you do not have, with what each would add.
- **The war table**: a window in the game's own look (framed window, inset panels, window tabs) with the dungeon map
  filling it, the plan's steps (entrance, pulls, bosses, quest givers, objectives) and your party beside it, and the
  sections (Map, Bosses, Pulls, Party, Gear, Runs, Share, Notes) as tabs under the window. Clicking a step shows it on
  the map. The instance and the plan are picked in the header; the instance picker searches by name or by level.
- **Home**: a table of dungeons and raids with level ranges, your plans and bosses killed, and a large preview;
  My plans and Shared (plans sent to you or imported) in the same place.
- **43 recommended plans** for the classic dungeons and raids and Forever's new dungeons: boss order, routes with
  numbered stops along the corridors, pulls, strategies and party positions. They are read-only; **Make an editable
  copy** to change one. Estimated spots carry a small "~". Sources and credits in docs/DATA-SOURCES.md.
- **Map planning** on the game's dungeon maps (the old dungeon map tiles; another addon's map or a parchment grid
  where the game has none): markers of 17 kinds, pulls in colour, routes with stops and direction chevrons, party
  positions per boss or pull, layers you can hide, labels, icon size, zoom and pan, undo and redo (50 steps).
- **Maps for Forever's new dungeons without other addons**: every floor that has no map in the game is drawn from the
  game's own minimap pictures (the ones the minimap shows inside the instance), north up: The Hall of Thanes, Ruins of
  Lordaeron, Excavation Site, City of Dalaran, The Drowned City, Krol'dok Stronghold, Alcaz Prison, all six floors of
  Blackmaw Hold, Shaper's Terrace and Scholomance's old floors. The recommended plans' routes and markers are placed
  on them through a transform per floor, in the same parchment colours as the classic dungeon maps (Settings, "Map
  colours": parchment or the game's minimap colours). Drawn maps (Santiago Reyes' bundled maps, above, else another
  addon's) come first unless you switch "Prefer drawn maps" off; `/dp debug` and `/dp scan` say where each floor's map
  comes from.
- **Map drawing** on your own plans: pen, line, arrow, circle, box, text, eraser and move, eight colours, three widths;
  drawings can belong to a boss or a pull and travel with the plan.
- **Enemies layer**: where bosses and some packs stand, from the plans' research.
- **Pulls** with tags (Interrupt, Crowd control, Line of sight, Pull with next, Skip, Careful), planned cooldowns and
  Bloodlust, and planned forces after each pull.
- **Bosses**, **Party** (assignments per boss and phase for a player, role, raid group or everyone; raid groups 1-8)
  and **raid pages**: named pages per boss with keywords for raid icons, roles, groups and classes, shown in a small
  Notes window that opens on the boss's pull. The raid leader can send pages to the group or post them to chat.
- **Gear** recommendations per class, role, slot and boss; with Dungeon Journal installed, its drops per boss.
- **Run mode**: a compact window with the current step, the next pull, the next boss's tips and a mini map; Prev / Next
  and the pull key bindings walk the steps, and a boss kill moves past its step.
- **Run recorder** (opt-in): pulls, boss kills, wipes and deaths of your runs, best and previous splits, a run against
  the plan (extra, skipped and out-of-order pulls), two runs side by side, **Create plan from run**, and progress
  against the plan in run mode.
- **Sharing**: send a plan to your group, guild or a player (accept or decline), see who in your group has it and
  whether their copy is outdated; export and import strings; instance packs; Discord text and a run summary.
- **Data from other addons**, read in your game only and switchable in the settings: Dungeon Journal (maps, boss pins,
  portraits, loot), Forever Dungeon Routes (its routes as a map layer, its maps), OpenMap (maps, boss pins), NeedRoll
  ("Open in NeedRoll"), Questie (the dungeon's quests). DBM or BigWigs as a backup for boss kills.
- **Boss information from Dungeon Journal**: with it installed, a boss marker's details on the map show the boss's
  portrait, name and level, its description and summon item where it has them, and its notable drops (item tooltips,
  Shift-click links the item), then the plan's strategy and note. The Bosses page shows the same under the strategy
  (and the level in its header), and run mode's "Next boss" leads with the level. Each section is credited "Dungeon
  Journal" and hidden when it has no data; the data-from-other-addons setting switches it off.
- **Boss facts built in**: the recommended plans' bosses now show their portrait, level, drops and **abilities** without
  any other addon. Each ability row has the game's spell icon and name, tags (interrupt, dispel, tank, healer, crowd
  control, area damage, ...), a short note where we wrote one, and the game's spell tooltip on hover; the section is
  credited "Sources: Wowhead, warcraft.wiki.gg". Run mode's "Next boss" shows up to three key abilities as icons.
  Dungeon Journal, when installed, only fills what the built-in data lacks and adds its description and summon item.
  Dungeon quest IDs (giver, objective items) are bundled for the instances too. Only IDs and numbers ship; the game
  supplies the names and descriptions. Forever's new dungeons are filled from Wowhead's WoW: Forever journal and guides:
  NPC IDs, portraits (display IDs), abilities with their tags, drops and quests for seven of the nine (Blackmaw Hold and
  Shaper's Terrace have no page there yet); classic bosses gain the drops Forever added. Three recommended plans'
  strategy notes were corrected against those guides.
- Polish interface (automatic with WoW Po Polsku, or chosen in the settings) and English; a colour-blind setting;
  minimap button, Addon Compartment, key bindings (none set for you), options in the game's Settings panel, profiles.
- **Its own logo**: a scroll map with a numbered route to a boss, drawn for the addon. It is the icon in the addon
  list, the Addon Compartment, the minimap button and the window's portrait ring; Settings > Game map icon brings
  back the game's map icon for the minimap button and the window.
- `/dp debug` (what this client provides, self-tests), `/dp scan` (diagnostics for bug reports) and a public API for
  other addons (docs/API.md).

### Changed
- Export strings start with `!DP2!` (format 4: drawings, pull marks, raid pages). Strings from earlier test builds
  (`!DP1!`) still import; older builds import newer strings without the parts they do not know.
- In-game sharing needs both players on this version (protocol 2).

### Fixed
Since the test builds:
- Map: until you open or fold it yourself, the legend starts folded wherever it would lie over the map, so Molten
  Core's painted title (and Hall of Thanes' and the Deadmines' corners) show; it opens by itself only beside a narrow
  map. Party positions belong to a boss or pull and show while it is in focus: at "Focus: everything" the legend's
  Party positions row now says "Focus a boss to show them", and a click there focuses the first boss with positions.
- Steps: a move step shows its map stop (a small disc ringed in the route's colour, with the step number the stop
  shows) instead of a badge like a pull's, so "2" no longer looks the same for a move and for Pull 2; a floor named
  as the instance ("The Deadmines") no longer follows every step's caption.
- Runs: with "Record my runs" on and no run yet, the Run column says "Recording is on. Your next run in this
  instance will appear here." instead of asking to turn recording on.
- Bosses: an ability's note starts under its name (a hanging indent), not under its icon.
- Instance picker: its search shows "Search dungeons and raids..." while empty, also while it has the focus.
- `/dp debug`: the font test is part of the dialog, under the Polish letters test, instead of a second panel that
  stacked under it over the window.
- Notes window: the page label sits between the page arrows ("1 of 3", "No pages" when there is none, where two dark
  squares stood alone), and the arrows have the game's size (32 px).
- Run mode: no gap between a one-line step and the mini map; the map takes that room.
- Pulls: a name on two lines has room between its lines ("Dirgehammer" touched the line above), the list sits in an
  inset, and a recommended plan's pull (marks, note, markers, where it comes in the run) is a card as tall as its text.
- The Party section no longer leaves its text on the left, a box on the right and an empty half below. A dungeon's party
  is a card of five seats with their role icons, centred at the top, with the assignments under it across the section;
  a raid's eight groups fill their column beside the assignments or pages. Empty lists say so in the middle of their
  box.
- The map is centred in its frame again (Molten Core sat 13 px from the left and 83 px from the right). With the
  legend open over the plan it shrinks a little about its centre before it moves; the legend's title folds it to one
  line (the choice is saved), and it starts folded where it would cover the plan or a map's painted title. The bands
  beside a 3:2 map are the parchment of the table, not a black gap.
- Recommended plans over more than one floor (The Deadmines, Blackrock Depths, Naxxramas and 13 more) listed their
  steps in turns between the floors, so the Deadmines showed "Pull 2" and Gilnid before Rhahk'Zor. The route's stops
  are now numbered once over every floor, and the steps follow the route from the entrance to the last boss.
- Item names in gear lists, boss drops, run mode and the Discord text no longer stay "Item 12345" while the client has
  not cached the item: it is asked to load it and the open lists update when the names arrive.
- Item names now really fill in while the Bosses and Gear pages are open (they listened for the wrong answer from the
  client, so only a later visit showed them); an item that does not arrive is asked again a few times, and hovering it
  asks once more.
- Boss portraits in raids and classic dungeons no longer show skulls for the first seconds: a plan's portraits start
  loading as soon as the plan is chosen (also when an instance is selected on the home table, and when you enter a
  dungeon or raid), the map pins and the steps take them over in place, and a boss seen once shows its face at once
  everywhere else.
- Map: the map fills its section and is centred, the legend floats over its edge instead of squeezing it (it never
  covers the plan's markers); "Map by Santiago Reyes" is a small chip in the map's own corner instead of a dark band
  above it; Labels and Icon size sit inside the frame, clear of its border.
- Home: the "Forever" chip sits beside the levels instead of under the name (it looked like an underline under
  "Wetlands"). Level ranges far above your level are orange, not red, and the Levels heading explains the colours.
- Pulls: a wider list with names on two lines; a recommended plan's pull says where it comes in the run. Party: the
  party box takes half the section, with larger rows and a hint on filling it. Notes: boss names in Progress are no
  longer cut ("Durgen..."), and the notes say spots are marked "~", in Polish too.
- The Notes window opens at a readable size (380 x 400, still resizable and saved) with the game's page arrows.
- Run mode: the mini map keeps a margin around the step (painted names and the route are not cut at its top), the
  next pull's name gets two lines, and Prev on the first step has the game's normal disabled look.
- Estimated steps no longer show a box and "94p" before the "~" mark (in the steps list, run mode and step captions).
- The estimate mark is a plain "~" (the old "≈" drew as "=" in the game's font); it never wraps onto a line alone.
- Settings: the long checkbox label is no longer cut off, and the window scale is a list of steps (the slider's value
  box sat on its track). The `/dp debug` dialog is wide enough that a font's name is not split over two lines.
- Marker details no longer say a name three times: a boss marker's pane has its portrait and name once; any other
  marker's name is its heading, with its kind under it.
- Map and side-panel pictures: loading-screen art, boss portraits that load in place, Polish letters in every font,
  level ranges from the Group Finder (WoW: Forever's Adventure Guide is empty).
- The window: scroll bar thumbs, tabs keeping their size, the close button and size grip above the window's border,
  text typed into a field no longer lost or moved to another item, header tooltips under their control.
- Escape closes the topmost of the planner's windows first (a confirmation before the planner), and hiding the UI
  (Alt+Z) no longer declines a plan offer or half-closes a dropdown. Buttons ignore right-clicks.
- Map: the dungeon's own map tiles before another map of the same name, Shadowfang Keep's floors in the right order,
  the Draw tool letting the map pan in combat, smoother panning, faster steps on large plans.
- The objective field adds only on Enter or its Add button, not when you click elsewhere.
- Sharing and saved data: late accepts still get the plan, damaged saved data is repaired or set aside instead of
  lost, hostile text cannot freeze the game.
- Each instance remembers the plan you last chose there: switching dungeons and back no longer jumps to the newest plan.
- Plan list: no scroll bar when every plan fits.
- Run mode: the title sits inside the title bar, the planner button beside the close button, and the empty row under the
  title is gone. Map tooltips open to the left when there is no room on the right, and wrap.
- Steps list: every step icon, bosses included, has the same gold ring, size and centre; the two text lines are centred
  on the row, clear of the selection's bright lines.
- Step icons, map pins, the Bosses list and the party icons: the gold ring is centred on the picture or number inside
  it (it sat down and to the right of it).
- Maps: one look for every dungeon. Floors drawn from the game's minimap pictures (Forever's new dungeons) show on
  parchment in its colours, with darkened edges, instead of dark 3D art on a grey box or full-colour terrain; Settings,
  "Map colours", switches them back to the game's minimap colours. Dungeon Journal's and Forever Dungeon Routes'
  drawn maps come first again when those addons are installed (the setting is on for everyone after the update).
- Map: route direction chevrons point the way the route goes (they all pointed up). The numbers on route stops are the
  step numbers of the side panel and run mode (they were the stops' own order). Labels stay inside the visible map
  instead of being cut at its edge; a quest item or object no longer covers the boss pin next to it.
- Ragefire Chasm: Oggleflint is one step, not two (a route stop that walks on past a boss no longer becomes that boss
  again). Quest items show their own icon and name; a long name keeps its end ("...Hungerer's Heart").
- `/dp debug`: the font test's text no longer runs under the Close button.
- Instance pictures for Hall of Thanes, Ruins of Lordaeron, Onyxia's Lair, Ruins and Temple of Ahn'Qiraj, Hyjal Summit
  and both Stratholme wings: the game's own loading screens, found under the names the game gives them. Forever's
  dungeons that are not out yet show Dungeon Journal's card picture when it is installed (credited in the preview),
  and their own loading screen once the Group Finder lists them; Forever's wide loading screens no longer show a thin
  empty band at the top and bottom.
- Polish letters: a font that failed to load once is no longer given up on for the whole session; the faces are tried
  again after the first loading screen, and a cleaned copy of the bundled font (DPSans.ttf) is tried too. WoW Po
  Polsku's font is only used while that addon is enabled. Without any Polish font, the interface stays Polish and says
  once (also when you choose Polish) that ą ć ę ń ś ź ż show as boxes. `/dp debug` no longer calls the bundled font
  "missing or damaged"; it reports "WoW Po Polsku is disabled" when that addon is disabled, and it draws a font test
  that it checks again a few seconds later. `/dp scan` saves that test.

### Developer
- Offline tests (`lua tests/run.lua`) load the whole addon against a client mock (wow-ui-harness, vendored in
  `tests/vendor/`), including micro-benchmarks that fail on performance regressions (`tests/test_perf.lua`).
- `lua tests/ui_dump.lua` dumps every view as JSON and lints the layout (truncated, clipped or overlapping text,
  overlapping buttons, things outside the window) in English and Polish; CI fails on new findings.
- `/dp shots` takes an in-game screenshot of every view (LibUIShots-1.0); AGENTS.md, "Seeing the UI".
- Recommended plans, spawn data and boss facts are generated from `data-src/` (`tools/gen_plans.lua`,
  `tools/gen_spawns.lua`, `tools/gen_bosses.lua`, `--check` in CI); route bends come from `tools/route_paths.py` and `tools/import_routes.py`.
- Widget kit split into `UI/Widgets.lua`, `UI/Fields.lua`, `UI/Tabs.lua`, `UI/Containers.lua`, `UI/Popup.lua`,
  `UI/Window.lua` (Escape handling: `W.CloseOnEscape`); plan operations into `Model/Plan.lua`, `Model/PlanLists.lua`,
  `Model/PlanBosses.lua`. `DB.Revision(plan)` for caches; `UI.Batch` for one refresh per change.
- Saved data: `DB.SCHEMA` 4 with migrations; invalid plans go to a quarantine; data from a newer version opens
  read-only.
