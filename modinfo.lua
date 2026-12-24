name = "萨卡兹舞者"
author = "塔rua"
version = "1.0.2" --版本

description = "当前版本: " .. version .. "\n\n" ..
    "这里是mod的游戏内简介内容"


forumthread = ""
-- Mod在klei论坛的地址，没有可以留空，但不可删除
api_version = 10
-- Mod的API版本，当前联机版固定为10

dst_compatible = true
-- 兼容联机版，因为是做联机版Mod，所以此项为true
all_clients_require_mod = true
-- 要求所有客户端都下载此Mod。当有需要发送给客户端的自定义数据时，此项为true。
-- 所谓自定义数据有两类，一是自定义动画和图片，二是自定义的网络变量。
dont_starve_compatible = false
reign_of_giants_compatible = false

server_filter_tags = {
    "character", "arknights", "sarkazdancer", "萨卡兹舞者", "明日方舟"
}
icon_atlas = "modicon.xml"
-- Mod的图标xml文档路径，需要有对应文件存在，否则Mod图标会显示为空白
icon = "modicon.tex"
-- Mod图标文件名称


local keylist = { --给每个键定个值
    { description = "Minus",        data = 45 },
    { description = "Alt",          data = 400 },
    { description = "Ctrl",         data = 401 },
    { description = "Shift",        data = 402 },
    { description = "Slash",        data = 47 },
    { description = "LeftBracket",  data = 91 },
    { description = "BackSlash",    data = 92 },
    { description = "RightBracket", data = 93 },
    { description = "Tilde",        data = 96 },
    { description = "A",            data = 97 },
    { description = "B",            data = 98 },
    { description = "C",            data = 99 },
    { description = "D",            data = 100 },
    { description = "E",            data = 101 },
    { description = "F",            data = 102 },
    { description = "G",            data = 103 },
    { description = "H",            data = 104 },
    { description = "I",            data = 105 },
    { description = "J",            data = 106 },
    { description = "K",            data = 107 },
    { description = "L",            data = 108 },
    { description = "M",            data = 109 },
    { description = "N",            data = 110 },
    { description = "O",            data = 111 },
    { description = "P",            data = 112 },
    { description = "Q",            data = 113 },
    { description = "R",            data = 114 },
    { description = "S",            data = 115 },
    { description = "T",            data = 116 },
    { description = "U",            data = 117 },
    { description = "V",            data = 118 },
    { description = "W",            data = 119 },
    { description = "X",            data = 120 },
    { description = "Y",            data = 121 },
    { description = "Z",            data = 122 },
    { description = "F1",           data = 282 },
    { description = "F2",           data = 283 },
    { description = "F3",           data = 284 },
    { description = "F4",           data = 285 },
    { description = "F5",           data = 286 },
    { description = "F6",           data = 287 },
    { description = "F7",           data = 288 },
    { description = "F8",           data = 289 },
    { description = "F9",           data = 290 },
    { description = "F10",          data = 291 },
    { description = "F11",          data = 292 },
    { description = "F12",          data = 293 },
    { description = "Up",           data = 273 },
    { description = "Down",         data = 274 },
    { description = "Right",        data = 275 },
    { description = "Left",         data = 276 },
    { description = "PageUp",       data = 280 },
    { description = "PageDown",     data = 281 },
    { description = "0",            data = 48 },
    { description = "1",            data = 49 },
    { description = "2",            data = 50 },
    { description = "3",            data = 51 },
    { description = "4",            data = 52 },
    { description = "5",            data = 53 },
    { description = "6",            data = 54 },
    { description = "7",            data = 55 },
    { description = "8",            data = 56 },
    { description = "9",            data = 57 }
}

local function AddTitle(title) -- 给每个选项加标题
    return {
        name = "",
        label = title,
        options = {
            { description = "", data = 0 }
        },
        default = 0
    }
end

configuration_options =
{
    AddTitle("语言 / Language"),
    {
        name = "language",
        label = "语言 / Language",
        hover = "选择模组显示语言 / Select mod language.",
        options = {
            { description = "自动 / Auto", data = "auto" },
            { description = "简体中文", data = "zh" },
            { description = "English", data = "en" },
        },
        default = "auto"
    },
    AddTitle("键位"),
    {
        name = "sarkazdancer_skill",
        label = "暗影舞步键位",
        hover = '给你的按键找个座位。',
        options = keylist,
        default = 114
    },
    {
        name = "sarkazdancer_moondance_key",
        label = "月下舞步键位",
        hover = "夜晚独舞，或邀请鼠标指向的近距离玩家。",
        options = keylist,
        default = 120
    },
    AddTitle("声音"),
    {
        name = "sarkazdancer_moondance_bgm_volume",
        label = "月下舞步 BGM 音量",
        hover = "仅调整月下舞步的独立 BGM 音量。",
        options = {
            { description = "关闭", data = 0 },
            { description = "25%", data = 0.25 },
            { description = "50%", data = 0.5 },
            { description = "75%", data = 0.75 },
            { description = "100%", data = 1 },
        },
        default = 1
    },
    AddTitle('数值调整'),
    {
        name = "sarkazdancer_skill_sanity",
        label = "暗影舞步san消耗",
        options = {
            { description = "15", data = 15, hover = '月黑无限连' },
            { description = "20", data = 20, hover = '轻松的消耗' },
            { description = "25", data = 25, hover = '正常的消耗' },
        },
        default = 25
    },
    {
        name = "sarkazdancer_health",
        label = "最大生命上限",
        hover = '使用饮泣之刺升级会翻倍。',
        options = {
            { description = "初始血量为1，后续可以升级", data = 1, hover = '诅咒之刃' },
            { description = "5", data = 5, hover = 'M属性大爆发' },
            { description = "25", data = 25, hover = '三分之一麦之力' },
            { description = "50", data = 50, hover = '蓝毒' },
            { description = "75", data = 75, hover = '一麦之力' },
            { description = "100", data = 100, hover = '正常的血量' },
        },
        default = 1
    },
    {
        name = "sarkazdancer_tool_attack_cost",
        label = "手持工具攻击三维消耗",
        hover = "使用装备在手部的工具攻击时，生命、饱食度和理智各减少该数值。",
        options = {
            { description = "0", data = 0 },
            { description = "1", data = 1 },
            { description = "2", data = 2 },
        },
        default = 1
    },
    {
        name = "sarkazdancer_sabre_finiteuse",
        label = "无惧之刃是否具有耐久",
        options = {
            { description = "有耐久限制", data = true },
            { description = "无耐久限制", data = false },
        },
        default = true
    },
    {
        name = "sarkazdancer_basereflect",
        label = "反伤基础值",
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
        label = "反伤倍率",
        options = {
            { description = "0.2", data = 0.2 },
            { description = "0.4", data = 0.4 },
            { description = "0.6", data = 0.6 },
        },
        default = 0.4
    },
}
