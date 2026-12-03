local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM
MM.ui = MM.ui or {}
MM.lib = MM.lib or {}

local Builders = MM.ui.builders or {}
MM.ui.builders = Builders

local Core = MM.lib.core
local DEFAULT_BOTTOM_SECTION_HEIGHT = 55

local function getUIState()
    local ui = Core.getUIConfig() or {}
    return ui, ui.textures or {}, ui.labels or {}, ui.margins or {}, ui.sizes or {}, ui.names or {}
end

local function getColorsState()
    return Core.getColors() or {}
end

local function getDimensionsList()
    return Core.getDimensions() or {}
end

local function applyGridRowSpec(grid, rowIndex, spec, fallbackPolicy, fallbackSize)
    local row = grid and grid[1] and grid[1][rowIndex]
    if not row then
        return
    end

    if type(spec) == 'number' then
        row.SizePolicy, row.Size = 'Fixed', spec
        return
    end

    if type(spec) == 'string' then
        local stretchWeight = spec:match('^Stretch:(%d+)$')
        if stretchWeight then
            row.SizePolicy, row.Size = 'Stretch', tonumber(stretchWeight) or 1
            return
        end
        if spec == 'Stretch' then
            row.SizePolicy, row.Size = 'Stretch', 1
            return
        end
    end

    row.SizePolicy, row.Size = fallbackPolicy, fallbackSize
end

local function getDimensionTabAppearance(selectedDim, dim, index)
    local colors = getColorsState()
    local dimensionsList = getDimensionsList()
    local ui = Core.getUIConfig() or {}
    local textures = ui.textures or {}

    if dim == selectedDim then
        return textures.tabButton or 'small_corner15', colors.black or '7.4', colors.yellow or '1.7'
    end

    local previousDim = dimensionsList[index - 1]
    local nextDim = dimensionsList[index + 1]
    local hasUnselectedAbove = previousDim ~= nil and previousDim ~= selectedDim
    local hasUnselectedBelow = nextDim ~= nil and nextDim ~= selectedDim

    if hasUnselectedBelow and not hasUnselectedAbove then
        return textures.tabButtonTop or 'small_corner3', colors.darkgrey or colors.grey, colors.white or '1.3'
    end
    if hasUnselectedAbove and not hasUnselectedBelow then
        return textures.tabButtonBottom or 'small_corner12', colors.darkgrey or colors.grey, colors.white or '1.3'
    end

    return textures.tabButton or 'small_corner15', colors.darkgrey or colors.grey, colors.white or '1.3'
end

function Builders.refreshFadeControls(ctx)
    local colors = getColorsState()
    local _, _, labels, _, _, names = getUIState()
    if ctx.fadeToggleBtnRef then
        ctx.fadeToggleBtnRef.Text = ctx.fadeEnabled and labels.fadeOn or labels.fadeOff
        Core.setBackcolor(ctx.fadeToggleBtnRef, ctx.fadeEnabled and colors.green or colors.darkgrey)
    else
        local frame = ctx.screenOverlay and ctx.screenOverlay:FindRecursive(names.frame, 'DialogFrame')
        if frame then
            local btn = frame:FindRecursive(names.fadeToggle, 'Button')
            if btn then
                btn.Text = ctx.fadeEnabled and labels.fadeOn or labels.fadeOff
                Core.setBackcolor(btn, ctx.fadeEnabled and colors.green or colors.darkgrey)
            end
        end
    end

    if ctx.fadeTimeLabelRef then
        ctx.fadeTimeLabelRef.Text = string.format(labels.fadeTime, ctx.fadeSeconds)
    else
        local frame = ctx.screenOverlay and ctx.screenOverlay:FindRecursive(names.frame, 'DialogFrame')
        if frame then
            local lbl = frame:FindRecursive(names.fadeTime, 'UIObject')
            if lbl then
                lbl.Text = string.format(labels.fadeTime, ctx.fadeSeconds)
            end
        end
    end
end

