AddRecipe2(
    "sarkazdancer_sabre",             --无惧之刃
    {
        Ingredient("horrorfuel", 5),  --5纯粹恐惧
        Ingredient("dreadstone", 5),  --5绝望石
        Ingredient("shadowheart", 1), --1黑心

    },
    TECH.LOST,                                                --蓝图
    {
        atlas = "images/sarkazdancer/sarkazdancer_sabre.xml", --纹理
        image = "sarkazdancer_sabre.tex",                     --图像
        product = "sarkazdancer_sabre",                       --产品
        numtogive = 1,                                        --给予数量
        tag = "sarkazdancer"                                  --只有萨卡兹舞者能做
    },
    { "CHARACTER", "MODS", "WEAPONS" }
)
AddRecipe2(
    "sarkazdancer_gown",              --衣服
    {
        Ingredient("horrorfuel", 10), --10纯粹恐惧

    },
    TECH.NONE,                                               --无限制
    {
        atlas = "images/sarkazdancer/sarkazdancer_gown.xml", --纹理
        image = "sarkazdancer_gown.tex",                     --图像
        product = "sarkazdancer_gown",                       --产品
        numtogive = 1,                                       --给予数量
        tag = "sarkazdancer"                                 --只有萨卡兹舞者能做
    },
    { "CHARACTER", "MODS", "ARMOUR", "CLOTHING", "MAGIC" }
)
AddRecipe2(
    "sarkazdancer_pocket",                --袋子
    {
        Ingredient("opalpreciousgem", 1), --1彩虹宝石
        Ingredient("tentaclespots", 2),   --2触手皮

    },
    TECH.NONE,                                                 --无限制
    {
        atlas = "images/sarkazdancer/sarkazdancer_pocket.xml", --纹理
        image = "sarkazdancer_pocket.tex",                     --图像
        product = "sarkazdancer_pocket",                       --产品
        numtogive = 1,                                         --给予数量
        tag = "sarkazdancer"                                   --只有萨卡兹舞者能做
    },
    { "CHARACTER", "MODS", "RESTORATION" }
)
AddRecipe2(
    "sarkazdancer_thron",                                     --刺
    {
        Ingredient("horrorfuel", 15),                         --15纯粹恐惧
        Ingredient("petals_evil", 15),                        --15深色花瓣
        Ingredient("nightmarefuel", 15),                      --15噩梦燃料
    },
    TECH.NONE,                                                --无限制
    {
        atlas = "images/sarkazdancer/sarkazdancer_thron.xml", --纹理
        image = "sarkazdancer_thron.tex",                     --图像
        product = "sarkazdancer_thron",                       --产品
        numtogive = 1,                                        --给予数量
        tag = "sarkazdancer",                                 --只有萨卡兹舞者能做
        builder_skill = "sarkazdancer_1_5",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)

AddRecipe2(
    "sarkazdancer_doll",                  --娃娃
    {
        Ingredient("turf_shellbeach", 2), --2贝壳地皮
        Ingredient("beefalowool", 2),     --2牛毛
        Ingredient("silk", 2),            --2蜘蛛丝

    },
    TECH.NONE,                                               --无限制
    {
        atlas = "images/sarkazdancer/sarkazdancer_doll.xml", --纹理
        image = "sarkazdancer_doll.tex",                     --图像
        product = "sarkazdancer_doll",                       --产品
        numtogive = 1,                                       --给予数量
        tag = "sarkazdancer"                                 --只有萨卡兹舞者能做
    },
    { "CHARACTER", "MODS" }
)
AddRecipe2(
    "sarkazdancer_petals_evil",  --深色花瓣
    {
        Ingredient("petals", 1), --花瓣
    },
    TECH.NONE,                   --无限制
    {
        tag = "sarkazdancer",    --只有萨卡兹舞者能做
        product = "petals_evil", --产品
        builder_skill = "sarkazdancer_1_1"
    },
    { "CHARACTER", "MODS" }
)
AddRecipe2(
    "sarkazdancer_dreadstone",       --绝望石
    {
        Ingredient("horrorfuel", 3), --纯粹恐惧
    },
    TECH.NONE,                       --无限制
    {
        tag = "sarkazdancer",        --只有萨卡兹舞者能做
        product = "dreadstone",      --产品
        builder_skill = "sarkazdancer_2_1",
    },
    { "CHARACTER", "MODS", "RESTORATION" }
)
AddRecipe2(
    "sarkazdancer_horrorfuel",       --绝望石
    {
        Ingredient("dreadstone", 1), --纯粹恐惧
    },
    TECH.NONE,                       --无限制
    {
        tag = "sarkazdancer",        --只有萨卡兹舞者能做
        product = "horrorfuel",      --产品
        numtogive = 2,               --给予数量
        builder_skill = "sarkazdancer_2_1",
    },
    { "CHARACTER", "MODS", "RESTORATION" }
)
AddRecipe2(
    "sarkazdancer_nightmarefuel",    --噩梦燃料
    {
        Ingredient("horrorfuel", 1), --纯粹恐惧
    },
    TECH.NONE,                       --无限制
    {
        tag = "sarkazdancer",        --只有萨卡兹舞者能做
        product = "nightmarefuel",   --产品
        numtogive = 2,               --给予数量
        builder_skill = "sarkazdancer_2_1",
    },
    { "CHARACTER", "MODS", "RESTORATION" }
)
AddRecipe2(
    "sarkazdancer_leif_idol",           --噩梦燃料
    {
        Ingredient("cutgrass", 3),      --草
        Ingredient("livinglog", 2),     --活木
        Ingredient("nightmarefuel", 5), --噩梦燃料
    },
    TECH.NONE,                          --无限制
    {
        tag = "sarkazdancer",           --只有萨卡兹舞者能做
        product = "leif_idol",          --产品
        numtogive = 1,                  --给予数量
        builder_skill = "sarkazdancer_3_2",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)

AddRecipe2(
    "sarkazdancer_horrorfuel_1",              --纯粹恐惧
    {
        Ingredient("cursed_monkey_token", 1), --诅咒饰品
    },
    TECH.NONE,                                --无限制
    {
        tag = "sarkazdancer",                 --只有萨卡兹舞者能做
        product = "horrorfuel",               --产品
        numtogive = 1,                        --给予数量
        builder_skill = "sarkazdancer_3_1",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)


AddRecipe2(
    "sarkazdancer_nightsword_1",                                                       --暗夜剑
    {
        Ingredient(CHARACTER_INGREDIENT.SANITY, TUNING.SARKAZDANCER_FAKESWORD_SANITY), --30san
    },
    TECH.NONE,                                                                         --无限制
    {
        tag = "sarkazdancer",                                                          --只有萨卡兹舞者能做
        product = 'nightsword',                                                        --产品--给予数量
        builder_skill = "sarkazdancer_1_4",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)

AddRecipe2(
    "sarkazdancer_temporarycrown_1",                                                   --临时面纱
    {
        Ingredient(CHARACTER_INGREDIENT.SANITY, TUNING.SARKAZDANCER_FAKECROWN_SANITY), --30san
    },
    TECH.NONE,                                                                         --无限制
    {
        tag = "sarkazdancer",                                                          --只有萨卡兹舞者能做
        atlas = "images/sarkazdancer/sarkazdancer_crown.xml",                          --纹理
        image = "sarkazdancer_crown.tex",                                              --图像
        product = 'sarkazdancer_temporarycrown',
        builder_skill = "sarkazdancer_1_3",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)
--[[
AddRecipe2(
    "sarkazdancer_armor_sanity_1",                                                     --影甲
    {
        Ingredient(CHARACTER_INGREDIENT.SANITY, TUNING.SARKAZDANCER_FAKECROWN_SANITY), --30san
    },
    TECH.NONE,                                                                         --无限制
    {
        tag = "sarkazdancer",                                                          --只有萨卡兹舞者能做
        product = 'armor_sanity',
        builder_skill = "sarkazdancer_1_6",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)]]

AddRecipe2(
    "sarkazdancer_amulet",                                                          --重生护符
    {
        Ingredient(CHARACTER_INGREDIENT.SANITY, TUNING.SARKAZDANCER_AMULET_SANITY), --200san
    },
    TECH.NONE,                                                                      --无限制
    {
        tag = "sarkazdancer",                                                       --只有萨卡兹舞者能做
        product = 'amulet',
        builder_skill = "sarkazdancer_1_6",
    },
    { "CHARACTER", "MODS", "MAGIC" }
)

AddRecipe2(
    "sarkazdancer_waxwelljournal", --暗影秘典，500san版本的配方
    {
        Ingredient(CHARACTER_INGREDIENT.SANITY,
            TUNING.SARKAZDANCER_WAXWELLJOURNAL_SANITY), --500san
        Ingredient("nightmarefuel", 2),                 --2噩梦燃料
        Ingredient("papyrus", 2)                        --2莎草纸
    },
    TECH.NONE,                                          --无限制
    {
        tag = "sarkazdancer",                           --只有萨卡兹舞者能做
        product = 'waxwelljournal',
    },
    { "CHARACTER", "MODS", "MAGIC" }
)
AddRecipe2(
    "sarkazdancer_piece",                                     --未叙魔王残片
    {
        Ingredient("nightmarefuel", 99),                      --99个噩梦燃料
        Ingredient("petals_evil", 99),                        --99个深色花瓣
    },
    TECH.ANCIENT_TWO,                                         --远古二级
    {
        atlas = "images/sarkazdancer/sarkazdancer_piece.xml", --纹理
        image = "sarkazdancer_piece.tex",                     --图像
        tag = "sarkazdancer",                                 --只有萨卡兹舞者能做
        product = 'sarkazdancer_piece',
    },
    { "CHARACTER", "MODS", "MAGIC" }
)

AddRecipe2(
    "turf_sarkazdancer_luminous_brick", --荧光砖地板
    {
        Ingredient("cutstone", 1),
        Ingredient("rock_avocado_fruit", 1, nil, nil, "rock_avocado_fruit_rockhard.tex"),
        Ingredient("lightbulb", 1),
        Ingredient("moonglass", 1),
    },
    TECH.CELESTIAL_THREE,
    {
        atlas = "images/inventoryimages/turf_sarkazdancer_luminous_brick.xml",
        image = "turf_sarkazdancer_luminous_brick.tex",
        numtogive = 4,
        nounlock = true,
        station_tag = "celestial_station",
    },
    { "DECOR", "LIGHT" }
)
