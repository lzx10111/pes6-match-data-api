local ByteDecoder = require("ByteDecoder")
local Json = require("Json")

---@class Data : ByteDecoder
---Core data model base class providing lifecycle hooks for data extraction (`setData`, `updateData`),
---JSON serialization (`toTable`, `toJson`), and binary memory serialization (`writeFieldsToMemory`)
---for external IPC (Inter-Process Communication) consumers.
local Data = {}
Data.__index = Data

setmetatable(Data, { __index = ByteDecoder })

---Abstract lifecycle hook meant to be overridden by leaf data classes.
---Subclasses should implement their specific game memory reading and decoding logic here.
function Data:setData()

end

---Iterates over all nested class instances (`getFieldClasses`) and triggers `child:setData()`.
---Designed for container classes to batch-update their child schemas automatically.
---Note: Nested containers calling `updateData()` inside their own `setData()` may cause redundant updates if invoked from higher-level roots.
function Data:updateData()
    local fields = self:getFieldClasses()

    for _, child in pairs(fields) do
        child:setData()
    end
end

---Recursively converts the instance and its nested `Data` objects (including arrays of `Data` objects)
---into a clean plain Lua table, stripping out methods, metatables, and filtered fields.
---@return table<string, any> tbl Plain Lua dictionary ready for serialization.
function Data:toTable()
    local tbl = {}
    local fields = self:getFields()

    for key, value in pairs(fields) do
        if key ~= "__index" and key ~= "super" and type(value) ~= "function" then
            if type(value) == "table" then
                if type(value.toTable) == "function" then
                    tbl[key] = value:toTable()
                else
                    local subTbl = {}
                    for subKey, subVal in pairs(value) do
                        if type(subVal) == "table" and type(subVal.toTable) == "function" then
                            subTbl[subKey] = subVal:toTable()
                        else
                            subTbl[subKey] = subVal
                        end
                    end
                    tbl[key] = subTbl
                end
            else
                tbl[key] = value
            end
        end
    end

    return tbl
end

---Formats a compact JSON string into a human-readable, multi-line indented layout.
---@param str string Raw compact JSON string.
---@return string formatted Indented JSON string.
local function formatJsonPretty(str)
    local result = ""
    local indent = 0
    local inString = false

    for i = 1, #str do
        local c = str:sub(i, i)

        if c == '"' and str:sub(i-1, i-1) ~= '\\' then
            inString = not inString
        end

        if not inString then
            if c == '{' or c == '[' then
                indent = indent + 1
                result = result .. c .. "\n" .. string.rep("    ", indent)
            elseif c == '}' or c == ']' then
                indent = indent - 1
                result = result .. "\n" .. string.rep("    ", indent) .. c
            elseif c == ',' then
                result = result .. c .. "\n" .. string.rep("    ", indent)
            elseif c == ':' then
                result = result .. ": "
            else
                result = result .. c
            end
        else
            result = result .. c
        end
    end

    return result
end

---Serializes the current object hierarchy into a JSON string.
---@param pretty? boolean If `true`, formats the output with newlines and 4-space indentation.
---@return string jsonString Encoded JSON representation of the object.
function Data:toJson(pretty)
    local cleanTable = self:toTable()
    local jsonString = Json.encode(cleanTable)

    if pretty then
        return formatJsonPretty(jsonString)
    end

    return jsonString
end

---Calculates the total memory footprint (in bytes) required to serialize all active fields
---and nested objects into a contiguous shared memory buffer.
---@param string_max_size? integer Fixed byte allocation per string field (defaults to `32`).
---@return integer total_bytes Total size in bytes.
function Data:getFieldsTotalSize(string_max_size)
    string_max_size = string_max_size or 32
    local total_bytes = 0
    local fields = self:getFields()

    for _, value in pairs(fields) do
        if type(value) == "table" and getmetatable(value) ~= nil then
            total_bytes = total_bytes + value:getFieldsTotalSize(string_max_size)
        else
            total_bytes = total_bytes + self:getValueSize(value, string_max_size)
        end
    end

    return total_bytes
end

---Determines the byte size of a single Lua value for binary memory serialization.
---Layout: Integer = 4 bytes, Float/Double = 8 bytes, Boolean = 1 byte, String = `string_max_size`, Array = sum of elements.
---@param value any The Lua value to measure.
---@param string_max_size? integer Fixed byte allocation for strings (defaults to `32`).
---@return integer bytes Size in bytes (`0` for unsupported types).
function Data:getValueSize(value, string_max_size)
    string_max_size = string_max_size or 32
    local data_type = type(value)

    if data_type == "number" then
        if value % 1 == 0 then
            return 4
        else
            return 8
        end
    elseif data_type == "string" then
        return string_max_size
    elseif data_type == "boolean" then
        return 1
    elseif data_type == "table" then
        local total_table_bytes = 0
        for i = 1, #value do
            total_table_bytes = total_table_bytes + self:getValueSize(value[i], string_max_size)
        end
        return total_table_bytes
    end

    return 0
end

---Serializes all active fields and nested objects sequentially into a shared memory region (IPC)
---in alphabetical field order (`getFieldOrder`), allowing external processes to read structured data directly.
---@param base_address integer Numeric base memory address where writing begins.
---@param string_max_size? integer Fixed byte length allocated per string field (defaults to `32`).
---@return integer current_offset Total number of bytes written to memory.
function Data:writeFieldsToMemory(base_address, string_max_size)
    string_max_size = string_max_size or 32
    local current_offset = 0
    local field_order = self:getFieldOrder()

    for i = 1, #field_order do
        local key = field_order[i]
        local value = self[key]

        if value ~= nil then
            local target_address = base_address + current_offset

            if type(value) == "table" and getmetatable(value) ~= nil then
                local bytes_written = value:writeFieldsToMemory(target_address, string_max_size)
                current_offset = current_offset + bytes_written
            else
                self:writeFieldRecursive(target_address, value, string_max_size)
                current_offset = current_offset + self:getValueSize(value, string_max_size)
            end
        end
    end

    return current_offset
end

---Recursively writes a primitive value or indexed array into process memory using Cheat Engine APIs.
---@param addr integer Target numeric memory address.
---@param val any Value or array to write (`integer`, `double`, `string`, `boolean`, or `table`).
---@param string_max_size? integer Maximum byte length for string fields (defaults to `32`).
function Data:writeFieldRecursive(addr, val, string_max_size)
    string_max_size = string_max_size or 32
    local data_type = type(val)

    if data_type == "number" then
        if val % 1 == 0 then
            writeInteger(addr, val)
        else
            writeDouble(addr, val)
        end
    elseif data_type == "string" then
        local safe_str = val:sub(1, string_max_size)
        writeString(addr, safe_str, false)
    elseif data_type == "boolean" then
        writeByte(addr, val and 1 or 0)
    elseif data_type == "table" then
        local table_offset = 0
        for j = 1, #val do
            self:writeFieldRecursive(addr + table_offset, val[j], string_max_size)
            table_offset = table_offset + self:getValueSize(val[j], string_max_size)
        end
    end
end

---@see Root.getSimpleName
function Data:getSimpleName()
    return "Data"
end

return Data