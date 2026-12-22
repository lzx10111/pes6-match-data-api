---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerCornerKick : Data
---@field address Address Memory address wrapper pointing to the player's bit-packed corner kick statistics struct.
---@field cornerKickTotal integer Total corner kicks taken by the player.
---@field cornerKickLeft integer Corner kicks taken by the player from the left side.
---@field cornerKickRight integer Corner kicks taken by the player from the right side.
---Represents individual player-level corner kick statistics (total, left, and right) in PES 6.
local MatchPlayerCornerKick = {}
MatchPlayerCornerKick.__index = MatchPlayerCornerKick

setmetatable(MatchPlayerCornerKick, { __index = Data })

---Creates a new `MatchPlayerCornerKick` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerCornerKick
function MatchPlayerCornerKick:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerCornerKick:setData()
    self.cornerKickTotal = self:getCornerKickTotal()
    self.cornerKickLeft = self:getCornerKickLeft()
    self.cornerKickRight = self:getCornerKickRight()
end

---@see Root.getSimpleName
function MatchPlayerCornerKick:getSimpleName()
    return "MatchPlayerCornerKick"
end

---Reads total corner kicks taken by the player from field index 1 (ignoring parity bit 2).
---@return integer
function MatchPlayerCornerKick:getCornerKickTotal()
    return self:readBaseValueIgnoringParity2(1)
end

---Reads left-side corner kicks taken by the player across field indices 3 and 4 (64-step bit pattern).
---@return integer
function MatchPlayerCornerKick:getCornerKickLeft()
    return self:readBaseValueBasedOnPattern64(3, 4)
end

---Reads right-side corner kicks taken by the player across field indices 2 and 3 (parity-based bit pattern).
---@return integer
function MatchPlayerCornerKick:getCornerKickRight()
    return self:readBaseValueBasedOnParity(2, 3)
end

return MatchPlayerCornerKick