local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM
MM.ui = MM.ui or {}
MM.lib = MM.lib or {}

local Actions = MM.ui.actions or {}
MM.ui.actions = Actions

local Core = MM.lib.core

local function getActionState()
    local colors = Core.getColors() or {}
    local ui = Core.getUIConfig() or {}
    return colors, ui.labels or {}, ui.names or {}
end

function Actions.getPresetMode(ctx)
    return ctx.presetMode
end

function Actions.setPresetMode(ctx, mode)
    ctx.presetMode = mode
end

function Actions.nextPresetMode(ctx)
    local mode = Actions.getPresetMode(ctx)
    if mode == nil then
        return 'store'
    elseif mode == 'store' then
        return 'name'
    elseif mode == 'name' then
        return 'clear'
    end
    return nil
end

local function closeDialogHandle(dialog)
    if not dialog then
        return false
    end
    local closed = false
    pcall(function()
        if dialog.Close then
            dialog:Close(true)
            closed = true
        end
    end)
    return closed
end

function Actions.clearOverlay(ctx)
    if not ctx then
        return
    end
    Core.releaseRecipeBinding()
    ctx.isClosing = true

    if closeDialogHandle(ctx.dialog) then
        ctx.dialog = nil
        return
    end

    local dialog = nil
    pcall(function()
        if ctx.screenOverlay and ctx.screenOverlay.FindRecursive then
            dialog = ctx.screenOverlay:FindRecursive(Core.getUIName('window', 'MAtricksModifierWindow'), 'BaseInput')
        end
    end)
    if closeDialogHandle(dialog) then
        ctx.dialog = nil
    end
end

