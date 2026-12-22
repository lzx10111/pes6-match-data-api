---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPassesCut : Data
---@field address Address Memory address wrapper pointing to the team's interceptions statistics struct.
---@field numberOfPassesCut integer Total opponent passes intercepted by the team.
---Represents team-level pass interception statistics in PES 6.
local MatchPassesCut = {}
MatchPassesCut.__index = MatchPassesCut

setmetatable(MatchPassesCut, { __index = Data })

---Creates a new `MatchPassesCut` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPassesCut
function MatchPassesCut:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPassesCut:setData()
    self.numberOfPassesCut = self:getNumberOfPassesCut()
end

---@see Root.getSimpleName
function MatchPassesCut:getSimpleName()
    return "MatchPassesCut"
end

---Reads total opponent passes intercepted by the team (field index 1).
---@return integer
function MatchPassesCut:getNumberOfPassesCut()
    return self.address:readFieldByIndex(1)
end

return MatchPassesCut