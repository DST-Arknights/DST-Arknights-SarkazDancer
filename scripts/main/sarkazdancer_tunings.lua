TUNING.SARKAZDANCER_CROWN_SPEEDMULT = .15                                             --文明的存续移速加成
TUNING.SARKAZDANCER_GOWN_SPEEDMULT = .1                                               --衣服移速加成
TUNING.SARKAZDANCER_TEMPORARYCROWN_SPEEDMULT = .1                                     --衣服移速加成
TUNING.SARKAZDANCER_GOWN_WIDGET = "piggyback"                                         --衣服容器
TUNING.SARKAZDANCER_DARPERNESS = 7 / 60                                               --舞者常驻回san
TUNING.SARKAZDANCER_CORBSOUP_PERISHTIMETIME = 4800                                    --玉米汤保鲜10天
TUNING.SARKAZDANCER_BRAISEDEGGPLANT_PERISHTIMETIME = 4800                             --玉米汤保鲜10天
TUNING.SARKAZDANCER_POCKET_WIDGET = 'sarkazdancer_pocket'                             --口袋容器
TUNING.SARKAZDANCER_SABRE_COLLDOWNTIME = 5                                            --剑冷却时间5秒
TUNING.SARKAZDANCER_FAKECROWN_PENALTY = .05                                           --假面纱的理智惩罚
TUNING.SARKAZDANCER_FAKECROWN_SANITY = 15                                             --假面纱的理智消耗
TUNING.SARKAZDANCER_FAKESWORD_PENALTY = .3                                            --假刀的理智惩罚
TUNING.SARKAZDANCER_FAKESWORD_SANITY = 30                                             --假刀的理智消耗
TUNING.SARKAZDANCER_WAXWELLJOURNAL_SANITY = 500                                       --san制作暗影秘典的理智消耗
TUNING.SARKAZDANCER_AMULET_SANITY = 200                                               --制作重生护符的理智消耗
TUNING.SARKAZDANCER_AMULET_HUNGER = 50                                                --制作重生护符的饱食度消耗
TUNING.SARKAZDANCER_THRON_SANITYAURA = 5                                              --饮泣之刺的疯狂光环值
TUNING.SARKAZDANCER_SHADOWDUELIST_HEALTH_PER_LEVEL = 5
TUNING.SARKAZDANCER_CURSE_DURATION = 10
TUNING.SARKAZDANCER_MOONDANCE_COOLDOWN = 240
TUNING.SARKAZDANCER_HONEY_CRYSTAL_DURATION = 240
TUNING.SARKAZDANCER_BASEREFLECT = GetModConfigData('sarkazdancer_basereflect') or 0    --饮泣之刺的反伤基础值
TUNING.SARKAZDANCER_REFLECTPERCENT = GetModConfigData('sarkazdancer_reflectpercent') or 0.4    --饮泣之刺的反伤倍率
---------------------------------------------------------------------------基础属性
TUNING.SARKAZDANCER_HEALTH = GetModConfigData('sarkazdancer_health') or 1            --血
TUNING.SARKAZDANCER_HUNGER = 100                                                      --饱食度
TUNING.SARKAZDANCER_SANITY = 300                                                      --san
---------------------------------------------------------------------------升级属性
TUNING.SARKAZDANCER_UPGRADE_MAXHEALTH = GetModConfigData('sarkazdancer_health') or 1 --血
TUNING.SARKAZDANCER_UPGRADE_MAXHUNGER = 150 - TUNING.SARKAZDANCER_HUNGER              --饱食度
TUNING.SARKAZDANCER_UPGRADE_MAXSANITY = 500 - TUNING.SARKAZDANCER_SANITY              --san
TUNING.SARKAZDANCER_SABRE_FINITEUSE = GetModConfigData('sarkazdancer_sabre_finiteuse')
-- Recipes whose first craft grants the character a maximum-health increase.
-- Keep this explicit so recipes added by other mods are not counted.
TUNING.SARKAZDANCER_SHADOW_TECH_RECIPES = {
    -- Prestihatitator (MAGIC_TWO)
    "slingshotammo_freeze", "book_sleep", "pocketwatch_recall", "pocketwatch_portal",
    "researchlab3", "sentryward", "nightlight", "nightmarefuel", "purplegem",
    "icestaff", "panflute", "onemanband", "moondial", "punchingbag_lunar",
    "punchingbag_shadow", "resurrectionstatue", "amulet", "blueamulet",
    -- Shadow Manipulator (MAGIC_THREE)
    "slingshotammo_slow", "book_brimstone", "pocketwatch_weapon", "batbat", "nightsword",
    "firestaff", "armor_sanity", "armorslurper", "purpleamulet", "telestaff", "telebase",
    -- Additional shadow-related crafts
    "tophat_magician", "magician_chest", "sarkazdancer_waxwelljournal",
    "armordreadstone", "dreadstonehat", "researchlab4", "townportal", "antlionhat",
    -- Shadowcraft Plinth (SHADOWFORGING_TWO)
    "slingshotammo_gelblob", "slingshotammo_horrorfuel", "slingshot_handle_voidcloth",
    "armor_voidcloth", "voidclothhat", "voidcloth_umbrella", "voidcloth_scythe",
    "voidcloth_boomerang", "voidcloth_kit", "beeswax_spray", "shadow_beef_bell",
    "saddle_shadow", "shadow_battleaxe", "gelblob_storage_kit",
}
TUNING.SARKAZDANCER_SHADOW_TECH_RECIPE_SET = {}
for _, recipe_name in ipairs(TUNING.SARKAZDANCER_SHADOW_TECH_RECIPES) do
    TUNING.SARKAZDANCER_SHADOW_TECH_RECIPE_SET[recipe_name] = true
end
TUNING.SARKAZDANCER_THRON_REPEAT_HEALTH_GAIN = 1
TUNING.SARKAZDANCER_SHADOW_TECH_HEALTH_GAIN = 1
TUNING.SARKAZDANCER_POST_THRON_HEALTH_MULTIPLIER = 2
TUNING.SARKAZDANCER_DEATH_MAX_STAT_MULTIPLIER = .75
TUNING.SARKAZDANCER_EVIL_PETALS_BLACK_STAT_RESTORE = 5
TUNING.SARKAZDANCER_TOOL_ATTACK_COST = GetModConfigData('sarkazdancer_tool_attack_cost') or 1


TUNING.sarkazdancer_skill_sanity = GetModConfigData('sarkazdancer_skill_sanity')
TUNING.sarkazdancer_skill = GetModConfigData('sarkazdancer_skill') or 114
TUNING.SARKAZDANCER_MOONDANCE_KEY = GetModConfigData('sarkazdancer_moondance_key') or 120
TUNING.SARKAZDANCER_MOONDANCE_BGM_VOLUME = GetModConfigData('sarkazdancer_moondance_bgm_volume') or 1

TUNING.STARTING_ITEM_IMAGE_OVERRIDE.sarkazdancer_gown = { --添加选人页面预制物图片
    atlas = "images/sarkazdancer/sarkazdancer_gown.xml",
    image = "sarkazdancer_gown.tex",
}

--选人界面初始物品显示
TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.SARKAZDANCER = { "sarkazdancer_gown", "waxwelljournal", "nightmarefuel",
    "nightmarefuel", "nightmarefuel", "nightmarefuel", "nightmarefuel", "nightmarefuel" }
