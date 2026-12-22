---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerShotsOnGoal : Data
---@field address Address Memory address wrapper pointing to the player's bit-packed shooting statistics struct.
---@field shots integer Total shot attempts taken by the player.
---@field shotsOnGoal integer Shots directed on target by the player.
---@field goalkeeperSaves integer Shots taken by the player saved by the opposing goalkeeper.
---@field inTheArea integer Shots taken by the player from inside the penalty area.
---@field header integer Headed shot attempts taken by the player.
---@field rightFoot integer Right-footed shot attempts taken by the player.
---@field leftFoot integer Left-footed shot attempts taken by the player.
---Represents individual player-level shooting breakdown statistics (total, on target, saves, box shots, and body part) in PES 6.
local MatchPlayerShotsOnGoal = {}
MatchPlayerShotsOnGoal.__index = MatchPlayerShotsOnGoal

setmetatable(MatchPlayerShotsOnGoal, { __index = Data })

---Creates a new `MatchPlayerShotsOnGoal` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerShotsOnGoal
function MatchPlayerShotsOnGoal:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerShotsOnGoal:setData()
    self.shots = self:getShots()
    self.shotsOnGoal = self:getShotsOnGoal()
    self.goalkeeperSaves = self:getGoalkeeperSaves()
    self.inTheArea = self:getInTheArea()
    self.header = self:getHeader()
    self.rightFoot = self:getRightFoot()
    self.leftFoot = self:getLeftFoot()
end

---@see Root.getSimpleName
function MatchPlayerShotsOnGoal:getSimpleName()
    return "MatchPlayerShotsOnGoal"
end

---Reads total shots taken by the player from field index 1 (ignoring parity bit).
---@return integer
function MatchPlayerShotsOnGoal:getShots()
    return self:readBaseValueIgnoringParity(1)
end

---Reads shots on target taken by the player from the lower 7 bits (`% 128`) of field index 2.
---@return integer
function MatchPlayerShotsOnGoal:getShotsOnGoal()
    local byte1 = self.address:readFieldByIndex(2)
    return byte1 % 128
end

---Reads opposing goalkeeper saves against the player's shots across field indices 2 and 3 (parity-based bit pattern).
---@return integer
function MatchPlayerShotsOnGoal:getGoalkeeperSaves()
    return self:readBaseValueBasedOnParity(2, 3)
end

---Decodes shots taken by the player from inside the penalty box across bit-packed bytes at field indices 3 and 4.
---@return integer
function MatchPlayerShotsOnGoal:getInTheArea()
    local byte2 = self.address:readFieldByIndex(3)
    local byte3 = self.address:readFieldByIndex(4)

    local area_pattern = math.floor(byte2 / 32)
    local area_loops = byte3 % 16

    return (area_loops * 8) + area_pattern
end

---Reads headed shots taken by the player from the lower 6 bits (`% 64`) of field index 5.
---@return integer
function MatchPlayerShotsOnGoal:getHeader()
    local byte1 = self.address:readFieldByIndex(5)
    return byte1 % 64
end

---Reads right-footed shots taken by the player across field indices 5 and 6 (64-step bit pattern).
---@return integer
function MatchPlayerShotsOnGoal:getRightFoot()
    return self:readBaseValueBasedOnPattern64(5, 6)
end

---Reads left-footed shots taken by the player across field indices 6 and 7 (64-step bit pattern).
---@return integer
function MatchPlayerShotsOnGoal:getLeftFoot()
    return self:readBaseValueBasedOnPattern64(6, 7)
end

return MatchPlayerShotsOnGoal