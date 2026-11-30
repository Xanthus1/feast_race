

-- core.register_node("ice_cream_snacks:ice_cream_blueberry", {
--     description = "Blueberry Ice Cream!",
--     tiles = {"blueberry_ice_cream.png"},
--     groups = {cracky = 1}
-- })

core.register_craftitem("ice_cream_snacks:ice_cream_blueberry", {
    description = "Blueberry Ice Cream",
    inventory_image = "blueberry_ice_cream.png",
    on_use = minetest.item_eat(4),
    groups = {food =1, eatable=1, food_icecream = 2}
})
core.register_craft({
    type = "shapeless",
    output = "ice_cream_snacks:ice_cream_blueberry 3",
    recipe = { "farming:wheat", "default:blueberries", "cheese:cactus_cream" },
})

core.register_craftitem("ice_cream_snacks:ice_cream_chocolate_chip", {
    description = "Chocolate Chip Ice Cream",
    inventory_image = "chocolate_chip_ice_cream.png",
    on_use = minetest.item_eat(4),
    groups = {food =1, eatable=1, food_icecream = 2}
})

core.register_craftitem("ice_cream_snacks:ice_cream_strawberry", {
    description = "Strawberry Ice Cream",
    inventory_image = "strawberry_ice_cream.png",
    on_use = minetest.item_eat(4),
    groups = {food =1, eatable=1, food_icecream = 2}
})

core.register_node("ice_cream_snacks:strawberry_cheesecake", {
    description = "Strawberry Cheesecake",
    drawtype = "plantlike",
    tiles = {"strawberry_cheescake_block.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})

core.register_node("ice_cream_snacks:watergate_salad", {
    description = "Watergate Salad",
    tiles = {"watergate_salad_block.png","watergate_salad_block_3.png",
        "watergate_salad_block_3.png","watergate_salad_block_3.png",
        "watergate_salad_block_3.png","watergate_salad_block_3.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})

core.register_node("ice_cream_snacks:7_layer_dip", {
    description = "7 Layer Dip",
    tiles = {"7_layer_dip_block.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})

core.register_node("ice_cream_snacks:swiss_cheese", {
    description = "Swiss Cheese",
    tiles = {"Swiss_Cheese_block.png"},
    on_use = minetest.item_eat(4),
    groups = {crumbly = 2, food=1, eatable=1}
})