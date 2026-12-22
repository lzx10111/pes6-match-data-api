---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerHeatmap : Data
---@field address Address Memory address wrapper pointing to the player's 18-zone pitch heatmap arrays.
---@field playZone integer[] 18-zone pitch array representing general movement/play activity zones for the player.
---@field shotZone integer[] 18-zone pitch array representing shooting locations for the player.
---@field possessionZone integer[] 18-zone pitch array representing ball possession/touch zones for the player.
---Represents individual player-level 18-zone pitch heatmaps (play, shot, and possession zones) in PES 6.
local MatchPlayerHeatmap = {}
MatchPlayerHeatmap.__index = MatchPlayerHeatmap

setmetatable(MatchPlayerHeatmap, { __index = Data })

---Creates a new `MatchPlayerHeatmap` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerHeatmap
function MatchPlayerHeatmap:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerHeatmap:setData()
    self.playZone = self:getPlayZone()
    self.shotZone = self:getShotZone()
    self.possessionZone = self:getPossessionZone()
end

---@see Root.getSimpleName
function MatchPlayerHeatmap:getSimpleName()
    return "MatchPlayerHeatmap"
end

---Reads the 18-zone general play heatmap array (field index 1).
---@return integer[]
function MatchPlayerHeatmap:getPlayZone()
    local address = self.address:addOffsetToAddress(1)
    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 18, 1, 1)
end

---Reads the 18-zone shooting heatmap array (field index 2).
---@return integer[]
function MatchPlayerHeatmap:getShotZone()
    local address = self.address:addOffsetToAddress(2)
    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 18, 1, 1)
end

---Reads the 18-zone ball possession heatmap array (field index 3).
---@return integer[]
function MatchPlayerHeatmap:getPossessionZone()
    local address = self.address:addOffsetToAddress(3)
    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 18, 1, 1)
end

return MatchPlayerHeatmap