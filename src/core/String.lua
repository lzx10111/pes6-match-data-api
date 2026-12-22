local Root = require("Root")

---@class String : Root
---Utility base class providing human-readable string serialization (`toString` and `toPrettyString`)
---for debugging class instances, nested entities, and memory arrays in console output.
local String = {}
String.__index = String

setmetatable(String, { __index = Root })

---Serializes the object and its active fields into a single-line compact string representation.
---Recursively calls `toString()` on nested class instances if available.
---@return string str Single-line formatted representation (e.g., `"ClassName [ key=value, ... ]"`).
function String:toString()
    local str = string.format("%s [ ", self:getSimpleName())
    local fields = self:getFields()
    local has_content = false

    if next(fields) ~= nil then
        has_content = true
        for key, value in pairs(fields) do
            if key ~= "__index" and key ~= "super" and type(value) ~= "function" then
                if type(value) == "table" and getmetatable(value) ~= nil and type(value.toString) == "function" then
                    str = str .. value:toString() .. ", "
                else
                    str = str .. key .. "=" .. self:typeTostring(value) .. ", "
                end
            end
        end
    end

    if has_content then
        str = str:sub(1, -3)
    end

    return str .. " ]"
end

---Serializes the object and its active fields into a multi-line indented string representation.
---Recursively formats nested class instances and multidimensional arrays.
---@param indent_level? integer Base number of spaces for indentation (defaults to `6`).
---@return string str Multi-line formatted string block.
function String:toPrettyString(indent_level)
    indent_level = indent_level or 6
    local current_indent = string.rep(" ", indent_level)
    local next_indent = string.rep(" ", indent_level + 4)

    local str = string.format("%s [\n", self:getSimpleName())
    local fields = self:getFields()
    local has_content = false

    if next(fields) ~= nil then
        has_content = true
        for key, value in pairs(fields) do
            if type(value) == "table" and getmetatable(value) ~= nil then
                str = str .. next_indent .. value:toPrettyString(indent_level + 4) .. ",\n"
            else
                str = str .. next_indent .. key .. " = " .. self:typeToPrettyString(value, indent_level + 4) .. ",\n"
            end
        end
    end

    if has_content then
        str = str:sub(1, -3) .. "\n"
    end

    return str .. current_indent .. "]"
end

---Converts a primitive value or a 1D/nested indexed table into a compact inline string.
---@param v any Value or array table to format.
---@return string str Formatted string representation (e.g., `"{ 1, 2, 3 }"`).
function String:typeTostring(v)
    if type(v) ~= "table" then
        return tostring(v)
    end

    local str = "{ "
    for i = 1, #v do
        str = str .. self:typeTostring(v[i]) .. ", "
    end

    if #v > 0 then
        str = str:sub(1, -3)
    end

    return str .. " }"
end

---Converts a primitive value, 1D array, or 2D matrix into a readable string,
---applying multi-line indentation if the table is a matrix.
---@param v any Value, array, or matrix table to format.
---@param indent_level? integer Current indentation level in spaces (defaults to `0`).
---@return string str Formatted inline or multi-line string.
function String:typeToPrettyString(v, indent_level)
    indent_level = indent_level or 0
    if type(v) ~= "table" then
        return tostring(v)
    end

    local is_matrix = type(v[1]) == "table"

    if not is_matrix then
        local str = "{ "
        for i = 1, #v do
            str = str .. tostring(v[i]) .. ", "
        end
        if #v > 0 then str = str:sub(1, -3) end
        return str .. " }"
    else
        local current_indent = string.rep(" ", indent_level)
        local next_indent = string.rep(" ", indent_level + 4)
        local str = "{\n"

        for i = 1, #v do
            str = str .. next_indent .. self:typeToPrettyString(v[i], indent_level + 4) .. ",\n"
        end

        if #v > 0 then str = str:sub(1, -3) .. "\n" end
        return str .. current_indent .. "}"
    end
end

---@see Root.getSimpleName
function String:getSimpleName()
    return "String"
end

return String