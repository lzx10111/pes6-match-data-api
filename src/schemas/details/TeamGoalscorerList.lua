---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local TeamGoalscorerItem = require("TeamGoalscorerItem")

---@class TeamGoalscorerList : Data
---@field address Address Memory address wrapper pointing to the team's goalscorers count, player IDs, goal counts, and goal minutes blocks.
---@field scorersCount integer Total number of distinct players who scored for the team.
---@field players integer[] Parallel array of player IDs corresponding to each scorer (`length = scorersCount`).
---@field goalCounts integer[] Parallel array of goal totals scored by each player (`length = scorersCount`).
---@field minutes integer[][] Parallel 2D array where `minutes[i]` holds the raw minute bytes for all goals scored by `players[i]`.
---@field goalscorers TeamGoalscorerItem[] Structured list of `TeamGoalscorerItem` objects combining `players`, `goalCounts`, and `minutes`.
---Reads and structures the list of goalscorers and their goal minutes for a single team in PES 6.
local TeamGoalscorerList = {}
TeamGoalscorerList.__index = TeamGoalscorerList

setmetatable(TeamGoalscorerList, { __index = Data })

---Creates a new `TeamGoalscorerList` instance.
---@param o? table Optional initial table containing `address`.
---@return TeamGoalscorerList
function TeamGoalscorerList:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function TeamGoalscorerList:setData()
    self.scorersCount = self:getScorersCount()
    self.players = self:getPlayers()
    self.goalCounts = self:getGoalCounts()
    self.minutes = self:getMinutes()
    self.goalscorers = self:getGoalscorers()
end

---@see Root.getSimpleName
function TeamGoalscorerList:getSimpleName()
    return "TeamGoalscorerList"
end

---Reads the total number of distinct goalscorers for the team (field index 1).
---@return integer scorersCount Number of players who scored.
function TeamGoalscorerList:getScorersCount()
    return self.address:readFieldByIndex(1)
end

---Reads the flat array of scorer player IDs (field index 2).
---@return integer[] players List of player IDs.
function TeamGoalscorerList:getPlayers()
    local address = self.address:addOffsetToAddress(2)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, self.scorersCount, 1, 1)
end

---Reads the flat array of goal counts per scorer (field index 3).
---@return integer[] goalCounts Number of goals scored by each corresponding player.
function TeamGoalscorerList:getGoalCounts()
    local address = self.address:addOffsetToAddress(2)

    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, self.scorersCount, 1, 1)
end

---Reads the 2D array of goal minute bytes for each scorer (field index 4, spaced by 10-byte intervals per player).
---@return integer[][] minutes Matrix of raw goal minute bytes per scorer.
function TeamGoalscorerList:getMinutes()
    local address = self.address:addOffsetToAddress(4)

    if not address then
        return {}
    end

    local len = self.scorersCount
    local interval = 10
    local typeValue = 1
    local sublen = self.goalCounts
    local arr = {}

    for i = 1, len do
        arr[i] = self:getArrayFromAddress(address, sublen[i], 1, typeValue)
        address = string.format("%X", tonumber(address, 16) + interval)
    end

    return arr
end

---Combines the parallel `players`, `goalCounts`, and `minutes` arrays into `TeamGoalscorerItem` instances.
---@return TeamGoalscorerItem[] goalscorers Structured goalscorer entries.
function TeamGoalscorerList:getGoalscorers()
    local arr = {}
    local len = self.scorersCount

    for i = 1, len do
        arr[i] = TeamGoalscorerItem:new({
            player = self.players[i],
            goalCount = self.goalCounts[i],
            minutes = self.minutes[i]
        })
    end

    return arr
end

return TeamGoalscorerList