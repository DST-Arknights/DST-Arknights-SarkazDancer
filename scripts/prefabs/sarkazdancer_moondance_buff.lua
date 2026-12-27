return ArkMakeBuff({
    name = "sarkazdancer_moondance_buff",
    icon_atlas = "images/sarkazdancer/skill_moondance.xml",
    icon_image = "skill_moondance.tex",
    title = function()
        return (STRINGS.SARKAZDANCER_BUFFS and STRINGS.SARKAZDANCER_BUFFS.MOONDANCE_TITLE) or "月下舞步"
    end,
    description = function()
        return (STRINGS.SARKAZDANCER_BUFFS and STRINGS.SARKAZDANCER_BUFFS.MOONDANCE_DESC)
            or "持续照明，每秒消耗饱食度回复生命与理智。\n移动即可结束起舞。"
    end,
})