function Builders.buildDialogShell(ctx)
    local _, textures, labels, _, sizes, names = getUIState()
    local titleInfo = ctx.isSelectionMode and "Selection" or (ctx.displayTargetName or ctx.matricksItem)

    local dialog, dialog_rows = Core.createUIObject(ctx.screenOverlay, 'BaseInput', {
        Name = names.window,
        H = ctx.dialogHeight,
        W = ctx.dialogWidth,
        Columns = 1,
        Rows = 2,
        AutoClose = "No",
        CloseOnEscape = "Yes"
    })
    ctx.dialog = dialog
    dialog_rows[1].SizePolicy, dialog_rows[1].Size = 'Fixed', sizes.titleRow or 46
    dialog_rows[2].SizePolicy = 'Stretch'

    Core.createUIObject(dialog, 'ResizeCorner', {
        Anchors = "0,1",
        AlignmentH = "Right",
        AlignmentV = "Bottom"
    })

    local title_bar, _, title_bar_columns = Core.createUIObject(dialog, 'TitleBar', {
        Columns = 2,
        Rows = 1,
        Texture = textures.titleBar,
        Anchors = '0,0,0,0'
    })
    title_bar_columns[2].SizePolicy, title_bar_columns[2].Size = 'Fixed', sizes.closeColumn

    Core.createUIObject(title_bar, 'TitleButton', {
        Texture = textures.title,
        Icon = "object_matricks",
        Text = labels.title,
        ShowAdditionalInfo = titleInfo and titleInfo ~= "" and "Yes" or "No",
        AdditionalInfo = titleInfo or "",
        Anchors = '0,0'
    })
    Core.createUIObject(title_bar, 'CloseButton', {
        Anchors = '1,0',
        Texture = textures.titleBar,
        Focus = 'Never',
        PluginComponent = ctx.myHandle,
        Clicked = 'OkButtonClicked'
    })

    local frame, _, frame_columns = Core.createUIObject(dialog, 'DialogFrame', {
        Name = names.frame,
        H = '100%',
        W = '100%',
        Columns = 1,
        Rows = 2,
        Anchors = '0,1,0,1'
    })
    frame_columns[1].SizePolicy, frame_columns[1].Size = 'Stretch', 1

    ctx.sectionToggleRowSlot = frame[1][1]
    frame[1][1].SizePolicy, frame[1][1].Size = 'Fixed', sizes.sectionToggleRow or 38
    frame[1][2].SizePolicy, frame[1][2].Size = 'Stretch', 1
    Builders.buildSectionToggleRow(ctx, frame, '0,0,0,0')
    Builders.applySectionControlsVisibility(ctx, ctx.sectionControlsVisible)

    local contentFrame, _, contentColumns = Core.createUIObject(frame, 'UILayoutGrid', {
        Columns = 2,
        Rows = 1,
        H = '100%',
        W = '100%',
        Anchors = '0,1,0,1'
    })
    local frameSizes = sizes.frameColumns or {}
    contentColumns[1].SizePolicy, contentColumns[1].Size = 'Stretch', frameSizes[1] or 13
    contentColumns[2].SizePolicy, contentColumns[2].Size = 'Stretch', frameSizes[2] or 87
    ctx.dlg_frame = contentFrame
end

