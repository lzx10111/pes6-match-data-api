---@diagnostic disable: duplicate-doc-field, duplicate-doc-alias, duplicate-set-field

local Data = require("Data")

---@alias HexAddress string|integer
---@alias OffsetValue string|integer

---@class Address : Data
---@field baseAddress string Initial resolved base uppercase hexadecimal memory address (after applying `baseOffset`).
---@field address string Current resolved memory address string (after traversing `pointerOffsets` if any).
---@field typeValue integer[] Array of data type codes (`1`=Byte, `2`=SmallInt, `3`=Int, `4`=Qword, `5`=Float) indexed by field.
---@field offset integer[] Array of decimal byte offsets relative to `address`, indexed by field.
---@field pointerOffsets? OffsetValue[] Optional array of pointer offsets for multi-level pointer resolution.
---Memory address and multi-level pointer resolver class.
---Supports raw hex strings (`"7898A4"`), numeric hex literals (`0x7898A4`),
---and module-relative addresses (`"example.exe+34546F"`).
local Address = {}
Address.__index = Address

setmetatable(Address, { __index = Data })

---Splits a module-relative address string (e.g., `"example.exe+34546F"`) into its module prefix and hex offset.
---@param addrStr string Address string to inspect.
---@return string prefix Module prefix including `+` (e.g., `"example.exe+"`), or `""`.
---@return string hexPart Hexadecimal offset portion.
local function splitModuleAddress(addrStr)
    local modName, hexPart = addrStr:match("^(.+)%+([0-9a-fA-FxX]+)$")
    if modName and hexPart then
        return modName .. "+", hexPart
    end
    return "", addrStr
end

---Normalizes a numeric address, hex string, or module-relative address (`"exe+HEX"`)
---into a standardized format with an uppercase hexadecimal portion.
---@param addr? HexAddress Address as integer (`0x7898A4`), hex string (`"7898A4"`), or module offset (`"example.exe+34546F"`).
---@return string normalized Normalized address string (defaults to `"0"`).
local function normalizeHex(addr)
    if type(addr) == "number" then
        return string.format("%X", addr)
    elseif type(addr) == "string" and addr ~= "" then
        local prefix, hexPart = splitModuleAddress(addr)
        local cleanHex = (hexPart:gsub("^0[xX]", "")):upper()
        return prefix .. cleanHex
    end
    return "0"
end

---Normalizes a single offset into a decimal integer.
---Numbers (e.g., `0x23`, `-58`) are used as-is; strings (e.g., `"23"`, `"0x23"`) are parsed as base-16.
---@param offset? OffsetValue Offset value as integer or hex string.
---@return integer decOffset Decimal byte offset.
local function normalizeOffset(offset)
    if type(offset) == "number" then
        return offset
    elseif type(offset) == "string" then
        return tonumber(offset, 16) or 0
    end
    return 0
end

---Creates a new instance of `Address`.
---@param o? table Optional initial table of properties.
---@return Address instance The newly created `Address` object.
function Address:new(o)
    o = o or {}
    setmetatable(o, self)
    return o
end

---Factory method that initializes an `Address` object and resolves its target memory location.
---First applies `baseOffset` to `baseAddress`, then resolves `pointerOffsets` if provided.
---@param baseAddress HexAddress Starting memory address (`"7898A4"`, `0x7898A4`, or `"example.exe+34546F"`).
---@param offsets? integer[] List of decimal byte offsets for individual fields.
---@param typeValues? integer[] List of Cheat Engine data type codes corresponding to each offset.
---@param baseOffset? OffsetValue Optional fixed byte offset added directly to `baseAddress` before pointer resolution.
---@param pointerOffsets? OffsetValue[] Optional array of pointer offsets (e.g., `{ 0x0 }`, `{ 0x10, 0x24 }`) to dereference via `setPointer`.
---@return Address addrObj Configured and resolved `Address` instance.
function Address:create(baseAddress, offsets, typeValues, baseOffset, pointerOffsets)
    local resolvedBase = normalizeHex(baseAddress)

    if baseOffset ~= nil and baseOffset ~= 0 then
        resolvedBase = Address.add(resolvedBase, baseOffset)
    end

    local addrObj = self:new({
        baseAddress    = resolvedBase,
        address        = resolvedBase,
        typeValue      = typeValues or {},
        offset         = offsets or {},
        pointerOffsets = pointerOffsets
    })

    if pointerOffsets and #pointerOffsets > 0 then
        addrObj:setPointer(resolvedBase, pointerOffsets)
    end

    return addrObj
