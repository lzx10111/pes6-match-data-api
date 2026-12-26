---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local Math = require("Math")
local MatchPlayerPerformance = require("MatchPlayerPerformance")
local MatchPlayerHeatmap = require("MatchPlayerHeatmap")
local MatchPlayerCornerKick = require("MatchPlayerCornerKick")
local MatchPlayerDribbling = require("MatchPlayerDribbling")
local MatchPlayerFoulKicks = require("MatchPlayerFoulKicks")
local MatchPlayerFouls = require("MatchPlayerFouls")
local MatchPlayerPass = require("MatchPlayerPass")
local MatchPlayerPassesCut = require("MatchPlayerPassesCut")
local MatchPlayerPassBetweenPlayers = require("MatchPlayerPassBetweenPlayers")
local MatchPlayerPossessionZone = require("MatchPlayerPossessionZone")
local MatchPlayerScoreBoard = require("MatchPlayerScoreBoard")
local MatchPlayerShotsOnGoal = require("MatchPlayerShotsOnGoal")
local MatchPlayerGoalkeeper = require("MatchPlayerGoalkeeper")

---@class PlayerMatchStats : Data
---@field baseAddress HexAddress Base hexadecimal memory address for the individual player's match statistics struct.
---@field liveBaseAddress? HexAddress Optional hexadecimal memory address pointing to the player's `0x88`-byte live match struct.
---@field totalPlayers? integer Total participating players in the team (`11 + totalSubstitutions`, capped at `18`).
---@field isGoalkeeper? boolean Optional flag; when `true`, initializes `matchGoalkeeper` statistics.
---@field matchGoalkeeper? MatchPlayerGoalkeeper Goalkeeper-specific statistics (only populated when `isGoalkeeper` is `true`).
---@field matchHeatmap MatchPlayerHeatmap 18-zone pitch heatmaps (play, shot, and possession zones).
---@field matchPerformance MatchPlayerPerformance Match rating (`0.0–10.0`), minutes played, and tactical position.
---@field matchCornerKick MatchPlayerCornerKick Corner kick statistics (total, left, right).
---@field matchDribbling MatchPlayerDribbling Dribbling count and distance covered.
---@field matchFoulKicks MatchPlayerFoulKicks Free kick breakdown (total, direct, indirect, passes, shots on goal).
---@field matchFouls MatchPlayerFouls Fouls committed, offsides, yellow cards, and red cards.
---@field matchPass MatchPlayerPass Passing statistics (total passes, crosses, completed passes).
---@field matchPassBetweenPlayers? MatchPlayerPassBetweenPlayers Player-to-player completed pass connections (`liveBaseAddress + 0x4A`).
---@field matchPassesCut MatchPlayerPassesCut Opponent passes intercepted.
---@field matchPossessionZone MatchPlayerPossessionZone Individual ball possession counter.
---@field matchScoreBoard MatchPlayerScoreBoard Scoring and assist breakdown (open-play goals, total goals, penalties, free kicks, assists).
---@field matchShotsOnGoal MatchPlayerShotsOnGoal Shooting breakdown (total, on target, saves, box shots, body part).
---Aggregates all individual match performance and statistical sub-schemas for a single player in PES 6.
local PlayerMatchStats = {}
PlayerMatchStats.__index = PlayerMatchStats

setmetatable(PlayerMatchStats, { __index = Data })

---Creates a new `PlayerMatchStats` instance and binds all individual player sub-schemas relative to `o.baseAddress`.
---@param o? table Initial table containing `baseAddress` and optional `isGoalkeeper` boolean.
---@return PlayerMatchStats
function PlayerMatchStats:new(o)
    o = o or {}
    setmetatable(o, self)

    if o.isGoalkeeper then
        o.matchGoalkeeper = Address:build(MatchPlayerGoalkeeper, o.baseAddress, Math.multiples(1, 8),
            Math.replicate(1, 8), 38)
    end

    if o.liveBaseAddress then
        local count = o.totalPlayers or 11
        local offsets = {}
        for idx = 0, count - 1 do
            offsets[#offsets + 1] = idx
        end

        o.matchPassBetweenPlayers = Address:build(
            MatchPlayerPassBetweenPlayers,
            o.liveBaseAddress,
            offsets,
            Math.replicate(1, count),
            74
        )
        o.matchPassBetweenPlayers.totalPlayers = count
    end

    o.matchHeatmap = Address:build(MatchPlayerHeatmap, o.baseAddress, { 0, 18, 36 }, { 1, 1, 1 }, -58)
    o.matchPerformance = Address:build(MatchPlayerPerformance, o.baseAddress, { 0, 1 }, { 1, 1 }, -2)
    o.matchCornerKick = Address:build(MatchPlayerCornerKick, o.baseAddress, { 0, 14, 15, 16 }, { 1, 1, 1, 1 }, 9)
    o.matchDribbling = Address:build(MatchPlayerDribbling, o.baseAddress, { 0, 5, 6 }, { 1, 1, 1 }, 31)
    o.matchFoulKicks = Address:build(MatchPlayerFoulKicks, o.baseAddress, { 0, 1, 2, 3 }, { 1, 1, 1, 1 }, 26)
    o.matchFouls = Address:build(MatchPlayerFouls, o.baseAddress, { 0, 1, 2, 3 }, { 1, 1, 1, 1 }, 20)
    o.matchPass = Address:build(MatchPlayerPass, o.baseAddress, { 0, 1, 2, 3 }, { 1, 1, 1, 1 }, 16)
    o.matchPassesCut = Address:build(MatchPlayerPassesCut, o.baseAddress, { 0 }, { 1 }, 30)
    o.matchPossessionZone = Address:build(MatchPlayerPossessionZone, o.baseAddress, { 0 }, { 2 })
    o.matchScoreBoard = Address:build(MatchPlayerScoreBoard, o.baseAddress, { 0, 1, 2, 3, 4 }, { 1, 1, 1, 1, 1 }, 2)
    o.matchShotsOnGoal = Address:build(MatchPlayerShotsOnGoal, o.baseAddress, { 0, 1, 2, 3, 4, 5, 6 },
        { 1, 1, 1, 1, 1, 1, 1 }, 10)

    return o
end

---@see Data.setData
function PlayerMatchStats:setData()
    self:updateData()
end

---@see Root.getSimpleName
function PlayerMatchStats:getSimpleName()
    return "PlayerMatchStats"
end

return PlayerMatchStats
