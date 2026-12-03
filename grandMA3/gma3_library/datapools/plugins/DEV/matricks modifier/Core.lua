local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM
MM.lib = MM.lib or {}
MM.data = MM.data or {}
MM.cache = MM.cache or {}
MM.state = MM.state or {}

local Core = MM.lib.core or {}
MM.lib.core = Core

local sectionOrder = { "grid", "fade", "delay", "speed", "phase", "presets" }
local UI_PROPERTY_PRIORITY = {
    PluginComponent = 1,
    Clicked = 2,
    SignalValue = 3,
}

local function presetCache()
    MM.cache.presets = MM.cache.presets or {}
    return MM.cache.presets
end

function Core.getColors()
    return MM.data.colors or {}
end

function Core.getDimensions()
    return MM.data.dimensionsList or {}
end

function Core.getUIConfig()
    return MM.data.ui or {}
end

function Core.getUIName(nameKey, fallback)
    local ui = Core.getUIConfig() or {}
    local names = ui.names or {}
    return names[nameKey] or fallback
end

local function getScalarSuffixes()
    return MM.data.scalarSuffixes or {}
end

local function getRangeProps()
    return MM.data.rangeProps or {}
end

local function getDefaultPresetCount()
    return MM.data.defaultPresetCount or 6
end

local function getPresetStorageSweep()
    return MM.data.presetStorageSweep or 32
end

local function readUserVarBool(name, defaultValue)
    local raw = GetVar(UserVars(), name)
    if raw == nil or tostring(raw) == "" then
        return defaultValue == true
    end

    local num = tonumber(tostring(raw))
    if num ~= nil then
        return num ~= 0
    end

    local normalized = tostring(raw):lower()
    return normalized == "true" or normalized == "yes" or normalized == "on"
end

local function sectionVisibilityUserVarName(sectionKey)
    local suffix = tostring(sectionKey or ""):gsub("^%l", string.upper)
    return "MatricksSectionShow" .. suffix
end

