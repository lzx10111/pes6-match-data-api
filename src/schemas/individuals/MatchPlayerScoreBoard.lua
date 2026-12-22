---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerScoreBoard : Data
---@field address Address Memory address wrapper pointing to the player's bit-packed goals and assists struct.
---@field goals integer Open-play goals scored by the player.
---@field totalGoals integer Total goals scored by the player across the match.
---@field penalties integer Penalty kick goals scored by the player.
---@field foulKick integer Direct free kick goals scored by the player.
---@field assists integer Total goal assists credited to the player.
---Represents individual player-level scoring and assist breakdown statistics in PES 6.
local MatchPlayerScoreBoard = {}
MatchPlayerScoreBoard.__index = MatchPlayerScoreBoard

setmetatable(MatchPlayerScoreBoard, { __index = Data })

---Creates a new `MatchPlayerScoreBoard` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerScoreBoard
function MatchPlayerScoreBoard:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerScoreBoard:setData()
    self.goals = self:getGoals()
    self.totalGoals = self:getTotalGoals()
    self.penalties = self:getPenalties()
    self.foulKick = self:getFoulKick()
    self.assists = self:getAssists()
end

---@see Root.getSimpleName
function MatchPlayerScoreBoard:getSimpleName()
    return "MatchPlayerScoreBoard"
end

---Reads open-play goals scored by the player from field index 1 (ignoring parity bit).
---@return integer
function MatchPlayerScoreBoard:getGoals()
    return self:readBaseValueIgnoringParity(1)
end

---Reads total goals scored by the player from field index 2 (ignoring parity bit).
---@return integer
function MatchPlayerScoreBoard:getTotalGoals()
    return self:readBaseValueIgnoringParity(2)
end

---Reads penalty goals scored by the player from field index 3 (ignoring parity bit 8).
---@return integer
function MatchPlayerScoreBoard:getPenalties()
    return self:readBaseValueIgnoringParity8(3)
end

---Reads free kick goals scored by the player from field index 4 (ignoring parity bit 2).
---@return integer
function MatchPlayerScoreBoard:getFoulKick()
    return self:readBaseValueIgnoringParity2(4)
end

---Reads total assists credited to the player from field index 5 (ignoring parity bit 4).
---@return integer
function MatchPlayerScoreBoard:getAssists()
    return self:readBaseValueIgnoringParity4(5)
end

return MatchPlayerScoreBoard