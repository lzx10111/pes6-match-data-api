-- =========================================================================
-- forms (Portable Component Bundle for lua-engine-form)
-- =========================================================================

---@class lua_engine_json_viewerNames
---@field About string # Target form Name: "frmAbout"
---@field JsonViewer string # Target form Name: "frmJsonViewer"

---@class lua_engine_json_viewer_AboutActions

---@class lua_engine_json_viewer_JsonViewerActions
---@field loadJsonString fun(self: lua_engine_json_viewer_JsonViewerActions, jsonString: string, rootLabel?: string): any Parses a raw JSON-formatted string and renders its hierarchical structure inside the JSON viewer. If `rootLabel` is a dot-separated path (e.g., `"root.player.name"`), only the last segment (`"name"`) is used as the root node title.
---@field loadJson fun(self: lua_engine_json_viewer_JsonViewerActions, data: string|table|any, rootLabel?: string): any Renders a raw JSON string or automatically serializes a Lua table/primitive value into the JSON viewer. If `rootLabel` is a dot-separated path (e.g., `"root.player.name"`), only the last segment (`"name"`) is used as the root node title.
---@field preLoadJsonString fun(self: lua_engine_json_viewer_JsonViewerActions): any Pre-warms the underlying Lazarus UI visual components to ensure faster, smoother rendering before loading large JSON payloads.
---@field getViewerCommands fun(self: lua_engine_json_viewer_JsonViewerActions): table Returns the JsonViewerCommands module to register into the console.

---@diagnostic disable: duplicate-set-field, duplicate-doc-field

local AboutEvents = (function()
local LEF = require("lua-engine-form")

local AboutEvents = {}

--- Lifecycle hook invoked automatically during Creator:init() right after the form is built and defaults are applied.
---@param fm FormManager
function AboutEvents:onReady(fm)
    -- Initialization logic here
end

function AboutEvents:onLblGithubUrlClick(fm, sender)
    ---@diagnostic disable-next-line: undefined-global
    shellExecute("https://github.com/lzx10111/lua-engine-json-viewer")
end

function AboutEvents:onBtnCloseClick(fm, sender)
    fm.form:close()
end

return AboutEvents

end)()

local AboutCreator = (function()
local LEF = require("lua-engine-form")
local AboutEvents = AboutEvents

---@class AboutCreator : FormCreator
local AboutCreator = setmetatable({}, { __index = LEF.FormCreator })
AboutCreator.__index = AboutCreator

function AboutCreator:config()
    return {
        parent = "frmJsonViewer"
    }
end

function AboutCreator:defaults()
    return {
        -- Component default properties (e.g., lblStatus = { Caption = "Ready" })
    }
end

function AboutCreator:build()
    local frmAbout = createForm(false)
    frmAbout.Name = "frmAbout"
    frmAbout.Caption = "About - lua-engine-json-viewer"
    frmAbout.Width = 380
    frmAbout.Height = 260
    frmAbout.Position = poScreenCenter

    ---@diagnostic disable-next-line: undefined-global
    local pnlLogo = createPanel(frmAbout)
    pnlLogo.Name = "pnlLogo"
    pnlLogo.Parent = frmAbout
    pnlLogo.Left = 20
    pnlLogo.Top = 20
    pnlLogo.Width = 64
    pnlLogo.Height = 64
    pnlLogo.Color = 0x002B2B2B
    pnlLogo.Font.Color = 0x0056D67A
    pnlLogo.Font.Name = "Consolas"
    pnlLogo.Font.Size = 20
    pnlLogo.Font.Style = "[fsBold]"
    pnlLogo.Caption = "{ }"

    ---@diagnostic disable-next-line: undefined-global
    local lblTitle = createLabel(frmAbout)
    lblTitle.Name = "lblTitle"
    lblTitle.Parent = frmAbout
    lblTitle.Left = 100
    lblTitle.Top = 22
    lblTitle.Caption = "lua-json-viewer-form"
    lblTitle.Font.Size = 13
    lblTitle.Font.Style = "[fsBold]"

    ---@diagnostic disable-next-line: undefined-global
    local lblFramework = createLabel(frmAbout)
    lblFramework.Name = "lblFramework"
    lblFramework.Parent = frmAbout
    lblFramework.Left = 100
    lblFramework.Top = 48
    lblFramework.Caption = "Built with lua-engine-form\nDeclarative UI Framework for Cheat Engine"
    lblFramework.Font.Size = 9

    ---@diagnostic disable-next-line: undefined-global
    local lblRepoTitle = createLabel(frmAbout)
    lblRepoTitle.Name = "lblRepoTitle"
    lblRepoTitle.Parent = frmAbout
    lblRepoTitle.Left = 20
    lblRepoTitle.Top = 105
    lblRepoTitle.Caption = "GitHub Repository:"
    lblRepoTitle.Font.Style = "[fsBold]"

    ---@diagnostic disable-next-line: undefined-global
    local lblGithubUrl = createLabel(frmAbout)
    lblGithubUrl.Name = "lblGithubUrl"
    lblGithubUrl.Parent = frmAbout
    lblGithubUrl.Left = 20
    lblGithubUrl.Top = 125
    lblGithubUrl.Caption = "https://github.com/lzx10111/lua-engine-json-viewer"
    lblGithubUrl.Font.Color = 0x00FF8000
    lblGithubUrl.Font.Style = "[fsUnderline]"
    lblGithubUrl.Cursor = crHandPoint

    ---@diagnostic disable-next-line: undefined-global
    local btnClose = createButton(frmAbout)
    btnClose.Name = "btnClose"
    btnClose.Parent = frmAbout
    btnClose.Caption = "Close"
    btnClose.Left = 140
    btnClose.Top = 195
    btnClose.Width = 100
    btnClose.Height = 30

    return frmAbout
end

function AboutCreator:events()
    return AboutEvents
end

return AboutCreator

end)()

