---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local Substitutions = require("Substitutions")

---@class TeamMatchData
---@field name string Clean null-terminated team name read from memory.
---@field startingLineup integer[] Array of 11 starting team-relative player IDs (`0`–`31`) for the team.

---@class MatchTeams : Data
---@field home TeamMatchData Home team metadata and starting lineup.
---@field away TeamMatchData Away team metadata and starting lineup.
---Reads and stores home and away team names along with their starting 11 lineups from game memory.
local MatchTeams = {
    home = { name = "", startingLineup = {} },
    away = { name = "", startingLineup = {} }
}
MatchTeams.__index = MatchTeams

setmetatable(MatchTeams, { __index = Data })

-- Direct memory addresses (no pointerOffsets)
local HOME_NAME_ADDR = Address:create("pes6.exe+CD3C16", { 0 }, { 1 })
local AWAY_NAME_ADDR = Address:create("pes6.exe+CD6E3E", { 0 }, { 1 })

---@see Data.setData
function MatchTeams:setData()
    Substitutions:setData()

    self.home = self:getTeamData("home")
    self.away = self:getTeamData("away")
end

---@see Root.getSimpleName
function MatchTeams:getSimpleName()
    return "MatchTeams"
end

---Reads and trims a null-terminated team name string (up to 20 bytes) from the given `Address`.
---@param addrObj Address Target `Address` instance pointing to the team name buffer.
---@return string cleanName Trimmed team name, or `""` if unreadable.
function MatchTeams:readTeamName(addrObj)
    local rawName = readString(addrObj.address, 20) or ""
    return rawName:match("^([^%z]+)") or ""
end

---Extracts the 11 starting lineup team-relative player IDs (`0`–`31`) relative to the team's substitutions list base address (`-75` bytes).
---@param side "home"|"away" Team side identifier.
---@return integer[] lineup Array of 11 starting player IDs, or `{}` if the substitutions address is unavailable.
function MatchTeams:getStartingLineup(side)
    local subsBaseAddress = nil

    if side == "home" and Substitutions.home and Substitutions.home.listAddress then
        subsBaseAddress = Substitutions.home.listAddress.address
    elseif side == "away" and Substitutions.away and Substitutions.away.listAddress then
        subsBaseAddress = Substitutions.away.listAddress.address
    end

    if not subsBaseAddress then
        return {}
    end

    local lineupAddress = Address.add(subsBaseAddress, -75)
    return self:getArrayFromAddress(lineupAddress, 11, 1, 1)
end

---Builds the complete team data table (`name` and `startingLineup`) for the specified side.
---@param side "home"|"away" Team side identifier.
---@return TeamMatchData teamData Populated team information structure.
function MatchTeams:getTeamData(side)
    local nameAddr = (side == "away") and AWAY_NAME_ADDR or HOME_NAME_ADDR

    return {
        name           = self:readTeamName(nameAddr),
        startingLineup = self:getStartingLineup(side)
    }
end

return MatchTeams