-- detect foods that have on_use, and have a group containing "food", and itemname not containing "raw"
-- todo: There are duplicates for some reason in core.registered_items, using hash map to ensure unique entries
-- todo: Animalia eggs have food group, but aren't edible. tph_eating has custom is_edible function for handling cases
feast_foods_hash = {}
feast_foods = {}
core.register_on_mods_loaded(function()
    for item, def in pairs(core.registered_items) do
        if def.groups and def.on_use then            
            for groupname, val  in pairs(def.groups) do
                if groupname:match("food") and not def.description:match("Raw") then
                    if not feast_foods_hash[item] then
                        feast_foods_hash[item] = 1
                        feast_foods[#feast_foods + 1] = item
                    end
                end
            end
        end
    end
end)

-- todo: change this so food spawning only happens once / is controlled
-- stuck in ground, respawning?
core.register_on_joinplayer(function(player)
    core.after(0.1, function()
        local meta = player:get_meta()

        player:set_pos({x=0,y=-1,z=0})
        if (meta:get_int("feast_intiialized") == 1) then
            return
        end

        meta:set_int("feast_intiialized", 1)
        core.chat_send_player(player:get_player_name(), "Foods: "..#feast_foods)
        generate_food()
    end)	
end)

function generate_food()
    -- generate floor below player in world
    for i=-10,10 do
        for j=-10, 10 do
            local p = {x=i, y=-2, z=j}
            core.set_node( p, {name="feast_race:block"})
            if i+11+(j+10)*20<=#feast_foods then
                core.set_node({x=i, y=-1, z=j}, {name="feast_race:table"})
                core.add_item({x=i,y=0,z=j}, ItemStack(feast_foods[i+11+(j+10)*20]))
            end
        end
    end
    
end


