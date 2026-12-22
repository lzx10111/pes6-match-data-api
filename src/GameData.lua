---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local MatchSummaryStats = require("MatchSummaryStats")
local MatchDetails = require("MatchDetails")
local IndividualMatchData = require("IndividualMatchData")
local MatchTeams = require("MatchTeams")
local MatchPlayers = require("MatchPlayers")
local MatchStateReader = require("MatchStateReader")

---@class GameData : Data
---@field matchSummaryStats MatchSummaryStats
---@field matchDetails MatchDetails Detailed chronological match events (substitutions, goalscorers, cards, etc.).
---@field individualMatchData IndividualMatchData Per-player individual match performance and statistics for both teams.
---@field matchTeams MatchTeams Home and away team metadata and starting 11 lineups.
---@field matchPlayers MatchPlayers Active player rosters, slot indices, shirt numbers, and names.
---@field matchStateReader MatchStateReader Current match lifecycle phase, timers, and period flags.
---Root orchestrator and public entry point for the PES 6 Match Data API.
---Aggregates all match sub-schemas and exposes unified update (`updateData`) and serialization (`toJson`, `exportJson`) methods.
local GameData = {}
GameData.__index = GameData

setmetatable(GameData, { __index = Data })

GameData.matchSummaryStats = MatchSummaryStats
GameData.matchDetails = MatchDetails
GameData.individualMatchData = IndividualMatchData
GameData.matchTeams = MatchTeams
GameData.matchPlayers = MatchPlayers
GameData.matchStateReader = MatchStateReader

---Converts the entire match data tree into a plain Lua table, optionally stripping out
---internal `Address` metadata objects and `baseAddress` strings.
---@param includeAddresses? boolean If `true`, retains `Address` objects and `baseAddress` fields for memory debugging (defaults to `false`).
---@return table<string, any> cleanTable Plain Lua dictionary ready for inspection or JSON encoding.
function GameData:exportTable(includeAddresses)
    if not includeAddresses then
        self.addGlobalFilter(function(key, value)
            local isAddress = type(value) == "table" and value.getSimpleName and value:getSimpleName() == "Address"
            return isAddress or key == "baseAddress"
        end)
    end

    local result = self:toTable()
    self.clearGlobalFilters()

    return result
end

---Serializes the entire match data tree into a JSON string, optionally hiding internal `Address` metadata.
---@param pretty? boolean If `true`, formats the output with newlines and 4-space indentation.
---@param includeAddresses? boolean If `true`, retains `Address` objects and `baseAddress` fields for memory debugging (defaults to `false`).
---@return string jsonString Encoded JSON representation of the match state.
function GameData:exportJson(pretty, includeAddresses)
    if not includeAddresses then
        self.addGlobalFilter(function(key, value)
            local isAddress = type(value) == "table" and value.getSimpleName and value:getSimpleName() == "Address"
            return isAddress or key == "baseAddress"
        end)
    end

    local result = self:toJson(pretty)
    self.clearGlobalFilters()

    return result
end

---@see Root.getSimpleName
function GameData:getSimpleName()
    return "GameData"
end

return GameData