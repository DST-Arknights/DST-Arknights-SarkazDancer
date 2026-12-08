STRINGS.CHARACTERS.SARKAZDANCER = require "speech_waxwell" -- Custom speech strings  ----人物语言文件  可以进去自定义
STRINGS.NAMES.SARKAZDANCER = "萨卡兹舞者" -- The character's name as appears in-game  --人物在游戏里面的名字
STRINGS.SKIN_NAMES.SARKAZDANCER = "萨卡兹舞者" --检查界面显示的名字

STRINGS.CHARACTER_TITLES.sarkazdancer = "萨卡兹舞者" --标题
STRINGS.CHARACTER_NAMES.sarkazdancer = "萨卡兹舞者" --名字
STRINGS.CHARACTER_DESCRIPTIONS.sarkazdancer = "你疑似欠仙人跳了" --描述
STRINGS.CHARACTER_SURVIVABILITY.sarkazdancer = "这里是生存几率" --生存几率
STRINGS.CHARACTER_QUOTES.sarkazdancer = "\" 博士从来不会拒绝萨卡兹少女的邀请。 \"" --引言

STRINGS.CHARACTER_TITLES.sarkazdancer_mask = "“侍者”"
STRINGS.CHARACTER_NAMES.sarkazdancer_mask = "“侍者”"
STRINGS.CHARACTER_DESCRIPTIONS.sarkazdancer_mask = "魔王的侍者，追随着暗影。"
STRINGS.CHARACTER_SURVIVABILITY.sarkazdancer_mask = "这里是生存几率"
STRINGS.CHARACTER_QUOTES.sarkazdancer_mask = "\" 博士从来不会拒绝萨卡兹少女的邀请。 \"" --同上，这是皮肤的

STRINGS.NAMES.sarkazdancer_mask = "“侍者”" --皮肤名字
STRINGS.NAMES.sarkazdancer = "萨卡兹舞者" --原皮名字
STRINGS.SARKAZDANCER_BLINK = "强力击" --无惧之刃技能名字
STRINGS.SARKAZDANCER_CHEST_RECYCLE = "回收箱子" --回收箱子的动作提示
STRINGS.SARKAZDANCER_USETHRON = "使用" --使用刺的动作提示
STRINGS.SARKAZDANCER_EAT = "吃" --使用魂和恐惧
STRINGS.SARKAZDANCER_FAKESWORD = "契约影刀" --契约影刀名字
STRINGS.SARKAZDANCER_CHANGEMOON = '魔王的残响将月的帘纱合拢，为这片大地降下了暗影的幕布。' --改月相
STRINGS.SARKAZDANCER_CHANGEMOON_UNDERGROUND = '悲伤在弥漫...' --改月相
STRINGS.SARKAZDANCER_NOSKILLTREE = '技能树未点亮' --执行时对应技能没点亮的提示词
STRINGS.SARKAZDANCER_ONSKILLCOOL = "提示语句：技能正在冷却" --技能正在冷却
STRINGS.SARKAZDANCER_NOT_ENOUGH_SANITY = "提示语句：你有san吗你就位移" --位移技能发动时缺san
STRINGS.sarkazdancer_gown_refuse = "我并不能为它添加这项升级。" --礼服升级失败

local upgrades = { --升级项目描述
    raincoat = "效果增加：防雷防水。",
    armordragonfly = "效果增加：防火。",
    trunkvest_winter = "效果增加：240保暖值。",
    hawaiianshirt = "效果增加：240隔热值。",
    armor_sanity = "效果增加：暗影等级+1。",
    armor_voidcloth = "效果增加：免疫负面理智光环，暗影等级+1。",
    amulet = "效果增加：可以作祟复活（仅一次）",
}
for k, v in pairs(upgrades) do
    print(k, "=", v)
    STRINGS["sarkazdancer_gown_upgrade_" .. k] = v
end


STRINGS.CHARACTER_SURVIVABILITY.SARKAZDANCER = "???" --生存几率

local function MakeItemString(name, data)
    STRINGS.NAMES[name] = data[1]
    STRINGS.CHARACTERS.GENERIC.DESCRIBE[name] = data[2] or data[1]
    STRINGS.CHARACTERS.SARKAZDANCER.DESCRIBE[name] = data[3] or data[1]
    STRINGS.RECIPE_DESC[name] = data[4] or data[1]
end

