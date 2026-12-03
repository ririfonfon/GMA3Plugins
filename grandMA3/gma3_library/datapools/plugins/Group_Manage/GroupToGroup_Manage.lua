--[[
Releases:
* 2.5.1.1

Version:
* 0.0.0.2

Created by Richard Fontaine "RIRI", July 2026.
--]]

function GroupToGroup_Manage_lua(gid, grp, mode)
    CmdIndirectWait('Preview Toggle')
    CmdIndirectWait('Group ' .. gid)
    -- CmdIndirectWait("Grid 'Linearize' 'Numerical'")
    if mode == 1 then
        CmdIndirectWait('Store Group ' .. grp .. '/Overwrite')
    else
        CmdIndirectWait('Store Group ' .. grp .. '/Remove')
    end
    CmdIndirectWait('Preview Toggle')
end
