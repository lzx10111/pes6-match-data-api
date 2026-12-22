---@class Math
---Static math utility module providing helper functions for generating
---offset sequences, repeated type arrays, and clamping numeric ranges.
local Math = {}

---Generates an array of consecutive multiples starting from `0`.
---Useful for building uniform byte offset arrays (e.g., `Math.multiples(4, 3)` -> `{ 0, 4, 8 }`).
---@param number integer Base step or multiplier value.
---@param count integer Total number of elements to generate.
---@return integer[] result Array containing `count` multiples starting at `0`.
function Math.multiples(number, count)
    local result = {}
    for i = 0, count - 1 do
        table.insert(result, i * number)
    end
    return result
end

---Generates an array containing `count` copies of the specified `number`.
---Useful for building uniform `typeValues` arrays for `Address` (e.g., `Math.replicate(1, 3)` -> `{ 1, 1, 1 }`).
---@param number integer Value to repeat.
---@param count integer Number of times to repeat the value.
---@return integer[] result Array populated with `count` instances of `number`.
function Math.replicate(number, count)
    local result = {}
    for i = 1, count do
        table.insert(result, number)
    end
    return result
end

---Restricts a numeric value within the inclusive `[min, max]` range.
---@param value number Input number to clamp.
---@param min number Lower bound.
---@param max number Upper bound.
---@return number clamped The clamped value between `min` and `max`.
function Math.clamp(value, min, max)
    if value < min then return min end
    if value > max then return max end
    return value
end

return Math