function Builders.buildLeftColumn(ctx)
    local colors = getColorsState()
    local dimensionsList = getDimensionsList()
    local ui, textures, labels, margins, sizes, names = getUIState()
    local left_col_grid = Core.createUIObject(ctx.dlg_frame, 'UILayoutGrid', {
        Columns = 1,
        Rows = 8,
        Anchors = '0,0,0,0',
        Margin = margins.none
    })
    local leftRows = sizes.leftColumnRows or {}
    applyGridRowSpec(left_col_grid, 1, leftRows[1], 'Fixed', 300)
    applyGridRowSpec(left_col_grid, 2, leftRows[2], 'Fixed', 30)
    applyGridRowSpec(left_col_grid, 3, leftRows[3], 'Stretch', 1)
    applyGridRowSpec(left_col_grid, 4, leftRows[4], 'Stretch', 1)
    applyGridRowSpec(left_col_grid, 5, leftRows[5], 'Fixed', 30)
    applyGridRowSpec(left_col_grid, 6, leftRows[6], 'Stretch', 1)
    applyGridRowSpec(left_col_grid, 7, leftRows[7], 'Stretch', 1)
    applyGridRowSpec(left_col_grid, 8, leftRows[8], 'Stretch', 1)

    local tabGrid = Core.createUIObject(left_col_grid, 'UILayoutGrid', {
        Columns = 1,
        Rows = #dimensionsList,
        Name = names.tabs,
        Anchors = '0,0,0,0'
    })
    for row = 1, #dimensionsList do
        tabGrid[1][row].SizePolicy, tabGrid[1][row].Size = 'Stretch', 1
    end
    ctx.dimensionTabButtons = {}
    for index, dim in ipairs(dimensionsList) do
        local texture, backcolor, textcolor = getDimensionTabAppearance(dimensionsList[1], dim, index)
        local button = Core.createUIObject(tabGrid, 'Button', {
            Name = Core.getUIName('tabs', 'my_tabs') .. '_' .. dim,
            Text = dim,
            Texture = texture,
            Font = ui.font,
            Margin = margins.none or '0,0,0,0',
            H = '100%',
            W = '100%',
            Focus = 'Never',
            PluginComponent = ctx.myHandle,
            Clicked = 'SelectDimension' .. dim,
            Anchors = string.format('0,%d,0,%d', index - 1, index - 1)
        })
        Core.setBackcolor(button, backcolor)
        Core.setTextcolor(button, textcolor)
        ctx.dimensionTabButtons[dim] = button
    end

    Core.createUIObject(left_col_grid, 'SwipeButton', {
        Text = labels.invertStyle,
        Texture = textures.button,
        Font = ui.font,
        Target = ctx.bindTarget,
        PluginComponent = ctx.myHandle,
        Property = "InvertStyle",
        Margin = margins.none,
        Anchors = '0,2,0,2'
    })
    Core.createUIObject(left_col_grid, 'SwipeButton', {
        Text = labels.transform,
        Texture = textures.button,
        Font = ui.font,
        Target = ctx.bindTarget,
        PluginComponent = ctx.myHandle,
        Property = "PhaserTransform",
        Margin = margins.none,
        Anchors = '0,3,0,3'
    })

    ctx.fadeToggleBtnRef = Core.createUIObject(left_col_grid, 'Button', {
        Name = names.fadeToggle,
        Text = ctx.fadeEnabled and labels.fadeOn or labels.fadeOff,
        Texture = textures.button,
        Font = ui.font,
        PluginComponent = ctx.myHandle,
        Clicked = 'ToggleFadeSwaps',
        Anchors = '0,5,0,5',
        Focus = 'Never'
    })
    Core.setBackcolor(ctx.fadeToggleBtnRef, ctx.fadeEnabled and colors.green or colors.darkgrey)

    ctx.fadeTimeLabelRef = Core.createUIObject(left_col_grid, 'UIObject', {
        Name = names.fadeTime,
        Text = string.format(labels.fadeTime, ctx.fadeSeconds),
        Texture = textures.button,
        Font = ui.font,
        Anchors = '0,6,0,6'
    })

    local fadeTimeGrid, _, ftCols = Core.createUIObject(left_col_grid, 'UILayoutGrid', {
        Columns = 2,
        Rows = 1,
        Anchors = '0,7,0,7',
        Margin = margins.none
    })
    ftCols[1].SizePolicy, ftCols[1].Size = 'Stretch', 1
    ftCols[2].SizePolicy, ftCols[2].Size = 'Stretch', 1
    Core.createUIObject(fadeTimeGrid, 'Button', {
        Text = labels.fadeDown,
        Texture = textures.button,
        Font = ui.font,
        Focus = 'Never',
        PluginComponent = ctx.myHandle,
        Clicked = 'DecFadeTime',
        Anchors = '0,0'
    })
    Core.createUIObject(fadeTimeGrid, 'Button', {
        Text = labels.fadeUp,
        Texture = textures.button,
        Font = ui.font,
        Focus = 'Never',
        PluginComponent = ctx.myHandle,
        Clicked = 'IncFadeTime',
        Anchors = '1,0'
    })

    Builders.refreshFadeControls(ctx)
    return tabGrid
end

