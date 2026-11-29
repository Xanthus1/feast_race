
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

minetest.register_node("feast_race:table", {
	description = "Feast Race Table",
	tiles = {"feast_race_table_top.png", "feast_race_block.png",
        "feast_race_table_side.png", "feast_race_table_side.png",
        "feast_race_table_side.png", "feast_race_table_side.png"},
	groups = {cracky = 3, stone = 1},
})

