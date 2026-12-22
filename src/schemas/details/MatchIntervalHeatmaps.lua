---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchIntervalHeatmaps : Data
---@field address Address Memory address wrapper pointing to the team's interval heatmap grid arrays.
---@field interval0to15 integer[] 48-zone full-pitch heatmap values (24 zones per half) for minutes 0–15.
---@field interval15to30 integer[] 48-zone full-pitch heatmap values (24 zones per half) for minutes 15–30.
---@field interval30to45 integer[] 48-zone full-pitch heatmap values (24 zones per half) for minutes 30–45 (including first-half stoppage time).
---@field interval45to60 integer[] 48-zone full-pitch heatmap values (24 zones per half) for minutes 45–60.
---@field interval60to75 integer[] 48-zone full-pitch heatmap values (24 zones per half) for minutes 60–75.
---@field interval75to90 integer[] 48-zone full-pitch heatmap values (24 zones per half) for minutes 75–90 (including second-half stoppage time).
---@field interval0to45 integer[] 48-zone full-pitch aggregated heatmap values (24 zones per half) for the entire first half (minutes 0–45).
---@field interval45to90 integer[] 48-zone full-pitch aggregated heatmap values (24 zones per half) for the entire second half (minutes 45–90).
---@field interval90to105 integer[] 48-zone full-pitch heatmap values (24 zones per half) for the first period of extra time (minutes 90–105).
---@field interval105to120 integer[] 48-zone full-pitch heatmap values (24 zones per half) for the second period of extra time (minutes 105–120).
---Represents team-level 48-zone full-pitch heatmaps (24 zones per half) segmented by match time intervals in PES 6.
local MatchIntervalHeatmaps = {}
MatchIntervalHeatmaps.__index = MatchIntervalHeatmaps

setmetatable(MatchIntervalHeatmaps, { __index = Data })

---Creates a new `MatchIntervalHeatmaps` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchIntervalHeatmaps
function MatchIntervalHeatmaps:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchIntervalHeatmaps:setData()
    self.interval0to15 = self:getInterval0to15()
    self.interval15to30 = self:getInterval15to30()
    self.interval30to45 = self:getInterval30to45()
    self.interval45to60 = self:getInterval45to60()
    self.interval60to75 = self:getInterval60to75()
    self.interval75to90 = self:getInterval75to90()
    self.interval0to45 = self:getInterval0to45()
    self.interval45to90 = self:getInterval45to90()
    self.interval90to105 = self:getInterval90to105()
    self.interval105to120 = self:getInterval105to120()
end

---@see Root.getSimpleName
function MatchIntervalHeatmaps:getSimpleName()
    return "MatchIntervalHeatmaps"
end

---Reads the 48-zone heatmap array for minutes 0–15 (field index 1).
---@return integer[]
function MatchIntervalHeatmaps:getInterval0to15()
    local address = self.address:addOffsetToAddress(1)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for minutes 15–30 (field index 2).
---@return integer[]
function MatchIntervalHeatmaps:getInterval15to30()
    local address = self.address:addOffsetToAddress(2)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for minutes 30–45 (field index 3).
---@return integer[]
function MatchIntervalHeatmaps:getInterval30to45()
    local address = self.address:addOffsetToAddress(3)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for minutes 45–60 (field index 4).
---@return integer[]
function MatchIntervalHeatmaps:getInterval45to60()
    local address = self.address:addOffsetToAddress(4)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for minutes 60–75 (field index 5).
---@return integer[]
function MatchIntervalHeatmaps:getInterval60to75()
    local address = self.address:addOffsetToAddress(5)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for minutes 75–90 (field index 6).
---@return integer[]
function MatchIntervalHeatmaps:getInterval75to90()
    local address = self.address:addOffsetToAddress(6)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for the full first half, minutes 0–45 (field index 7).
---@return integer[]
function MatchIntervalHeatmaps:getInterval0to45()
    local address = self.address:addOffsetToAddress(7)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for the full second half, minutes 45–90 (field index 8).
---@return integer[]
function MatchIntervalHeatmaps:getInterval45to90()
    local address = self.address:addOffsetToAddress(8)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for the first extra-time period, minutes 90–105 (field index 9).
---@return integer[]
function MatchIntervalHeatmaps:getInterval90to105()
    local address = self.address:addOffsetToAddress(9)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

---Reads the 48-zone heatmap array for the second extra-time period, minutes 105–120 (field index 10).
---@return integer[]
function MatchIntervalHeatmaps:getInterval105to120()
    local address = self.address:addOffsetToAddress(10)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 48, 2, 1)
end

return MatchIntervalHeatmaps