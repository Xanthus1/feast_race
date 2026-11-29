

-- core.register_node("ice_cream_snacks:ice_cream_blueberry", {
--     description = "Tasty Blueberry Ice Cream!",
--     tiles = {"blueberry_ice_cream.png"},
--     groups = {cracky = 1}
-- })

core.register_craftitem("ice_cream_snacks:ice_cream_blueberry", {
    description = "Tasty Blueberry Ice Cream!",
    inventory_image = "blueberry_ice_cream.png",
    on_use = minetest.item_eat(10),
    groups = {food =1, eatable=1, food_icecream = 2}
})

core.register_craft({
    type = "shapeless",
    output = "ice_cream_snacks:ice_cream_blueberry 3",
    recipe = { "farming:wheat", "default:blueberries", "cheese:cactus_cream" },
})