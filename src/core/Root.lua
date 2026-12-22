---@diagnostic disable-next-line: duplicate-doc-alias
---@alias GlobalFieldFilter fun(key: string, value: any): boolean

---@type GlobalFieldFilter[]
local globalFilters = {}

---@class Root
---Fundamental base class providing introspection, field serialization,
---global temporary filters, and memory-reading (Cheat Engine) methods for project entities.
local Root = {}
Root.__index = Root

---Registers a temporary global filter predicate applied to `getFields()` across all subclasses.
---If any registered filter returns `true` for `(key, value)`, the field is excluded.
---@param filterFn GlobalFieldFilter Predicate returning `true` to ignore the field.
function Root.addGlobalFilter(filterFn)
    table.insert(globalFilters, filterFn)
end

---Removes all active global filters, restoring normal field introspection.
function Root.clearGlobalFilters()
    globalFilters = {}
end

---Returns the simple identifier name of the current class or subclass.
---Subclasses should override this method; otherwise, it falls back to `"UnnamedClass"`.
---@return string name The simple name of the class, or `"UnnamedClass"` if not overridden.
function Root:getSimpleName()
    return "UnnamedClass"
end

---Retrieves all active fields (properties) of the instance, excluding methods,
---attributes in `ignoredFields()`, and fields matched by active `globalFilters`.
---@return table<string, any> fields A dictionary containing key-value pairs of active fields.
function Root:getFields()
    local fields = {}
    local ignored = {}

    for _, fieldName in ipairs(self:ignoredFields()) do
        ignored[fieldName] = true
    end

    for key, value in pairs(self) do
        if type(value) ~= "function" and not ignored[key] then
            local isFiltered = false
            for _, filterFn in ipairs(globalFilters) do
                if filterFn(key, value) then
                    isFiltered = true
                    break
                end
            end

            if not isFiltered then
                fields[key] = value
            end
        end
    end

    return fields
end

---Filters and returns only the fields that are instances of other classes
---(tables with an assigned metatable), ignoring inheritance metadata.
---@return table<string, table> classes A dictionary of sub-classes or nested entities.
function Root:getFieldClasses()
    local classes = {}

    for key, value in pairs(self) do
        if key ~= "__index" and key ~= "super" and type(value) ~= "function" then
            if type(value) == "table" and getmetatable(value) ~= nil then
                classes[key] = value
            end
        end
    end

    return classes
end

---Generates an alphabetically sorted list of active field names.
---Useful for maintaining a consistent key order during JSON serialization.
---@return string[] field_order An ordered list of property names.
function Root:getFieldOrder()
    local field_order = {}
    local fields = self:getFields()

    for key in pairs(fields) do
        table.insert(field_order, key)
    end

    table.sort(field_order)

    return field_order
end

---Defines which properties should be ignored during field extraction or serialization.
---Child classes should override this method if they need to hide specific attributes.
---@return string[] ignored Names of the fields to exclude.
function Root:ignoredFields()
    return {}
end

---Reads a value from process memory according to the specified data type.
---Falls back to `0` if the address cannot be read (e.g., process detached or invalid pointer).
---@param typeValue integer Data type code: `1` = Byte, `2` = SmallInteger (2 bytes), `3` = Integer (4 bytes), `4` = Qword (8 bytes), `5` = Float.
---@param address string Memory address in hexadecimal format (e.g., `"00A1B2C3"`).
---@return number value The value read from memory, or `0` if unreadable or invalid type.
function Root:readByType(typeValue, address)
    if typeValue == 1 then
        return readByte(address) or 0
    end
    if typeValue == 2 then
        return readSmallInteger(address) or 0
    end
    if typeValue == 3 then
        return readInteger(address) or 0
    end
    if typeValue == 4 then
        return readQword(address) or 0
    end
    if typeValue == 5 then
        return readFloat(address) or 0
    end

    return 0
end

---Reads a linear sequence of values from memory and returns them as a one-dimensional array.
---@param address string Starting memory address in hexadecimal format.
---@param len integer Total number of elements to read.
---@param interval integer Byte offset (step) between each consecutive element.
---@param typeValue? integer Data type code to read (defaults to `1` / Byte).
---@return number[] arr An array containing the extracted values.
function Root:getArrayFromAddress(address, len, interval, typeValue)
    typeValue = typeValue or 1
    local arr = {}

    for i = 1, len do
        arr[i] = self:readByType(typeValue, address)
        address = string.format("%X", tonumber(address, 16) + interval)
    end

    return arr
end

---Reads a matrix-like structure from memory and returns it as a two-dimensional array (array of arrays).
---@param address string Starting memory address in hexadecimal format.
---@param len integer Number of rows (outer arrays) to read.
---@param interval integer Byte offset (step) between the start of one row and the next.
---@param typeValue? integer Data type code to read (defaults to `1` / Byte).
---@param sublen integer Number of elements (columns) within each row, read with a 1-byte step.
---@return number[][] arr A two-dimensional matrix containing the extracted values.
function Root:getDoubleArrayFromAddress(address, len, interval, typeValue, sublen)
    typeValue = typeValue or 1
    local arr = {}

    for i = 1, len do
        arr[i] = self:getArrayFromAddress(address, sublen, 1, typeValue)
        address = string.format("%X", tonumber(address, 16) + interval)
    end

    return arr
end

return Root