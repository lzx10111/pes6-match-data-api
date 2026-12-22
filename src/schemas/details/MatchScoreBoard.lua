---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchScoreBoard : Data
---@field address Address Memory address wrapper pointing to the team's scoring breakdown struct.
---@field goals integer Total goals scored by the team.
---@field penalties integer Goals scored from penalty kicks.
---@field foulKick integer Goals scored directly from free kicks.
---@field assists integer Total goal assists recorded for the team.
---Represents team-level scoring and assist breakdown statistics in PES 6.
local MatchScoreBoard = {}
MatchScoreBoard.__index = MatchScoreBoard

setmetatable(MatchScoreBoard, { __index = Data })

---Creates a new `MatchScoreBoard` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchScoreBoard
function MatchScoreBoard:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchScoreBoard:setData()
    self.goals = self:getGoals()
    self.penalties = self:getPenalties()
    self.foulKick = self:getFoulKick()
    self.assists = self:getAssists()
end

---@see Root.getSimpleName
function MatchScoreBoard:getSimpleName()
    return "MatchScoreBoard"
end

---Reads total goals scored by the team (field index 1).
---@return integer
function MatchScoreBoard:getGoals()
    return self.address:readFieldByIndex(1)
end

---Reads penalty kick goals scored by the team (field index 2).
---@return integer
function MatchScoreBoard:getPenalties()
    return self.address:readFieldByIndex(2)
end

---Reads direct free kick goals scored by the team (field index 3).
---@return integer
function MatchScoreBoard:getFoulKick()
    return self.address:readFieldByIndex(3)
end

---Reads total assists credited to the team (field index 4).
---@return integer
function MatchScoreBoard:getAssists()
    return self.address:readFieldByIndex(4)
end

return MatchScoreBoard