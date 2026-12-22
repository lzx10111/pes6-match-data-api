---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class AntecedentRecord : Data
---@field minute integer Raw minute byte (`0–255`). Bits `0–6` (`value & 0x7F`) hold the base minute; if the most significant bit (`0x80` / `128`) is `1`, the event occurred during added/stoppage time.
---@field messageId integer Numeric code representing a specific match event message (goal, assist, yellow/red card, substitution, etc.).
---@field playerId integer Raw player identifier byte (`0–255`). Bits `0–6` (`value & 0x7F`) hold the player ID; the most significant bit (`0x80` / `128`) indicates team side (`0` = home team, `1` = away team).
---Represents a single chronological match event entry from PES 6's match highlights ("Antecedentes") table.
local AntecedentRecord = {}
AntecedentRecord.__index = AntecedentRecord

setmetatable(AntecedentRecord, { __index = Data })

---Creates a new `AntecedentRecord` instance from a raw 3-byte row.
---@param o? table Optional initial table containing `minute`, `messageId`, and `playerId`.
---@return AntecedentRecord
function AntecedentRecord:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Root.getSimpleName
function AntecedentRecord:getSimpleName()
    return "AntecedentRecord"
end

return AntecedentRecord
