local signalTable = select(3, ...)
local componentHandle = select(4, ...)

local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM
MM.ui = MM.ui or {}
MM.lib = MM.lib or {}

local Handlers = MM.ui.handlers or {}
MM.ui.handlers = Handlers

function Handlers.getComponentHandle()
    return componentHandle
end

local Core = MM.lib.core
local Actions = MM.ui.actions
local Builders = MM.ui.builders

local function getHandlerState()
    local ui = Core.getUIConfig() or {}
    return Core.getDimensions() or {}, ui.labels or {}
end

local function bindSignal(name, handler)
    signalTable[name] = handler
end

function Handlers.registerDimensionHandlers(ctx)
    local dimensionsList = Core.getDimensions() or {}
    for _, dim in ipairs(dimensionsList) do
        bindSignal("onRandomShuffleClicked" .. dim, function(caller)
            Core.writeProperty(ctx.targets, dim .. 'shuffle', math.random(9999))
        end)

        bindSignal("onNoShuffleClicked" .. dim, function(caller)
            Core.writeProperty(ctx.targets, dim .. 'shuffle', 0)
        end)

        for _, prop in ipairs({ 'Fade', 'Delay', 'Speed' }) do
            bindSignal("Swap" .. prop .. dim, function(caller)
                ctx.swapValues(dim, string.lower(prop), 0)
            end)
        end

        bindSignal("SwapPhase" .. dim, function(caller)
            local dur = (ctx.fadeEnabled and (ctx.fadeSeconds or 0)) or 0
            ctx.swapValues(dim, 'phase', dur)
        end)

        bindSignal("HeaderClicked" .. dim, function(caller)
            Actions.handleHeaderClick(ctx)
        end)
    end
end

function Handlers.registerPresetHandlers(ctx)
    bindSignal("StoreButtonClicked", function(caller)
        Actions.handleStoreButtonClick(ctx, caller)
    end)

    local presetCount = Core.getPresetCount()
    for j = 1, presetCount do
        bindSignal("PresetClicked" .. j, function(caller)
            Actions.handlePresetClick(ctx, j)
        end)
    end
end

function Handlers.registerGeneralHandlers(ctx)
    local dimensionsList, labels = getHandlerState()
    for _, sectionKey in ipairs(Core.getSectionKeys() or {}) do
        local signalName = Core.getSectionToggleSignalName(sectionKey)
        bindSignal(signalName, function(caller)
            Actions.handleSectionVisibilityToggle(ctx, sectionKey, caller)
        end)
    end

    bindSignal("PromptPresetSlotCount", function(caller)
        Actions.handlePresetSlotCountButtonClick(ctx)
    end)

    for _, dim in ipairs(dimensionsList) do
        bindSignal("SelectDimension" .. dim, function(caller)
            Builders.selectDimension(ctx, dim)
        end)
    end

    bindSignal("OkButtonClicked", function(caller)
        Actions.clearOverlay(ctx)
    end)

    bindSignal("ToggleFadeSwaps", function(caller)
        ctx.fadeEnabled = not ctx.fadeEnabled
        SetVar(UserVars(), 'MatricksFadeEnabled', ctx.fadeEnabled and '1' or '0')
        if ctx.refreshFadeControls then
            ctx.refreshFadeControls(ctx)
        end
    end)

    bindSignal("DecFadeTime", function(caller)
        Actions.setFadeSeconds(ctx, (ctx.fadeSeconds or 0) - 0.5)
    end)

    bindSignal("IncFadeTime", function(caller)
        Actions.setFadeSeconds(ctx, (ctx.fadeSeconds or 0) + 0.5)
    end)

    bindSignal("ToggleClearOnRecall", function(caller)
        local newState = not Core.getClearOnRecall()
        SetVar(UserVars(), 'MatricksClearOnRecall', newState and '1' or '0')
        local text = newState and (labels.clearOn or 'Clear On') or (labels.clearOff or 'Clear Off')
        local buttons = ctx.clearOnRecallButtons
        if type(buttons) ~= 'table' or #buttons == 0 then buttons = { caller } end
        for _, btn in ipairs(buttons) do
            btn.Text = text
        end
    end)

    bindSignal("ResetButtonClicked", function(caller)
        Actions.runWithUndo('MAtricks Modifier', function()
            Core.resetMatricks(ctx.matricksItem, ctx.isSelectionMode, ctx.targets)
            Core.writeProperty(ctx.targets, 'InvertStyle', 'Pan')
        end)
        Actions.refreshPresetButtons(ctx)
    end)

    bindSignal("RestoreButtonClicked", function(caller)
        if not ctx.target then return end

        Actions.runWithUndo('MAtricks Modifier', function()
            Core.restoreInitialValues(ctx)
        end)
        Actions.refreshPresetButtons(ctx)
    end)
end

return function()
    return Handlers
end
