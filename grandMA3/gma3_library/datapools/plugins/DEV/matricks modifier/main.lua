local MM = _G.MatricksModifier or {}
_G.MatricksModifier = MM
MM.ui = MM.ui or {}
MM.lib = MM.lib or {}

local function main(display_handle, argument)
    if not MM.ui.window or not MM.ui.window.open then
        ErrEcho("Matricks Modifier: missing UI component (MM.ui.window.open)")
        return
    end
    if not MM.lib.core or not MM.lib.core.setCurrentTargetSpec then
        ErrEcho("Matricks Modifier: missing core component (MM.lib.core.setCurrentTargetSpec)")
        return
    end

    if MM.lib.core.isClearAllCommand and MM.lib.core.isClearAllCommand(argument) then
        local ui = MM.lib.core.getUIConfig and MM.lib.core.getUIConfig() or {}
        local labels = ui.labels or {}
        local confirmed = true
        if MessageBox then
            local res = MessageBox({
                title = labels.clearAllTitle or "Matricks Modifier",
                message = labels.clearAllMessage or "Delete all saved Matricks Modifier presets, preset names and settings?",
                commands = {
                    { value = 1, name = labels.clearAllYes or "Delete" },
                    { value = 0, name = labels.clearAllNo or "Cancel" },
                }
            })
            confirmed = res and res.result == 1
        end

        if confirmed and MM.lib.core.clearAllSavedState then
            MM.lib.core.clearAllSavedState()
        end
        return
    end

    MM.lib.core.setCurrentTargetSpec(argument)
    MM.ui.window.open()
end

return main