local function buildReopenPluginCommand(ctx)
    local args = {}
    local targetSpec = (ctx and ctx.matricksItem) or Core.getCurrentTargetSpec()
    if targetSpec and tostring(targetSpec) ~= "" then
        args[#args + 1] = tostring(targetSpec)
    end

    local pluginRef = 'Plugin "Matricks Modifier"'
    local parent = ctx and ctx.myHandle and ctx.myHandle.Parent and ctx.myHandle:Parent()
    if parent and parent.ToAddr then
        local ok, addr = pcall(parent.ToAddr, parent)
        if ok and addr and tostring(addr) ~= "" then
            pluginRef = tostring(addr)
        end
    end

    if #args == 0 then
        return 'Call ' .. pluginRef
    end
    return string.format('Call %s "%s"', pluginRef, table.concat(args, ","))
end

function Actions.reopenDialogSafely(ctx)
    local reopenCommand = buildReopenPluginCommand(ctx)
    if CmdIndirect then
        local ok = pcall(function()
            CmdIndirect(reopenCommand)
        end)
        if ok then
            return
        end
    end
    if Cmd then
        local ok = pcall(function()
            Cmd(reopenCommand)
        end)
        if ok then
            return
        end
    end
    if ctx and ctx.reopenDialog then
        ctx.reopenDialog()
    end
end

function Actions.refreshPresetButtons(ctx)
    Core.updatePresetButtons(ctx.screenOverlay)
end

function Actions.handleSectionVisibilityToggle(ctx, sectionKey, caller)
    if not ctx or not sectionKey then
        return
    end
    ctx.sectionVisibility = ctx.sectionVisibility or {}
    local nextState = not Core.isSectionVisible(ctx.sectionVisibility, sectionKey)
    ctx.sectionVisibility[sectionKey] = nextState
    Core.setSectionVisibility(sectionKey, nextState)
    if ctx.applySectionVisibility then
        ctx.applySectionVisibility(ctx, sectionKey, nextState)
    end
end

function Actions.handleHeaderClick(ctx)
    if not ctx then
        return
    end
    ctx.sectionControlsVisible = not ctx.sectionControlsVisible
    if ctx.applySectionControlsVisibility then
        ctx.applySectionControlsVisibility(ctx, ctx.sectionControlsVisible)
    end
end

function Actions.setStoreButtonAppearance(ctx, text, color)
    local buttons = ctx and ctx.storeButtons
    if type(buttons) == 'table' and #buttons > 0 then
        for _, btn in ipairs(buttons) do
            if btn then
                btn.Text = text
                Core.setBackcolor(btn, color)
            end
        end
        return
    end
    if not ctx or not ctx.storeButton then return end
    ctx.storeButton.Text = text
    Core.setBackcolor(ctx.storeButton, color)
end

function Actions.currentStoreButtonLabel(ctx)
    local _, labels = getActionState()
    local mode = Actions.getPresetMode(ctx)
    if mode == 'store' then
        return labels.store
    end
    if mode == 'name' then
        return labels.namePreset
    end
    if mode == 'clear' then
        return labels.clearPreset
    end
    return labels.store
end

function Actions.syncStoreButton(ctx)
    local colors = Core.getColors() or {}
    local mode = Actions.getPresetMode(ctx)
    local color = colors.darkgrey
    if mode == 'store' or mode == 'name' then
        color = colors.green
    elseif mode == 'clear' then
        color = colors.red
    end
    Actions.setStoreButtonAppearance(ctx, Actions.currentStoreButtonLabel(ctx), color)
end

function Actions.finishPresetAction(ctx, shouldRefresh)
    Actions.setPresetMode(ctx, nil)
    Actions.syncStoreButton(ctx)
    if shouldRefresh then
        Actions.refreshPresetButtons(ctx)
    end
end

function Actions.setFadeSeconds(ctx, value)
    ctx.fadeSeconds = math.min(30.0, math.max(0.0, tonumber(value) or 0.0))
    SetVar(UserVars(), 'MatricksFadeSeconds', tostring(ctx.fadeSeconds))
    if ctx.refreshFadeControls then
        ctx.refreshFadeControls(ctx)
    end
end

function Actions.promptPresetSlotCount()
    local _, labels = getActionState()
    local before = Core.getPresetCount()
    local current = tostring(before)
    local value = TextInput and TextInput(labels.presetSlotsPrompt or 'Preset slots', current) or current
    if not value then
        return nil, before
    end

    local num = tonumber(value)
    if not num then
        return nil, before
    end

    return math.max(1, math.floor(num)), before
end

function Actions.promptPresetName(slot)
    local _, labels = getActionState()
    local current = GetVar(UserVars(), 'MatricksPresetName' .. slot) or ''
    local newName = TextInput and TextInput(labels.presetNamePrompt or 'Preset Name', current) or current
    if newName == nil then
        return nil
    end
    return tostring(newName)
end

function Actions.runWithUndo(label, fn)
    local undo = CreateUndo and CreateUndo(label) or nil
    fn()
    if undo and CloseUndo then
        CloseUndo(undo)
    end
end

function Actions.handlePresetSlotCountButtonClick(ctx)
    local num, before = Actions.promptPresetSlotCount()
    if not num or num == before then
        return
    end

    SetVar(UserVars(), 'MatricksPresetSlots', tostring(num))
    Actions.clearOverlay(ctx)
    Actions.reopenDialogSafely(ctx)
end

function Actions.handleStoreButtonClick(ctx, caller)
    ctx.storeButton = caller
    Actions.setPresetMode(ctx, Actions.nextPresetMode(ctx))
    Actions.syncStoreButton(ctx)
end

function Actions.handlePresetClick(ctx, slot)
    local mode = Actions.getPresetMode(ctx)

    if mode == 'clear' then
        Core.clearPreset(slot)
        Actions.finishPresetAction(ctx, true)
        return
    end

    if mode == 'name' then
        local newName = Actions.promptPresetName(slot)
        if newName ~= nil then
            SetVar(UserVars(), 'MatricksPresetName' .. slot, newName)
            Actions.finishPresetAction(ctx, true)
        end
        return
    end

    if mode == 'store' then
        Core.storePreset(slot, ctx.target)
        Actions.finishPresetAction(ctx, true)
        return
    end

    Actions.runWithUndo('MAtricks Modifier', function()
        Core.recallPreset(slot, ctx)
    end)
end

function Actions.buildDialogContext(myHandle, matricksItem, displayTargetName, isSelectionMode, target, display, screenOverlay)
    local ui = Core.getUIConfig() or {}
    local sizes = ui.sizes or {}
    local displayWidth = tonumber(display and display.W) or 1000
    local displayHeight = tonumber(display and display.H) or 800
    local dialogWidthScale = tonumber(sizes.dialogWidthScale) or 0.7
    local dialogHeightScale = tonumber(sizes.dialogHeightScale) or 0.95
    return {
        myHandle = myHandle,
        matricksItem = matricksItem,
        displayTargetName = displayTargetName,
        isSelectionMode = isSelectionMode,
        target = target,
        targets = { target },
        bindTarget = target,
        isRecipeMode = false,
        initialSnapshots = {},
        screenOverlay = screenOverlay,
        sectionVisibility = Core.getSectionVisibilityState(),
        sectionRefs = {},
        sectionToggleRefs = {},
        sectionControlsVisible = false,
        dialogWidth = math.floor(displayWidth * dialogWidthScale),
        dialogHeight = math.floor(displayHeight * dialogHeightScale),
        fadeEnabled = (tonumber(GetVar(UserVars(), 'MatricksFadeEnabled') or '1') or 1) ~= 0,
        fadeSeconds = tonumber(GetVar(UserVars(), 'MatricksFadeSeconds') or '3') or 3,
        presetMode = nil,
        storeButton = nil,
    }
end

return function()
    return Actions
end
