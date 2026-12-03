local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM

MM.lib = MM.lib or {}
MM.ui = MM.ui or {}
MM.data = MM.data or {}
MM.cache = MM.cache or {}
MM.state = MM.state or {}
MM.cache.presets = MM.cache.presets or {}

-- UI color slots by name (Color Theme > UI Colors). Names are stable across MA versions and follow
-- the user's color theme; numeric "x.y" indices shift whenever MA adds a slot.
MM.data.colors = {
    red = "Button.BackgroundClear",
    green = "MAtricks.BackgroundActive",
    grey = "Global.BackgroundSelected",
    darkgrey = "Button.Background",
    presetUnused = "Global.BackgroundSelectedInverted",
    black = "Global.Darkened",
    white = "Button.Text",
    yellow = "Global.Selected"
}

MM.data.dimensionsList = { 'X', 'Y', 'Z' }
MM.data.scalarSuffixes = { 'block', 'shuffle', 'group', 'shift', 'wings', 'width' }
MM.data.rangeProps = { 'fade', 'delay', 'phase', 'speed' }
MM.data.defaultPresetCount = 6
MM.data.presetStorageSweep = 32
MM.data.ui = {
    textures = {
        button = "corner15",
        title = "corner1",
        titleBar = "corner2",
        tabButton = "small_corner15",
        tabButtonTop = "small_corner3",
        tabButtonBottom = "small_corner12",
    },
    font = "Medium20",
    names = {
        window = "MAtricksModifierWindow",
        frame = "dlg_frame",
        tabs = "my_tabs",
        tabContents = "tab_contents",
        fadeToggle = "FadeToggleBtn",
        fadeTime = "FadeTimeLabel",
        presetGrid = "PresetGrid",
        sectionToggleRow = "SectionToggleRow",
    },
    margins = {
        none = "0,0,0,0",
        control = "5,5,5,5",
        sectionToggleRow = "8,0,8,0",
        sectionToggleButton = "3,5,3,5",
        section = "10,10,10,10",
        row = "10,0,10,0",
        header = "15,2,15,5",
    },
    labels = {
        title = "MAtricks Modifier",
        invertStyle = "Invert Style",
        transform = "Transform",
        fadeOn = "Fade\nPhase: On",
        fadeOff = "Fade\nPhase: Off",
        fadeTime = "Time: %.2fs",
        fadeDown = "-0.5s",
        fadeUp = "+0.5s",
        randomShuffle = "Random\nShuffle",
        noShuffle = "No\nShuffle",
        swap = "Swap",
        ok = "Ok",
        reset = "Reset",
        restore = "Restore",
        clearOn = "Clear On",
        clearOff = "Clear Off",
        store = "Store",
        namePreset = "Name Preset",
        clearPreset = "Clear Preset",
        presetSlotsPrompt = "Preset slots",
        presetNamePrompt = "Preset Name",
        clearAllTitle = "Matricks Modifier",
        clearAllMessage = "Delete all saved Matricks Modifier presets, preset names and settings?",
        clearAllYes = "Delete",
        clearAllNo = "Cancel",
        selectionHeader = "Selection (%s)",
        poolHeader = "MAtrick: %s (%s)",
        recipeHeader = "%s (%s)",
        presetSlotsButton = "Presets %d",
        sectionPresets = "Presets",
        sectionGrid = "Grid",
        sectionFade = "Fade",
        sectionPhase = "Phase",
        sectionDelay = "Delay",
        sectionSpeed = "Speed",
    },
    sizes = {
        titleRow = 46,
        sectionToggleRow = 48,
        closeColumn = "50",
        frameColumns = { 16, 84 },
        dialogWidthScale = 0.7,
        dialogHeightScale = 0.95,
        leftColumnRows = { "Stretch:3", 12, "Stretch", "Stretch", 10, "Stretch", "Stretch", "Stretch" },
        tabHeaderHeight = 42,
        sideButtonWidth = 100,
        bottomSectionHeight = 55,
    },
}

return function()
    return MM
end
