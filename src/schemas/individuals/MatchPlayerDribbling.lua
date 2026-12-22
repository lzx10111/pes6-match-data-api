---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerDribbling : Data
---@field address Address Memory address wrapper pointing to the player's dribbling statistics struct.
---@field number integer Total number of dribbles performed by the player.
---@field distanceTraveled number Total distance traveled by the player while dribbling the ball (in meters).
---Represents individual player-level dribbling statistics (dribble count and distance covered) in PES 6.
local MatchPlayerDribbling = {}
MatchPlayerDribbling.__index = MatchPlayerDribbling

setmetatable(MatchPlayerDribbling, { __index = Data })

---Creates a new `MatchPlayerDribbling` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerDribbling
function MatchPlayerDribbling:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerDribbling:setData()
    self.number = self:getNumber()
    self.distanceTraveled = self:getDistanceTraveled()
end

---@see Root.getSimpleName
function MatchPlayerDribbling:getSimpleName()
    return "MatchPlayerDribbling"
end

---Reads total dribbles performed by the player (field index 1).
---@return integer
function MatchPlayerDribbling:getNumber()
    return self.address:readFieldByIndex(1)
end

---Reads total distance covered while dribbling across field indices 2 and 3 (encoded float pattern).
---@return number
function MatchPlayerDribbling:getDistanceTraveled()
    return self:readBaseValueBasedOnFloatPattern(2, 3)
end

return MatchPlayerDribbling