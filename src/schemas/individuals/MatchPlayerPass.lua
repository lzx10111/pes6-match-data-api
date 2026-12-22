---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerPass : Data
---@field address Address Memory address wrapper pointing to the player's bit-packed passing statistics struct.
---@field passes integer Total passes attempted by the player.
---@field crossPasses integer Total crosses attempted by the player.
---@field successes integer Total completed passes by the player.
---Represents individual player-level passing statistics (total passes, crosses, and completed passes) in PES 6.
local MatchPlayerPass = {}
MatchPlayerPass.__index = MatchPlayerPass

setmetatable(MatchPlayerPass, { __index = Data })

---Creates a new `MatchPlayerPass` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerPass
function MatchPlayerPass:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerPass:setData()
    self.passes = self:getPasses()
    self.crossPasses = self:getCrossPasses()
    self.successes = self:getSuccesses()
end

---@see Root.getSimpleName
function MatchPlayerPass:getSimpleName()
    return "MatchPlayerPass"
end

---Reads total passes attempted by the player across field indices 1 and 2 (64-step bit pattern).
---@return integer
function MatchPlayerPass:getPasses()
    return self:readBaseValueBasedOnPattern64(1, 2)
end

---Reads total crosses attempted by the player from field index 4 (ignoring parity bit 4).
---@return integer
function MatchPlayerPass:getCrossPasses()
    return self:readBaseValueIgnoringParity4(4)
end

---Reads total completed passes by the player (field index 3).
---@return integer
function MatchPlayerPass:getSuccesses()
    return self.address:readFieldByIndex(3)
end

return MatchPlayerPass