local WORK_ACTIONS = {
    ACTIONS.CHOP,
    ACTIONS.MINE,
    ACTIONS.HAMMER,
    ACTIONS.DIG,
    ACTIONS.NET,
}

local function ApplyBonus(inst, target)
    if target == nil or not target:IsValid() then
        return
    end
    if target.components.workmultiplier == nil then
        target:AddComponent("workmultiplier")
    end
    for _, action in ipairs(WORK_ACTIONS) do
        target.components.workmultiplier:AddMultiplier(action, 2, inst)
    end
end

local function RemoveBonus(inst, target)
    target = target or (inst.components.debuff ~= nil and inst.components.debuff.target or nil)
    if target ~= nil and target:IsValid() and target.components.workmultiplier ~= nil then
        for _, action in ipairs(WORK_ACTIONS) do
            target.components.workmultiplier:RemoveMultiplier(action, inst)
        end
    end
end

return ArkMakeBuff({
    name = "sarkazdancer_honey_crystal_buff",
    duration = TUNING.SARKAZDANCER_HONEY_CRYSTAL_DURATION,
    icon_atlas = "images/sarkazdancer/skill_moondance.xml",
    icon_image = "skill_moondance.tex",
    title = function()
        return (STRINGS.SARKAZDANCER_BUFFS and STRINGS.SARKAZDANCER_BUFFS.HONEY_CRYSTAL_TITLE) or "蜜晶祝福"
    end,
    description = function()
        return (STRINGS.SARKAZDANCER_BUFFS and STRINGS.SARKAZDANCER_BUFFS.HONEY_CRYSTAL_DESC) or "劳作效率翻倍"
    end,
    OnAttached = function(inst, target)
        ApplyBonus(inst, target)
    end,
    OnExtended = function(inst, target)
        ApplyBonus(inst, target)
    end,
    OnDetached = function(inst, target)
        RemoveBonus(inst, target)
    end,
})