function Core.getSectionKeys()
    local keys = {}
    for _, key in ipairs(sectionOrder) do
        keys[#keys + 1] = key
    end
    return keys
end

function Core.isSectionVisible(sectionVisibility, sectionKey)
    return not (sectionVisibility and sectionVisibility[sectionKey] == false)
end

function Core.getSectionToggleSignalName(sectionKey)
    if not sectionKey or sectionKey == '' then
        return nil
    end
    return "ToggleSection" .. sectionKey:sub(1, 1):upper() .. sectionKey:sub(2)
end

function Core.getSectionDefaults()
    return {
        presets = true,
        grid = true,
        fade = true,
        phase = true,
        delay = true,
        speed = true,
    }
end

function Core.getSectionVisibilityState()
    local defaults = Core.getSectionDefaults()
    local state = {}
    for _, key in ipairs(sectionOrder) do
        state[key] = readUserVarBool(sectionVisibilityUserVarName(key), defaults[key])
    end
    return state
end

function Core.setSectionVisibility(sectionKey, visible)
    if not sectionKey or visible == nil then
        return
    end
    SetVar(UserVars(), sectionVisibilityUserVarName(sectionKey), visible and "1" or "0")
end

function Core.isClearAllCommand(value)
    if value == nil then return false end
    local spec = tostring(value):lower():gsub("[%s_%-%./]", "")
    return spec == "clearall"
end

function Core.normalizeTargetSpec(value)
    if value == nil then return "Selection" end
    local spec = tostring(value):match("^%s*(.-)%s*$")
    if spec == "" then return "Selection" end
    if spec:match("^'.*'$") or spec:match('^".*"$') then
        spec = spec:sub(2, -2):match("^%s*(.-)%s*$")
    end
    if spec == "" then return "Selection" end
    if spec:lower() == "selection" then
        return "Selection"
    end
    return spec
end

function Core.setCurrentTargetSpec(value)
    MM.state.currentTargetSpec = Core.normalizeTargetSpec(value)
    return MM.state.currentTargetSpec
end

function Core.getCurrentTargetSpec()
    return Core.normalizeTargetSpec(MM.state.currentTargetSpec)
end

function Core.isSelectionTargetSpec(spec)
    return Core.normalizeTargetSpec(spec) == "Selection"
end

function Core.isRecipeTargetSpec(spec)
    local normalized = Core.normalizeTargetSpec(spec)
    return normalized ~= nil and normalized:lower() == "recipe"
end

function Core.isNumericTargetSpec(spec)
    local normalized = Core.normalizeTargetSpec(spec)
    return normalized ~= nil and normalized:match("^%d+$") ~= nil
end

function Core.formatTargetResolveError(spec)
    local normalized = Core.normalizeTargetSpec(spec)
    if Core.isRecipeTargetSpec(normalized) then
        return 'Matricks Modifier: Please select one or more recipe rows in the Recipe Editor.'
    end
    return string.format(
        'Matricks Modifier: could not resolve MAtricks target "%s". Call without an argument to use Selection, or pass a valid MAtricks name or pool id.',
        tostring(normalized)
    )
end

-- Cue numbers are stored as integers x1000 (Cue 1.5 -> 1500).
local function formatCueNumber(cue)
    if not cue then return "?" end
    local no = tonumber(cue.no)
    if no then
        local num = no / 1000
        if num == math.floor(num) then
            return tostring(math.floor(num))
        end
        return (string.format("%.3f", num):gsub("0+$", ""))
    end
    return (tostring(cue.name or "?"):gsub("^Cue%s*", ""))
end

-- Part objects have no .no; the user-facing part number lives in .part (Part 0 is the base part).
local function formatPartNumber(part)
    if not part then return "?" end
    return tostring(part.part or part.name or "?")
end

function Core.formatRecipeTitle(recipeList)
    if not recipeList or #recipeList == 0 then return "Recipe" end
    local part = recipeList[1]:Parent()
    local cue = part and part:Parent()
    local isCuePart = cue and cue.IsClass and cue:IsClass("Cue")

    local sameCue, samePart = true, true
    for i = 2, #recipeList do
        local p = recipeList[i]:Parent()
        if p ~= part then samePart = false end
        if (p and p:Parent()) ~= cue then sameCue = false end
    end

    if samePart then
        local rows = {}
        for _, r in ipairs(recipeList) do
            rows[#rows + 1] = tostring(r:Index())
        end
        if isCuePart then
            return string.format("Recipe: Cue %s Part %s (Row %s)", formatCueNumber(cue), formatPartNumber(part), table.concat(rows, ","))
        end
        local parentLabel = (part and part.Name and part.Name ~= "") and tostring(part.Name) or "Preset"
        return string.format("Recipe: %s (Row %s)", parentLabel, table.concat(rows, ","))
    elseif sameCue and isCuePart then
        return string.format("Recipe: Cue %s (%d rows)", formatCueNumber(cue), #recipeList)
    end
    return string.format("Recipe: %d rows", #recipeList)
end

function Core.setBackcolor(obj, color)
    if obj and color then obj.BackColor = color end
end

function Core.setTextcolor(obj, color)
    if obj and color then obj.TextColor = color end
end

function Core.getPresetCount()
    local raw = GetVar(UserVars(), 'MatricksPresetSlots')
    local v = tonumber(raw and tostring(raw) or nil)
    if v then
        v = math.max(1, math.floor(v))
        return v
    end
    return getDefaultPresetCount()
end

function Core.getClearOnRecall()
    local raw = GetVar(UserVars(), 'MatricksClearOnRecall')
    return (tonumber(raw and tostring(raw) or '1') or 1) ~= 0
end

function Core.readProp(matricks, prop)
    -- Check raw value first: on a Recipe that inherits from a linked MAtricks pool item,
    -- Display returns "<Value>" (invalid to write back), while raw Get returns "None".
    local okRaw, raw = pcall(matricks.Get, matricks, prop)
    if okRaw and (raw == nil or raw == 'None') then
        return 'None'
    end
    local disp = matricks:Get(prop, Enums.Roles.Display)
    if type(disp) == 'string' and disp:match('^<.*>$') then
        return 'None'
    end
    return disp
end

function Core.readSpeedValue(matricks, prop)
    local v = matricks:Get(prop)
    if type(v) == 'number' then return v end
    local s = tostring(matricks:Get(prop, Enums.Roles.Display) or '')
    local num = tonumber((s:match('^%s*([%-%d%.]+)')))
    if num then return num end
    if s:lower():find('stop', 1, true) then return 0 end
    return nil
end

function Core.setMatricksProperty(matricks, prop, value)
    if not matricks or value == nil then return end
    if tostring(prop):match('^speed') then
        matricks[prop] = value
    else
        matricks:Set(prop, value)
    end
end

local function isTargetValid(target)
    if target == nil then return false end
    if IsObjectValid then return IsObjectValid(target) end
    return true
end

local function valuesEqual(current, wanted)
    if current == nil then return false end
    local a, b = tonumber(current), tonumber(wanted)
    if a and b then
        return math.abs(a - b) < 1e-4
    end
    return tostring(current):lower() == tostring(wanted):lower()
end

-- Single write path for every Lua-driven change. Reads are free but recipe writes cost ~1-3 ms each,
-- even when the value is unchanged, so equal values are skipped. Returns the number of writes made.
function Core.writeProperty(targets, prop, value)
    if value == nil or type(targets) ~= 'table' then return 0 end
    local writes = 0
    for _, target in ipairs(targets) do
        if isTargetValid(target) then
            local okRead, current = pcall(target.Get, target, prop)
            if not (okRead and valuesEqual(current, value)) then
                Core.setMatricksProperty(target, prop, value)
                writes = writes + 1
            end
        end
    end
    return writes
end

-- Property names (upper case) supported by each UI class in the running MA version. UI classes
-- gain and lose properties between releases (2.5 removed ValueFadeControl.UseDefaultValue), and
-- writing an unknown property logs an API error, so unsupported properties are skipped.
local supportedPropsByClass = {}
local function supportedProps(element)
    local class = element:GetClass()
    local props = supportedPropsByClass[class]
    if not props then
        props = {}
        for i = 0, element:PropertyCount() - 1 do
            props[element:PropertyName(i):upper()] = true
        end
        supportedPropsByClass[class] = props
    end
    return props
end

function Core.createUIObject(parent, class, properties)
    if not parent or not class then
        return nil
    end
    local element = parent:Append(class)
    local props = supportedProps(element)
    local orderedKeys = {}
    for key in pairs(properties or {}) do
        if type(key) == 'string' and props[key:upper()] then
            orderedKeys[#orderedKeys + 1] = key
        end
    end
    table.sort(orderedKeys, function(a, b)
        local pa = UI_PROPERTY_PRIORITY[a] or 0
        local pb = UI_PROPERTY_PRIORITY[b] or 0
        if pa ~= pb then
            return pa < pb
        end
        return a < b
    end)
    for _, key in ipairs(orderedKeys) do
        pcall(function()
            element[key] = properties[key]
        end)
    end
    return element, element[1], element[2]
end

-- Returns: primaryTarget, isSelectionMode, normalizedSpec, errorMessage, targetList
function Core.resolveTargetSpec(matricksItem)
    local spec = Core.normalizeTargetSpec(matricksItem)
    if Core.isSelectionTargetSpec(spec) then
        local target = Selection and Selection() or nil
        if target ~= nil then
            return target, true, spec, nil, { target }
        end
        return nil, true, spec, Core.formatTargetResolveError(spec)
    end

    if Core.isRecipeTargetSpec(spec) then
        local recipes = {}
        for _, item in ipairs((ObjectList and ObjectList("UIGridSelection")) or {}) do
            if item:IsClass("Recipe") or item:IsClass("PhaserRecipe") then
                recipes[#recipes + 1] = item
            end
        end
        if #recipes == 0 then
            return nil, false, spec, Core.formatTargetResolveError(spec)
        end
        return recipes[1], false, spec, nil, recipes
    end

    local dp = DataPool()
    if not dp or not dp.Matricks then
        return nil, false, spec, Core.formatTargetResolveError(spec)
    end

    local target = nil
    if Core.isNumericTargetSpec(spec) then
        target = dp.Matricks[tonumber(spec)]
    end
    if target == nil then
        target = dp.Matricks[tostring(spec)]
    end

    if target ~= nil then
        return target, false, spec, nil, { target }
    end

    return nil, false, spec, Core.formatTargetResolveError(spec)
end

-- Recipe mode binds UI controls to the user's RecipeEditor with TargetRecipes set to the selected rows.
-- MA then writes every slider/swipe change to all rows natively (same mechanism as MA's own MAtricks window).
-- The previous TargetRecipes list is remembered and restored by releaseRecipeBinding().
function Core.bindRecipeTargets(recipes)
    local env = CurrentEnvironment and CurrentEnvironment()
    local editor = env and env.RecipeEditor
    if not editor or type(recipes) ~= 'table' or #recipes == 0 then
        return nil
    end
    if MM.state.recipeBinding == nil then
        local previous = {}
        for _, r in ipairs(editor.TargetRecipes or {}) do
            previous[#previous + 1] = r
        end
        MM.state.recipeBinding = { editor = editor, previous = previous }
    end
    editor.TargetRecipes = recipes
    return editor
end

function Core.releaseRecipeBinding()
    local binding = MM.state.recipeBinding
    if not binding then return end
    MM.state.recipeBinding = nil
    local previous = {}
    for _, r in ipairs(binding.previous or {}) do
        if isTargetValid(r) then
            previous[#previous + 1] = r
        end
    end
    pcall(function()
        binding.editor.TargetRecipes = previous
    end)
end

function Core.getTargetDisplayName(target, fallback, targets)
    if Core.isRecipeTargetSpec(fallback) then
        return Core.formatRecipeTitle(targets or { target })
    end

    if target ~= nil then
        local okGet, value = pcall(function()
            if target.Get then
                return target:Get("Name")
            end
        end)
        if okGet and value ~= nil and tostring(value) ~= "" then
            return tostring(value)
        end

        local okName, name = pcall(function()
            return target.Name
        end)
        if okName and name ~= nil and tostring(name) ~= "" then
            return tostring(name)
        end
    end

    return Core.normalizeTargetSpec(fallback)
end

-- Every property the plugin tracks, built from MM.data so there is one source of truth.
function Core.getTrackedPropertyNames()
    local names = {}
    for _, dim in ipairs(Core.getDimensions()) do
        names[#names + 1] = dim
        for _, suf in ipairs(getScalarSuffixes()) do
            names[#names + 1] = dim .. suf
        end
        for _, base in ipairs(getRangeProps()) do
            names[#names + 1] = base .. 'from' .. dim
            names[#names + 1] = base .. 'to' .. dim
        end
    end
    names[#names + 1] = 'PhaserTransform'
    return names
end

-- Values that make a recipe fall back to its referenced/inherited MAtricks.
-- InvertStyle is excluded: callers set it explicitly (Reset writes 'Pan').
local function clearedValueMap()
    local values = {}
    for _, prop in ipairs(Core.getTrackedPropertyNames()) do
        values[prop] = 'None'
    end
    return values
end

function Core.resetMatricks(matricksItem, isSelectionMode, targets)
    if isSelectionMode then
        Cmd('Reset Selection MAtricks')
    elseif Core.isRecipeTargetSpec(matricksItem) then
        for prop, value in pairs(clearedValueMap()) do
            Core.writeProperty(targets or {}, prop, value)
        end
    elseif Core.isNumericTargetSpec(matricksItem) then
        Cmd(string.format('Reset MAtricks %s', Core.normalizeTargetSpec(matricksItem)))
    else
        Cmd(string.format('Reset MAtricks "%s"', Core.normalizeTargetSpec(matricksItem)))
    end
end

function Core.round2(num)
    return math.floor((tonumber(num) or 0) * 100 + 0.5) / 100
end

function Core.normalizePhase(value)
    local numValue = tonumber(value)
    if not numValue then
        local s = tostring(value or "0")
        numValue = tonumber(s:match("%-?%d+%.?%d*")) or 0
    end
    if numValue == 720 or numValue == -720 then return numValue end
    local v = ((numValue % 1440) + 1440) % 1440
    if v >= 720 then v = v - 1440 end
    return Core.round2(v)
end

function Core.getDisplayAndOverlay()
    local display = GetFocusDisplay()
    if not display and GetDisplayByIndex then
        display = GetDisplayByIndex(1)
    end
    if not display or not display.ScreenOverlay then return nil, nil end
    return display, display.ScreenOverlay
end

local function escapeCodecToken(value)
    return tostring(value):gsub("([^%w%-%._ ])", function(ch)
        return string.format("%%%02X", string.byte(ch))
    end)
end

local function unescapeCodecToken(value)
    return tostring(value):gsub("%%(%x%x)", function(hex)
        return string.char(tonumber(hex, 16))
    end)
end

function Core.encodeStateMap(values)
    if type(values) ~= "table" then
        return "KV1\n"
    end

    local keys = {}
    for key in pairs(values) do
        keys[#keys + 1] = tostring(key)
    end
    table.sort(keys)

    local lines = { "KV1" }
    for _, key in ipairs(keys) do
        local value = values[key]
        local valueType = type(value)
        local tag, encodedValue

        if valueType == "number" then
            tag, encodedValue = "n", tostring(value)
        elseif valueType == "boolean" then
            tag, encodedValue = "b", value and "1" or "0"
        elseif value == nil then
            tag, encodedValue = "z", ""
        else
            tag, encodedValue = "s", escapeCodecToken(value)
        end

        lines[#lines + 1] = table.concat({ escapeCodecToken(key), tag, encodedValue }, "\t")
    end

    return table.concat(lines, "\n")
end

function Core.decodeStateMap(str)
    if type(str) ~= "string" or str == "" then
        return {}
    end

    if not str:match("^KV1\n") and str ~= "KV1" then
        return {}
    end

    local values = {}
    for line in (str .. "\n"):gmatch("(.-)\n") do
        if line ~= "" and line ~= "KV1" then
            local key, tag, encodedValue = line:match("^([^\t]+)\t([^\t]+)\t(.*)$")
            if key and tag then
                key = unescapeCodecToken(key)
                if tag == "n" then
                    values[key] = tonumber(encodedValue)
                elseif tag == "b" then
                    values[key] = encodedValue == "1"
                elseif tag == "s" then
                    values[key] = unescapeCodecToken(encodedValue)
                elseif tag == "z" then
                    values[key] = nil
                end
            end
        end
    end

    return values
end

function Core.deleteUserVar(name)
    local vars = UserVars and UserVars() or nil
    if not vars or not name then return false end
    if DelVar then
        local ok, success = pcall(DelVar, vars, name)
        if ok then
            return success == true
        end
        return false
    elseif SetVar then
        SetVar(vars, name, '')
        return true
    end
    return false
end

function Core.savePresetToUserVar(presetNumber, presetData)
    SetVar(UserVars(), "MatricksPreset" .. presetNumber, Core.encodeStateMap(presetData))
end

function Core.loadPresetFromUserVar(presetNumber)
    if not presetNumber then
        return {}
    end
    local presetEncoded = GetVar(UserVars(), "MatricksPreset" .. tostring(presetNumber))
    if presetEncoded then
        local success, loadedPreset = pcall(Core.decodeStateMap, presetEncoded)
        if success and type(loadedPreset) == "table" then
            return loadedPreset
        end
    end
    return {}
end

function Core.loadPresetsFromUserVars()
    local presets = presetCache()
    for k in pairs(presets) do presets[k] = nil end
    for i = 1, Core.getPresetCount() do
        presets[i] = Core.loadPresetFromUserVar(i)
    end
end

function Core.presetHasContent(presetNumber)
    local nonStandardDefaults = {
        InvertStyle = "Pan",
        PhaserTransform = "None"
    }

    if not presetNumber then
        return false
    end
    local presetData = presetCache()[presetNumber] or Core.loadPresetFromUserVar(presetNumber)
    if not presetData or next(presetData) == nil then
        return false
    end

    for prop, value in pairs(presetData) do
        if nonStandardDefaults[prop] ~= nil then
            if value ~= nonStandardDefaults[prop] then
                return true
            end
        else
            if tostring(prop):match('^speed') then
                local n = tonumber(value)
                if n and n ~= 0 then
                    return true
                end
            elseif value ~= 'None' and value ~= nil then
                return true
            end
        end
    end

    return 'onlyNull'
end

function Core.collectTrackedValues(matricks, opts)
    opts = opts or {}
    local dimensionsList = Core.getDimensions()
    local scalarSuffixes = getScalarSuffixes()
    local rangeProps = getRangeProps()
    local fallback = opts.fallbackValue
    local readScalar = opts.readScalar or Core.readProp
    local rangeReaders = opts.rangeReaders or {}
    local values = {}

    local function assign(prop, value)
        if value ~= nil then
            values[prop] = tonumber(value) or value
        elseif fallback ~= nil then
            values[prop] = fallback
        end
    end

    for _, dim_name in ipairs(dimensionsList) do
        assign(dim_name, readScalar(matricks, dim_name))

        for _, suf in ipairs(scalarSuffixes) do
            local fullProp = dim_name .. suf
            assign(fullProp, readScalar(matricks, fullProp))
        end

        for _, base in ipairs(rangeProps) do
            local reader = rangeReaders[base] or readScalar
            local fromProp = base .. 'from' .. dim_name
            local toProp = base .. 'to' .. dim_name
            assign(fromProp, reader(matricks, fromProp))
            assign(toProp, reader(matricks, toProp))
        end
    end

    values["InvertStyle"] = Core.readProp(matricks, "InvertStyle")
    values["PhaserTransform"] = Core.readProp(matricks, "PhaserTransform")
    return values
end

-- Captures each target's own starting values for Restore. Kept in memory only.
function Core.captureInitialSnapshots(targets)
    local snapshots = {}
    for i, target in ipairs(targets or {}) do
        snapshots[i] = Core.collectTrackedValues(target, { fallbackValue = 'None' })
    end
    return snapshots
end

function Core.storePreset(presetNumber, target)
    if not target then return end

    local presetData = Core.collectTrackedValues(target, {
        rangeReaders = {
            speed = Core.readSpeedValue,
        }
    })
    presetCache()[presetNumber] = presetData
    Core.savePresetToUserVar(presetNumber, presetData)
    if Core.presetHasContent(presetNumber) ~= true then
        SetVar(UserVars(), 'MatricksPresetName' .. presetNumber, '')
    end
end

function Core.clearPreset(presetNumber)
    if not presetNumber then return end
    presetCache()[presetNumber] = nil
    Core.deleteUserVar("MatricksPreset" .. tostring(presetNumber))
    Core.deleteUserVar("MatricksPresetName" .. tostring(presetNumber))
end

function Core.clearAllSavedState()
    local sweep = math.max(Core.getPresetCount(), getDefaultPresetCount(), getPresetStorageSweep())
    for i = 1, sweep do
        presetCache()[i] = nil
        Core.deleteUserVar("MatricksPreset" .. i)
        Core.deleteUserVar("MatricksPresetName" .. i)
    end
    Core.deleteUserVar("MatricksInitialValues") -- written by earlier versions
    for _, name in ipairs({ 'MatricksPresetSlots', 'MatricksClearOnRecall', 'MatricksFadeEnabled', 'MatricksFadeSeconds' }) do
        Core.deleteUserVar(name)
    end
    for _, key in ipairs(sectionOrder) do
        Core.deleteUserVar(sectionVisibilityUserVarName(key))
    end
end

-- Applies a value map to every target in scope. With clearFirst, recipes get one combined pass
-- (cleared values overlaid with the new ones) so no property is written twice; pool/selection keep
-- MA's own Reset command. scope = { targets, matricksItem, isSelectionMode, isRecipeMode }.
function Core.applyValues(scope, values, clearFirst)
    local targets = scope and scope.targets
    if not targets or #targets == 0 then return end

    -- MA property names are case-insensitive, so key by lowercase name: a new value must
    -- replace its cleared entry rather than both being written in arbitrary order.
    local desired = {}
    if clearFirst then
        if scope.isRecipeMode then
            for prop, value in pairs(clearedValueMap()) do
                desired[prop:lower()] = value
            end
        else
            Core.resetMatricks(scope.matricksItem, scope.isSelectionMode, targets)
        end
    end
    for prop, value in pairs(values or {}) do
        if value ~= nil and value ~= 'None' then
            desired[tostring(prop):lower()] = value
        end
    end
    -- Write in deterministic order: clears ('None') first, then *to* before *from*
    -- (MA3 resets PhaseFrom when PhaseTo is written, so From must be written after To).
    local orderedProps = {}
    for prop in pairs(desired) do
        orderedProps[#orderedProps + 1] = prop
    end
    local function propWritePriority(prop)
        if desired[prop] == 'None' then return 1 end
        if prop:match('to[xyz]$') then return 2 end
        if prop:match('from[xyz]$') then return 3 end
        return 2
    end
    table.sort(orderedProps, function(a, b)
        local pa, pb = propWritePriority(a), propWritePriority(b)
        if pa ~= pb then return pa < pb end
        return a < b
    end)
    for _, prop in ipairs(orderedProps) do
        Core.writeProperty(targets, prop, desired[prop])
    end
end

function Core.recallPreset(presetNumber, scope)
    local presetData = presetCache()[presetNumber]
    if presetData and next(presetData) ~= nil then
        Core.applyValues(scope, presetData, Core.getClearOnRecall())
    end
end

-- Restores every target to its own snapshot (rows may have started with different values).
function Core.restoreInitialValues(scope)
    local snapshots = scope and scope.initialSnapshots or {}
    for i, target in ipairs(scope and scope.targets or {}) do
        if snapshots[i] then
            Core.applyValues({
                targets = { target },
                matricksItem = scope.matricksItem,
                isSelectionMode = scope.isSelectionMode,
                isRecipeMode = scope.isRecipeMode,
            }, snapshots[i], true)
        end
    end
end

function Core.updatePresetButtons(overlay)
    if not overlay then return end
    local colors = Core.getColors()
    local dimensionsList = Core.getDimensions()
    local ui = Core.getUIConfig()
    local names = ui.names or {}
    local frame = overlay:FindRecursive(Core.getUIName('window', 'MAtricksModifierWindow'), 'BaseInput')
    if not frame then return end

    local presetCount = Core.getPresetCount()
    local statusCache, nameCache = {}, {}
    for j = 1, presetCount do
        statusCache[j] = Core.presetHasContent(j)
        local nm = GetVar(UserVars(), 'MatricksPresetName' .. j)
        nameCache[j] = (nm and nm ~= '') and tostring(nm) or nil
    end

    for i = 1, #dimensionsList do
        local grid = frame:FindRecursive('value' .. i, 'UILayoutGrid')
        if grid then
            local presetGrid = grid:FindRecursive(names.presetGrid or "PresetGrid", 'UILayoutGrid')
            if presetGrid then
                for j = 1, presetCount do
                    local button = presetGrid:FindRecursive("PresetButton" .. j, 'Button')
                    if button then
                        local contentStatus = statusCache[j]
                        local buttonColor = colors.presetUnused or colors.darkgrey
                        if contentStatus == true then
                            buttonColor = colors.green
                        elseif contentStatus == 'onlyNull' then
                            buttonColor = colors.grey
                        end
                        Core.setBackcolor(button, buttonColor)
                        button.Text = nameCache[j] or tostring(j)
                    end
                end
            end
        end
    end
end

return function()
    return Core
end
