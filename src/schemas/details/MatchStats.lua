---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local Math = require("Math")
local MatchHeatmaps = require("MatchHeatmaps")
local MatchCornerKick = require("MatchCornerKick")
local MatchDribbling = require("MatchDribbling")
local MatchFoulKicks = require("MatchFoulKicks")
local MatchFouls = require("MatchFouls")
local MatchPass = require("MatchPass")
local MatchPassesCut = require("MatchPassesCut")
local MatchPossessionZone = require("MatchPossessionZone")
local MatchScoreBoard = require("MatchScoreBoard")
local MatchShotsOnGoal = require("MatchShotsOnGoal")

---@class MatchStats : Data
---@field baseAddress HexAddress Base hexadecimal memory address for the team's detailed match statistics block.
---@field side "home"|"away" Team side identifier used to resolve side-specific heatmap offsets.
---@field matchHeatmaps MatchHeatmaps Interval and tactical pitch heatmaps for the team.
---@field matchCornerKick MatchCornerKick Corner kick statistics (total, left, right).
---@field matchDribbling MatchDribbling Dribbling count and distance covered.
---@field matchFoulKicks MatchFoulKicks Free kick breakdown (total, direct, indirect, passes, shots on goal).
---@field matchFouls MatchFouls Fouls committed, offsides, yellow cards, and red cards.
---@field matchPass MatchPass Passing statistics (total passes, crosses, completed passes).
---@field matchPassesCut MatchPassesCut Opponent passes intercepted.
---@field matchPossessionZone MatchPossessionZone Pitch zone ball possession counter.
---@field matchScoreBoard MatchScoreBoard Scoring and assist breakdown (goals, penalties, free kicks, assists).
---@field matchShotsOnGoal MatchShotsOnGoal Shooting breakdown (total, on target, saves, box shots, body part).
---Aggregates all detailed team-level match statistics sub-modules for a single team (home or away) in PES 6.
local MatchStats = {}
MatchStats.__index = MatchStats

setmetatable(MatchStats, { __index = Data })

---Creates a new `MatchStats` instance and binds all statistical sub-schemas to offsets relative to `o.baseAddress`.
---@param o? table Initial table containing `baseAddress` and `side` (`"home"` or `"away"`).
---@return MatchStats
function MatchStats:new(o)
    o = o or {}
    setmetatable(o, self)

    local offsetsHeatmap = {}

    if o.side == "home" then
        offsetsHeatmap = { 134, 296 }
    elseif o.side == "away" then
        offsetsHeatmap = { 164, 1196 }
    end

    o.matchHeatmaps = Address:build(MatchHeatmaps, o.baseAddress, offsetsHeatmap, nil, 0)
    o.matchCornerKick = Address:build(MatchCornerKick, o.baseAddress, { 0, 2, 1 }, Math.replicate(1, 3), 33)
    o.matchDribbling = Address:build(MatchDribbling, o.baseAddress, { 0, 2 }, { 2, 2 }, 42)
    o.matchFoulKicks = Address:build(MatchFoulKicks, o.baseAddress, Math.multiples(1, 5), Math.replicate(1, 5), 36)
    o.matchFouls = Address:build(MatchFouls, o.baseAddress, Math.multiples(1, 6), Math.replicate(1, 6), 28)
    o.matchPass = Address:build(MatchPass, o.baseAddress, { 0, 4, 2 }, { 2, 1, 2 }, 22)
    o.matchPassesCut = Address:build(MatchPassesCut, o.baseAddress, { 0 }, { 1 }, 27)
    o.matchPossessionZone = Address:build(MatchPossessionZone, o.baseAddress, { 0 }, { 2 }, 0)
    o.matchScoreBoard = Address:build(MatchScoreBoard, o.baseAddress, { 0, 4, 5, 10 }, Math.replicate(1, 4), 2)
    o.matchShotsOnGoal = Address:build(MatchShotsOnGoal, o.baseAddress, Math.multiples(1, 7), Math.replicate(1, 7), 14)

    return o
end

---@see Data.setData
function MatchStats:setData()
    self:updateData()
end

---@see Root.getSimpleName
function MatchStats:getSimpleName()
    return "MatchStats"
end

return MatchStats