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

        player:set_pos({x=0,y=-1,z=0})
        local player_name = player:get_player_name()
        
        feast_huds[player_name] = player:hud_add(hud_def)
        feast_scores[player_name] = 0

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

-- update score on item eat
core.register_on_item_eat(function(hp_change, replace_with_item, itemstack, user, pointed_thing)
    local player_name = user:get_player_name()
    feast_scores[player_name] += hp_change
    user:hud_change(feast_huds[player_name], 'text', "Feast Score: "..feast_scores[player_name]*10)
end)


