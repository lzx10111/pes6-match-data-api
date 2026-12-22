---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local TeamCardList = require("TeamCardList")

---@class CardRegistration : Data
---@field home TeamCardList Disciplinary card records (yellow, second yellow, and straight red cards) for the home team.
---@field away TeamCardList Disciplinary card records (yellow, second yellow, and straight red cards) for the away team.
---Aggregates match disciplinary card lists for both home and away teams in PES 6.
local CardRegistration = {}
CardRegistration.__index = CardRegistration

setmetatable(CardRegistration, { __index = Data })

CardRegistration.home = Address:build(TeamCardList, "010D07C0", { -2 }, { 1 })
CardRegistration.away = Address:build(TeamCardList, "010D0824", { -101 }, { 1 })

---@see Data.setData
function CardRegistration:setData()
    if self.home then
        self.home:setData()
    end

    if self.away then
        self.away:setData()
    end
end

---@see Root.getSimpleName
function CardRegistration:getSimpleName()
    return "CardRegistration"
end

return CardRegistration