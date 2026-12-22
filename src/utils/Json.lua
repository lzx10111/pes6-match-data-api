---@class Json
---Lightweight, standalone JSON serializer and parser module for converting
---Lua tables/primitives into JSON strings (`encode`) and vice versa (`decode`).
local Json = {}

---Escapes special control characters and quotes in a string, wrapping it in double quotes.
---@param s string Raw input string.
---@return string escaped JSON-safe quoted string.
local function escapeStr(s)
    s = s:gsub("\\", "\\\\")
    s = s:gsub('"', '\\"')
    s = s:gsub("\n", "\\n")
    s = s:gsub("\r", "\\r")
    s = s:gsub("\t", "\\t")
    return '"' .. s .. '"'
end

---Determines whether a Lua table should be serialized as a contiguous 1-based JSON array
---rather than a key-value JSON object.
---@param t table Table to inspect.
---@return boolean isArr `true` if `t` is a sequential 1-based array with no holes; `false` otherwise.
local function isArray(t)
    local count = 0
    for k, _ in pairs(t) do
        if type(k) ~= "number" or k <= 0 or math.floor(k) ~= k then
            return false
        end
        count = count + 1
    end
    for i = 1, count do
        if t[i] == nil then return false end
    end
    return true
end

---Serializes a Lua value (table, string, number, boolean, or nil) into a compact JSON string.
---@param val any The Lua value or nested table structure to encode.
---@return string jsonString Compact JSON string representation.
function Json.encode(val)
    local t = type(val)
    if val == nil then
        return "null"
    elseif t == "boolean" or t == "number" then
        return tostring(val)
    elseif t == "string" then
        return escapeStr(val)
    elseif t == "table" then
        local parts = {}
        if isArray(val) then
            for i = 1, #val do
                parts[i] = Json.encode(val[i])
            end
            return "[" .. table.concat(parts, ",") .. "]"
        else
            for k, v in pairs(val) do
                table.insert(parts, escapeStr(tostring(k)) .. ":" .. Json.encode(v))
            end
            return "{" .. table.concat(parts, ",") .. "}"
        end
    else
        return '"' .. tostring(val) .. '"'
    end
end

---Parses a JSON-formatted string and converts it back into its corresponding Lua value or table.
---Throws a runtime error if the input is not a string or contains malformed JSON syntax.
---@param str string Valid JSON string to parse.
---@return any result Decoded Lua value (`table`, `string`, `number`, `boolean`, or `nil`).
function Json.decode(str)
    if type(str) ~= "string" then error("Expected string for JSON decode") end
    local pos = 1
    local len = #str

    local function skipWhitespace()
        while pos <= len do
            local c = str:sub(pos, pos)
            if c == " " or c == "\t" or c == "\n" or c == "\r" then
                pos = pos + 1
            else
                break
            end
        end
    end

    local parseValue

    local function parseString()
        pos = pos + 1
        local res = {}
        while pos <= len do
            local c = str:sub(pos, pos)
            if c == '"' then
                pos = pos + 1
                return table.concat(res)
            elseif c == "\\" then
                local nxt = str:sub(pos + 1, pos + 1)
                if nxt == '"' or nxt == "\\" or nxt == "/" then table.insert(res, nxt)
                elseif nxt == "b" then table.insert(res, "\b")
                elseif nxt == "f" then table.insert(res, "\f")
                elseif nxt == "n" then table.insert(res, "\n")
                elseif nxt == "r" then table.insert(res, "\r")
                elseif nxt == "t" then table.insert(res, "\t")
                elseif nxt == "u" then
                    local hex = str:sub(pos + 2, pos + 5)
                    local code = tonumber(hex, 16)
                    if code and code < 128 then table.insert(res, string.char(code)) end
                    pos = pos + 4
                end
                pos = pos + 2
            else
                table.insert(res, c)
                pos = pos + 1
            end
        end
        error("Unterminated string in JSON")
    end

    local function parseNumber()
        local startPos = pos
        while pos <= len do
            local c = str:sub(pos, pos)
            if c:match("[%d%.%+%-eE]") then
                pos = pos + 1
            else
                break
            end
        end
        local num = tonumber(str:sub(startPos, pos - 1))
        if not num then error("Invalid number in JSON") end
        return num
    end

    local function parseArray()
        pos = pos + 1
        local arr = {}
        skipWhitespace()
        if str:sub(pos, pos) == "]" then
            pos = pos + 1
            return arr
        end
        while true do
            skipWhitespace()
            table.insert(arr, parseValue())
            skipWhitespace()
            local c = str:sub(pos, pos)
            if c == "]" then
                pos = pos + 1
                return arr
            elseif c == "," then
                pos = pos + 1
            else
                error("Expected ',' or ']' in JSON array")
            end
        end
    end

    local function parseObject()
        pos = pos + 1
        local obj = {}
        skipWhitespace()
        if str:sub(pos, pos) == "}" then
            pos = pos + 1
            return obj
        end
        while true do
            skipWhitespace()
            if str:sub(pos, pos) ~= '"' then error("Expected string key in JSON object") end
            local key = parseString()
            skipWhitespace()
            if str:sub(pos, pos) ~= ":" then error("Expected ':' after key in JSON object") end
            pos = pos + 1
            skipWhitespace()
            obj[key] = parseValue()
            skipWhitespace()
            local c = str:sub(pos, pos)
            if c == "}" then
                pos = pos + 1
                return obj
            elseif c == "," then
                pos = pos + 1
            else
                error("Expected ',' or '}' in JSON object")
            end
        end
    end

    parseValue = function()
        skipWhitespace()
        local c = str:sub(pos, pos)
        if c == '"' then return parseString()
        elseif c == "{" then return parseObject()
        elseif c == "[" then return parseArray()
        elseif c == "t" and str:sub(pos, pos + 3) == "true" then pos = pos + 4; return true
        elseif c == "f" and str:sub(pos, pos + 4) == "false" then pos = pos + 5; return false
        elseif c == "n" and str:sub(pos, pos + 3) == "null" then pos = pos + 4; return nil
        elseif c:match("[%d%-]") then return parseNumber()
        else error("Unexpected character in JSON at pos " .. pos .. ": " .. c)
        end
    end

    local result = parseValue()
    skipWhitespace()
    return result
end

return Json