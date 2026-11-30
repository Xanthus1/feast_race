-- The hand
minetest.register_item(":", {
	type = "none",
	wield_image = "feast_race_hand.png",
	wield_scale = {x=1,y=1.5,z=1},
	tool_capabilities = {
		full_punch_interval = 0.9,
		max_drop_level = 0,
		groupcaps = {
			crumbly = {times={[2]=3.00, [3]=0.70}, uses=0, maxlevel=1},
			snappy = {times={[3]=0.40}, uses=0, maxlevel=1},
			oddly_breakable_by_hand = {times={[1]=3.50,[2]=2.00,[3]=0.70}, uses=0}
		},
		damage_groups = {fleshy=1},
	}
})

minetest.register_node("feast_race:block", {
	description = "Feast Race Block",
	tiles = {"feast_race_block.png"},
	groups = {cracky = 3, stone = 1},
})

minetest.register_node("feast_race:block_gold", {
	description = "Feast Race Block Gold",
	tiles = {"feast_race_block_gold.png"},
	groups = {cracky = 3, stone = 1},
})

minetest.register_node("feast_race:light", {
	description = "Feast Race Light",
	tiles = {"feast_race_light.png"},
	groups = {cracky = 3, stone = 1},
	light_source = 20,
})


minetest.register_node("feast_race:table", {
	description = "Feast Race Table",
	tiles = {"feast_race_table_top.png", "feast_race_block.png",
        "feast_race_table_side.png", "feast_race_table_side.png",
        "feast_race_table_side.png", "feast_race_table_side.png"},
	groups = {cracky = 3, stone = 1},
	light_source = 8,
})

minetest.register_node("feast_race:start", {
	description = "Feast Race Start",
	tiles = {"feast_race_start.png"},
	groups = {cracky = 3, stone = 1},
})

minetest.register_node("feast_race:finish", {
	description = "Feast Race Finish",
	tiles = {"feast_race_finish.png"},
	groups = {cracky = 3, stone = 1},
})

-- Register Turkey node
-- edible when placed and then used
function register_turkey(size)
    local groups = {oddly_breakable_by_hand=3, falling_node = 1, food=1}
    local description = "Turkey"
    if (size<4) then
        groups["not_in_creative_inventory"]=1
    end
    core.register_node( "feast_race:turkey_"..size,
        {
            description="Turkey",
            drawtype="plantlike",
            paramtype2 = "facedir",
            tiles={"feast_race_turkey.png"},
            walkable=false,
            visual_scale=0.25+size*.25,
            groups = groups,
            drop = "",
            on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
                -- eats and replaces turkey block with next value
                -- if value is 1, remove node
                -- eat a virtual turkey from a temporary itemstack
                -- so it doesn't remove any actual inventory
                local itemstack_temp = ItemStack("feast_race:turkey")
                core.do_item_eat(3, nil, itemstack_temp, clicker, pointed_thing)

                local base_node_name = node.name:sub(1,-2)
                local num = tonumber(node.name:sub(-1))
                num = num-1
                if (num==0) then
                    core.remove_node(pos)
                else
                    core.set_node(pos, {name = base_node_name..num})
                end
            end
        }
    )
end

for i=1,4 do
    register_turkey(i)
end
