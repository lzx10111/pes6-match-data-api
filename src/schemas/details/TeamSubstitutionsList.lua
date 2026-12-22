---@diagnostic disable: duplicate-doc-field, duplicate-doc-alias

local Data = require("Data")
local Address = require("Address")

---@alias SubstitutionRecord { slot: integer, playerInId: integer, playerOutId: integer, minute: integer }
---Single substitution entry (`8-byte` stride, up to `6` slots per team):
---* `slot`: 0-based substitution slot index (`0–5`).
---* `playerInId`: Direct player ID entering the pitch (`255` indicates empty/invalid slot).
---* `playerOutId`: Direct player ID leaving the pitch (`255` indicates empty/invalid slot).
---* `minute`: Raw minute byte (`0–255`). Bits `0–6` (`value & 0x7F`) hold the base minute; if the most significant bit (`0x80` / `128`) is `1`, the substitution occurred during added/stoppage time.

---@class TeamSubstitutionsList : Data
---@field countAddress Address Memory address wrapper pointing to the team's substitution counter (`1 byte`).
---@field listAddress Address Memory address wrapper pointing to the team's substitution slots array (`6 slots × 8-byte stride`).
---@field totalSubstitutions integer Number of substitutions performed by the team (clamped to `0–6`).
---@field substitutions SubstitutionRecord[] Ordered list of valid substitution records for the team.
---Reads and structures the substitution history for a single team (home or away) in PES 6.
local TeamSubstitutionsList = {}
TeamSubstitutionsList.__index = TeamSubstitutionsList

setmetatable(TeamSubstitutionsList, { __index = Data })

local SUB_STRIDE = 8
local MAX_SLOTS  = 6

local ALL_OFFSETS = {}
local ALL_SIZES   = {}
for i = 0, MAX_SLOTS - 1 do
    local base = i * SUB_STRIDE
    table.insert(ALL_OFFSETS, base)
    table.insert(ALL_OFFSETS, base + 1)
    table.insert(ALL_OFFSETS, base + 2)

    table.insert(ALL_SIZES, 1)
    table.insert(ALL_SIZES, 1)
    table.insert(ALL_SIZES, 1)
end

---Creates a new `TeamSubstitutionsList` instance bound to the given counter and list memory addresses.
---@param countAddrStr HexAddress Memory address storing the team's substitution count.
---@param listBaseAddrStr HexAddress Base memory address of the team's substitution slots buffer.
---@return TeamSubstitutionsList
function TeamSubstitutionsList:new(countAddrStr, listBaseAddrStr)
    local instance = setmetatable({}, TeamSubstitutionsList)
    instance.countAddress = Address:create(countAddrStr, { 0 }, { 1 })
    instance.listAddress  = Address:create(listBaseAddrStr, ALL_OFFSETS, ALL_SIZES)

    instance.totalSubstitutions = 0
    instance.substitutions = {}
    return instance
end

---@see Data.setData
function TeamSubstitutionsList:setData()
    self.countAddress:refresh()
    local total = self.countAddress:readFieldByIndex(1) or 0
    if total > MAX_SLOTS then
        total = MAX_SLOTS
    end

    self.totalSubstitutions = total
    self.substitutions = {}

    if total <= 0 then
        return
    end

    self.listAddress:refresh()

    for i = 0, total - 1 do
        local fieldBase   = i * 3
        local playerInId  = self.listAddress:readFieldByIndex(fieldBase + 1)
        local playerOutId = self.listAddress:readFieldByIndex(fieldBase + 2)
        local minute      = self.listAddress:readFieldByIndex(fieldBase + 3)

        if playerInId ~= nil and playerInId ~= 255 and playerOutId ~= nil and playerOutId ~= 255 then
            table.insert(self.substitutions, {
                slot        = i,
                playerInId  = playerInId,
                playerOutId = playerOutId,
                minute      = minute or 0
            })
        end
    end
end

---@see Root.getSimpleName
function TeamSubstitutionsList:getSimpleName()
    return "TeamSubstitutionsList"
end

return TeamSubstitutionsList