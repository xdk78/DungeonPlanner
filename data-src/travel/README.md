# Travel facts (`data-src/travel`)

What the Prep section's "Getting there" card knows about reaching each recommended plan's instance. The addon does not
load these files: `lua tools/gen_travel.lua` turns them into `Data/TravelData.lua`, which `Data/Travel.lua` reads.
Only facts ship: positions, IDs, names of places, and a short hint of our own per instance.

## `openmap.json` (generated, do not edit)

Written by `lua tools/gen_travel.lua --openmap <OpenMap folder>` from a local install of
[OpenMap](https://github.com/openmap-world/openmap) (MIT, docs/licenses/OpenMap-LICENSE.txt): its
`Data/Forever/Places.lua` and `Data/Forever/FlightData.lua`, which OpenMap generates from the game's own tables. The
tool reads them as data (an empty environment; they only assign tables) and keeps:

- `entrances[slug]`: where the instance is entered outside. Either world yards on a continent
  (`{ continent, x, y }`, the game's frame: x north, y west; the place a ghost returns to) or, for Forever's new
  dungeons, a spot on the zone's map (`{ map = uiMapID, x, y }`, 0..1). Naxxramas, Hyjal Summit and The Barrow Deeps
  have none (OpenMap 0.8.17 predates Forever's raids); the two raids take theirs from `places.json` (`entrance`).
- `nodes`: the flight masters (`id`, `name`, `continent`, `x`, `y`, `factions`: 1 Alliance, 2 Horde, 3 both); class-only
  flight paths are left out.
- `transports`: boats, zeppelins and airships (`kind`, `route`, the dock's `continent`, `x`, `y`, `toContinent`, and
  the other dock's `toX`, `toY`).

The plan slugs are matched to OpenMap's instance names (the Group Finder's) by the table `OPENMAP_SLUGS` in the tool.

A transport leg's faction is derived when `Data/TravelData.lua` is written: a dock serves the factions of the flight
masters within `DOCK_RADIUS` (1000) yards of it, and a leg is Alliance or Horde when that is the only faction both
its docks serve (Grom'gol, Orgrimmar and Undercity: Horde; Menethil, Theramore, Auberdine, Rut'theran, Feathermoon,
Southshore, Stormwind: Alliance). Booty Bay and Ratchet serve both; a dock with no flight master that near (Forever's
goblin ports, Zephras Isle's airships) leaves the leg open to both. Getting there offers a player only the legs of
their faction or open to both.

A leg's label is written the same way: the names of the two docks' nearest flight masters within `DOCK_RADIUS`
(the town before the comma, "Grom'gol - Undercity"), in the direction of travel. A leg whose dock has no flight master
that near, or whose docks share one, keeps OpenMap's route name.

Each record also carries, from the plan itself (`data-src/dungeons/<slug>.json`), its instance map ID (`iid`, the
plan's `instanceMapID`) and its floors' uiMapIDs (`maps`), so the live map knows which instance the player entered
from `GetInstanceInfo` without its localized name, and which wing of a shared instance from the floor map. A record
without an `iid` opens nothing when the player walks in and learns no entrance; `--report` lists every record without
one (none since Hyjal Summit's map ID, 2981, is known from the client's Map table). Arrival needs the client to call the instance a dungeon
or a raid (`GetInstanceInfo`'s type `party` or `raid`); Zul'Gurub is a raid instance, and either type counts.

## `places.json` (researched)

```json
{ "schema": 1, "updated": "YYYY-MM-DD",
  "sources": [ { "id": 1, "name": "...", "url": "...", "licence": "...", "what": "..." } ],
  "places": { "the-deadmines": { "zone": "Westfall", "zoneMap": 1436, "subzone": "Moonbrook",
    "zoneFaction": "alliance", "approach": "cave", "stone": { "zone": "Wetlands", "map": 1437, "x": 53.4, "y": 65.3 },
    "hint": "...", "src": [1, 2, 4] } } }
```

- Every plan with an entrance in `openmap.json` needs a place (the generator checks).
- `zone`: the outside zone in English (shown only when the client has no name for `zoneMap`). `zoneMap`: that zone's
  uiMapID (OpenMap's map tables, source 4): the entrance is placed on this map and the card shows the map's name in
  the client's language. Blackrock Mountain lies between Searing Gorge and Burning Steppes; its places name Burning
  Steppes (the map they are placed on) as the zone and Blackrock Mountain as the area, and their `zoneFaction` is
  Blackrock Mountain's. `subzone`: the named area the entrance lies in or is reached through (Molten Core: Blackrock
  Depths; Blackwing Lair: Upper Blackrock Spire). The card leaves it out when it reads the same as the zone shown.
- `zoneFaction`: the zone's control as the wiki's zone page states it: `alliance`, `horde`, `contested`, `neutral`.
  Left out where the page has no faction field (Ashenvale, Alterac Mountains, Badlands, Swamp of Sorrows, Stranglethorn
  Vale, both Plaguelands, Un'Goro Crater).
- `approach`: how it is entered where a page says so: `cave`, `building`, `mountain`, `open`, `underwater`, `ship`,
  `tower`.
- `stone`: a summoning or meeting stone with its zone, that zone's `map` (uiMapID) and coordinates (0-100 on that
  map), only where a Forever page states
  them (City of Dalaran, Excavation Site: Wetlands). Classic stones are listed on the wiki without coordinates, and
  the wiki says Classic meeting stones do not work, so none are recorded.
- `entrance`: where the instance is entered, as a spot on `zoneMap` (0-100), only for an instance `openmap.json` has
  no entrance for (the generator refuses both). Hyjal Summit (89, 32) and The Barrow Deeps (70, 62, the Mount Hyjal
  way in of its three) from Warcraft Tavern's Forever raid guides; a guide's map spot, so near rather than exact.
- `hint`: at most 80 characters, written by us from the page's facts, never copied.
- `src`: ids of `sources`: warcraft.wiki.gg (the World of Warcraft: Forever page, instance pages, zone pages; CC BY-SA
  4.0, facts only), OpenMap's map tables (MIT) for the uiMapIDs, and Warcraft Tavern's raid guides for the raids'
  entrances.

Known doubts (kept out or noted): Razorfen Downs is in the Barrens on the Classic page and the Forever table (Thousand
Needles on the retail page); the Stockade's area is the Canals on its infobox (the Mage Quarter on the stone table); The
Drowned City and Blackmaw Hold have no area on their pages; the raids Forever does not have at launch (Molten Core,
Blackwing Lair, Zul'Gurub, both Ahn'Qiraj raids, Naxxramas) carry Classic facts.

## Regenerating

```sh
lua tools/gen_travel.lua --openmap "<World of Warcraft>/_forever_/Interface/AddOns/OpenMap"   # refresh openmap.json
lua tools/gen_travel.lua            # writes Data/TravelData.lua
lua tools/gen_travel.lua --check    # exits 1 on invalid JSON or an out-of-date file (CI)
lua tools/gen_travel.lua --report   # coverage
```
