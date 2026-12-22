---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local Math = require("Math")
local MatchSummaryTeamStats = require("MatchSummaryTeamStats")

---@class MatchSummaryStats : Data
---@field home MatchSummaryTeamStats Aggregated match statistics for the home team.
---@field away MatchSummaryTeamStats Aggregated match statistics for the away team.
---Aggregated team-level match statistics container (shots, passes, possession, fouls, cards, etc.) for both teams.
local MatchSummaryStats = {}
MatchSummaryStats.__index = MatchSummaryStats

setmetatable(MatchSummaryStats, { __index = Data })

local offsets = Math.multiples(2, 15)
table.remove(offsets, 6)
table.insert(offsets, offsets[#offsets] + 1)

local offsetsHome = { table.unpack(offsets) }
table.insert(offsetsHome, offsetsHome[#offsetsHome] + 756067)

local offsetsAway = { table.unpack(offsets) }
table.insert(offsetsAway, offsetsAway[#offsetsAway] + 755312)

MatchSummaryStats.home = Address:build(MatchSummaryTeamStats, "01017B30", offsetsHome, Math.replicate(1, 16))
MatchSummaryStats.away = Address:build(MatchSummaryTeamStats, "01017E24", offsetsAway, Math.replicate(1, 16))

MatchSummaryStats.home.side = "home"
MatchSummaryStats.away.side = "away"

---@see Data.setData
function MatchSummaryStats:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end
end

---@see Root.getSimpleName
function MatchSummaryStats:getSimpleName()
    return "MatchSummaryStats"
end

return MatchSummaryStats