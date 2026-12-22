---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerPerformance : Data
---@field address Address Memory address wrapper pointing to the player's match rating, minutes played, and position bytes.
---@field classification number Post-match player rating on a `0.0–10.0` scale in `0.5` increments (`0` if the player did not participate / `0xF5`).
---@field minutes number Total match minutes played by the player (`0` if unused substitute).
---@field position integer Tactical field position code assigned to the player during the match (upper nibble of field index 2).
---Represents individual player-level match performance summary (match rating, minutes played, and tactical position) in PES 6.
local MatchPlayerPerformance = {}
MatchPlayerPerformance.__index = MatchPlayerPerformance

setmetatable(MatchPlayerPerformance, { __index = Data })

---Creates a new `MatchPlayerPerformance` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerPerformance
function MatchPlayerPerformance:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerPerformance:setData()
    self.classification = self:getClassification()
    self.minutes = self:getMinutes()
    self.position = self:getPosition()
end

---@see Root.getSimpleName
function MatchPlayerPerformance:getSimpleName()
    return "MatchPlayerPerformance"
end

---Decodes the player's match rating (`0.0–10.0` in `0.5` steps) from the lower nibble of field index 1 (`0` if `0xF5`).
---@return number
function MatchPlayerPerformance:getClassification()
    local byte1 = self.address:readFieldByIndex(1)

    if byte1 == 0xF5 then
        return 0
    end

    return (byte1 & 0x0F) / 2
end

---Decodes total minutes played by the player across bit-packed bytes at field indices 1 and 2 (`0` if unused).
---@return number
function MatchPlayerPerformance:getMinutes()
    local byte1 = self.address:readFieldByIndex(1)
    local byte2 = self.address:readFieldByIndex(2)

    if byte1 == 0xF5 and (byte2 & 0x0F) == 0x0F then
        return 0
    end

    local value1 = ((byte2 >> 4) & 0x0F) * 8
    local value2 = byte2 & 0x0F

    if (byte1 & 0x08) ~= 0 then
        value2 = value2 / 2
    else
        value2 = (value2 - 1) / 2
    end

    return value1 + value2
end

---Reads the player's tactical position code from the upper nibble (`(byte >> 4) & 0x0F`) of field index 2.
---@return integer
function MatchPlayerPerformance:getPosition()
    local byte1 = self.address:readFieldByIndex(2)
    return (byte1 >> 4) & 0x0F
end

return MatchPlayerPerformance