local Json = (function()
local Json = {}

-- ==========================================
-- ENCODER (Tabla Lua -> String JSON)
-- ==========================================
local function escapeStr(s)
    s = s:gsub("\\", "\\\\")
    s = s:gsub('"', '\\"')
    s = s:gsub("\n", "\\n")
    s = s:gsub("\r", "\\r")
    s = s:gsub("\t", "\\t")
    return '"' .. s .. '"'
end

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

-- ==========================================
-- DECODER (String JSON -> Tabla Lua)
-- ==========================================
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
        pos = pos + 1 -- skip opening '"'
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
        pos = pos + 1 -- skip '['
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
        pos = pos + 1 -- skip '{'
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
end)()

local JsonViewerCommands = (function()
---@diagnostic disable: duplicate-doc-alias

---@alias CommandContext { console: Console, commands: ConsoleCommands }

local JsonViewerCommands = {}

local function getPathString(currentPath)
    return (not currentPath or #currentPath == 0)
        and "root"
        or ("root." .. table.concat(currentPath, "."))
end

local function resolveNode(dataSource, currentPath, extraPath)
    local node = (type(dataSource) == "function") and dataSource() or dataSource
    if type(node) ~= "table" then return nil end

    for _, key in ipairs(currentPath or {}) do
        if type(node) == "table" then
            node = node[key] or node[tonumber(key)]
        else
            return nil
        end
    end

    if extraPath and extraPath ~= "" then
        for key in string.gmatch(extraPath, "[^%.]+") do
            if type(node) == "table" then
                node = node[key] or node[tonumber(key)]
            else
                return nil
            end
        end
    end

    return node
end

JsonViewerCommands.view = {
    usage = "/view [sub.path]",
    desc = "Resolves and opens a JSON node in the external viewer.",
    ---@param ctx CommandContext
    ---@param extraPath? string
    handler = function(ctx, extraPath)
        extraPath = (type(extraPath) == "string") and extraPath:match("^%s*(.-)%s*$") or ""

        local currentPath = ctx.commands.getState("currentPath", {})
        local dataSource = ctx.commands.getState("dataSource", {})
        local onViewNode = ctx.commands.state.onViewNode
        local fullLabel = getPathString(currentPath) .. (extraPath ~= "" and ("." .. extraPath) or "")

        ctx.console.system("Viewing: " .. fullLabel, "view")

        ---@diagnostic disable-next-line: undefined-global
        createThread(function(thread)
            local targetNode = resolveNode(dataSource, currentPath, extraPath)

            thread.synchronize(function()
                if targetNode ~= nil then
                    if type(onViewNode) == "function" then
                        onViewNode(targetNode, fullLabel, ctx)
                    else
                        ctx.console.data(fullLabel .. " = " .. tostring(targetNode))
                    end
                else
                    ctx.console.error("Path not found: " .. fullLabel)
                end
            end)
        end)
    end
}

return JsonViewerCommands
end)()

local JsonViewerEvents = (function()
local LEF = require("lua-engine-form")
local Json = Json
local JsonViewerCommands = JsonViewerCommands

local JsonViewerEvents = {}

---Recursively builds TreeView nodes and indexes each node's raw key and value by `AbsoluteIndex`.
---@param nodeMap table<integer, { key: any, value: any, isRoot?: boolean }>
---@param parentNode any
---@param luaData any
local function populateTree(nodeMap, parentNode, luaData)
    if type(luaData) ~= "table" then
        local displayValue = (type(luaData) == "string") and ('"' .. luaData .. '"') or tostring(luaData)
        parentNode.Text = string.format("%s: %s", parentNode.Text, displayValue)
        return
    end

    for key, value in pairs(luaData) do
        if type(value) == "table" then
            local isArray = (#value > 0)
            local nodeLabel = isArray and string.format("%s [Array]", tostring(key)) or tostring(key)

            local childNode = parentNode.add(nodeLabel)
            nodeMap[childNode.AbsoluteIndex] = { key = key, value = value }

            populateTree(nodeMap, childNode, value)
        else
            local displayValue = tostring(value)
            if type(value) == "string" then displayValue = '"' .. displayValue .. '"' end
            local displayText = string.format("%s: %s", tostring(key), displayValue)

            local leafNode = parentNode.add(displayText)
            nodeMap[leafNode.AbsoluteIndex] = { key = key, value = value }
        end
    end
end

---Updates the enabled state of Copy Key and Copy Value buttons based on the currently selected TreeView node.
---@param fm FormManager
local function updateCopyButtonsState(fm)
    if not fm or not fm.components then return end
    local tree = fm.components.treeView
    local btnKey = fm.components.btnCopyKey
    local btnVal = fm.components.btnCopyValue
    if not tree or not btnKey or not btnVal then return end

    local selected = tree.Selected
    local nodeInfo = selected and fm.states.nodeData and fm.states.nodeData[selected.AbsoluteIndex]

    if nodeInfo then
        btnKey.Enabled = not nodeInfo.isRoot
        btnVal.Enabled = true
    else
        btnKey.Enabled = false
        btnVal.Enabled = false
    end
end

---Briefly changes a button's caption to `"Copied!"` and restores its original label after 900ms.
---@param button any
---@param originalCaption string
local function flashButtonFeedback(button, originalCaption)
    if not button then return end
    button.Caption = "Copied!"
    ---@diagnostic disable-next-line: undefined-global
    local t = createTimer()
    t.Interval = 900
    t.OnTimer = function(timer)
        timer.destroy()
        if button then
            button.Caption = originalCaption
        end
    end
end

local function parseMemoContent(fm, rootText)
    local jsonString = fm.components.jsonMemo.Lines.Text
    if jsonString == "" then jsonString = "{}" end

    ---@diagnostic disable-next-line: undefined-global
    createThread(function(thread)
        local success, parsedTable = pcall(Json.decode, jsonString)

        thread.synchronize(function()
            fm.components.treeView.beginUpdate()
            fm.components.treeView.Items.clear()
            fm.states.nodeData = {}

            if success and parsedTable ~= nil then
                fm.isValidJson = true
                local rootTitle = rootText or "JSON_DATA_ROOT"
                local rootNode = fm.components.treeView.Items.add(rootTitle)
                fm.states.nodeData[rootNode.AbsoluteIndex] = {
                    key = rootTitle,
                    value = parsedTable,
                    isRoot = true
                }

                populateTree(fm.states.nodeData, rootNode, parsedTable)
                rootNode.expand(false)
            else
                fm.isValidJson = false
            end

            fm.components.treeView.endUpdate()
            updateCopyButtonsState(fm)
        end)
    end)
end

--- Lifecycle hook invoked automatically during Creator:init() right after the form is built and defaults are applied.
---@param fm FormManager
function JsonViewerEvents:onReady(fm)
    self:preLoadJsonString(fm)
end

--- Parses a raw JSON-formatted string and renders its hierarchical structure inside the JSON viewer.
--- If `rootLabel` is a dot-separated path (e.g., `"root.player.name"`), only the last segment (`"name"`) is used as the root node title.
---@param fm FormManager The active FormManager instance for the JSON viewer
---@param jsonString string A valid JSON-formatted string to parse and display
---@param rootLabel? string Optional key name or dot-separated path for the root node (defaults to `"JSON_DATA_ROOT"`)
function JsonViewerEvents:loadJsonString(fm, jsonString, rootLabel)
    if fm and fm.components.jsonMemo then
        local rootText = nil
        if type(rootLabel) == "string" and rootLabel ~= "" then
            rootText = rootLabel:match("([^%.]+)$") or rootLabel
        end

        fm.components.jsonMemo.Lines.Text = jsonString or "{\n}"
        parseMemoContent(fm, rootText)
    end
end

--- Renders a raw JSON string or automatically serializes a Lua table/primitive value into the JSON viewer.
--- If `rootLabel` is a dot-separated path (e.g., `"root.player.name"`), only the last segment (`"name"`) is used as the root node title.
---@param fm FormManager The active FormManager instance for the JSON viewer
---@param data string|table|any A raw JSON-formatted string or a Lua table/value to serialize and display
---@param rootLabel? string Optional key name or dot-separated path for the root node (defaults to `"JSON_DATA_ROOT"`)
function JsonViewerEvents:loadJson(fm, data, rootLabel)
    local jsonStr = (type(data) == "string") and data or Json.encode(data)
    self:loadJsonString(fm, jsonStr, rootLabel)
end

--- Pre-warms the underlying Lazarus UI visual components to ensure faster, smoother rendering before loading large JSON payloads.
---@param fm FormManager The active FormManager instance for the JSON viewer
function JsonViewerEvents:preLoadJsonString(fm)
    if not fm or not fm.form or fm._warmedUp then return end
    fm._warmedUp = true

    local isChildForm = (fm.hasParent ~= nil)

    if isChildForm then
        fm.form.Position = "poDesigned"
        fm.form.Left = -32000
        fm.form.Top = -32000
        fm:show()
    end

    local items = {}
    for i = 1, 50 do
        items[i] = tostring(i)
    end

    local staticWarmupJson = "[" .. table.concat(items, ",") .. "]"
    self:loadJsonString(fm, staticWarmupJson)

    if isChildForm then
        fm:hide()
        fm.form.Position = "poOwnerFormCenter"
    end
end

--- Returns the JsonViewerCommands module to register into the console.
---@param fm FormManager
---@return table
function JsonViewerEvents:getViewerCommands(fm)
    return JsonViewerCommands
end

---@param fm FormManager
function JsonViewerEvents:onTreeViewClick(fm, sender)
    updateCopyButtonsState(fm)
end

---@param fm FormManager
function JsonViewerEvents:onBtnCopyKeyClick(fm, sender)
    local selected = fm.components.treeView.Selected
    local nodeInfo = selected and fm.states.nodeData and fm.states.nodeData[selected.AbsoluteIndex]
    if not nodeInfo or nodeInfo.isRoot then return end

    ---@diagnostic disable-next-line: undefined-global
    writeToClipboard(tostring(nodeInfo.key))
    flashButtonFeedback(sender, "Copy Key")
end

---@param fm FormManager
function JsonViewerEvents:onBtnCopyValueClick(fm, sender)
    local selected = fm.components.treeView.Selected
    local nodeInfo = selected and fm.states.nodeData and fm.states.nodeData[selected.AbsoluteIndex]
    if not nodeInfo then return end

    local textToCopy
    if type(nodeInfo.value) == "table" then
        textToCopy = Json.encode(nodeInfo.value)
    else
        textToCopy = tostring(nodeInfo.value)
    end

    ---@diagnostic disable-next-line: undefined-global
    writeToClipboard(textToCopy)
    flashButtonFeedback(sender, "Copy Value")
end

---@param fm FormManager
function JsonViewerEvents:onBtnAboutClick(fm, sender)
    local aboutFM = LEF.FormFactory:getByName("frmAbout")
    if aboutFM then
        aboutFM:show()
    end
end

return JsonViewerEvents
end)()

local JsonViewerCreator = (function()
local LEF = require("lua-engine-form")
local JsonViewerEvents = JsonViewerEvents

---@class JsonViewerCreator : FormCreator
local JsonViewerCreator = setmetatable({}, { __index = LEF.FormCreator })
JsonViewerCreator.__index = JsonViewerCreator

function JsonViewerCreator:config()
    return {
        -- parent = "frmMain",
        -- container = "pnlWorkspace"
    }
end

function JsonViewerCreator:defaults()
    return {
        -- Component default properties (e.g., lblStatus = { Caption = "Ready" })
    }
end

function JsonViewerCreator:build()
    local frmJsonViewer = createForm(false)
    frmJsonViewer.Name = "frmJsonViewer"
    frmJsonViewer.Caption = "Extra: JSON String Viewer"
    frmJsonViewer.Width = 500
    frmJsonViewer.Height = 600

    ---@diagnostic disable-next-line: undefined-global
    local pnlTopBar = createPanel(frmJsonViewer)
    pnlTopBar.Name = "pnlTopBar"
    pnlTopBar.Caption = ""
    pnlTopBar.Parent = frmJsonViewer
    pnlTopBar.Align = alTop
    pnlTopBar.Height = 34
    ---@diagnostic disable-next-line: undefined-global
    pnlTopBar.BevelOuter = bvNone

    ---@diagnostic disable-next-line: undefined-global
    local btnAbout = createButton(pnlTopBar)
    btnAbout.Name = "btnAbout"
    btnAbout.Parent = pnlTopBar
    btnAbout.Caption = "About"
    btnAbout.Align = alRight
    btnAbout.Width = 75
    btnAbout.Left = 1000

    ---@diagnostic disable-next-line: undefined-global
    local btnCopyValue = createButton(pnlTopBar)
    btnCopyValue.Name = "btnCopyValue"
    btnCopyValue.Parent = pnlTopBar
    btnCopyValue.Caption = "Copy Value"
    btnCopyValue.Align = alRight
    btnCopyValue.Width = 85
    btnCopyValue.Left = 900
    btnCopyValue.Enabled = false

    ---@diagnostic disable-next-line: undefined-global
    local btnCopyKey = createButton(pnlTopBar)
    btnCopyKey.Name = "btnCopyKey"
    btnCopyKey.Parent = pnlTopBar
    btnCopyKey.Caption = "Copy Key"
    btnCopyKey.Align = alRight
    btnCopyKey.Width = 80
    btnCopyKey.Left = 800
    btnCopyKey.Enabled = false

    ---@diagnostic disable-next-line: undefined-global
    local jsonMemo = createMemo(frmJsonViewer)
    jsonMemo.Name = "jsonMemo"
    jsonMemo.Parent = frmJsonViewer
    jsonMemo.Align = alTop
    jsonMemo.Top = pnlTopBar.Height
    jsonMemo.Height = 130
    jsonMemo.Font.Name = "Consolas"
    jsonMemo.Font.Size = 10

    ---@diagnostic disable-next-line: undefined-global
    local treeView = createTreeView(frmJsonViewer)
    treeView.Name = "treeView"
    treeView.Parent = frmJsonViewer
    treeView.Align = alClient
    treeView.ReadOnly = true
    treeView.HideSelection = false
    treeView.Font.Size = 10

    return frmJsonViewer
end

function JsonViewerCreator:events()
    return JsonViewerEvents
end

return JsonViewerCreator

end)()

---@type { Names: lua_engine_json_viewerNames, AboutCreator: FormCreator<lua_engine_json_viewer_AboutActions>, JsonViewerCreator: FormCreator<lua_engine_json_viewer_JsonViewerActions> }
return {
    Names = {
        About = "frmAbout",
        JsonViewer = "frmJsonViewer"
    },
    AboutCreator = AboutCreator,
    JsonViewerCreator = JsonViewerCreator
}
