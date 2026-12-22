---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local TeamSubstitutionsList = require("TeamSubstitutionsList")

---@class Substitutions : Data
---@field home TeamSubstitutionsList Substitution records for the home team.
---@field away TeamSubstitutionsList Substitution records for the away team.
---Aggregates substitution histories for both home and away teams in PES 6.
local Substitutions = {}
Substitutions.__index = Substitutions

setmetatable(Substitutions, { __index = Data })

Substitutions.home = TeamSubstitutionsList:new("03BE0A78", "03BE1632")
Substitutions.away = TeamSubstitutionsList:new("03BE0A79", "03BE16BD")

---@see Data.setData
function Substitutions:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end
end

---@see Root.getSimpleName
function Substitutions:getSimpleName()
    return "Substitutions"
end

return Substitutions