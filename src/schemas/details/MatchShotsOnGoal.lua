---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchShotsOnGoal : Data
---@field address Address Memory address wrapper pointing to the team's shooting statistics struct.
---@field shots integer Total shot attempts taken by the team.
---@field shotsOnGoal integer Shots directed on target.
---@field goalkeeperSaves integer Shots saved by the opposing goalkeeper.
---@field inTheArea integer Shots taken from inside the penalty area.
---@field header integer Headed shot attempts.
---@field rightFoot integer Shot attempts taken with the right foot.
---@field leftFoot integer Shot attempts taken with the left foot.
---Represents team-level shooting breakdown statistics (total, on target, saves, box shots, and body part) in PES 6.
local MatchShotsOnGoal = {}
MatchShotsOnGoal.__index = MatchShotsOnGoal

setmetatable(MatchShotsOnGoal, { __index = Data })

---Creates a new `MatchShotsOnGoal` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchShotsOnGoal
function MatchShotsOnGoal:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchShotsOnGoal:setData()
    self.shots = self:getShots()
    self.shotsOnGoal = self:getShotsOnGoal()
    self.goalkeeperSaves = self:getGoalkeeperSaves()
    self.inTheArea = self:getInTheArea()
    self.header = self:getHeader()
    self.rightFoot = self:getRightFoot()
    self.leftFoot = self:getLeftFoot()
end

---@see Root.getSimpleName
function MatchShotsOnGoal:getSimpleName()
    return "MatchShotsOnGoal"
end

---Reads total shots taken by the team (field index 1).
---@return integer
function MatchShotsOnGoal:getShots()
    return self.address:readFieldByIndex(1)
end

---Reads shots on target (field index 2).
---@return integer
function MatchShotsOnGoal:getShotsOnGoal()
    return self.address:readFieldByIndex(2)
end

---Reads opposing goalkeeper saves against the team's shots (field index 3).
---@return integer
function MatchShotsOnGoal:getGoalkeeperSaves()
    return self.address:readFieldByIndex(3)
end

---Reads shots taken from inside the penalty box (field index 4).
---@return integer
function MatchShotsOnGoal:getInTheArea()
    return self.address:readFieldByIndex(4)
end

---Reads headed shots taken by the team (field index 5).
---@return integer
function MatchShotsOnGoal:getHeader()
    return self.address:readFieldByIndex(5)
end

---Reads right-footed shots taken by the team (field index 6).
---@return integer
function MatchShotsOnGoal:getRightFoot()
    return self.address:readFieldByIndex(6)
end

---Reads left-footed shots taken by the team (field index 7).
---@return integer
function MatchShotsOnGoal:getLeftFoot()
    return self.address:readFieldByIndex(7)
end

return MatchShotsOnGoal