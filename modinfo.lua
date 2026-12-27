local function T(tbl)
    return ChooseTranslationTable(tbl) or tbl["en"]
end

name = T({
    en = "Sarkaz Dancer",
    zh = "萨卡兹舞者",
})
author = "塔rua"
version = "2.0.0"

-- 版本更新说明（由发布脚本自动维护，请勿手动编辑）
local UPDATE_EN = [[
v2.0.0 (2026-12-27)
- Fully integrated with the Arknights: Nexus shared framework (skill bar and area selector, buff icons, stat modifiers, standard true damage, targeting rules, and bilingual localization).
- Reworked Shadow Step (X key, 1-tile dashed selector) and Moonlight Waltz (C key, solo/duet dance with invitation flow and Honey Crystal Blessing for both dancers), with 3D linear distance attenuation for the dance music.
- Migrated Festival Goldfish Pouch and Skadi Plush Doll to the Nexus built-in versions while keeping legacy save migration support.
- Unified mod icon framing, split animation bundles, aligned item tuning parameters, and integrated the shared build and packaging pipeline.
]]

local UPDATE_ZH = [[
v2.0.0 (2026-12-27)
- 全面接入「源枢」共用框架，包括技能栏与区域选择器、Buff 图标、属性修改器、标准真实伤害、敌我目标判定与中英文双语本地化。
- 重构一技能「暗影舞步」（X 键，一格虚线选区）与二技能「月下舞步」（C 键，支持独舞、双人邀请共舞及双人蜜晶祝福），并为月下舞步音乐添加 3D 线性距离衰减。
- 将「神奇的小袋子」与「斯卡蒂小玩偶」迁移至源枢内置版本，同时保留旧存档兼容迁移。
- 统一模组图标黑边、拆分动画资源包、对齐物品数值配置并接入统一构建打包流程。
]]

description = T({
    en = [[A DST character mod: Sarkaz Dancer, who weaves shadows into deadly grace beneath the veil of night.

Requires: Arknights: Nexus (Workshop ID: 3677284770)

Current version: ]] .. version .. "\n" .. UPDATE_EN,
    zh = [[饥荒联机版角色模组：萨卡兹舞者，于漫漫长夜之中与暗影共舞。

前置依赖：源枢 (Arknights: Nexus，工坊 ID：3677284770)

当前版本: ]] .. version .. "\n" .. UPDATE_ZH,
})

forumthread = "https://steamcommunity.com/sharedfiles/filedetails/?id=3677284770"
api_version = 10

dst_compatible = true
all_clients_require_mod = true
dont_starve_compatible = false
reign_of_giants_compatible = false

server_filter_tags = {
    "character", "arknights", "sarkazdancer", "萨卡兹舞者", "明日方舟"
}
icon_atlas = "modicon.xml"
icon = "modicon.tex"

local function AddTitle(title)
    return {
        name = "",
        label = title,
        options = {
            { description = "", data = 0 }
        },
        default = 0
    }
end

configuration_options = {
    AddTitle(T({ en = "Language", zh = "语言" })),
    {
        name = "language",
        label = T({ en = "Text Language", zh = "界面文本语言" }),
        hover = T({
            en = "Select mod text language (Auto follows game language).",
            zh = "选择模组显示语言（自动跟随游戏语言）。",
        }),
        options = {
            { description = T({ en = "Auto (follow game)", zh = "自动（跟随游戏）" }), data = "auto" },
            { description = T({ en = "Simplified Chinese", zh = "简体中文" }), data = "zh" },
            { description = T({ en = "English", zh = "English" }), data = "en" },
        },
        default = "auto"
    },
    AddTitle(T({ en = "Audio", zh = "声音" })),
    {
        name = "sarkazdancer_moondance_bgm_volume",
        label = T({ en = "Moonlight Waltz BGM Volume", zh = "月下舞步 BGM 音量" }),
        hover = T({
            en = "Adjust only the standalone Moonlight Waltz BGM volume.",
            zh = "仅调整月下舞步的独立 BGM 音量。",
        }),
        options = {
            { description = T({ en = "Off", zh = "关闭" }), data = 0 },
            { description = "25%", data = 0.25 },
            { description = "50%", data = 0.5 },
            { description = "75%", data = 0.75 },
            { description = "100%", data = 1 },
        },
        default = 1
    },
    AddTitle(T({ en = "Balance", zh = "数值调整" })),
    {
        name = "sarkazdancer_skill_sanity",
        label = T({ en = "Shadow Step Sanity Cost", zh = "暗影舞步理智消耗" }),
        options = {
            { description = "15", data = 15 },
            { description = "20", data = 20 },
            { description = "25", data = 25 },
        },
        default = 25
    },
    {
        name = "sarkazdancer_health",
        label = T({ en = "Initial Max Health", zh = "初始最大生命上限" }),
        hover = T({
            en = "Doubles upon using the Weeping Thorn for the first time.",
            zh = "首次使用饮泣之刺升级时会翻倍。",
        }),
        options = {
            { description = T({ en = "1 (Upgradeable)", zh = "1（后续可升级）" }), data = 1 },
            { description = "5", data = 5 },
            { description = "25", data = 25 },
            { description = "50", data = 50 },
            { description = "75", data = 75 },
            { description = "100", data = 100 },
        },
        default = 1
    },
    {
        name = "sarkazdancer_tool_attack_cost",
        label = T({ en = "Tool Attack Stat Cost", zh = "手持工具攻击三维消耗" }),
        hover = T({
            en = "Health, hunger, and sanity deducted per attack with a held tool.",
            zh = "使用装备在手部的工具攻击时，生命、饱食度和理智各减少该数值。",
        }),
        options = {
            { description = "0", data = 0 },
            { description = "1", data = 1 },
            { description = "2", data = 2 },
        },
        default = 1
    },
    {
        name = "sarkazdancer_sabre_finiteuse",
        label = T({ en = "Fearless Blade Durability", zh = "无惧之刃耐久限制" }),
        options = {
            { description = T({ en = "Finite", zh = "有耐久限制" }), data = true },
            { description = T({ en = "Infinite", zh = "无耐久限制" }), data = false },
        },
        default = true
    },
    {
        name = "sarkazdancer_basereflect",
        label = T({ en = "Chest Reflect Base Damage", zh = "刺箱反伤基础值" }),
        options = {
            { description = "0",  data = 0 },
            { description = "5",  data = 5 },
            { description = "10", data = 10 },
            { description = "20", data = 20 },
        },
        default = 0
    },
    {
        name = "sarkazdancer_reflectpercent",
        label = T({ en = "Chest Reflect Multiplier", zh = "刺箱反伤倍率" }),
        options = {
            { description = "0.2", data = 0.2 },
            { description = "0.4", data = 0.4 },
            { description = "0.6", data = 0.6 },
        },
        default = 0.4
    },
}

mod_dependencies = {
    { ["DST-Arknights-Nexus"] = false },
}
