---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPossessionZone : Data
---@field address Address Memory address wrapper pointing to the team's possession zone counter.
---@field number integer Ball possession count/touches recorded in a specific pitch zone for the team.
---Represents team-level ball possession count within a pitch zone in PES 6.
local MatchPossessionZone = {}
MatchPossessionZone.__index = MatchPossessionZone

setmetatable(MatchPossessionZone, { __index = Data })

---Creates a new `MatchPossessionZone` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPossessionZone
function MatchPossessionZone:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPossessionZone:setData()
    self.number = self:getNumber()
end

---@see Root.getSimpleName
function MatchPossessionZone:getSimpleName()
    return "MatchPossessionZone"
end

---Reads the possession count recorded for the zone (field index 1).
---@return integer
function MatchPossessionZone:getNumber()
    return self.address:readFieldByIndex(1)
end

return MatchPossessionZone