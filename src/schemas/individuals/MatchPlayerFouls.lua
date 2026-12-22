---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local Bit = require("Bit")

---@class MatchPlayerFouls : Data
---@field address Address Memory address wrapper pointing to the player's bit-packed fouls, offsides, and disciplinary cards struct.
---@field fouls integer Total fouls committed by the player.
---@field directFouls integer Fouls committed by the player resulting in a direct free kick.
---@field indirectFouls integer Fouls committed by the player resulting in an indirect free kick.
---@field offside integer Total offside calls against the player (decoded across field indices 3 and 4).
---@field yellowCards integer Total yellow cards received by the player (upper nibble of field index 4).
---@field redCards integer Red card indicator for the player (`1` if sent off, `0` otherwise; bit 3 of field index 4).
---Represents individual player-level fouls, offsides, and disciplinary card statistics in PES 6.
local MatchPlayerFouls = {}
MatchPlayerFouls.__index = MatchPlayerFouls

setmetatable(MatchPlayerFouls, { __index = Data })

---Creates a new `MatchPlayerFouls` instance.
---@param o? table Optional initial table containing `address`.
---@return MatchPlayerFouls
function MatchPlayerFouls:new(o)
    o = o or {}
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerFouls:setData()
    self.fouls = self:getFouls()
    self.directFouls = self:getDirectFouls()
    self.indirectFouls = self:getIndirectFouls()
    self.offside = self:getOffside()
    self.yellowCards = self:getYellowCards()
    self.redCards = self:getRedCards()
end

---@see Root.getSimpleName
function MatchPlayerFouls:getSimpleName()
    return "MatchPlayerFouls"
end

---Reads total fouls committed by the player from field index 1 (ignoring parity bit 2).
---@return integer
function MatchPlayerFouls:getFouls()
    return self:readBaseValueIgnoringParity2(1)
end

---Reads fouls resulting in a direct free kick (field index 2).
---@return integer
function MatchPlayerFouls:getDirectFouls()
    return self.address:readFieldByIndex(2)
end

---Reads fouls resulting in an indirect free kick from field index 3 (stripping the `0x80` bit flag).
---@return integer
function MatchPlayerFouls:getIndirectFouls()
    local byte1 = self.address:readFieldByIndex(3)
    if not byte1 then return 0 end

    if byte1 >= 0x80 then
        return byte1 - 0x80
    else
        return byte1
    end
end

---Decodes total offside calls against the player across bit-packed bytes at field indices 3 and 4.
---@return integer
function MatchPlayerFouls:getOffside()
    local byte1 = self.address:readFieldByIndex(3)
    local byte2 = self.address:readFieldByIndex(4)
    if not byte1 or not byte2 then return 0 end

    local lowNibbleSecond = Bit.band(byte2, 0x0F)
    local baseOffsides = 0

    if lowNibbleSecond >= 8 then
        baseOffsides = (lowNibbleSecond - 8) * 2
    else
        baseOffsides = lowNibbleSecond * 2
    end

    local highNibbleFirst = Bit.rshift(Bit.band(byte1, 0xF0), 4)
    local isOdd = Bit.band(highNibbleFirst, 0x08) == 0x08

    local totalOffsides = baseOffsides
    if isOdd then
        totalOffsides = totalOffsides + 1
    end

    return totalOffsides
end

---Reads yellow cards received by the player from the upper nibble (`0xF0 >> 4`) of field index 4.
---@return integer
function MatchPlayerFouls:getYellowCards()
    local byte1 = self.address:readFieldByIndex(4)
    if not byte1 then return 0 end
    return Bit.rshift(Bit.band(byte1, 0xF0), 4)
end

---Reads red card status (`1` or `0`) from bit 3 (`lowNibble >= 8`) of field index 4.
---@return integer
function MatchPlayerFouls:getRedCards()
    local byte1 = self.address:readFieldByIndex(4)
    if not byte1 then return 0 end
    local lowNibble = Bit.band(byte1, 0x0F)
    if lowNibble >= 8 then
        return 1
    else
        return 0
    end
end

return MatchPlayerFouls