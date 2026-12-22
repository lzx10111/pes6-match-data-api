# PES 6 Match Data API

A Lua memory-reading API for **Pro Evolution Soccer 6 (PES 6)** built for **Cheat Engine**. It reads match state, team lineups, player rosters, detailed match events, tactical heatmaps, and individual player statistics from process memory, exposing them both as native Lua tables and as a clean JSON string.

---

## Quick Start

Import the bundled module (`pes6-match-data-api.lua`), refresh the memory values, and serialize the data:

```lua
local pes6_api = require("pes6-match-data-api")

-- 1. Read and update the entire match data tree from PES 6 memory
pes6_api:updateData()

-- 2. Return a JSON-encoded string (does not write a file to disk)
-- Parameters: pretty (boolean), includeAddresses (boolean)
local jsonString = pes6_api:exportJson(false, false)

-- 3. Or return a plain Lua table (does not write a file to disk)
-- Parameters: includeAddresses (boolean)
local matchTable = pes6_api:exportTable(false)
```

> **Note on `exportJson` and `exportTable`:** Neither method writes files to disk. `exportJson` returns a serialized JSON `string`, while `exportTable` returns a native Lua `table`. Passing `false` for `includeAddresses` strips internal `Address` metadata objects so only clean match data is returned.

---

## Selective Updates & Data Availability

You do not need to update the entire API tree on every tick. Every sub-module exposes its own `:setData()` method to refresh only the section you need:

```lua
local pes6_api = require("pes6-match-data-api")
local matchStateReader = pes6_api.matchStateReader

-- Refresh only matchStateReader and its internal flags
matchStateReader:setData()

if matchStateReader.isInterval then
    print("Match is currently at an interval / halftime screen")
end
```

### When Data Is Available

Because PES 6 updates different memory structures at different stages of a match, data availability depends on the current game state:

| Availability Window | Modules | Notes |
| :--- | :--- | :--- |
| **Always (In-Match & Out-of-Match)** | `matchStateReader` | Safe to poll continuously in menus (`PRE_MATCH`), loading screens, active gameplay, and intervals. |
| **Real-Time (Throughout the Match)** | `matchPlayers`, `matchTeams` | Active rosters, player IDs, shirt numbers, team names, and starting 11 lineups are available during the entire match. |
| **Intervals & Full-Time** | `matchSummaryStats`, `matchDetails`, `individualMatchData` | Can be called at any time without errors, but complete statistical breakdowns and heatmaps are populated by PES 6 during halftime/interval screens (`isInterval == true`) and at full-time. |

---

## Data Schema Overview

Calling `pes6_api:exportJson(false, false)` or `pes6_api:exportTable(false)` produces the following top-level structure:

```text
GameData
├── matchStateReader          # Match lifecycle phase, timers, period flags, and interval state
├── matchTeams                # Home and away team names and starting 11 player IDs
├── matchPlayers              # Registered home and away rosters (id, slotIndex, shirtNumber, name)
├── matchSummaryStats         # Match summary screen stats (goals, shots, fouls, cards, possession)
├── matchDetails              # Detailed match events, timelines, and team heatmaps:
│   ├── antecedent            # Chronological match highlights ("Antecedentes")
│   ├── goalscorers           # Home and away goalscorers, goal counts, and goal minutes
│   ├── cardRegistration      # Home and away disciplinary cards (yellow, second yellow, red)
│   ├── substitutions         # Home and away substitutions (playerInId, playerOutId, minute)
│   ├── possessionHistory     # Total possession, 10-interval percentages, 6-lane timeline, and 48-zone area
│   ├── shotsOnGoal           # Play-by-play shot sequences with buildup steps and X/Y coordinates
│   ├── matchResultsHome      # Detailed home team stats and 48-zone / 18-zone heatmaps
│   └── matchResultsAway      # Detailed away team stats and 48-zone / 18-zone heatmaps
└── individualMatchData       # Per-player match ratings, minutes, heatmaps, and individual stats (11 + subs)
```

---

## Bitmask & Encoding Reference

Several raw byte fields preserve PES 6's native memory encoding so consumers (Python, JavaScript, etc.) can decode flags without losing information:

* **Added / Stoppage Time Bitmask (`0x80` / `128`):**
  Applies to `minute` fields in `antecedent.records`, `cardRegistration`, `goalscorers`, and `substitutions`.
  * **Base minute (`0–127`):** `minute & 0x7F`
  * **Is stoppage/added time (`boolean`):** `(minute & 0x80) ~= 0`
* **Player Side Bitmask in `antecedent.records.playerId` (`0x80` / `128`):**
  Because `antecedent` stores home and away events in a single shared list:
  * **Team-relative player ID (`0–31`):** `playerId & 0x7F`
  * **Team side:** `(playerId & 0x80) ~= 0` (`false` = home team, `true` = away team)
  *(Note: `goalscorers`, `cardRegistration`, `substitutions`, and `individualMatchData` separate `home` and `away` in memory, so their player IDs do not carry the `0x80` team flag).*
* **Card Type Codes (`cardRegistration`):**
  * `39` = Yellow card
  * `38` = Second yellow card (sent off)
  * `37` = Straight red card

---

## Advanced: Including Internal `Address` Metadata

For memory debugging or offset inspection, pass `true` as the final argument to retain `Address` objects and `baseAddress` strings in the output:

```lua
local debugJson  = pes6_api:exportJson(true, true)
local debugTable = pes6_api:exportTable(true)
```

---

## Projects Using This API

* **[PES 6 Auto Clipper](https://github.com/lzx10111/pes6-auto-clipper)** – Automated match highlight and clip recorder powered by real-time match state and event detection from `pes6-match-data-api`.