local items = {
    sarkazdancer_sabre = {
        "无惧之刃", --中文名
        "他站在城门前，为卡兹戴尔守住这处门户。", --通用检查
        "他站在城门前，为卡兹戴尔守住这处门户。", --物品描述（专属检查）
        "他站在城门前，为卡兹戴尔守住这处门户。", --制造栏描述
    },
    sarkazdancer_gown = {
        "舞者的礼服", --中文名
        "以虚无来保护", --通用检查
        "以虚无来保护", --物品描述（专属检查）
        "以虚无来保护", --制造栏描述
    },
    sarkazdancer_piece = {
        "未叙魔王残片", --中文名
        "你是否会梦见，魔王遗失的回忆？", --通用检查
        "你是否会梦见，魔王遗失的回忆？", --物品描述（专属检查）
        "你是否会梦见，魔王遗失的回忆？", --制造栏描述
    },
    sarkazdancer_pocket = {
        "神奇的小袋子", --中文名
        "放条小鱼进去怎么样？", --通用检查
        "放条小鱼进去怎么样？", --物品描述（专属检查）
        "放条小鱼进去怎么样？", --制造栏描述
    },
    sarkazdancer_thron = {
        "饮泣之刺", --中文名
        "如怨如慕，如泣如诉。", --通用检查
        "如怨如慕，如泣如诉。", --物品描述（专属检查）
        "如怨如慕，如泣如诉。", --制造栏描述
    },
    sarkazdancer_crown = {
        "“文明的存续”", --中文名
        "小小的黑色王冠。", --通用检查
        "小小的黑色王冠。", --物品描述（专属检查）
        "小小的黑色王冠。", --制造栏描述
    },
    sarkazdancer_braisedeggplant = {
        "红烧茄子", --中文名
        "下饭的神器。", --通用检查
        "下饭的神器。", --物品描述（专属检查）
        "下饭的神器。", --制造栏描述
    },
    sarkazdancer_corbsoup = {
        "排骨玉米汤", --中文名
        "暖暖的，很贴心。", --通用检查
        "暖暖的，很贴心。", --物品描述（专属检查）
        "暖暖的，很贴心。", --制造栏描述
    },
    sarkazdancer_doll = {
        "斯卡蒂小玩偶", --中文名
        "呀，可爱蒂蒂！", --通用检查
        "呀，可爱蒂蒂！", --物品描述（专属检查）
        "呀，可爱蒂蒂！", --制造栏描述
    },
    sarkazdancer_temporarycrown = {
        "或然面纱", --中文名
        "就像一层影子一样轻薄虚幻。", --通用检查
        "就像一层影子一样虚无缥缈。", --物品描述（专属检查）
        "小小把戏！", --制造栏描述
    },
    sarkazdancer_potion = {
        "超级理智回魂药剂", --中文名
        "理智大还丹。", --通用检查
        "理智大还丹。", --物品描述（专属检查）
        "", --制造栏描述
    },
    sarkazdancer_chestmizuki = {
        "水月刺箱", --中文名
        "峥嵘栋梁，一旦而摧。水月镜像，无心去来。", --通用检查
        "峥嵘栋梁，一旦而摧。水月镜像，无心去来。", --物品描述（专属检查）
        "峥嵘栋梁，一旦而摧。水月镜像，无心去来。", --制造栏描述
    },
    sarkazdancer_chestmizuki_item = {
        "水月刺箱", --中文名
        "峥嵘栋梁，一旦而摧。水月镜像，无心去来。", --通用检查
        "峥嵘栋梁，一旦而摧。水月镜像，无心去来。", --物品描述（专属检查）
        "峥嵘栋梁，一旦而摧。水月镜像，无心去来。", --制造栏描述
    },
    sarkazdancer_chestjoklumarkar = {
        "萨米刺箱", --中文名
        "朔风吹雪遍天涯，荆棘丛深路转赊。", --通用检查
        "朔风吹雪遍天涯，荆棘丛深路转赊。", --物品描述（专属检查）
        "朔风吹雪遍天涯，荆棘丛深路转赊。", --制造栏描述
    },
    sarkazdancer_chestjoklumarkar_item = {
        "萨米刺箱", --中文名
        "朔风吹雪遍天涯，荆棘丛深路转赊。", --通用检查
        "朔风吹雪遍天涯，荆棘丛深路转赊。", --物品描述（专属检查）
        "朔风吹雪遍天涯，荆棘丛深路转赊。", --制造栏描述
    },
    turf_sarkazdancer_luminous_brick = {
        "荧光砖地板", --中文名
        "要致富先修路", --通用检查
        "要致富先修路", --物品描述（专属检查）
        "要致富先修路", --制造栏描述
    },

}

for name, data in pairs(items) do
    MakeItemString(string.upper(name), data)
end
