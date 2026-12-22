---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")

---@class PlayerRosterEntry
---@field id integer Zero-based player identifier within the team (`0`–`31`).
---@field slotIndex integer Global memory slot index across both teams (`0`–`63`).
---@field shirtNumber integer Player jersey number (`1`-based).
---@field name string Clean null-terminated player name.

---@class MatchPlayers : Data
---@field home PlayerRosterEntry[] List of registered players for the home team.
---@field away PlayerRosterEntry[] List of registered players for the away team.
---Reads and stores the active home and away team player rosters (ID, global slot, shirt number, and name) from game memory.
local MatchPlayers = {}
MatchPlayers.__index = MatchPlayers

setmetatable(MatchPlayers, { __index = Data })

local PLAYERS_BASE_ADDR = "03BCF550"
local PLAYER_STRUCT_SIZE = 0x348
local NAME_OFFSET = 0x138
local TEAM_SLOT_COUNT = 32

---@see Data.setData
function MatchPlayers:setData()
    self.home = self:getTeamPlayers(0)
    self.away = self:getTeamPlayers(TEAM_SLOT_COUNT)
end

---@see Root.getSimpleName
function MatchPlayers:getSimpleName()
    return "MatchPlayers"
end

---Reads and trims a null-terminated player name string from the specified memory address.
---@param nameAddrHex string Hexadecimal memory address pointing to the player's name buffer.
---@return string cleanName Trimmed player name, or `""` if unreadable.
function MatchPlayers:readPlayerName(nameAddrHex)
    local rawName = readString(nameAddrHex, 32) or ""
    return rawName:match("^([^%z]+)") or ""
end

---Iterates through all player slots for a single team starting at `startSlot` and extracts valid player entries.
---@param startSlot integer Starting global slot offset (`0` for home team, `32` for away team).
---@return PlayerRosterEntry[] players Array of valid player objects found in memory.
function MatchPlayers:getTeamPlayers(startSlot)
    local players = {}

    for i = 0, TEAM_SLOT_COUNT - 1 do
        local slotIndex = startSlot + i
        local slotOffset = slotIndex * PLAYER_STRUCT_SIZE
        local playerAddr = Address:create(PLAYERS_BASE_ADDR, { 0, NAME_OFFSET }, { 1 }, slotOffset)
        local rawShirt = playerAddr:readFieldByIndex(1) or 255
        local nameAddrHex = playerAddr:addOffsetToAddress(2)
        local name = nameAddrHex and self:readPlayerName(nameAddrHex) or ""

        if rawShirt ~= 255 and name ~= "" and name ~= "No registrado" then
            table.insert(players, {
                id          = i,
                slotIndex   = slotIndex,
                shirtNumber = rawShirt + 1,
                name        = name
            })
        end
    end

    return players
end

---Searches for a specific player entry by their team-relative ID (`0`–`31`).
---@param side "home"|"away" Team side identifier.
---@param playerId integer Zero-based player identifier within the team.
---@return PlayerRosterEntry|nil player Matching player entry, or `nil` if not found.
function MatchPlayers:findPlayer(side, playerId)
    local list = (side == "away") and self.away or self.home
    if not list then return nil end

    for _, player in ipairs(list) do
        if player.id == playerId then
            return player
        end
    end
    return nil
end

return MatchPlayers