---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Antecedent = require("Antecedent")
local Goalscorers = require("Goalscorers")
local PossessionHistory = require("PossessionHistory")
local ShotsOnGoal = require("ShotsOnGoal")
local Substitutions = require("Substitutions")
local MatchResultsHome = require("MatchResultsHome")
local MatchResultsAway = require("MatchResultsAway")
local CardRegistration = require("CardRegistration")

---@class MatchDetails : Data
---@field antecedent Antecedent Chronological match highlights/events ("Antecedentes") shown during halftime and full-time intervals.
---@field goalscorers Goalscorers Home and away goalscorers with goal counts and timestamps.
---@field possessionHistory PossessionHistory Team ball possession percentages, 6-lane interval timelines, and 48-zone spatial distribution.
---@field shotsOnGoal ShotsOnGoal Detailed play-by-play shot sequences and buildup coordinates for both teams.
---@field substitutions Substitutions Home and away substitution records (`playerInId`, `playerOutId`, and `minute`).
---@field matchResultsHome MatchResultsHome Detailed match statistics and heatmaps for the home team.
---@field matchResultsAway MatchResultsAway Detailed match statistics and heatmaps for the away team.
---@field cardRegistration CardRegistration Home and away disciplinary card logs (yellow, second yellow, and straight red cards).
---Aggregates all detailed match events, timelines, heatmaps, and team breakdowns in PES 6.
local MatchDetails = {}
MatchDetails.__index = MatchDetails

setmetatable(MatchDetails, { __index = Data })

MatchDetails.antecedent = Antecedent
MatchDetails.goalscorers = Goalscorers
MatchDetails.possessionHistory = PossessionHistory
MatchDetails.shotsOnGoal = ShotsOnGoal
MatchDetails.substitutions = Substitutions
MatchDetails.matchResultsHome = MatchResultsHome
MatchDetails.matchResultsAway = MatchResultsAway
MatchDetails.cardRegistration = CardRegistration

---@see Data.setData
function MatchDetails:setData()
    self:updateData()
end

---@see Root.getSimpleName
function MatchDetails:getSimpleName()
    return "MatchDetails"
end

return MatchDetails