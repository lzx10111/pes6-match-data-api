---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local TeamPossessionHistory = require("TeamPossessionHistory")
local PossessionHistoryArea = require("PossessionHistoryArea")

---@class PossessionHistory : Data
---@field home TeamPossessionHistory Ball possession percentages and interval timeline history for the home team.
---@field away TeamPossessionHistory Ball possession percentages and interval timeline history for the away team.
---@field area PossessionHistoryArea Spatial 48-zone pitch possession distribution across the 10 match intervals.
---Aggregates team ball possession percentages, interval history, and spatial zone possession for the match in PES 6.
local PossessionHistory = {}
PossessionHistory.__index = PossessionHistory

setmetatable(PossessionHistory, { __index = Data })

PossessionHistory.home = Address:build(TeamPossessionHistory, "010D0888", { 0, 20 }, nil)
PossessionHistory.away = Address:build(TeamPossessionHistory, "010D0892", { 0, 130 }, nil)
PossessionHistory.area = Address:build(PossessionHistoryArea, "010D098C", { 0 }, nil)

PossessionHistory.home.side = "home"
PossessionHistory.away.side = "away"

---@see Data.setData
function PossessionHistory:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end

    if self.area then
        self.area:setData()
    end
end

---@see Root.getSimpleName
function PossessionHistory:getSimpleName()
    return "PossessionHistory"
end

return PossessionHistory