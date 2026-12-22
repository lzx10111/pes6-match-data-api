---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class TeamGoalscorerItem : Data
---@field player integer Direct player identifier (`ID`) who scored the goal(s) (no team bitmask, as home and away scorers are stored separately in memory).
---@field goalCount integer Total number of goals scored by this player during the match.
---@field minutes integer[] Array of raw minute bytes (`0–255`) for each goal scored by the player. For each element, bits `0–6` (`value & 0x7F`) hold the base minute; if the most significant bit (`0x80` / `128`) is `1`, the goal was scored during added/stoppage time.
---Represents a single goalscorer and their goal timestamps for a team in PES 6.
local TeamGoalscorerItem = {}
TeamGoalscorerItem.__index = TeamGoalscorerItem

setmetatable(TeamGoalscorerItem, { __index = Data })

---Creates a new `TeamGoalscorerItem` instance.
---@param o? table Optional initial table containing `player`, `goalCount`, and `minutes`.
---@return TeamGoalscorerItem
function TeamGoalscorerItem:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Root.getSimpleName
function TeamGoalscorerItem:getSimpleName()
    return "TeamGoalscorerItem"
end

return TeamGoalscorerItem