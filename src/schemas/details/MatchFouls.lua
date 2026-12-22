---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchFouls : Data
---@field address Address Memory address wrapper pointing to the team's fouls and disciplinary statistics struct.
---@field fouls integer Total fouls committed by the team.
---@field directFouls integer Fouls committed resulting in a direct free kick.
---@field indirectFouls integer Fouls committed resulting in an indirect free kick.
---@field offside integer Total offside calls against the team (decoded via `readBaseValueIgnoringParity2` at field index 4).
---@field yellowCards integer Total yellow cards received by the team (decoded via `readBaseValueIgnoringParity8` at field index 5).
---@field redCards integer Total red cards received by the team (extracted via modulo `8` from field index 5).
---Represents team-level fouls, offsides, and disciplinary card statistics in PES 6.
local MatchFouls = {}
MatchFouls.__index = MatchFouls

setmetatable(MatchFouls, { __index = Data })

---Creates a new `MatchFouls` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchFouls
function MatchFouls:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchFouls:setData()
    self.fouls = self:getFouls()
    self.directFouls = self:getDirectFouls()
    self.indirectFouls = self:getIndirectFouls()
    self.offside = self:getOffside()
    self.yellowCards = self:getYellowCards()
    self.redCards = self:getRedCards()
end

---@see Root.getSimpleName
function MatchFouls:getSimpleName()
    return "MatchFouls"
end

---Reads total fouls committed by the team (field index 1).
---@return integer
function MatchFouls:getFouls()
    return self.address:readFieldByIndex(1)
end

---Reads fouls resulting in a direct free kick (field index 2).
---@return integer
function MatchFouls:getDirectFouls()
    return self.address:readFieldByIndex(2)
end

---Reads fouls resulting in an indirect free kick (field index 3).
---@return integer
function MatchFouls:getIndirectFouls()
    return self.address:readFieldByIndex(3)
end

---Reads offside calls against the team from field index 4 (ignoring parity bit 2).
---@return integer
function MatchFouls:getOffside()
    return self:readBaseValueIgnoringParity2(4)
end

---Reads yellow cards received by the team from field index 5 (upper bits ignoring red card remainder mod 8).
---@return integer
function MatchFouls:getYellowCards()
    return self:readBaseValueIgnoringParity8(5)
end

---Reads red cards received by the team from the lower 3 bits (`% 8`) of field index 5.
---@return integer
function MatchFouls:getRedCards()
    return self.address:readFieldByIndex(5) % 8
end

return MatchFouls