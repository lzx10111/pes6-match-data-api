---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchFoulKicks : Data
---@field address Address Memory address wrapper pointing to the team's free kick statistics struct.
---@field numberOfFoulKick integer Total free kicks awarded to the team.
---@field directFoulKick integer Direct free kicks taken by the team.
---@field pass integer Free kicks played as a pass.
---@field shotsOnGoal integer Free kicks resulting in a shot on target.
---@field indirectFoulKick integer Indirect free kicks taken by the team.
---Represents team-level free kick statistics (total, direct, indirect, passes, and shots on goal) in PES 6.
local MatchFoulKicks = {}
MatchFoulKicks.__index = MatchFoulKicks

setmetatable(MatchFoulKicks, { __index = Data })

---Creates a new `MatchFoulKicks` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchFoulKicks
function MatchFoulKicks:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchFoulKicks:setData()
    self.numberOfFoulKick = self:getNumberOfFoulKick()
    self.directFoulKick = self:getDirectFoulKick()
    self.pass = self:getPass()
    self.shotsOnGoal = self:getShotsOnGoal()
    self.indirectFoulKick = self:getIndirectFoulKick()
end

---@see Root.getSimpleName
function MatchFoulKicks:getSimpleName()
    return "MatchFoulKicks"
end

---Reads total free kicks awarded to the team (field index 1).
---@return integer
function MatchFoulKicks:getNumberOfFoulKick()
    return self.address:readFieldByIndex(1)
end

---Reads direct free kicks taken by the team (field index 2).
---@return integer
function MatchFoulKicks:getDirectFoulKick()
    return self.address:readFieldByIndex(2)
end

---Reads free kicks played as a pass (field index 3).
---@return integer
function MatchFoulKicks:getPass()
    return self.address:readFieldByIndex(3)
end

---Reads free kicks resulting in a shot on target (field index 4).
---@return integer
function MatchFoulKicks:getShotsOnGoal()
    return self.address:readFieldByIndex(4)
end

---Reads indirect free kicks taken by the team (field index 5).
---@return integer
function MatchFoulKicks:getIndirectFoulKick()
    return self.address:readFieldByIndex(5)
end

return MatchFoulKicks