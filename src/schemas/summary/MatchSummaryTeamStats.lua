---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchSummaryTeamStats : Data
---@field address Address Memory address wrapper pointing to the team's match statistics struct.
---@field side "home"|"away" Team side identifier used to calculate relative stats like ball possession.
---@field goalsFirstHalf number Goals scored during the first half.
---@field goalsSecondHalf number Goals scored during the second half.
---@field goalsFirstExtraTime number Goals scored during the first period of extra time.
---@field goalsSecondExtraTime number Goals scored during the second period of extra time.
---@field goalsPenalties number Goals scored during the penalty shootout.
---@field goalsTotal number Total goals scored across regular and extra time (excludes shootout).
---@field shots number Total shot attempts taken by the team.
---@field shotsOnGoal number Shots directed on target.
---@field penalties number Penalty kicks awarded to the team during the match.
---@field freeKick number Free kicks awarded to the team.
---@field cornerKickLeft number Corner kicks taken from the left side.
---@field cornerKickRight number Corner kicks taken from the right side.
---@field fouls number Total fouls committed by the team.
---@field offside number Total offside calls against the team.
---@field yellowCards number Total yellow cards received by the team.
---@field redCards number Total red cards received by the team.
---@field ballPossession number Team ball possession percentage (0 to 100).
---Represents aggregated match statistics for a single team (home or away) in PES 6.
local MatchSummaryTeamStats = {}
MatchSummaryTeamStats.__index = MatchSummaryTeamStats

setmetatable(MatchSummaryTeamStats, { __index = Data })

---Creates a new `MatchSummaryTeamStats` instance.
---@param o? table Optional initial table containing `address` and `side` fields.
---@return MatchSummaryTeamStats
function MatchSummaryTeamStats:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchSummaryTeamStats:setData()
    self.goalsFirstHalf = self:getGoalsFirstHalf()
    self.goalsSecondHalf = self:getGoalsSecondHalf()
    self.goalsFirstExtraTime = self:getGoalsFirstExtraTime()
    self.goalsSecondExtraTime = self:getGoalsSecondExtraTime()
    self.goalsPenalties = self:getGoalsPenalties()
    self.goalsTotal = self:getGoalsTotal()
    self.shots = self:getShots()
    self.shotsOnGoal = self:getShotsOnGoal()
    self.penalties = self:getPenalties()
    self.freeKick = self:getFreeKick()
    self.cornerKickLeft = self:getCornerKickLeft()
    self.cornerKickRight = self:getCornerKickRight()
    self.fouls = self:getFouls()
    self.offside = self:getOffside()
    self.yellowCards = self:getYellowCards()
    self.redCards = self:getRedCards()
    self.ballPossession = self:getBallPossession()
end

---@see Root.getSimpleName
function MatchSummaryTeamStats:getSimpleName()
    return "MatchSummaryTeamStats"
end

---Reads goals scored in the first half (field index 1).
---@return number
function MatchSummaryTeamStats:getGoalsFirstHalf()
    return self.address:readFieldByIndex(1)
end

---Reads goals scored in the second half (field index 2).
---@return number
function MatchSummaryTeamStats:getGoalsSecondHalf()
    return self.address:readFieldByIndex(2)
end

---Reads goals scored in the first half of extra time (field index 3).
---@return number
function MatchSummaryTeamStats:getGoalsFirstExtraTime()
    return self.address:readFieldByIndex(3)
end

---Reads goals scored in the second half of extra time (field index 4).
---@return number
function MatchSummaryTeamStats:getGoalsSecondExtraTime()
    return self.address:readFieldByIndex(4)
end

---Reads total match goals excluding penalty shootouts (field index 5).
---@return number
function MatchSummaryTeamStats:getGoalsTotal()
    return self.address:readFieldByIndex(5)
end

---Reads goals scored in the penalty shootout (field index 6).
---@return number
function MatchSummaryTeamStats:getGoalsPenalties()
    return self.address:readFieldByIndex(6)
end

---Reads total shots taken (field index 7).
---@return number
function MatchSummaryTeamStats:getShots()
    return self.address:readFieldByIndex(7)
end

---Reads total penalties awarded during open play (field index 8).
---@return number
function MatchSummaryTeamStats:getPenalties()
    return self.address:readFieldByIndex(8)
end

---Reads shots on target (field index 9).
---@return number
function MatchSummaryTeamStats:getShotsOnGoal()
    return self.address:readFieldByIndex(9)
end

---Reads total fouls committed (field index 10).
---@return number
function MatchSummaryTeamStats:getFouls()
    return self.address:readFieldByIndex(10)
end

---Reads total offsides committed (field index 11).
---@return number
function MatchSummaryTeamStats:getOffside()
    return self.address:readFieldByIndex(11)
end

---Reads corner kicks taken from the left side (field index 12).
---@return number
function MatchSummaryTeamStats:getCornerKickLeft()
    return self.address:readFieldByIndex(12)
end

---Reads corner kicks taken from the right side (field index 13).
---@return number
function MatchSummaryTeamStats:getCornerKickRight()
    return self.address:readFieldByIndex(13)
end

---Reads yellow cards received (field index 14).
---@return number
function MatchSummaryTeamStats:getYellowCards()
    return self.address:readFieldByIndex(14)
end

---Reads red cards received (field index 15).
---@return number
function MatchSummaryTeamStats:getRedCards()
    return self.address:readFieldByIndex(15)
end

---Reads free kicks awarded (field index 16).
---@return number
function MatchSummaryTeamStats:getFreeKick()
    return self.address:readFieldByIndex(16)
end

---Calculates ball possession percentage (0-100) from memory address `pes6.exe+CD04BA` based on `self.side`.
---@return number
function MatchSummaryTeamStats:getBallPossession()
    local percentage = readByte("pes6.exe+CD04BA") or 0

    if self.side == "home" then
        return percentage
    elseif self.side == "away" then
        return 100 - percentage
    else
        return 0
    end
end

return MatchSummaryTeamStats