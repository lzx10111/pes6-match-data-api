---@diagnostic disable: duplicate-doc-field, duplicate-doc-alias

local Data = require("Data")
local Math = require("Math")

---@alias TacticalArrow { startX: number, startY: number, endX: number, endY: number }

---@class MatchTacticalHeatmaps : Data
---@field address Address Memory address wrapper pointing to the team's offensive and defensive zone arrays.
---@field throwInCountAddr Address Pointer address wrapper for the team's throw-in counter.
---@field throwInArrayAddr Address Pointer address wrapper for the team's throw-in arrow coordinate floats (up to 10 visible arrows).
---@field freeKickCountAddr Address Pointer address wrapper for the team's free-kick counter.
---@field freeKickArrayAddr Address Pointer address wrapper for the team's free-kick arrow coordinate floats (up to 10 visible arrows).
---@field offensiveZone integer[] 18-zone array representing ball/attacking activity in the offensive zones.
---@field defensiveZone integer[] 18-zone array representing defensive activity/recoveries in the defensive zones.
---@field throwInCount integer Total number of throw-ins recorded for the team.
---@field freeKickCount integer Total number of free kicks recorded for the team.
---@field throwIn TacticalArrow[] List of up to 10 most recent throw-in trajectory arrows (`{ startX, startY, endX, endY }`).
---@field freeKick TacticalArrow[] List of up to 10 most recent free-kick trajectory arrows (`{ startX, startY, endX, endY }`).
---Represents team-level tactical heatmaps (18-zone offensive/defensive grids and set-piece trajectory arrows) in PES 6.
local MatchTacticalHeatmaps = {}
MatchTacticalHeatmaps.__index = MatchTacticalHeatmaps

setmetatable(MatchTacticalHeatmaps, { __index = Data })

---Creates a new `MatchTacticalHeatmaps` instance.
---@param o? table Optional initial table containing `address` and set-piece pointer `Address` fields.
---@return MatchTacticalHeatmaps
function MatchTacticalHeatmaps:new(o)
    o = o or {}
    setmetatable(o, self)
    return o
end

---@see Data.setData
function MatchTacticalHeatmaps:setData()
    self.throwInCountAddr:refresh()
    self.throwInArrayAddr:refresh()
    self.freeKickCountAddr:refresh()
    self.freeKickArrayAddr:refresh()

    self.offensiveZone = self:getOffensiveZone()
    self.defensiveZone = self:getDefensiveZone()

    -- 1. Primero se ejecutan los getters de contador (preparan offset y typeValue)
    self.throwInCount  = self:getThrowInCount()
    self.freeKickCount = self:getFreeKickCount()

    -- 2. Después se ejecutan los getters de las flechas ya configuradas
    self.throwIn  = self:getThrowIn()
    self.freeKick = self:getFreeKick()
end

---@see Root.getSimpleName
function MatchTacticalHeatmaps:getSimpleName()
    return "MatchTacticalHeatmaps"
end

---Reads the 18-zone offensive activity array (field index 1).
---@return integer[]
function MatchTacticalHeatmaps:getOffensiveZone()
    local address = self.address:addOffsetToAddress(1)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 18, 1, 1)
end

---Reads the 18-zone defensive activity array (field index 2).
---@return integer[]
function MatchTacticalHeatmaps:getDefensiveZone()
    local address = self.address:addOffsetToAddress(2)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 18, 1, 1)
end

---Reads the total set-piece count from `countAddr` and dynamically configures `arrayAddr` offsets and float types for up to 10 visible arrows (`4 floats` per arrow).
---@param countAddr Address Address wrapper holding the total event count.
---@param arrayAddr Address Address wrapper to configure for reading float coordinates.
---@return integer totalCount Total set-piece count read from memory.
function MatchTacticalHeatmaps:prepareArrowsAddress(countAddr, arrayAddr)
    local totalCount = countAddr:readFieldByIndex(1) or 0
    local visibleCount = Math.clamp(totalCount, 0, 10)
    local totalFloats = visibleCount * 4

    arrayAddr.offset = Math.multiples(4, totalFloats)
    arrayAddr.typeValue = Math.replicate(5, totalFloats)

    return totalCount
end

---Reads total throw-ins and prepares `self.throwInArrayAddr` to read arrow coordinates.
---@return integer
function MatchTacticalHeatmaps:getThrowInCount()
    return self:prepareArrowsAddress(self.throwInCountAddr, self.throwInArrayAddr)
end

---Reads total free kicks and prepares `self.freeKickArrayAddr` to read arrow coordinates.
---@return integer
function MatchTacticalHeatmaps:getFreeKickCount()
    return self:prepareArrowsAddress(self.freeKickCountAddr, self.freeKickArrayAddr)
end

---Reads all prepared 4-float trajectory vectors (`startX`, `startY`, `endX`, `endY`) from `arrayAddr`.
---@param arrayAddr Address Configured address wrapper pointing to the float coordinate buffer.
---@return TacticalArrow[] arrows List of arrow coordinate structs.
function MatchTacticalHeatmaps:readPreparedArrows(arrayAddr)
    local arrows = {}
    local visibleCount = #arrayAddr.offset / 4

    for i = 0, visibleCount - 1 do
        local baseIdx = i * 4
        table.insert(arrows, {
            startX = arrayAddr:readFieldByIndex(baseIdx + 1),
            startY = arrayAddr:readFieldByIndex(baseIdx + 2),
            endX   = arrayAddr:readFieldByIndex(baseIdx + 3),
            endY   = arrayAddr:readFieldByIndex(baseIdx + 4)
        })
    end

    return arrows
end

---Reads the list of throw-in trajectory arrows.
---@return TacticalArrow[]
function MatchTacticalHeatmaps:getThrowIn()
    return self:readPreparedArrows(self.throwInArrayAddr)
end

---Reads the list of free-kick trajectory arrows.
---@return TacticalArrow[]
function MatchTacticalHeatmaps:getFreeKick()
    return self:readPreparedArrows(self.freeKickArrayAddr)
end

return MatchTacticalHeatmaps