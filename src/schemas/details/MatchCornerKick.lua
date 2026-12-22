---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchCornerKick : Data
---@field address Address Memory address wrapper pointing to the corner kick statistics struct.
---@field cornerKickTotal integer Total corner kicks taken.
---@field cornerKickLeft integer Corner kicks taken from the left side.
---@field cornerKickRight integer Corner kicks taken from the right side.
---Represents team-level corner kick statistics (total, left, and right) in PES 6.
local MatchCornerKick = {}
MatchCornerKick.__index = MatchCornerKick

setmetatable(MatchCornerKick, { __index = Data })

---Creates a new `MatchCornerKick` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchCornerKick
function MatchCornerKick:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchCornerKick:setData()
    self.cornerKickTotal = self:getCornerKickTotal()
    self.cornerKickLeft = self:getCornerKickLeft()
    self.cornerKickRight = self:getCornerKickRight()
end

---@see Root.getSimpleName
function MatchCornerKick:getSimpleName()
    return "MatchCornerKick"
end

---Reads total corner kicks taken (field index 1).
---@return integer
function MatchCornerKick:getCornerKickTotal()
    return self.address:readFieldByIndex(1)
end

---Reads corner kicks taken from the left side (field index 2).
---@return integer
function MatchCornerKick:getCornerKickLeft()
    return self.address:readFieldByIndex(2)
end

---Reads corner kicks taken from the right side (field index 3).
---@return integer
function MatchCornerKick:getCornerKickRight()
    return self.address:readFieldByIndex(3)
end

return MatchCornerKick