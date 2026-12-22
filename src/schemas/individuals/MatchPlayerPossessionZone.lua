---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerPossessionZone : Data
---@field address Address Memory address wrapper pointing to the player's ball possession counter.
---@field number integer Total ball possession count/touches recorded for the player.
---Represents individual player-level ball possession count in PES 6.
local MatchPlayerPossessionZone = {}
MatchPlayerPossessionZone.__index = MatchPlayerPossessionZone

setmetatable(MatchPlayerPossessionZone, { __index = Data })

---Creates a new `MatchPlayerPossessionZone` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerPossessionZone
function MatchPlayerPossessionZone:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerPossessionZone:setData()
    self.number = self:getNumber()
end

---@see Root.getSimpleName
function MatchPlayerPossessionZone:getSimpleName()
    return "MatchPlayerPossessionZone"
end

---Reads the player's ball possession count (field index 1).
---@return integer
function MatchPlayerPossessionZone:getNumber()
    return self.address:readFieldByIndex(1)
end

return MatchPlayerPossessionZone