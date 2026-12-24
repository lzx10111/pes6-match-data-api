---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local TeamShotsOnGoal = require("TeamShotsOnGoal")

---@class ShotsOnGoal : Data
---@field home TeamShotsOnGoal Detailed shot sequences and pitch coordinates for the home team.
---@field away TeamShotsOnGoal Detailed shot sequences and pitch coordinates for the away team.
---Aggregates detailed shot-on-goal play-by-play sequences for both home and away teams in PES 6.
local ShotsOnGoal = {}
ShotsOnGoal.__index = ShotsOnGoal

setmetatable(ShotsOnGoal, { __index = Data })

local shotsCountAddr = Address:create("pes6.exe+CD31F0", { 0 }, { 2 })
local shotsArrayAddr = Address:create("pes6.exe+CD31F4", nil, nil, 0, { 0 })

ShotsOnGoal.home = TeamShotsOnGoal:new({
    address   = shotsArrayAddr,
    countAddr = shotsCountAddr,
    side      = "home"
})

ShotsOnGoal.away = TeamShotsOnGoal:new({
    address   = shotsArrayAddr,
    countAddr = shotsCountAddr,
    side      = "away"
})

---@see Data.setData
function ShotsOnGoal:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end
end

---@see Root.getSimpleName
function ShotsOnGoal:getSimpleName()
    return "ShotsOnGoal"
end

return ShotsOnGoal