function Builders.buildSwapValues(ctx)
    local function lerp(a, b, t)
        return (a or 0) + ((b or 0) - (a or 0)) * t
    end

    local activeTweens = {}
    local function tweenKey(dim, property)
        return tostring(dim or '') .. ':' .. tostring(property or '')
    end

    -- Phase rate of change acts like a temporary speed change on a running phaser, so a linear fade
    -- makes fixtures jerk at start and end. Smoothstep eases the rate in and out.
    local function ease(t)
        if t <= 0 then return 0 end
        if t >= 1 then return 1 end
        return t * t * (3 - 2 * t)
    end

    -- Step as fast as the write cost allows: pool/selection writes are cheap (~50 Hz);
    -- recipe writes cost ~1-3 ms each (2 per row per step), so slow down only for many rows.
    local function stepSecondsFor(targetCount)
        if not ctx.isRecipeMode then return 0.02 end
        return math.min(0.05, math.max(0.02, (targetCount or 1) * 0.006))
    end

    local function readEndpoint(target, prop, property)
        if property == 'phase' then
            return Core.normalizePhase(Core.readProp(target, prop))
        end
        return tonumber(Core.readProp(target, prop)) or 0
    end

    -- Each target swaps its own from/to values; rows may hold different values.
    local function buildPlan(fromProp, toProp, property)
        local plan = {}
        for _, target in ipairs(ctx.targets or { ctx.target }) do
            local fromValue = readEndpoint(target, fromProp, property)
            local toValue = readEndpoint(target, toProp, property)
            plan[#plan + 1] = {
                target = { target },
                fromValue = fromValue,
                toValue = toValue,
                targetFrom = property == 'phase' and Core.normalizePhase(toValue) or toValue,
                targetTo = property == 'phase' and Core.normalizePhase(fromValue) or fromValue,
            }
        end
        return plan
    end

    local function writeStep(plan, fromProp, toProp, property, t)
        for _, entry in ipairs(plan) do
            local curFrom = lerp(entry.fromValue, entry.targetFrom, t)
            local curTo = lerp(entry.toValue, entry.targetTo, t)
            if property == 'phase' then
                curFrom = Core.normalizePhase(curFrom)
                curTo = Core.normalizePhase(curTo)
            end
            Core.writeProperty(entry.target, fromProp, Core.round2(curFrom))
            Core.writeProperty(entry.target, toProp, Core.round2(curTo))
        end
    end

    return function(dim, property, fadeSeconds)
        local fromProp = property .. 'from' .. dim
        local toProp = property .. 'to' .. dim
        local duration = tonumber(fadeSeconds) or 0
        local key = tweenKey(dim, property)

        -- A second Swap during a running fade: finish the running one first, so the new swap
        -- starts from clean end values and simply reverses it (no half-swapped values).
        local running = activeTweens[key]
        if running then
            running.stop = true
            activeTweens[key] = nil
            writeStep(running.plan, fromProp, toProp, property, 1)
        end

        if property == 'speed' then
            for _, target in ipairs(ctx.targets or { ctx.target }) do
                local rawFrom = target:Get(fromProp)
                local rawTo = target:Get(toProp)
                if type(rawFrom) == 'number' and type(rawTo) == 'number' then
                    Core.writeProperty({ target }, fromProp, rawTo)
                    Core.writeProperty({ target }, toProp, rawFrom)
                end
            end
            return
        end

        local plan = buildPlan(fromProp, toProp, property)
        -- Fade only when this handler may yield; otherwise apply the swap at once instead of
        -- failing halfway through.
        local canYield = coroutine and coroutine.isyieldable and coroutine.isyieldable()
        if duration <= 0 or not Time or not canYield then
            writeStep(plan, fromProp, toProp, property, 1)
            return
        end

        local startTime = Time()
        local stepSeconds = stepSecondsFor(#plan)
        local state = { stop = false, plan = plan }
        activeTweens[key] = state
        while not state.stop and not ctx.isClosing do
            local t = (Time() - startTime) / duration
            if t >= 1 then break end
            writeStep(plan, fromProp, toProp, property, ease(t))
            coroutine.yield(stepSeconds)
        end
        -- Superseded fades were already finished by the new swap; everything else (done, window
        -- closed) lands exactly on the swapped values.
        if not state.stop then
            writeStep(plan, fromProp, toProp, property, 1)
        end
        if activeTweens[key] == state then
            activeTweens[key] = nil
        end
    end
end

function Builders.addValueFadeControl(ctx, parent, propInfo, anchors)
    local _, textures, _, margins = getUIState()
    Core.createUIObject(parent, 'ValueFadeControl', {
        Text = propInfo.Text,
        Texture = textures.button or 'corner15',
        Property = propInfo.Property,
        Usedefaultvalue = propInfo.Usedefaultvalue,
        Forcefastfade = propInfo.Forcefastfade,
        Target = ctx.bindTarget,
        Margin = propInfo.Margin or margins.control or '5,5,5,5',
        Anchors = anchors
    })
end

function Builders.addActionButton(ctx, parent, buttonInfo, anchors)
    local ui, textures, _, margins = getUIState()
    local btn = Core.createUIObject(parent, 'Button', {
        Text = buttonInfo.Text,
        Font = ui.font or "Medium20",
        Texture = textures.button or 'corner15',
        PluginComponent = ctx.myHandle,
        Clicked = buttonInfo.Clicked,
        H = buttonInfo.H,
        W = buttonInfo.W,
        Margin = buttonInfo.Margin or margins.control or '5,5,5,5',
        Anchors = anchors or buttonInfo.Anchors,
        Focus = 'Never',
        Name = buttonInfo.Name
    })
    if buttonInfo.Backcolor then Core.setBackcolor(btn, buttonInfo.Backcolor) end
    return btn
end

local function registerSectionRef(ctx, tabName, sectionKey, container, parentGrid, rowIndex, defaultPolicy, defaultSize)
    ctx.sectionRefs = ctx.sectionRefs or {}
    ctx.sectionRefs[tabName] = ctx.sectionRefs[tabName] or {}
    ctx.sectionRefs[tabName][sectionKey] = {
        container = container,
        parentGrid = parentGrid,
        rowIndices = type(rowIndex) == 'table' and rowIndex or { rowIndex },
        defaultPolicy = defaultPolicy,
        defaultSize = defaultSize,
    }
end

local function applySectionRef(ref, visible)
    if not ref then
        return
    end
    if ref.container then
        ref.container.Visible = visible
    end
    if ref.parentGrid and ref.parentGrid[1] then
        for _, rowIndex in ipairs(ref.rowIndices or {}) do
            local rowRef = ref.parentGrid[1][rowIndex]
            if rowRef then
                if visible then
                    rowRef.SizePolicy = ref.defaultPolicy or 'Stretch'
                    rowRef.Size = ref.defaultSize or 1
                else
                    rowRef.SizePolicy = 'Fixed'
                    rowRef.Size = 0
                end
            end
        end
    end
end

local function applySectionToggleButtonAppearance(button, visible)
    if not button then
        return
    end

    local colors = getColorsState()
    Core.setBackcolor(button, visible and (colors.green or colors.grey) or (colors.darkgrey or colors.grey))
    Core.setTextcolor(button, colors.white or '1')
end

function Builders.applySectionVisibility(ctx, sectionKey, visible)
    if not ctx or not sectionKey then
        return
    end

    for _, refs in pairs(ctx.sectionRefs or {}) do
        applySectionRef(refs[sectionKey], visible)
    end

    local toggleRef = ctx.sectionToggleRefs and ctx.sectionToggleRefs[sectionKey]
    if toggleRef then
        applySectionToggleButtonAppearance(toggleRef, visible)
    end
end

function Builders.buildSectionToggleRow(ctx, parent, anchors)
    local colors = getColorsState()
    local ui, textures, labels, margins, _, names = getUIState()
    local sectionLabels = {
        presets = labels.sectionPresets or "Presets",
        grid = labels.sectionGrid or "Grid",
        fade = labels.sectionFade or "Fade",
        phase = labels.sectionPhase or "Phase",
        delay = labels.sectionDelay or "Delay",
        speed = labels.sectionSpeed or "Speed",
    }
    local keys = Core.getSectionKeys()
    local toggleGrid = Core.createUIObject(parent or ctx.dialog, 'UILayoutGrid', {
        Name = names.sectionToggleRow or "SectionToggleRow",
        Columns = #keys + 1,
        Rows = 1,
        DefaultMargin = "0",
        Margin = margins.sectionToggleRow or margins.row or '10,0,10,0',
        Anchors = anchors or '0,1,0,1'
    })

    ctx.sectionToggleRowRef = toggleGrid
    ctx.sectionToggleRefs = ctx.sectionToggleRefs or {}
    for index, key in ipairs(keys) do
        local signalName = Core.getSectionToggleSignalName(key)
        toggleGrid[2][index].SizePolicy, toggleGrid[2][index].Size = 'Stretch', 1
        ctx.sectionToggleRefs[key] = Core.createUIObject(toggleGrid, 'Button', {
            Text = sectionLabels[key],
            Font = ui.font or "Medium20",
            Texture = textures.button or 'corner15',
            PluginComponent = ctx.myHandle,
            Clicked = signalName,
            Margin = margins.sectionToggleButton or margins.control or '5,5,5,5',
            Anchors = string.format('%d,0', index - 1),
            Focus = 'Never',
        })
        applySectionToggleButtonAppearance(ctx.sectionToggleRefs[key], Core.isSectionVisible(ctx.sectionVisibility, key))
    end

    local presetButtonColumn = #keys + 1
    toggleGrid[2][presetButtonColumn].SizePolicy, toggleGrid[2][presetButtonColumn].Size = 'Stretch', 1
    ctx.presetSlotCountButton = Core.createUIObject(toggleGrid, 'Button', {
        Text = string.format(labels.presetSlotsButton or 'Presets %d', Core.getPresetCount()),
        Font = ui.font or "Medium20",
        Texture = textures.button or 'corner15',
        Backcolor = colors.darkgrey or colors.grey,
        PluginComponent = ctx.myHandle,
        Clicked = "PromptPresetSlotCount",
        Margin = margins.sectionToggleButton or margins.control or '5,5,5,5',
        Anchors = string.format('%d,0', presetButtonColumn - 1),
        Focus = 'Never',
    })
end

function Builders.applySectionControlsVisibility(ctx, visible)
    if not ctx then
        return
    end

    local _, _, _, _, sizes = getUIState()
    ctx.sectionControlsVisible = visible == true

    if ctx.sectionToggleRowRef then
        ctx.sectionToggleRowRef.Visible = ctx.sectionControlsVisible
    end

    if ctx.sectionToggleRowSlot then
        ctx.sectionToggleRowSlot.SizePolicy = 'Fixed'
        ctx.sectionToggleRowSlot.Size = ctx.sectionControlsVisible and (sizes.sectionToggleRow or 38) or 0
    end
end

local function buildBottomButtons(ctx, parent)
    local colors = getColorsState()
    local _, _, labels, margins = getUIState()
    local bottomButtonGrid = Core.createUIObject(parent, 'UILayoutGrid', {
        Columns = 4,
        Rows = 1,
        DefaultMargin = "0",
        Margin = margins.row or '10,0,10,0',
        Anchors = '0,0,0,0'
    })

    for index = 1, 4 do
        bottomButtonGrid[2][index].SizePolicy, bottomButtonGrid[2][index].Size = 'Stretch', 1
    end

    local buttonProperties = {
        { Text = Core.getClearOnRecall() and (labels.clearOn or "Clear On") or (labels.clearOff or "Clear Off"), Clicked = "ToggleClearOnRecall", Anchors = '0,0', H = '100%', W = '100%' },
        { Text = labels.reset or "Reset", Clicked = "ResetButtonClicked", Anchors = '1,0', H = '100%', W = '100%' },
        { Text = labels.restore or "Restore", Clicked = "RestoreButtonClicked", Anchors = '2,0', H = '100%', W = '100%' },
        { Text = labels.ok or "Ok", Clicked = "OkButtonClicked", Anchors = '3,0', Backcolor = colors.green, H = '100%', W = '100%' }
    }

    ctx.clearOnRecallButtons = ctx.clearOnRecallButtons or {}
    for _, prop in ipairs(buttonProperties) do
        local btn = Builders.addActionButton(ctx, bottomButtonGrid, prop)
        if prop.Clicked == "ToggleClearOnRecall" then
            ctx.clearOnRecallButtons[#ctx.clearOnRecallButtons + 1] = btn
        end
    end
end

local function buildPresetSection(ctx, parent)
    local colors = getColorsState()
    local _, _, labels, margins, _, names = getUIState()
    local sectionGrid = Core.createUIObject(parent, 'UILayoutGrid', {
        Columns = 1,
        Rows = 1,
        DefaultMargin = "0",
        Margin = margins.none or '0,0,0,0',
        Anchors = '0,0,0,0'
    })

    local presetCount = Core.getPresetCount()
    local presetCols = math.max(2, math.ceil(presetCount / 2))
    local presetRows = math.max(2, math.ceil(presetCount / presetCols))
    local presetGrid = Core.createUIObject(sectionGrid, 'UILayoutGrid', {
        Columns = presetCols + 1,
        Rows = presetRows,
        DefaultMargin = "0",
        Margin = margins.row or '10,0,10,0',
        Anchors = '0,0,0,0',
        Name = names.presetGrid or "PresetGrid"
    })

    for row = 1, presetRows do
        presetGrid[1][row].SizePolicy, presetGrid[1][row].Size = 'Stretch', 1
    end

    for column = 1, (presetCols + 1) do
        presetGrid[2][column].SizePolicy, presetGrid[2][column].Size = 'Stretch', 1
    end

    for j = 1, presetCount do
        local initialName = GetVar(UserVars(), 'MatricksPresetName' .. j)
        local btnText = (initialName and initialName ~= '') and tostring(initialName) or tostring(j)
        Builders.addActionButton(ctx, presetGrid, {
            Text = btnText,
            Clicked = "PresetClicked" .. j,
            Name = "PresetButton" .. j,
            H = '100%',
            W = '100%'
        }, string.format("%d,%d", (j - 1) % presetCols, math.floor((j - 1) / presetCols)))
    end

    local storeBtn = Builders.addActionButton(ctx, presetGrid, {
        Text = labels.store or "Store",
        Clicked = "StoreButtonClicked",
        Backcolor = colors.darkgrey,
        H = '100%',
        W = '100%'
    }, string.format("%d,0,%d,%d", presetCols, presetCols, math.max(0, presetRows - 1)))
    ctx.storeButton = storeBtn
    ctx.storeButtons = ctx.storeButtons or {}
    ctx.storeButtons[#ctx.storeButtons + 1] = storeBtn

    return sectionGrid
end

local function buildGridSection(ctx, parent, dim, anchors)
    local _, _, labels, margins, sizes = getUIState()
    local sectionGrid = Core.createUIObject(parent, 'UILayoutGrid', {
        Columns = 1,
        Rows = 1,
        DefaultMargin = "0",
        Margin = margins.none or '0,0,0,0',
        Anchors = anchors
    })

    local contentGrid, _, contentColumns = Core.createUIObject(sectionGrid, 'UILayoutGrid', {
        Columns = 3,
        Rows = 4,
        DefaultMargin = "0",
        Margin = margins.row or '10,0,10,0',
        Anchors = '0,0,0,0'
    })
    for row = 1, 4 do
        contentGrid[1][row].SizePolicy, contentGrid[1][row].Size = 'Stretch', 1
    end
    contentColumns[1].SizePolicy, contentColumns[1].Size = 'Stretch', 1
    contentColumns[2].SizePolicy, contentColumns[2].Size = 'Stretch', 1
    contentColumns[3].SizePolicy, contentColumns[3].Size = 'Fixed', sizes.sideButtonWidth or 100

    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim, Property = dim, Usedefaultvalue = 'Yes' }, '0,0,1,0')
    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim .. ' Block', Property = dim .. 'block', Usedefaultvalue = 'Yes' }, '0,1')
    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim .. ' Shuffle', Property = dim .. 'shuffle', Usedefaultvalue = 'Yes' }, '1,1')
    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim .. ' Group', Property = dim .. 'group', Usedefaultvalue = 'Yes' }, '0,2')
    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim .. ' Shift', Property = dim .. 'shift', Usedefaultvalue = 'Yes' }, '1,2')
    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim .. ' Wings', Property = dim .. 'wings', Usedefaultvalue = 'Yes' }, '0,3')
    Builders.addValueFadeControl(ctx, contentGrid, { Text = dim .. ' Width', Property = dim .. 'width', Usedefaultvalue = 'Yes' }, '1,3')
    Builders.addActionButton(ctx, contentGrid, { Text = labels.randomShuffle or "Random\nShuffle", Clicked = "onRandomShuffleClicked" .. dim }, '2,1')
    Builders.addActionButton(ctx, contentGrid, { Text = labels.noShuffle or "No\nShuffle", Clicked = "onNoShuffleClicked" .. dim }, '2,2')

    return sectionGrid
