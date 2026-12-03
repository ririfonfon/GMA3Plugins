return function()
    -- local Dump_Object = Root().ShowData.ShowSettings.MidiSettings:Children()
    -- local Dump_Object = Root().ShowData.ShowSettings.MidiSettings:Children()
    -- local Dump_Object = Root().StationSettings:Children()
    -- local Dump_Object = ShowData().OSCBase:Children()
    -- local Dump_Object = DataPool().Groups[1]:Children()
    local Dump_Object = DataPool().Groups[1].selectiondata


    for i, content in pairs(Dump_Object) do
        Echo(i)
        local subfixture = GetSubfixture(content.sf_index)
        if subfixture and subfixture.fixture then
            local fid = subfixture.fixture.fid
            Echo("Fixture ID : " .. tostring(fid))
        end
        -- Echo(content)
        if content.grid then
            -- for j, cont in pairs(content.grid) do
            --     Echo(j)
            -- Echo(j.Value)
            Echo('x = ' .. content.grid.x)
            Echo('y = ' .. content.grid.y)
            Echo('z = ' .. content.grid.z)
            -- end
        end
    end
    -- Dump_Object:Dump()
end
