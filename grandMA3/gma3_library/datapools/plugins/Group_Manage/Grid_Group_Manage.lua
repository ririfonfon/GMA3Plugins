--[[
Releases:
* 2.5.1.1

Version :
* 0.0.0.1

Created by Richard Fontaine "RIRI", Decembre 2026.
--]]

function Grid_Group_Manage_lua(grp_ref, grp_cible)
    local Grid_Ref = DataPool().Groups[grp_ref].selectiondata
    local Grp_cible = DataPool().Groups[grp_cible].selectiondata
    local fixd, fidx, fidy, fidz, full_id
    local cible = {}
    CmdIndirectWait('Blind On')
    CmdIndirectWait('Store Group 999/Overwrite')
    CmdIndirectWait('Clear')
    for i, cib in pairs(Grp_cible) do
        local fixcib = GetSubfixture(cib.sf_index)
        local levels = {}
        local current = fixcib
        while current and current:GetClass() ~= 'Fixture' do
            table.insert(levels, 1, current.index)
            current = current:Parent()
        end
        full_id = tostring(current.fid)
        for _, inst in ipairs(levels) do
            full_id = full_id .. "." .. tostring(inst)
        end
        if fixcib and fixcib.fixture then
            cible[i] = full_id
        end
    end
    for _, fid in pairs(cible) do
        for _, item in pairs(Grid_Ref) do
            local subfixture = GetSubfixture(item.sf_index)
            if subfixture and subfixture.fixture then
                fixd = subfixture.fixture.fid
            end
            if math.floor(fid) == fixd then
                fidx = item.grid.x
                fidy = item.grid.y
                fidz = item.grid.z
            end
        end
        Cmd(string.format("Grid %d/%d/%d", fidx, fidy, fidz))
        coroutine.yield(0.01)
        Cmd('fixture ' .. fid)
    end
    Cmd('Store Group ' .. grp_cible .. '/Overwrite')
    CmdIndirectWait('Clear')
    CmdIndirectWait('Group 999')
    CmdIndirectWait('Blind Off')
end
