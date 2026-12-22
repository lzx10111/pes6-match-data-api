---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchDribbling : Data
---@field address Address Memory address wrapper pointing to the team's dribbling statistics struct.
---@field number integer Total number of dribbles performed by the team.
---@field distanceTraveled number Total distance traveled while dribbling the ball (in meters).
---Represents team-level dribbling statistics (dribble count and distance covered) in PES 6.
local MatchDribbling = {}
MatchDribbling.__index = MatchDribbling

setmetatable(MatchDribbling, { __index = Data })

---Creates a new `MatchDribbling` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchDribbling
function MatchDribbling:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchDribbling:setData()
    self.number = self:getNumber()
    self.distanceTraveled = self:getDistanceTraveled()
end

---@see Root.getSimpleName
function MatchDribbling:getSimpleName()
    return "MatchDribbling"
end

---Reads total number of dribbles performed by the team (field index 1).
---@return integer
function MatchDribbling:getNumber()
    return self.address:readFieldByIndex(1)
end

---Reads total distance covered while dribbling (field index 2).
---@return number
function MatchDribbling:getDistanceTraveled()
    return self.address:readFieldByIndex(2)
end

return MatchDribbling