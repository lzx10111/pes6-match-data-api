---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPass : Data
---@field address Address Memory address wrapper pointing to the team's passing statistics struct.
---@field passes integer Total passes attempted by the team.
---@field crossPasses integer Total crosses attempted by the team.
---@field successes integer Total completed passes by the team.
---Represents team-level passing statistics (total passes, crosses, and completed passes) in PES 6.
local MatchPass = {}
MatchPass.__index = MatchPass

setmetatable(MatchPass, { __index = Data })

---Creates a new `MatchPass` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPass
function MatchPass:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPass:setData()
    self.passes = self:getPasses()
    self.crossPasses = self:getCrossPasses()
    self.successes = self:getSuccesses()
end

---@see Root.getSimpleName
function MatchPass:getSimpleName()
    return "MatchPass"
end

---Reads total passes attempted by the team (field index 1).
---@return integer
function MatchPass:getPasses()
    return self.address:readFieldByIndex(1)
end

---Reads total crosses attempted by the team (field index 2).
---@return integer
function MatchPass:getCrossPasses()
    return self.address:readFieldByIndex(2)
end

---Reads total completed passes by the team (field index 3).
---@return integer
function MatchPass:getSuccesses()
    return self.address:readFieldByIndex(3)
end

return MatchPass