---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class PossessionHistoryArea : Data
---@field address Address Memory address wrapper pointing to the 480-element ball possession area buffer.
---@field area integer[] Flat 480-value array representing 48 full-pitch zones (24 per half) across 10 consecutive match intervals (`0–15`, `15–30`, `30–45`, `45–60`, `60–75`, `75–90`, `0–45`, `45–90`, `90–105`, `105–120`).
---Represents spatial ball possession distribution across 48 pitch zones segmented over 10 match intervals in PES 6.
local PossessionHistoryArea = {}
PossessionHistoryArea.__index = PossessionHistoryArea

setmetatable(PossessionHistoryArea, { __index = Data })

---Creates a new `PossessionHistoryArea` instance.
---@param o? table Optional initial table containing `address`.
---@return PossessionHistoryArea
function PossessionHistoryArea:new(o)
    o = o or {}
    setmetatable(o, self)
    return o
end

---@see Data.setData
function PossessionHistoryArea:setData()
    self.area = self:getArea()
end

---@see Root.getSimpleName
function PossessionHistoryArea:getSimpleName()
    return "PossessionHistoryArea"
end

---Reads the 480-value possession zone array (10 intervals × 48 zones, 2 bytes per entry) from field index 1.
---@return integer[]
function PossessionHistoryArea:getArea()
    local address = self.address:addOffsetToAddress(1)
    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 480, 2, 2)
end

return PossessionHistoryArea