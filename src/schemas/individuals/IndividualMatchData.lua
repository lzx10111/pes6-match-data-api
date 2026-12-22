---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local TeamIndividualMatchDataList = require("TeamIndividualMatchDataList")

---@class IndividualMatchData : Data
---@field home TeamIndividualMatchDataList Individual match statistics for all participating home team players (`baseAddress = "010CF63E"`).
---@field away TeamIndividualMatchDataList Individual match statistics for all participating away team players (`baseAddress = "010CFD8E"`).
---Aggregates per-player individual match performance and statistics for both home and away teams in PES 6.
local IndividualMatchData = {}
IndividualMatchData.__index = IndividualMatchData

setmetatable(IndividualMatchData, { __index = Data })

IndividualMatchData.home = TeamIndividualMatchDataList:new({ baseAddress = "010CF63E", side = "home" })
IndividualMatchData.away = TeamIndividualMatchDataList:new({ baseAddress = "010CFD8E", side = "away" })

---@see Data.setData
function IndividualMatchData:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end
end

---@see Root.getSimpleName
function IndividualMatchData:getSimpleName()
    return "IndividualMatchData"
end

return IndividualMatchData