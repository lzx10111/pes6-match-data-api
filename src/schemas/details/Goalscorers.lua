---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local TeamGoalscorerList = require("TeamGoalscorerList")

---@class Goalscorers : Data
---@field home TeamGoalscorerList Goalscorers and goal timestamps for the home team.
---@field away TeamGoalscorerList Goalscorers and goal timestamps for the away team.
---Aggregates goalscorer lists for both home and away teams in PES 6.
local Goalscorers = {}
Goalscorers.__index = Goalscorers

setmetatable(Goalscorers, { __index = Data })

Goalscorers.home = Address:build(TeamGoalscorerList, "010D04E1", { -38, 0, 36, 72 }, { 1, 1, 1, 1 })
Goalscorers.away = Address:build(TeamGoalscorerList, "010D04F3", { -55, 0, 36, 234 }, { 1, 1, 1, 1 })

---@see Data.setData
function Goalscorers:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end
end

---@see Root.getSimpleName
function Goalscorers:getSimpleName()
    return "Goalscorers"
end

return Goalscorers