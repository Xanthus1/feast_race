-- detect foods that have on_use, and have a group containing "food", and itemname not containing "raw"
-- todo: clear inventory on initialize/finish
-- todo: There are duplicates for some reason in core.registered_items, using hash table to ensure unique entries
-- todo: using tph_eating with other mods causes overwriting and not finding items with is_edible below
    -- Should be marked with tph_eating for groups, but checking this wasn't working
-- todo: Animalia eggs have food group, but aren't edible. tph_eating has custom is_edible function for handling cases    

-- todo: namespace functions

feast_race = {}
feast_race.foods_hash = {}
feast_race.foods = {}
feast_race.tph_eating_enabled = false
feast_race.huds = {}
feast_race.scores = {}
feast_race.slow_status = {}
feast_race.started = false
feast_race.finishing = false
feast_race.muncher = nil

feast_race.width = 8 -- half the width
feast_race.length = 70

feast_race.finish = function()
    feast_race.finishing = true
    core.chat_send_all("Race ending in 3 seconds... EAT UP!")
    core.after(3, function()         
        core.chat_send_all("-- RESULTS --")        
        for pname,score in pairs(feast_race.scores) do
            core.chat_send_all(pname..": "..score*10)        
        end
        core.chat_send_all("Muncher: "..feast_race.muncher:get_luaentity():get_score())
        initialize_level()
    end)
end

if core.get_modpath("tph_eating") then
    feast_race.tph_eating_enabled = true
