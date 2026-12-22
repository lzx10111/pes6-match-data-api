---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local Substitutions = require("Substitutions")
local PlayerMatchStats = require("PlayerMatchStats")

---@class TeamIndividualMatchDataList : Data
---@field baseAddress HexAddress Starting hexadecimal memory address for the team's first player (goalkeeper) individual stats block.
---@field side "home"|"away" Team side identifier used to query the team's substitution count from `Substitutions`.
---@field playersMatchStats PlayerMatchStats[] Ordered list of individual player match statistics (`11 + totalSubstitutions` entries, `104-byte` stride per player; index `1` is initialized as goalkeeper).
---Reads and structures individual match statistics for all participating players (starting XI plus substitutes) of a single team in PES 6.
local TeamIndividualMatchDataList = {}
TeamIndividualMatchDataList.__index = TeamIndividualMatchDataList

setmetatable(TeamIndividualMatchDataList, { __index = Data })

---Creates a new `TeamIndividualMatchDataList` instance.
---@param o? table Optional initial table containing `baseAddress` and `side`.
---@return TeamIndividualMatchDataList
function TeamIndividualMatchDataList:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function TeamIndividualMatchDataList:setData()
    Substitutions:setData()

    self.playersMatchStats = self:getPlayersMatchStats()
end

---@see Root.getSimpleName
function TeamIndividualMatchDataList:getSimpleName()
    return "TeamIndividualMatchDataList"
end

---Iterates over all participating players (`11 + totalSubstitutions`, spaced by `104 bytes` each) and builds their `PlayerMatchStats` instances.
---@return PlayerMatchStats[] arr List of populated `PlayerMatchStats` objects for the team.
function TeamIndividualMatchDataList:getPlayersMatchStats()
    local totalSubstitutions = 0

    if self.side == "home" and Substitutions.home then
        totalSubstitutions = Substitutions.home.totalSubstitutions
    elseif self.side == "away" and Substitutions.away then
        totalSubstitutions = Substitutions.away.totalSubstitutions
    end

    local totalPlayers = 11 + totalSubstitutions
    local actualAddress = self.baseAddress
    local arr = {}

    for i = 1, totalPlayers do
        if i == 1 then
            arr[i] = PlayerMatchStats:new({ baseAddress = actualAddress, isGoalkeeper = true })
        else
            arr[i] = PlayerMatchStats:new({ baseAddress = actualAddress })
        end

        arr[i]:setData()
        actualAddress = Address.add(actualAddress, 104)
    end

    return arr
end

return TeamIndividualMatchDataList