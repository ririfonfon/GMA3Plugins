local myHandle = select(4, ...)

local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM
MM.ui = MM.ui or {}
MM.lib = MM.lib or {}

local UI = MM.ui.window or {}
MM.ui.window = UI

local Core = MM.lib.core
local Actions = MM.ui.actions
local Builders = MM.ui.builders
local Handlers = MM.ui.handlers

local function openDialog()
    -- A previous window closed via Escape never reached clearOverlay; drop its recipe binding first.
    Core.releaseRecipeBinding()

    local matricksItem = Core.getCurrentTargetSpec()
    local target, isSelectionMode, normalizedSpec, targetError, targets = Core.resolveTargetSpec(matricksItem)
    local tabContentsName = Core.getUIName('tabContents', 'tab_contents')

    if not target then
        ErrEcho(targetError or Core.formatTargetResolveError(matricksItem))
        return
    end

    local display, screenOverlay = Core.getDisplayAndOverlay()
    if not screenOverlay then return end

    local isRecipeMode = Core.isRecipeTargetSpec(normalizedSpec)
    local bindTarget = target
    if isRecipeMode then
        bindTarget = Core.bindRecipeTargets(targets) or target
    end

    Core.loadPresetsFromUserVars()
    local initialSnapshots = Core.captureInitialSnapshots(targets)

    if Time then
        math.randomseed(math.floor(Time() * 1000))
    end

    local activeHandle = (Handlers.getComponentHandle and Handlers.getComponentHandle()) or myHandle
    if IsObjectValid and not IsObjectValid(activeHandle) then
        ErrEcho("Matricks Modifier: stale plugin handle (another copy was deleted). Run ReloadAllPlugins.")
        return
    end

    local displayTargetName = isSelectionMode and normalizedSpec or Core.getTargetDisplayName(target, normalizedSpec, targets)
    local ctx = Actions.buildDialogContext(activeHandle, normalizedSpec, displayTargetName, isSelectionMode, target, display, screenOverlay)
    ctx.targets = targets
    ctx.bindTarget = bindTarget
    ctx.isRecipeMode = isRecipeMode
    ctx.initialSnapshots = initialSnapshots
    ctx.reopenDialog = openDialog
    ctx.refreshFadeControls = Builders.refreshFadeControls
    ctx.applySectionVisibility = Builders.applySectionVisibility
    ctx.applySectionControlsVisibility = Builders.applySectionControlsVisibility

    Builders.buildDialogShell(ctx)
    local dimensionTabGrid = Builders.buildLeftColumn(ctx)
    ctx.dialog_container = Core.createUIObject(ctx.dlg_frame, 'DialogContainer', {
        Name = tabContentsName,
        Anchors = '1,0,1,0'
    })
    ctx.swapValues = Builders.buildSwapValues(ctx)

    Handlers.registerDimensionHandlers(ctx)
    for i, dim in ipairs(Core.getDimensions() or {}) do
        Builders.buildDimensionTab(ctx, i, dim)
    end

    Builders.initializeTabs(ctx, dimensionTabGrid) -- also paints the preset buttons
    Handlers.registerPresetHandlers(ctx)
    Handlers.registerGeneralHandlers(ctx)
end

UI.open = openDialog

return function()
    return UI
end
