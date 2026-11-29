-- detect foods that have on_use, and have a group containing "food", and itemname not containing "raw"
-- todo: There are duplicates for some reason in core.registered_items, using hash map to ensure unique entries
-- todo: using tph_eating with other mods causes overwriting and not finding items with is_edible below
    -- Should be marked with tph_eating for groups, but checking this wasn't working
-- todo: Animalia eggs have food group, but aren't edible. tph_eating has custom is_edible function for handling cases    
    
feast_foods_hash = {}
feast_foods = {}
local tph_eating_enabled = false
if core.get_modpath("tph_eating") then
    tph_eating_enabled = true
end
core.register_on_mods_loaded(function()
    for item, def in pairs(core.registered_items) do
        if def.groups then            
            for groupname, val in pairs(def.groups) do                
                -- exclude Raw meats, use if it's a food group with on_use (if tph isn't being used)
                -- otherwise, need to match to the tph_eating group because on_use is removed.
                -- todo: still not perfect wheat and other stuff still seem to show up (wheat, flour, throwable eggs            
                local is_edible = true -- def.description:match("Raw")==nil
                    and (
                        (
                            groupname:match("food")~=nil
                            and def.on_use~=nil
                            and not tph_eating_enabled
                        ) 
                        or 
                        (
                            groupname:match("tph_eating")~=nil
                            and def.on_use~=nil
                        )
                    )                        
                if is_edible then
                    if not feast_foods_hash[item] then
                        feast_foods_hash[item] = 1
                        feast_foods[#feast_foods + 1] = item                                           
                    end
                end
                -- update and force secondary use to eat     
                -- todo: make a configurable setting           
                local on_use = def.on_use
                core.override_item(item, {
                    on_secondary_use = on_use
                })
                def.on_use = nil
            end
        end
    end
end)

local feast_huds = {}
local hud_def = {
    type = "text", -- string
    -- Type of element, can be "compass", "hotbar" (46 ¹), "image", "image_waypoint",
    -- "inventory", "minimap" (44 ¹), "statbar", "text" or "waypoint"
    -- ¹: minimal protocol version for client-side support
    -- If undefined "text" will be used.

    position = {x=0.5, y=0.8}, -- two numbers
    -- Screen position, as a fraction of the screen size.
    -- Where the element is drawn relative to it depends
    -- on `alignment` and `offset`

    name = "feast_score", -- string

    scale = {x = 1, y = 1}, -- two numbers

    text = "FeastScore: 0", -- string

    -- text2 = "<text>", -- string

    number = 0xFFFFFF, -- integer with range [u32]

    item = 0, -- integer with range [u32]

    z_index = 0, -- integer [s16]
    -- Z index: lower z-index HUDs are displayed behind higher z-index HUDs

    style = 0xF, -- integer [u32]

    hideable = true, -- bool
}
local feast_scores = {}

-- todo: change this so food spawning only happens once / is controlled
-- stuck in ground, respawning?
core.register_on_joinplayer(function(player)
    core.after(0.1, function()
        local meta = player:get_meta()
        player:set_physics_override({speed=1.5})

        player:set_pos({x=0,y=-1,z=0})
        local player_name = player:get_player_name()
        
        feast_huds[player_name] = player:hud_add(hud_def)
        feast_scores[player_name] = 0

        if (meta:get_int("feast_intiialized") == 1) then
            return
        end

        meta:set_int("feast_intiialized", 1)
        core.chat_send_player(player:get_player_name(), "Foods: "..#feast_foods)        
        generate_level()
    end)	
end)

function generate_level()
    -- generate floor below player in world
    local width = 8 -- half the width
    local length = 100

    local players = minetest.get_connected_players()
	for i = 1, #players do
		players[i]:set_pos({x=-5,y=-1,z=0})
	end

    -- remove item entities
    for id,entity in pairs(core.luaentities) do
        local name = entity.name
        if entity.object and entity.object:is_valid() and entity.name == "__builtin:item" then
            entity.object:remove()
        end
    end

    -- wall at the end
    core.after(0.1, function()
        for j=-width,width do
            core.set_node( {x=101, y=-1, z=j}, {name="feast_race:block"})
            core.set_node( {x=101, y=0, z=j}, {name="feast_race:block"})
            core.set_node( {x=101, y=1, z=j}, {name="feast_race:block"})
        end
    end)

    -- clear previous level
    for i=-10,length do
        for j=-width,width do
            minetest.after(math.max(0,i/100), function()
                core.remove_node({x=i, y=-2, z=j})                  
                core.remove_node({x=i, y=-1, z=j})                  
            end)
        end
    end
    
    for i=-10,length do
        for j=-width,width do
            local p = {x=i, y=-2, z=j}
            minetest.after(math.max(0,i/5), function()
                core.set_node( p, {name="feast_race:block"})                        
            end)
        end
        -- at intervals of i, set a random table at an J position
        if i>0 && i%3==0 then
            local rnd_j = math.floor(math.random(width*2))-width
            minetest.after(math.max(0,i/5), function()
                core.set_node({x=i, y=-1, z=rnd_j}, {name="feast_race:table"})
                core.add_item({x=i,y=0,z=rnd_j}, ItemStack(feast_foods[math.random(#feast_foods)]))            
            end)
        end
    end
    -- reset when wall reaches end
    minetest.after(length/5, function()        
        generate_level()
    end)
end

-- update score on item eat
core.register_on_item_eat(function(hp_change, replace_with_item, itemstack, user, pointed_thing)
    local player_name = user:get_player_name()
    feast_scores[player_name] += hp_change
    user:hud_change(feast_huds[player_name], 'text', "Feast Score: "..feast_scores[player_name]*10)

    -- for raw/damaging foods, slow down temporarily
    if itemstack:get_short_description():match("Raw") or hp_change<0 then
        user:set_physics_override({speed=1})
        core.after(3, function()
            user:set_physics_override({speed=1.5})
        end)
    end
end)