end
core.register_on_mods_loaded(function()
    for item, def in pairs(core.registered_items) do
        if def.groups then            
            for groupname, val in pairs(def.groups) do                
                -- use if it's a food group with on_use (if tph isn't being used)
                -- otherwise, need to match to the tph_eating group because on_use is removed.
                -- todo: default apple / mushrooms are nodes not items. 
                -- todo: still not perfect wheat and other stuff still seem to show up (wheat, flour, throwable eggs            
                local is_edible = true -- def.description:match("Raw")==nil
                    and (
                        (
                            groupname:match("food")~=nil
                            and def.on_use~=nil
                            and not feast_race.tph_eating_enabled
                        ) 
                        or 
                        (
                            groupname:match("tph_eating")~=nil
                            and def.on_use~=nil
                        )
                        or
                        (
                            groupname:match("eatable")~=nil
                        )
                    )                        
                if is_edible then
                    if not feast_race.foods_hash[item] then
                        feast_race.foods_hash[item] = 1
                        feast_race.foods[#feast_race.foods + 1] = item                                           
                    end
                end
                -- update and force secondary use to eat     
                -- todo: make a configurable setting      
                --[[     
                if not feast_race.tph_eating_enabled then
                    local on_use = def.on_use
                    core.override_item(item, {
                        on_secondary_use = on_use
                    })
                    def.on_use = nil
                end
                ]]
            end
        end
    end
end)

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

-- todo: change this so food spawning only happens once / is controlled
-- stuck in ground, respawning?
core.register_on_joinplayer(function(player)
    core.after(0.1, function()
        local meta = player:get_meta()
        player:set_physics_override({speed=1.5})

        player:set_pos({x=0,y=-1,z=0})
        local player_name = player:get_player_name()
        
        feast_race.huds[player_name] = player:hud_add(hud_def)
        feast_race.scores[player_name] = 0
        feast_race.slow_status[player_name] = 0

        initialize_level()
    end)	
end)

function initialize_level()
    -- generate floor below player in world
    feast_race.started = false
    feast_race.finishing = false

    if feast_race.muncher then
        feast_race.muncher:remove()
    end

    local players = core.get_connected_players()
	for i = 1, #players do
		players[i]:set_pos({x=-15,y=-1,z=0})
        players[i]:set_look_horizontal(-3.14/2)        
	end

    -- remove item entities
    core.after(0.1, function()
        for id,entity in pairs(core.luaentities) do
            local name = entity.name
            if entity.object and entity.object:is_valid() and entity.name == "__builtin:item" then
                entity.object:remove()
            end
        end
    end)

    -- start line
    core.after(0.1, function()
        for j=-feast_race.width,feast_race.width do
            core.set_node( {x=-5, y=-2, z=j}, {name="feast_race:start"})
        end
    end)

    -- finish/wall at the end
    core.after(0.1, function()
        for j=-feast_race.width,feast_race.width do
            core.set_node( {x=feast_race.length+1, y=-2, z=j}, {name="feast_race:finish"})
            core.set_node( {x=feast_race.length+2, y=-1, z=j}, {name="feast_race:block"})
            core.set_node( {x=feast_race.length+2, y=0, z=j}, {name="feast_race:block"})
            core.set_node( {x=feast_race.length+2, y=1, z=j}, {name="feast_race:block"})
        end

        -- walls
        for j=-2,2 do
            core.set_node({x=feast_race.length+1,y=j,z=-feast_race.width-1}, {name="feast_race:block_gold"})
            core.set_node({x=feast_race.length+1,y=j,z=feast_race.width+1}, {name="feast_race:block_gold"})
        end

        -- turkey table at the end
        core.set_node( {x=feast_race.length+1, y=-1, z=0}, {name="feast_race:table"})
        core.set_node( {x=feast_race.length+1, y=0, z=0}, {name="feast_race:turkey_4"})
    end)

    -- clear previous level
    for i=-10,feast_race.length do
        for j=-feast_race.width,feast_race.width do
            core.after(math.max(0,i/100), function()
                core.remove_node({x=i, y=-3, z=j})      
                core.remove_node({x=i, y=-2, z=j})                  
                core.remove_node({x=i, y=-1, z=j})                  
                core.remove_node({x=i, y=0, z=j})   
                core.remove_node({x=i, y=1, z=j})   
            end)
        end
    end
    
    -- initial platform generation
    for i=-20,0 do
        for j=-feast_race.width,feast_race.width do
            local p = {x=i, y=-2, z=j}
            core.after(math.max(0,i/5), function()
                core.set_node( p, {name="feast_race:block"})   
            end)                     
        end
    end
end

-- update score on item eat
core.register_on_item_eat(function(hp_change, replace_with_item, itemstack, user, pointed_thing)
    local player_name = user:get_player_name()
    -- feast_race.scores[player_name] += hp_change
    feast_race.scores[player_name] += 2 -- flat score, like the muncher
    user:hud_change(feast_race.huds[player_name], 'text', "Feast Score: "..feast_race.scores[player_name]*10)

    -- slowing down after eating, worse for raw/damaging foods
    if itemstack:get_short_description():match("Raw") or hp_change<0 then        
        user:set_physics_override({speed=0.9})
        feast_race.slow_status[player_name] = 3
    else        
        user:set_physics_override({speed=1.1})
        feast_race.slow_status[player_name] = 2
    end
end)

function start_race()
    core.chat_send_all("Race starting in 3 seconds...")
    -- feast_race.foods)
    core.after(3, function()
        core.chat_send_all("GO!")

        -- spawn muncher
        feast_race.muncher = core.add_entity({x=-5, y=0, z=5}, "feast_race:muncher")
    end)

    -- math.randomseed(123) -- todo: use file seed and increment each generation?

    -- reset player scores and move positions to starting line
    local players = core.get_connected_players()
	for i = 1, #players do
        local player = players[i]
        local player_name = player:get_player_name()
        
        feast_race.scores[player_name]=0;
        if feast_race.huds[player_name] then
            player:hud_change(feast_race.huds[player_name], 'text', "Feast Score: "..feast_race.scores[player_name]*10)
        end
        local pos = player:get_pos()
        pos.x = -5;
        player:set_pos({x=-5, y=pos.y, z=pos.z})

        -- stop player until race begins
        local vel = player:get_velocity()
        player:add_velocity(-vel)
        player:set_physics_override({speed=0.1})              
        core.after(0.5, function()
            local vel = player:get_velocity()
            player:add_velocity(-vel)
            player:set_physics_override({speed=0.01})
            player:set_pos({x=-5, y=pos.y, z=pos.z})
        end)
        core.after(3, function()            
            player:set_physics_override({speed=1.5})
        end)

        feast_race.slow_status[player_name] = 0
    end

    feast_race.started = true
    for i=1,feast_race.length do
        for j=-feast_race.width,feast_race.width do
            local p = {x=i, y=-2, z=j}
            -- little pits near the end, and every 12 rows
            if i>feast_race.length*.75 and i%12>6 and i%3~=0 then
                p.y-=1
            elseif (i%12==1 or i%12==2) then
                p.y-=1
            end
            core.after(math.max(0,i/5), function()
                core.set_node( p, {name="feast_race:block"})                        
            end)      
            -- ceiling   
            local height = math.min(6,3+feast_race.width-math.abs(j))
            core.after(math.max(0,i/5), function()
                core.set_node( {x=p.x,y=height,z=p.z}, {name="feast_race:block_gold"})                        
            end)     
        end
        -- lights
        if i%3==0 then
            core.after(math.max(0,i/5), function()
                core.set_node({x=i, y=3, z=0}, {name="feast_race:light"})
                core.set_node({x=i, y=3, z=-4}, {name="feast_race:light"})
                core.set_node({x=i, y=3, z=4}, {name="feast_race:light"})
            end)
        end
        -- walls
        for j=-2,2 do
            -- windows
            if i%3==2 and (j==0 or j==1) then
                continue
            end
            core.after(math.max(0,i/5), function()
                core.set_node({x=i,y=j,z=-feast_race.width-1}, {name="feast_race:block_gold"})
                core.set_node({x=i,y=j,z=feast_race.width+1}, {name="feast_race:block_gold"})
            end)
        end

        -- at intervals of i, set a random table at an J position
        if i%3==0 then
            local rnd_j = math.floor(math.random(feast_race.width*2))-feast_race.width
            core.after(math.max(0,i/5), function()
                core.set_node({x=i, y=-1, z=rnd_j}, {name="feast_race:table"})
                core.add_item({x=i,y=0,z=rnd_j}, ItemStack(feast_race.foods[math.random(#feast_race.foods)]))            
            end)
        elseif i%6==5 then
            -- small tower
            local rnd_j = math.floor(math.random(feast_race.width*2))-feast_race.width
            core.after(math.max(0,i/5), function()
                for k=-1,1 do
                    core.set_node({x=i, y=-2, z=rnd_j+k}, {name="feast_race:block"})
                    core.set_node({x=i, y=-1, z=rnd_j+k}, {name="feast_race:block"})
                    core.set_node({x=i, y=0, z=rnd_j+k}, {name="feast_race:block"})
                    core.set_node({x=i, y=1, z=rnd_j+k}, {name="feast_race:block"})
                end
            end)
        end
    end
end


-- race starting / finishing
core.register_globalstep(function(dtime)
    local players = core.get_connected_players()
	for i = 1, #players do
        local player = players[i]
        local player_name = player:get_player_name()
        local pos = player:get_pos()
		pos = {x = pos.x, y = pos.y - 0.2, z = pos.z}
        local foot_node = core.get_node(pos)
        
        if foot_node.name == "feast_race:start" and not feast_race.started then
            start_race()
        elseif foot_node.name == "feast_race:finish" and not feast_race.finishing then
            feast_race.finish()
            feast_race.scores[player_name] += 5 -- 50 points
            player:hud_change(feast_race.huds[player_name], 'text', "Feast Score: "..feast_race.scores[player_name]*10)
        end

        if feast_race.slow_status[player_name] and feast_race.slow_status[player_name] > 0 then
            feast_race.slow_status[player_name] -= dtime
            if (feast_race.slow_status[player_name] <= 0) then
                player:set_physics_override({speed=1.5})
            end
        end     
	end
end)
