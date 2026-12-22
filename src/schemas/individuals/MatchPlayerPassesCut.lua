---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerPassesCut : Data
---@field address Address Memory address wrapper pointing to the player's interceptions statistics struct.
---@field numberOfPassesCut integer Total opponent passes intercepted by the player.
---Represents individual player-level pass interception statistics in PES 6.
local MatchPlayerPassesCut = {}
MatchPlayerPassesCut.__index = MatchPlayerPassesCut

setmetatable(MatchPlayerPassesCut, { __index = Data })

---Creates a new `MatchPlayerPassesCut` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerPassesCut
function MatchPlayerPassesCut:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerPassesCut:setData()
    self.numberOfPassesCut = self:getNumberOfPassesCut()
end

---@see Root.getSimpleName
function MatchPlayerPassesCut:getSimpleName()
    return "MatchPlayerPassesCut"
end

---Reads total opponent passes intercepted by the player (field index 1).
---@return integer
function MatchPlayerPassesCut:getNumberOfPassesCut()
    return self.address:readFieldByIndex(1)
end

return MatchPlayerPassesCut