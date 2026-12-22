---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerFoulKicks : Data
---@field address Address Memory address wrapper pointing to the player's bit-packed free kick statistics struct.
---@field numberOfFoulKick integer Total free kicks taken by the player.
---@field directFoulKick integer Direct free kicks taken by the player.
---@field pass integer Free kicks played as a pass by the player.
---@field shotsOnGoal integer Free kicks taken by the player resulting in a shot on target.
---@field indirectFoulKick integer Indirect free kicks taken by the player.
---Represents individual player-level free kick statistics (total, direct, indirect, passes, and shots on goal) in PES 6.
local MatchPlayerFoulKicks = {}
MatchPlayerFoulKicks.__index = MatchPlayerFoulKicks

setmetatable(MatchPlayerFoulKicks, { __index = Data })

---Creates a new `MatchPlayerFoulKicks` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerFoulKicks
function MatchPlayerFoulKicks:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerFoulKicks:setData()
    self.numberOfFoulKick = self:getNumberOfFoulKick()
    self.directFoulKick = self:getDirectFoulKick()
    self.pass = self:getPass()
    self.shotsOnGoal = self:getShotsOnGoal()
    self.indirectFoulKick = self:getIndirectFoulKick()
end

---@see Root.getSimpleName
function MatchPlayerFoulKicks:getSimpleName()
    return "MatchPlayerFoulKicks"
end

---Reads total free kicks taken by the player from field index 1 (ignoring parity bit).
---@return integer
function MatchPlayerFoulKicks:getNumberOfFoulKick()
    return self:readBaseValueIgnoringParity(1)
end

---Reads direct free kicks taken by the player from field index 2 (ignoring parity bit).
---@return integer
function MatchPlayerFoulKicks:getDirectFoulKick()
    return self:readBaseValueIgnoringParity(2)
end

---Reads free kicks played as a pass across field indices 2 and 3 (parity-based bit pattern).
---@return integer
function MatchPlayerFoulKicks:getPass()
    return self:readBaseValueBasedOnParity(2, 3)
end

---Reads free kicks resulting in a shot on target across field indices 3 and 4 (32-step bit pattern).
---@return integer
function MatchPlayerFoulKicks:getShotsOnGoal()
    return self:readBaseValueBasedOnPattern32(3, 4)
end

---Reads indirect free kicks taken by the player from field index 4 (ignoring parity bit 8).
---@return integer
function MatchPlayerFoulKicks:getIndirectFoulKick()
    return self:readBaseValueIgnoringParity8(4)
end

return MatchPlayerFoulKicks