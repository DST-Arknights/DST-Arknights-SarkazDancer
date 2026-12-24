return ArkMakeBuff({
    name = "sarkazdancer_moonnew_buff",
    duration = 555,
    keepondespawn = true,
    icon_atlas = "images/sarkazdancer/sarkazdancer_thron.xml",
    icon_image = "sarkazdancer_thron.tex",
    title = function()
        return (STRINGS.SARKAZDANCER_BUFFS and STRINGS.SARKAZDANCER_BUFFS.MOONNEW_TITLE) or "暗影幕布"
    end,
    description = function()
        return (STRINGS.SARKAZDANCER_BUFFS and STRINGS.SARKAZDANCER_BUFFS.MOONNEW_DESC) or "暗影舞步视为月黑强化"
    end,
    OnAttached = function(inst, target)
        if target ~= nil and target:IsValid() then
            target:AddTag("sarkazdancer_moonnew")
        end
    end,
    OnDetached = function(inst, target)
        if target ~= nil and target:IsValid() then
            target:RemoveTag("sarkazdancer_moonnew")
        end
    end,
})
