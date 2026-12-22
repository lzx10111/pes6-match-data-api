---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local TeamCardListItem = require("TeamCardListItem")

---@class TeamCardList : Data
---@field address Address Memory address wrapper pointing to the team's disciplinary cards struct.
---@field totalCards integer Total number of yellow and red cards received by the team.
---@field cards integer[][] Raw 2D array of 3-byte card entries (`{ minute, card, player }`) read from memory.
---@field items TeamCardListItem[] Structured list of `TeamCardListItem` objects mapped from `cards`.
---Reads and structures the disciplinary card list (yellow and red cards) for a single team in PES 6.
local TeamCardList = {}
TeamCardList.__index = TeamCardList

setmetatable(TeamCardList, { __index = Data })

---Creates a new `TeamCardList` instance.
---@param o? table Optional initial table containing `address`.
---@return TeamCardList
function TeamCardList:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function TeamCardList:setData()
    self.totalCards = self:getTotalCards()
    self.cards = self:getCards()
    self.items = self:getItems()
end

---@see Root.getSimpleName
function TeamCardList:getSimpleName()
    return "TeamCardList"
end

---Reads the total number of cards recorded for the team (field index 1).
---@return integer totalCards Total cards count.
function TeamCardList:getTotalCards()
    return self.address:readFieldByIndex(1)
end

---Reads the raw 2D array of card entries from `self.address.address`.
---@return integer[][] cards Raw list of `{ minute, card, player }` byte arrays.
function TeamCardList:getCards()
    return self:getDoubleArrayFromAddress(self.address.address, self:getTotalCards(), 4, 1, 3)
end

---Converts the raw `self.cards` matrix into an array of `TeamCardListItem` instances.
---@return TeamCardListItem[] items Structured card entries.
function TeamCardList:getItems()
    local arr = {}
    local len = self.totalCards

    for i = 1, len do
        local item = self.cards[i]
        arr[i] = TeamCardListItem:new({
            minute = item[1],
            card = item[2],
            player = item[3]
        })
    end

    return arr
end

return TeamCardList