---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Address = require("Address")
local AntecedentRecord = require("AntecedentRecord")

---@class Antecedent : Data
---@field address Address Memory address wrapper pointing to the match events counter (`+0`) and event array (`+1`).
---@field total integer Total number of recorded match events in the current match.
---@field records AntecedentRecord[] Chronological list of match event records.
---Reads the chronological match events ("Antecedentes" / Match Highlights) shown during halftime and full-time intervals in PES 6.
local Antecedent = {}
Antecedent.__index = Antecedent

setmetatable(Antecedent, { __index = Data })

Antecedent.address = Address:new({
    address = "010D0691",
    typeValue = { 1, 1 },
    offset = { 0, 1 }
})

---@see Data.setData
function Antecedent:setData()
    self.total = self:getTotal()
    self.records = self:getRecords()
end

---@see Root.getSimpleName
function Antecedent:getSimpleName()
    return "Antecedent"
end

---Reads the raw 3-byte event rows starting at offset `+1` (`010D0692`) and maps each entry into an `AntecedentRecord` instance.
---@return AntecedentRecord[] records List of structured match event records.
function Antecedent:getRecords()
    local address = self.address:addOffsetToAddress(2)

    if not address then
        return {}
    end

    local total = self:getTotal()
    local rawRows = self:getDoubleArrayFromAddress(address, total, 3, 1, 3)

    local records = {}
    for _, row in ipairs(rawRows) do
        table.insert(records, AntecedentRecord:new({
            minute = row[1],
            messageId = row[2],
            playerId = row[3]
        }))
    end

    return records
end

---Reads the total count of recorded match events from offset `+0` (`010D0691`).
---@return integer total Number of events currently stored in the table.
function Antecedent:getTotal()
    return self.address:readFieldByIndex(1)
end

return Antecedent