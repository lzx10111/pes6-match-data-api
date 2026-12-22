---@class Bit
---Lightweight bitwise operation wrapper using native Lua 5.3+ bitwise operators (`&`, `>>`).
---Used for unpacking bitfields and masking parity bits from raw game memory bytes.
local Bit = {}

---Performs a bitwise AND operation between two integers (`a & b`).
---Commonly used with bitmasks (e.g., `0x7F` to strip the most significant parity bit).
---@param a integer First integer operand.
---@param b integer Second integer operand (bitmask).
---@return integer result Resulting integer after bitwise AND.
function Bit.band(a, b)
    return a & b
end

---Performs a logical right bit-shift (`a >> b`).
---Shifts the bits of `a` to the right by `b` positions, filling vacated upper bits with zeros.
---@param a integer Integer value to shift.
---@param b integer Number of bit positions to shift right.
---@return integer result Resulting shifted integer.
function Bit.rshift(a, b)
    return a >> b
end

return Bit