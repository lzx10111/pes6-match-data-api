---Build script that bundles all project modules into a single self-contained Lua file
---using `package.preload`, ready for distribution or Cheat Engine Table integration.

local OUTPUT_FILE = "dist/pes6-match-data-api.lua"
local ENTRY_POINT = "src/GameData.lua" -- Change this to your main entry file (e.g., src/init.lua)

---Directories containing the modules to bundle into `package.preload`.
local SOURCE_DIRS = {
    "src/core",
    "src/utils",
    "src/schemas",
    "src/schemas/details",
    "src/schemas/individuals",
    "src/schemas/summary"
}

---Reads the entire content of a file at the given path.
---@param path string File path to read.
---@return string|nil content File contents, or `nil` if the file cannot be opened.
local function readFile(path)
    local file = io.open(path, "r")
    if not file then return nil end
    local content = file:read("*a")
    file:close()
    return content
end

---Lists all `.lua` filenames inside a directory (Windows).
---@param dir string Target directory path.
---@return string[] files List of `.lua` filenames found.
local function getLuaFiles(dir)
    local files = {}
    local p = io.popen('dir "' .. dir .. '\\*.lua" /b 2>nul')
    if p then
        for filename in p:lines() do
            table.insert(files, filename)
        end
        p:close()
    end
    return files
end

-- Create output directory if it does not exist
os.execute('mkdir dist 2>nul')

local bundle = {}
table.insert(bundle, "---@diagnostic disable: duplicate-set-field, duplicate-doc-field")
table.insert(bundle, "-- Auto-generated build\n")

-- 1. Register all modules into package.preload
for _, dir in ipairs(SOURCE_DIRS) do
    local files = getLuaFiles(dir)
    for _, filename in ipairs(files) do
        local moduleName = filename:gsub("%.lua$", "")
        local fullPath = dir .. "/" .. filename
        local code = readFile(fullPath)

        if code then
            table.insert(bundle, string.format('package.preload["%s"] = function(...)', moduleName))
            table.insert(bundle, code)
            table.insert(bundle, "end\n")
            print("[OK] Bundled module: " .. moduleName)
        end
    end
end

-- 2. Append the entry point script at the end
local mainCode = readFile(ENTRY_POINT)
if mainCode then
    table.insert(bundle, "-- Entry point")
    table.insert(bundle, mainCode)
else
    error("[ERROR] Entry point file not found: " .. ENTRY_POINT)
end

-- 3. Write final bundled output
local out = io.open(OUTPUT_FILE, "w")
if out then
    out:write(table.concat(bundle, "\n"))
    out:close()
    print("\n[SUCCESS] Build generated at: " .. OUTPUT_FILE)
else
    error("[ERROR] Failed to write output file: " .. OUTPUT_FILE)
end