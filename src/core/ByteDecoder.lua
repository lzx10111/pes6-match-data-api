---@diagnostic disable: duplicate-doc-field, duplicate-set-field


local String = require("String")
local Bit = require("Bit")

---@class ByteDecoder : String
---@field address table Memory reader wrapper expected to implement `readFieldByIndex(index)`.
---Base decoder class responsible for translating raw packed bytes, bitmasks,
---and custom half-precision floating-point patterns into readable numeric game values.
---Inherits from `String` and serves as the parent class for `Data`.
local ByteDecoder = {}
ByteDecoder.__index = ByteDecoder

setmetatable(ByteDecoder, { __index = String })

---Decodes a numeric value by combining a parity bit from the first byte with a 5-bit base from the second byte.
---Used for fields where the least significant bit (odd/even) is stored in the MSB of `byte1`.
---@param index1 integer Field index of the first byte (provides the parity flag via `>= 128`).
---@param index2 integer Field index of the second byte (provides the base value via `byte2 % 32`).
---@return integer value Decoded integer value (`base * 2 + parity`).
function ByteDecoder:readBaseValueBasedOnParity(index1, index2)
    local byte1 = self.address:readFieldByIndex(index1)
    local byte2 = self.address:readFieldByIndex(index2)

    if not byte1 or not byte2 then return 0 end

    local is_odd = (byte1 >= 128)
    local base = byte2 % 32

    local value = base * 2
    if is_odd then
        value = value + 1
    end

    return value
end

---Decodes a 16-bit custom floating-point value (bfloat16-like layout: 1 sign/unused bit, 8 exponent bits, 7 mantissa bits)
---from two consecutive or paired bytes in memory.
---@param index1 integer Field index of the low byte (LSB).
---@param index2 integer Field index of the high byte (MSB).
---@return number value Decoded floating-point number, or `0` if bytes are nil or exponent is zero.
function ByteDecoder:readBaseValueBasedOnFloatPattern(index1, index2)
    local byte1 = self.address:readFieldByIndex(index1)
    local byte2 = self.address:readFieldByIndex(index2)

    if not byte1 or not byte2 then return 0 end

    local w = byte1 + (byte2 * 256)
    local exponent = math.floor(w / 128) % 256
    local mantissa_bits = w % 128

    if exponent == 0 then
        return 0
    end

    return (1 + mantissa_bits / 128) * (2 ^ (exponent - 127))
end

---Decodes a value distributed across two bytes using cyclic overflow counters (`loops`) and a scaled offset (`position`).
---@param index1 integer Field index of the first byte (fine position).
---@param index2 integer Field index of the second byte (loop counter).
---@param divisor? integer Divisor applied to `byte1` to extract the position offset (defaults to `1`).
---@return integer value Decoded integer value (`loops * 4 + position`).
function ByteDecoder:readBaseValueBasedOnPattern(index1, index2, divisor)
    local byte1 = self.address:readFieldByIndex(index1)
    local byte2 = self.address:readFieldByIndex(index2)

    if not byte1 or not byte2 then return 0 end

    local position = math.floor(byte1 / (divisor or 1))
    local loop_limit = (divisor == 32) and 8 or 16
    local loops = byte2 % loop_limit

    return (loops * 4) + position
end

---Convenience wrapper for `readBaseValueBasedOnPattern` using a divisor of `64` (loop limit `16`).
---@param index1 integer Field index of the first byte.
---@param index2 integer Field index of the second byte.
---@return integer value Decoded integer value.
function ByteDecoder:readBaseValueBasedOnPattern64(index1, index2)
    return self:readBaseValueBasedOnPattern(index1, index2, 64)
end

---Convenience wrapper for `readBaseValueBasedOnPattern` using a divisor of `32` (loop limit `8`).
---@param index1 integer Field index of the first byte.
---@param index2 integer Field index of the second byte.
---@return integer value Decoded integer value.
function ByteDecoder:readBaseValueBasedOnPattern32(index1, index2)
    return self:readBaseValueBasedOnPattern(index1, index2, 32)
end

---Reads a single byte, masks out its highest bit (`0x7F` / parity flag), and divides the remaining 7-bit value.
---@param index integer Field index of the byte to read.
---@param divisor? integer Optional integer divisor to scale down the masked value (defaults to `1`).
---@return integer value Decoded 7-bit integer value, or `0` if the byte cannot be read.
function ByteDecoder:readBaseValueIgnoringParity(index, divisor)
    local byte1 = self.address:readFieldByIndex(index)

    if not byte1 then return 0 end
    divisor = divisor or 1

    local value = Bit.band(byte1, 0x7F)

    return math.floor(value / divisor)
end

---Reads a byte ignoring the parity bit (`0x7F`) and divides the result by `2`.
---@param index integer Field index of the byte to read.
---@return integer value Decoded integer value.
function ByteDecoder:readBaseValueIgnoringParity2(index)
    return self:readBaseValueIgnoringParity(index, 2)
end

---Reads a byte ignoring the parity bit (`0x7F`) and divides the result by `4`.
---@param index integer Field index of the byte to read.
---@return integer value Decoded integer value.
function ByteDecoder:readBaseValueIgnoringParity4(index)
    return self:readBaseValueIgnoringParity(index, 4)
end

---Reads a byte ignoring the parity bit (`0x7F`) and divides the result by `8`.
---@param index integer Field index of the byte to read.
---@return integer value Decoded integer value.
function ByteDecoder:readBaseValueIgnoringParity8(index)
    return self:readBaseValueIgnoringParity(index, 8)
end

return ByteDecoder