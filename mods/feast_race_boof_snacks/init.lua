
core.register_craftitem("feast_race_boof_snacks:ice_cream_blueberry", {
    description = "Blueberry Ice Cream",
    inventory_image = "feast_race_boof_snacks_blueberry_ice_cream.png",
    on_use = minetest.item_eat(4),
    groups = {food =1, eatable=1, food_icecream = 2}
})

core.register_craft({
    type = "shapeless",
    output = "feast_race_boof_snacks:ice_cream_blueberry 3",
    recipe = { "farming:wheat", "default:blueberries", "cheese:cactus_cream" },
})

core.register_craftitem("feast_race_boof_snacks:ice_cream_chocolate_chip", {
    description = "Chocolate Chip Ice Cream",
    inventory_image = "feast_race_boof_snacks_chocolate_chip_ice_cream.png",
    on_use = minetest.item_eat(4),
    groups = {food =1, eatable=1, food_icecream = 2}
})

core.register_craftitem("feast_race_boof_snacks:ice_cream_strawberry", {
    description = "Strawberry Ice Cream",
    inventory_image = "feast_race_boof_snacks_strawberry_ice_cream.png",
    on_use = minetest.item_eat(4),
    groups = {food =1, eatable=1, food_icecream = 2}
})

core.register_node("feast_race_boof_snacks:strawberry_cheesecake", {
    description = "Strawberry Cheesecake",
    drawtype = "plantlike",
    tiles = {"feast_race_boof_snacks_strawberry_cheescake_block.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})

core.register_node("feast_race_boof_snacks:watergate_salad", {
    description = "Watergate Salad",
    tiles = {"feast_race_boof_snacks_watergate_salad_block.png","feast_race_boof_snacks_watergate_salad_block_3.png",
        "feast_race_boof_snacks_watergate_salad_block_3.png","feast_race_boof_snacks_watergate_salad_block_3.png",
        "feast_race_boof_snacks_watergate_salad_block_3.png","feast_race_boof_snacks_watergate_salad_block_3.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})

core.register_node("feast_race_boof_snacks:7_layer_dip", {
    description = "7 Layer Dip",
    tiles = {"feast_race_boof_snacks_7_layer_dip_block.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})

core.register_node("feast_race_boof_snacks:swiss_cheese", {
    description = "Swiss Cheese",
    tiles = {"feast_race_boof_snacks_Swiss_Cheese_block.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})