---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class TeamCardListItem : Data
---@field minute integer Raw minute byte (`0–255`) when the card was shown. Bits `0–6` (`value & 0x7F`) hold the base minute; if the most significant bit (`0x80` / `128`) is `1`, the card was shown during added/stoppage time.
---@field card integer Card type code in PES 6 (`39` = yellow card, `38` = second yellow / red card, `37` = straight red card).
---@field player integer Player identifier (`ID`) who received the card (direct ID without team bitmask, as home and away card lists are stored separately in memory).
---Represents a single disciplinary card entry (yellow, second yellow, or straight red) for a team in PES 6.
local TeamCardListItem = {}
TeamCardListItem.__index = TeamCardListItem

setmetatable(TeamCardListItem, { __index = Data })

---Creates a new `TeamCardListItem` instance.
---@param o? table Optional initial table containing `minute`, `card`, and `player`.
---@return TeamCardListItem
function TeamCardListItem:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Root.getSimpleName
function TeamCardListItem:getSimpleName()
    return "TeamCardListItem"
end

return TeamCardListItem