end

local function buildRangeSection(ctx, parent, dim, anchors, config)
    local _, _, labels, margins, sizes = getUIState()
    local sectionGrid = Core.createUIObject(parent, 'UILayoutGrid', {
        Columns = 1,
        Rows = 1,
        DefaultMargin = "0",
        Margin = margins.none or '0,0,0,0',
        Anchors = anchors
    })

    local rowCount = math.max(1, #config.rows)
    local contentGrid, _, contentColumns = Core.createUIObject(sectionGrid, 'UILayoutGrid', {
        Columns = 3,
        Rows = rowCount,
        DefaultMargin = "0",
        Margin = margins.row or '10,0,10,0',
        Anchors = '0,0,0,0'
    })
    for row = 1, rowCount do
        contentGrid[1][row].SizePolicy, contentGrid[1][row].Size = 'Stretch', 1
    end
    contentColumns[1].SizePolicy, contentColumns[1].Size = 'Stretch', 1
    contentColumns[2].SizePolicy, contentColumns[2].Size = 'Stretch', 1
    contentColumns[3].SizePolicy, contentColumns[3].Size = 'Fixed', sizes.sideButtonWidth or 100

    for rowIndex, row in ipairs(config.rows) do
        Builders.addValueFadeControl(ctx, contentGrid, row.left, string.format('0,%d', rowIndex - 1))
        Builders.addValueFadeControl(ctx, contentGrid, row.right, string.format('1,%d', rowIndex - 1))
        Builders.addActionButton(ctx, contentGrid, {
            Text = row.buttonText or (labels.swap or "Swap"),
            Clicked = row.clicked,
        }, string.format('2,%d', rowIndex - 1))
    end

    return sectionGrid
end

local function buildResponsiveDimensionTab(ctx, i, dim)
    local colors = getColorsState()
    local ui, textures, labels, margins, sizes = getUIState()
    local tabName = 'value' .. i
    local bottomSectionHeight = sizes.bottomSectionHeight or DEFAULT_BOTTOM_SECTION_HEIGHT
    local grid = Core.createUIObject(ctx.dialog_container, 'UILayoutGrid', {
        DefaultMargin = "0",
        Margin = margins.section or '10,10,10,10',
        Rows = 4,
        Columns = 1,
        Name = tabName,
        Anchors = '0,0,1,1',
        Visible = (i == 1)
    })
    ctx.dimensionViews = ctx.dimensionViews or {}
    ctx.dimensionViews[dim] = grid

    grid[1][1].SizePolicy, grid[1][1].Size = 'Fixed', sizes.tabHeaderHeight or 42
    grid[1][2].SizePolicy, grid[1][2].Size = 'Stretch', 8
    grid[1][3].SizePolicy, grid[1][3].Size = 'Fixed', bottomSectionHeight * 2
    grid[1][4].SizePolicy, grid[1][4].Size = 'Fixed', bottomSectionHeight

    local headerText
    if ctx.isSelectionMode then
        headerText = string.format(labels.selectionHeader or "Selection (%s)", dim)
    elseif ctx.isRecipeMode then
        headerText = string.format(labels.recipeHeader or "%s (%s)", ctx.displayTargetName or ctx.matricksItem, dim)
    else
        headerText = string.format(labels.poolHeader or "MAtrick: %s (%s)", ctx.displayTargetName or ctx.matricksItem, dim)
    end
    Core.createUIObject(grid, 'Button', {
        Text = headerText,
        Texture = textures.button or 'corner15',
        Font = ui.font or "Medium20",
        Margin = margins.header or '15,5,15,0',
        Anchors = '0,0,0,0',
        Backcolor = ctx.isSelectionMode and colors.red or colors.green,
        Clicked = "HeaderClicked" .. dim,
        Focus = 'Never',
        PluginComponent = ctx.myHandle
    })

    local contentArea = Core.createUIObject(grid, 'UILayoutGrid', {
        DefaultMargin = "0",
        Margin = margins.none or '0,0,0,0',
        Rows = 8,
        Columns = 1,
        Anchors = '0,1,0,1'
    })
    for row = 1, 8 do
        contentArea[1][row].SizePolicy, contentArea[1][row].Size = 'Stretch', 1
    end

    local gridSection = buildGridSection(ctx, contentArea, dim, '0,0,0,3')
    registerSectionRef(ctx, tabName, 'grid', gridSection, contentArea, { 1, 2, 3, 4 }, 'Stretch', 1)

    local fadeSection = buildRangeSection(ctx, contentArea, dim, '0,4,0,4', {
        rows = {
            {
                left = { Text = dim .. ' Fade From', Property = 'fadefrom' .. dim },
                right = { Text = dim .. ' Fade To', Property = 'fadeto' .. dim },
                clicked = "SwapFade" .. dim,
            },
        }
    })
    registerSectionRef(ctx, tabName, 'fade', fadeSection, contentArea, 5, 'Stretch', 1)

    local delaySection = buildRangeSection(ctx, contentArea, dim, '0,5,0,5', {
        rows = {
            {
                left = { Text = dim .. ' Delay From', Property = 'delayfrom' .. dim },
                right = { Text = dim .. ' Delay To', Property = 'delayto' .. dim },
                clicked = "SwapDelay" .. dim,
            },
        }
    })
    registerSectionRef(ctx, tabName, 'delay', delaySection, contentArea, 6, 'Stretch', 1)

    local speedSection = buildRangeSection(ctx, contentArea, dim, '0,6,0,6', {
        rows = {
            {
                left = { Text = dim .. ' Speed From', Property = 'speedfrom' .. dim },
                right = { Text = dim .. ' Speed To', Property = 'speedto' .. dim },
                clicked = "SwapSpeed" .. dim,
            },
        }
    })
    registerSectionRef(ctx, tabName, 'speed', speedSection, contentArea, 7, 'Stretch', 1)

    local phaseSection = buildRangeSection(ctx, contentArea, dim, '0,7,0,7', {
        rows = {
            {
                left = { Text = dim .. ' Phase From', Property = 'phasefrom' .. dim, Forcefastfade = 'Yes' },
                right = { Text = dim .. ' Phase To', Property = 'phaseto' .. dim, Forcefastfade = 'Yes' },
                clicked = "SwapPhase" .. dim,
            },
        }
    })
    registerSectionRef(ctx, tabName, 'phase', phaseSection, contentArea, 8, 'Stretch', 1)

    local presetSection = buildPresetSection(ctx, grid)
    presetSection.Anchors = '0,2,0,2'
    registerSectionRef(ctx, tabName, 'presets', presetSection, grid, 3, 'Fixed', bottomSectionHeight * 2)

    local bottomSection = Core.createUIObject(grid, 'UILayoutGrid', {
        Columns = 1,
        Rows = 1,
        DefaultMargin = "0",
        Margin = margins.none or '0,0,0,0',
        Anchors = '0,3,0,3'
    })
    buildBottomButtons(ctx, bottomSection)

    for _, sectionKey in ipairs(Core.getSectionKeys()) do
        Builders.applySectionVisibility(ctx, sectionKey, Core.isSectionVisible(ctx.sectionVisibility, sectionKey))
    end
end

function Builders.buildDimensionTab(ctx, i, dim)
    buildResponsiveDimensionTab(ctx, i, dim)
end

function Builders.selectDimension(ctx, selectedDim)
    if not ctx or not selectedDim then
        return
    end

    local dimensionsList = getDimensionsList()
    ctx.selectedDimension = selectedDim
    for index, dim in ipairs(dimensionsList) do
        local view = ctx.dimensionViews and ctx.dimensionViews[dim]
        if view then
            view.Visible = (dim == selectedDim)
        end

        local button = ctx.dimensionTabButtons and ctx.dimensionTabButtons[dim]
        if button then
            local texture, backcolor, textcolor = getDimensionTabAppearance(selectedDim, dim, index)
            button.Texture = texture
            Core.setBackcolor(button, backcolor)
            Core.setTextcolor(button, textcolor)
        end
    end
    Core.updatePresetButtons(ctx.screenOverlay)
end

function Builders.initializeTabs(ctx, tabGrid)
    local dimensionsList = getDimensionsList()
    if tabGrid and tabGrid.WaitInit then
        tabGrid:WaitInit()
    end
    Builders.selectDimension(ctx, dimensionsList[1])
end

return function()
    return Builders
end