end

---Re-evaluates and updates the resolved `address` by traversing `pointerOffsets` again from `baseAddress`.
function Address:refresh()
    if self.baseAddress and self.pointerOffsets and #self.pointerOffsets > 0 then
        self:setPointer(self.baseAddress, self.pointerOffsets)
    end
end

---Convenience builder that creates a resolved `Address` object and injects it into a new instance of `TargetClass`.
---@generic T : Data
---@param TargetClass T Data schema class implementing `:new({ address = ... })`.
---@param baseAddress HexAddress Starting memory address (`"7898A4"`, `0x7898A4`, or `"example.exe+34546F"`).
---@param offsets? integer[] List of decimal byte offsets for individual fields.
---@param typeValues? integer[] List of data type codes corresponding to each offset.
---@param baseOffset? OffsetValue Optional fixed byte offset added directly to `baseAddress`.
---@param pointerOffsets? OffsetValue[] Optional array of pointer offsets for multi-level pointer resolution.
---@return T instance New instance of `TargetClass` bound to the resolved `Address`.
function Address:build(TargetClass, baseAddress, offsets, typeValues, baseOffset, pointerOffsets)
    if not TargetClass then
        error("Error: 'TargetClass' is nil. Did you forget to require the class or misspell its name?")
    end

    local addrObj = self:create(baseAddress, offsets, typeValues, baseOffset, pointerOffsets)
    return TargetClass:new({ address = addrObj })
end

---@see Root.getSimpleName
function Address:getSimpleName()
    return "Address"
end

---Traverses a multi-level pointer chain starting from `address` and updates `self.address` to the final target.
---Sets `self.address` to `"0"` if any intermediate pointer evaluates to `nil` or `0` (null pointer).
---@param address HexAddress Base address to start dereferencing from.
---@param pointerOffsets OffsetValue[] Ordered array of pointer offsets (`integer` or hex `string`).
function Address:setPointer(address, pointerOffsets)
    self.address = normalizeHex(address)
    for i = 1, #pointerOffsets do
        local value = self:readByType(3, self.address)
        if not value or value == 0 then
            self.address = "0"
            return
        end
        self.address = string.format("%X", value)
        self.address = self:addValueToAddress(pointerOffsets[i])
    end
end

---Adds a byte offset (`integer` or hex `string`) to the instance's current resolved `address`.
---@param value OffsetValue Offset to add.
---@return string hexAddress Resulting address string.
function Address:addValueToAddress(value)
    return Address.add(self.address, value)
end

---Calculates the target address for a specific field by adding its configured offset to `self.address`.
---@param index integer 1-based field index in `self.offset`.
---@return string|nil hexAddress Target address string, or `nil` if the field index does not exist.
function Address:addOffsetToAddress(index)
    local offset = self.offset[index]
    if offset == nil then return nil end
    return Address.add(self.address, offset)
end

---Reads a field's value from memory using its configured type and offset at the given `index`.
---Falls back to `0` if the index is out of bounds or the memory address is unreadable.
---@param index integer 1-based index matching entries in `self.offset` and `self.typeValue`.
---@return number value The value read from memory, or `0` if out of bounds or unreadable.
function Address:readFieldByIndex(index)
    local typeValue = self.typeValue[index]
    local address = self:addOffsetToAddress(index)
    if typeValue == nil or address == nil then return 0 end
    return self:readByType(typeValue, address)
end

---Static utility that adds an offset (`integer` or hex `string`) to a base address (`HexAddress`).
---Preserves module prefixes (e.g., `Address.add("example.exe+34546F", 4)` -> `"example.exe+345473"`).
---@param hexAddress? HexAddress Base address as hex string, integer, or `"module.exe+HEX"` (defaults to `"0"`).
---@param valueToAdd? OffsetValue Offset to add as integer or hex string (defaults to `0`).
---@return string result Resulting uppercase hexadecimal address string (with module prefix if present).
function Address.add(hexAddress, valueToAdd)
    local normalized = normalizeHex(hexAddress)
    local prefix, hexPart = splitModuleAddress(normalized)

    local baseDecimal = tonumber(hexPart, 16) or 0
    local addDecimal = normalizeOffset(valueToAdd)

    return prefix .. string.format("%X", baseDecimal + addDecimal)
end

return Address