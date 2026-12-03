return function()
    local mode = 1
    local grp = 107
    local Grid_Ref = DataPool().Groups[1000].selectiondata
    local Grp_cible = DataPool().Groups[grp].selectiondata
    local fixd, fidx, fidy, fidz,full_id
    local cible = {}
    CmdIndirectWait('Blind On')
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
        -- Echo('full_id ' .. full_id)
        if fixcib and fixcib.fixture then
            -- Echo('fixtures ' .. fixcib.fixture.fid)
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

    Cmd('Store Group ' .. grp .. '/Overwrite')

    CmdIndirectWait('Clear All')
    CmdIndirectWait('Blind Off')
end




-- cmd seq master
-- return function()
--     local Group, Pool, Seq_S, Seq_E
--     -- create inputs:
--     local inputs = {
--         { name = "Pool",      value = "3", whiteFilter = "0123456789" },
--         { name = "Group",     value = "",  whiteFilter = "0123456789" },
--         { name = "Seq_start", value = "",  whiteFilter = "0123456789" },
--         { name = "Seq_end",   value = "",  whiteFilter = "0123456789" }
--     }

--     -- open messagebox:
--     local resultTable =
--         MessageBox(
--             {
--                 title = "cmd manage group",
--                 message = "cmd manage group",
--                 message_align_h = Enums.AlignmentH.Left,
--                 message_align_v = Enums.AlignmentV.Top,
--                 commands = { { value = 1, name = "Ok" }, { value = 0, name = "Cancel" } },
--                 inputs = inputs,
--                 backColor = "Global.Default",
--                 icon = "logo_small",
--                 titleTextColor = "Global.AlertText",
--                 messageTextColor = "Global.Text",
--                 autoCloseOnInput = true
--             }
--         )

--     -- print results:
--     for k, v in pairs(resultTable.inputs) do
--         -- Printf("Input '%s' = '%s'", k, v)
--         if k == 'Group' then
--             Group = v
--         elseif k == 'Pool' then
--             Pool = v
--         elseif k == 'Seq_start' then
--             Seq_S = v
--         elseif k == 'Seq_end' then
--             Seq_E = v
--         end
--     end
--     Pool = tonumber(Pool)
--     Seq_S = tonumber(Seq_S)
--     Seq_E = tonumber(Seq_E)

--     -- for i = Seq_S, Seq_E do
--     --     local SeqObject = Root().ShowData.DataPools[Pool].Sequences
--     --     local Seq = SeqObject[i]
--     --     if Seq ~= nil then
--     --         local id = string.match(Seq.Name, "%d+")
--     --         Seq[3][1].command = "Lua'Group_Manage_lua(" .. id .. ',' .. Group .. ",1)"
--     --         Seq[4][1].command = "Lua'Group_Manage_lua(" .. id .. ',' .. Group .. ",0)"
--     --         local off = Seq['OffCue'][1]
--     --         off.command = "Lua'Group_Manage_lua(" .. id .. ',' .. Group .. ",0)"
--     --     end
--     -- end

--     -- for i = Seq_S, Seq_E do
--     --     local SeqObject = Root().ShowData.DataPools[Pool].Sequences
--     --     local Seq = SeqObject[i]
--     --     if Seq ~= nil then
--     --         local id = string.match(Seq.Name, "%d+")
--     --         Seq[3][1].command = "Lua'Group_Manage_lua(" .. id .. '.1,' .. Group .. ",1)"
--     --         Seq[4][1].command = "Lua'Group_Manage_lua(" .. id .. '.1,' .. Group .. ",0)"
--     --         local off = Seq['OffCue'][1]
--     --         off.command = "Lua'Group_Manage_lua(" .. id .. '.1,' .. Group .. ",0)"
--     --     end
--     -- end

--     for i = Seq_S, Seq_E do
--         local SeqObject = Root().ShowData.DataPools[Pool].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             local id = string.match(Seq.Name, "%d+")
--             Seq[3][1].command = "Lua'Group_Manage_lua(" .. id .. '.2,' .. Group .. ",1)"
--             Seq[4][1].command = "Lua'Group_Manage_lua(" .. id .. '.2,' .. Group .. ",0)"
--             local off = Seq['OffCue'][1]
--             off.command = "Lua'Group_Manage_lua(" .. id .. '.2,' .. Group .. ",0)"
--         end
--     end
-- end
-- return function()
--     for i = 89, 95 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             Seq[3][1].Appearance = 232
--         end
--     end
-- end
-- return function()
--     for i = 1, 95 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             local id = string.match(Seq.Name, "%d+")
--             Seq[3][1].command = "Lua'Layout_Manage_id_lua(".. id..",0)"
--             Seq[4][1].command = "Lua'Layout_Manage_id_lua(".. id..",1)"
--             local off = Seq['OffCue'][1]
--             off.command = "Lua'Layout_Manage_id_lua(".. id..",0)"
--         end
--     end
-- end
-- return function()
--     local id_search = "id_201"
--     for i = 1053, 1080 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 if Seq.Note == id_search then
--                     Echo(Seq.Name)
--                     CmdIndirectWait('Copy DataPool 9 Sequence ' .. Seq.No .. ' At DataPool 3 Sequence ' .. Seq.No .. ' /NC')
--                 end
--             end
--         end
--     end
-- end

