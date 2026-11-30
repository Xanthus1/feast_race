-- Muncher

local Muncher = {
    initial_properties = {
        hp_max = 100,
        physical = true,
        collide_with_objects = false,
        collisionbox = {-0.3, -0.3, -0.3, 0.3, 0.3, 0.3},
        visual = "cube",        
        textures = {"feast_race_munch.png", "feast_race_munch.png",
            "feast_race_munch.png", "feast_race_munch.png",
            "feast_race_munch.png", "feast_race_munch.png"},
        visual_size = {x = 0.8, y = 0.8},
        spritediv = {x = 1, y = 1},
        initial_sprite_basepos = {x = 0, y = 0},
    },
    next_think=0,
    target_pos=nil,
    score = 0
}

function Muncher:get_score()
    return self.score
end

function Muncher:on_step(dtime)
    self.next_think -= dtime

    if self.next_think >0 then
        return
    end

    self.next_think = 0.2

    local pos      = self.object:get_pos()
    -- stay on plane of y=1
    -- self.object:set_pos({x=pos.x, y=0,z=pos.z});

    -- todo: default moving forward (x increases)
    -- zig zag, if you get close to wall, go slightly to the other direction

    local objs = minetest.get_objects_inside_radius(pos, 8)
    
    self.target_pos = nil
    for n = 1, #objs do
        if not objs[n]:is_player() then
            obj = objs[n]:get_luaentity()
            if obj and obj.name == "__builtin:item" then
                local item_pos = objs[n]:get_pos()
                -- don't backtrack more than 2 spaces
                if item_pos.x<=pos.x-2 then
                    continue
                end 
                local dist = vector.distance(pos, item_pos)
                if self.target_pos==nil then
                    self.target_pos = item_pos
                    if dist<1 then
                        self.score += 20
                        core.chat_send_all("Muncher: ".. self.score)
                        objs[n]:remove()
                    end
                elseif dist < vector.distance(pos, self.target_pos) then
                    -- todo: eat item, score, etc. if close enough
                    self.target_pos = item_pos
                    if dist<1 then
                        self.score += 20
                        core.chat_send_all("Muncher: ".. self.score)
                        objs[n]:remove()
                    end
                end
            end
        end
    end   

    -- finish
    if pos.x == feast_race.length+1 then
        -- head towards turkey at finish
        self.target_pos = {x=feast_race.length+1, y=0, z=0}        
        if pos.z == self.target_pos.z then            
            if core.get_node(pos).name:match("turkey") then
                -- get 50 points for turkey
                self.score += 50
                core.chat_send_all("Muncher: ".. self.score)
                core.remove_node(pos)
            end
            self.next_think = 999
            return
        end

        if not feast_race.finishing then
            -- stop and finish game
            self.score += 50
            core.chat_send_all("Muncher: ".. self.score)
            feast_race.finish()
        end
    end

    -- simple snap movement
    local valid_path = false
    if self.target_pos~=nil then  
        local path_to_target = core.find_path(pos,self.target_pos,10,1,1,"A*_noprefetch")
        if path_to_target and #path_to_target>1 then
            self.object:set_pos(path_to_target[2])
            valid_path = true
        end        
    end

    if not valid_path then
        -- move forward        
        local forward_pos = {x=pos.x+1, y=pos.y, z=pos.z}
        local forward_up_pos = {x=pos.x+1, y=pos.y+1, z=pos.z}
        local left_pos = {x=pos.x, y=pos.y, z=pos.z-1}
        local right_pos = {x=pos.x, y=pos.y, z=pos.z+1}
        local new_pos = nil
        if core.get_node(forward_pos).name == "air" then
            new_pos = forward_pos
        elseif core.get_node(forward_up_pos).name == "air" then
            new_pos = forward_up_pos
        elseif core.get_node(left_pos).name == "air" then
            new_pos = left_pos
        elseif core.get_node(right_pos).name == "air" then
            new_pos = right_pos
        end
        self.object:set_pos(new_pos)
    end
end

core.register_entity("feast_race:muncher", Muncher)