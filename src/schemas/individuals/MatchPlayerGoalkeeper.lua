---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerGoalkeeper : Data
---@field address Address Memory address wrapper pointing to the goalkeeper's match statistics struct.
---@field shotsOnGoalInArea integer Opponent shots on target faced from inside the penalty area.
---@field shotsOnGoalOutArea integer Opponent shots on target faced from outside the penalty area.
---@field missedShotsInArea integer Opponent off-target shots faced from inside the penalty area.
---@field missedShotsOutArea integer Opponent off-target shots faced from outside the penalty area.
---@field savesInArea integer Saves made against shots taken from inside the penalty area.
---@field savesOutArea integer Saves made against shots taken from outside the penalty area.
---@field clearances integer Total ball clearances performed by the goalkeeper.
---@field goalKicks integer Total goal kicks taken by the goalkeeper.
---@field shotsOnGoal integer Computed total opponent shots on target faced (`shotsOnGoalInArea + shotsOnGoalOutArea`).
---@field missedShots integer Computed total opponent off-target shots faced (`missedShotsInArea + missedShotsOutArea`).
---@field saves integer Computed total saves made (`savesInArea + savesOutArea`).
---@field opponentShots integer Computed total opponent shots faced (`shotsOnGoal + missedShots`).
---Represents individual goalkeeper match statistics (saves, shots faced by zone, clearances, and goal kicks) in PES 6.
local MatchPlayerGoalkeeper = {}
MatchPlayerGoalkeeper.__index = MatchPlayerGoalkeeper

setmetatable(MatchPlayerGoalkeeper, { __index = Data })

---Creates a new `MatchPlayerGoalkeeper` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerGoalkeeper
function MatchPlayerGoalkeeper:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerGoalkeeper:setData()
    self.shotsOnGoalInArea  = self:getShotsOnGoalInArea()
    self.shotsOnGoalOutArea = self:getShotsOnGoalOutArea()
    self.missedShotsInArea  = self:getMissedShotsInArea()
    self.missedShotsOutArea = self:getMissedShotsOutArea()
    self.savesInArea        = self:getSavesInArea()
    self.savesOutArea       = self:getSavesOutArea()
    self.clearances         = self:getClearances()
    self.goalKicks          = self:getGoalKicks()

    self.shotsOnGoal        = self:getShotsOnGoal()
    self.missedShots        = self:getMissedShots()
    self.saves              = self:getSaves()
    self.opponentShots      = self:getOpponentShots()
end

---@see Root.getSimpleName
function MatchPlayerGoalkeeper:getSimpleName()
    return "MatchPlayerGoalkeeper"
end

---Reads opponent shots on target faced from inside the penalty box (field index 1).
---@return integer
function MatchPlayerGoalkeeper:getShotsOnGoalInArea()
    return self.address:readFieldByIndex(1)
end

---Reads opponent shots on target faced from outside the penalty box (field index 2).
---@return integer
function MatchPlayerGoalkeeper:getShotsOnGoalOutArea()
    return self.address:readFieldByIndex(2)
end

---Reads opponent missed shots faced from inside the penalty box (field index 3).
---@return integer
function MatchPlayerGoalkeeper:getMissedShotsInArea()
    return self.address:readFieldByIndex(3)
end

---Reads opponent missed shots faced from outside the penalty box (field index 4).
---@return integer
function MatchPlayerGoalkeeper:getMissedShotsOutArea()
    return self.address:readFieldByIndex(4)
end

---Reads saves made against shots from inside the penalty box (field index 5).
---@return integer
function MatchPlayerGoalkeeper:getSavesInArea()
    return self.address:readFieldByIndex(5)
end

---Reads saves made against shots from outside the penalty box (field index 6).
---@return integer
function MatchPlayerGoalkeeper:getSavesOutArea()
    return self.address:readFieldByIndex(6)
end

---Reads total clearances made by the goalkeeper (field index 7).
---@return integer
function MatchPlayerGoalkeeper:getClearances()
    return self.address:readFieldByIndex(7)
end

---Reads total goal kicks taken by the goalkeeper (field index 8).
---@return integer
function MatchPlayerGoalkeeper:getGoalKicks()
    return self.address:readFieldByIndex(8)
end

---Calculates total opponent shots on target faced (`shotsOnGoalInArea + shotsOnGoalOutArea`).
---@return integer
function MatchPlayerGoalkeeper:getShotsOnGoal()
    return self:getShotsOnGoalInArea() + self:getShotsOnGoalOutArea()
end

---Calculates total opponent off-target shots faced (`missedShotsInArea + missedShotsOutArea`).
---@return integer
function MatchPlayerGoalkeeper:getMissedShots()
    return self:getMissedShotsInArea() + self:getMissedShotsOutArea()
end

---Calculates total saves made by the goalkeeper (`savesInArea + savesOutArea`).
---@return integer
function MatchPlayerGoalkeeper:getSaves()
    return self:getSavesInArea() + self:getSavesOutArea()
end

---Calculates total opponent shots faced (`shotsOnGoal + missedShots`).
---@return integer
function MatchPlayerGoalkeeper:getOpponentShots()
    return self:getShotsOnGoal() + self:getMissedShots()
end

return MatchPlayerGoalkeeper