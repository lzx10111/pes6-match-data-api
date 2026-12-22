---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local Math = require("Math")
local MatchIntervalHeatmaps = require("MatchIntervalHeatmaps")
local MatchTacticalHeatmaps = require("MatchTacticalHeatmaps")

---@class MatchHeatmaps : Data
---@field address Address Memory address wrapper pointing to the team's tactical and interval heatmap offsets.
---@field matchTactical MatchTacticalHeatmaps Tactical heatmaps (18-zone offensive/defensive grids) and set-piece trajectory arrows (throw-ins, free kicks).
---@field matchInterval MatchIntervalHeatmaps 48-zone full-pitch heatmaps segmented across 10 match time intervals.
---Aggregates tactical positional heatmaps and interval-based pitch heatmaps for a single team in PES 6.
local MatchHeatmaps = {}
MatchHeatmaps.__index = MatchHeatmaps

setmetatable(MatchHeatmaps, { __index = Data })

---Creates a new `MatchHeatmaps` instance, initializing its tactical and interval sub-schemas
---and automatically resolving home/away pointer offsets based on memory layout (`> 0x10D0DF0`).
---@param o? table Optional initial table containing `address`.
---@return MatchHeatmaps
function MatchHeatmaps:new(o)
    o = o or {}
    setmetatable(o, self)

    local tacticalBase = o.address:addOffsetToAddress(1) or "0"
    local isAway = (tonumber(tacticalBase, 16) or 0) > 0x10D0DF0

    o.matchTactical = MatchTacticalHeatmaps:new({
        address           = Address:create(tacticalBase, { 0, 18 }),
        throwInCountAddr  = Address:create("pes6.exe+CD31D8", { 0 }, { 3 }, nil, isAway and { "10" } or { "0" }),
        throwInArrayAddr  = Address:create("pes6.exe+CD31D8", nil, nil, nil, isAway and { "14", "0" } or { "4", "0" }),
        freeKickCountAddr = Address:create("pes6.exe+CD31D8", { 0 }, { 3 }, nil, isAway and { "18" } or { "8" }),
        freeKickArrayAddr = Address:create("pes6.exe+CD31D8", nil, nil, nil, isAway and { "1C", "0" } or { "C", "0" })
    })

    local intervalBase = o.address:addOffsetToAddress(2) or "0"
    o.matchInterval = Address:build(MatchIntervalHeatmaps, intervalBase, Math.multiples(96, 10))

    return o
end

---@see Data.setData
function MatchHeatmaps:setData()
    if self.matchTactical then
        self.matchTactical:setData()
    end
    if self.matchInterval then
        self.matchInterval:setData()
    end
end

---@see Root.getSimpleName
function MatchHeatmaps:getSimpleName()
    return "MatchHeatmaps"
end

return MatchHeatmaps