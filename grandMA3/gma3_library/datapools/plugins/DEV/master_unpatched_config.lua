
return function()
    for i = 1, 2887 do
        local SeqObject = Root().ShowData.DataPools[10].Sequences
        local Seq = SeqObject[i]
        if Seq ~= nil then
            if Seq.Name ~= nil then
                local texte = Seq.Tags
                local resultats = {}
                -- Extrait tout ce qui se trouve entre les virgules et les deux-points
                for item in string.gmatch(texte, "([^,:]+):[^,]+") do
                    table.insert(resultats, item)
                end
                for _, valeur in ipairs(resultats) do
                    CmdIndirectWait("Assign Off Tag '" .. valeur .. "' at " .. Seq)
                end
                CmdIndirect('delete DataPool 10 Sequence ' .. Seq.No .. ' Cue 1 Thru 2 / NC')
                local off = Seq['OffCue'][1]
                off.command = ''
            end
        end
    end
end