-- -- clear cmd
-- return function()
--     for i = 1, 2887 do
--         local SeqObject = Root().ShowData.DataPools[10].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             Seq[3][1].command = ''
--             Seq[4][1].command = ''
--             local off = Seq['OffCue'][1]
--             off.command = ''
--         end
--     end
-- end

-- del cue 1 & 2 clear off cmd
-- return function()
--     for i = 1827, 1874 do
--         local SeqObject = Root().ShowData.DataPools[10].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 Echo(Seq.Name)
--                 CmdIndirect('delete DataPool 10 Sequence ' .. Seq.No .. ' Cue 1 Thru 2 / NC')
--                 local off = Seq['OffCue'][1]
--                 off.command = ''
--             end
--         end
--     end
-- end

-- -- OFF TAG
-- return function()
--     for i = 1890, 1937 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 Echo(Seq.Name)
--                 -- Echo(Seq.Tags)

--                 local texte = Seq.Tags
--                 local resultats = {}

--                 -- Extrait tout ce qui se trouve entre les virgules et les deux-points
--                 for item in string.gmatch(texte, "([^,:]+):[^,]+") do
--                     table.insert(resultats, item)
--                 end

--                 -- Affichage pour vérifier le résultat
--                 for _, valeur in ipairs(resultats) do
--                     Echo("extract " .. valeur)
--                     CmdIndirectWait("Assign Off Tag '" .. valeur .. "' at " .. Seq)
--                 end
--             end
--         end
--     end
-- end

-- return function()
--     for i = 2001, 2458 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 Echo(Seq.Name)
--                 local New_Name = Seq.Name:gsub("(%w+) (%d+) (%w+) (%d+)", "%1_%2_%3%4")
--                 Echo(New_Name)

--                 local prefixe, numero = Seq.Name:match("^(%a+)%s+(%d+)")
--                 local New_Note = prefixe .. "_" .. numero
--                 Echo(New_Note)
--                 Seq.Name = New_Name
--                 Seq.Note = New_Note
--             end
--         end
--     end
-- end
-- return function()
--     for i = 2535, 2887 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 Echo(Seq.Name)
--                 -- local New_Name = Seq.Name:gsub("^(%w+)%s+(%d+):(%d+)%s+(%w+)%s+(%d+)$", "%1_%2#%3_%4%5")
--                 -- Echo(New_Name)

--                 -- local part1, part2 = string.match(Seq.Name, "id%s+(%d+):(%d+)")
--                 -- local New_Note = "id_" .. part1 .. "#" .. part2

--                 local avant_diese = Seq.Name:match("([^#]+)")
--                 local New_Note = avant_diese:gsub(" ", "_")
--                 Echo(New_Note)
--                 -- Seq.Name = New_Name
--                 Seq.Note = New_Note
--             end
--         end
--     end
-- end
-- return function()
--     for i = 2001, 2001 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 Echo(Seq.Name)
--                 -- On capture : 1 lettre (%a), 1 nombre (%d+), le mot "id" et le dernier nombre (%d+)
--                 local lettre, num1, id_texte, num2 = Seq.Name:match("(%a)%s+(%d+)%s+(%a+)%s+(%d+)")
--                 -- On réassemble le tout dans le bon ordre
--                 local New_Name = id_texte .. "_" .. num2 .. "_" .. lettre .. num1
--                 Echo(New_Name)
--                 local New_Note = id_texte .. "_" .. num2
--                 Echo(New_Note)
--                 -- Seq.Name = New_Name
--                 -- Seq.Note = New_Note
--             end
--         end
--     end
-- end
-- return function()
--     for i = 68, 160 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Name ~= nil then
--                 Echo(Seq.Name)
--                 local New_Name = string.gsub(Seq.Name,"(%w+)%s*(%w+)", "%2 %1")
--                 New_Name = string.gsub(New_Name," ", "_")
--                 New_Name = "id_".. New_Name
--                 Echo(New_Name)
--                 local New_Note = string.gsub(Seq.Name,"(%w+)%s*(%w+)", "%2")
--                 New_Note = "id_".. New_Note
--                 Echo(New_Note)
--                 Seq.Name = New_Name
--                 Seq.Note = New_Note
--             end
--         end
--     end
-- end
-- return function()
--     for i = 612, 625 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             if Seq.Note ~= nil then
--                 if Seq.Note == 'id 109' then
--                     Echo(Seq.Note)
--                     CmdIndirectWait("Assign Off Tag 113 at " .. Seq)
--                     -- CmdIndirectWait("Assign Off Tag 'DIM 2' at " .. Seq)
--                     Echo(Seq.Tags)
--                 end
--             end
--         end
--     end
-- end

-- return function()
--     for i = 1023, 2887 do
--         local SeqObject = Root().ShowData.DataPools[3].Sequences
--         local Seq = SeqObject[i]
--         if Seq ~= nil then
--             local cmd = Seq[4][1].command
--             local off = Seq['OffCue'][1]
--             off.command = string.format(cmd)
--         end
--     end
-- end

-- return function()
--     for key, value in ipairs(GetObjApiDescriptor()) do
--         if value[1] ~= nil then
--             Printf("Api " .. key .. " is " .. value[1])
--         end
--         if value[2] ~= nil then
--             Printf("Arguments: " .. value[2])
--         end
--         if value[3] ~= nil then
--             Printf("Returns: " .. value[3])
--         end
--         Printf(" ")
--     end
-- end
