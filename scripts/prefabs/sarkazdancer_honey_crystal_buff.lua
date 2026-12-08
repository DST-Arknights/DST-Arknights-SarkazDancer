local WORK_ACTIONS = {
    ACTIONS.CHOP,
    ACTIONS.MINE,
    ACTIONS.HAMMER,
    ACTIONS.DIG,
    ACTIONS.NET,
}

local function RemoveBonus(inst)
    local target = inst.components.debuff ~= nil and inst.components.debuff.target or nil
    if target ~= nil and target:IsValid() and target.components.workmultiplier ~= nil then
        for _, action in ipairs(WORK_ACTIONS) do
            target.components.workmultiplier:RemoveMultiplier(action, inst)
        end
    end
end

local function OnAttached(inst, target)
    inst.entity:SetParent(target.entity)
    inst.Transform:SetPosition(0, 0, 0)

    if target.components.workmultiplier == nil then
        target:AddComponent("workmultiplier")
    end
    for _, action in ipairs(WORK_ACTIONS) do
        target.components.workmultiplier:AddMultiplier(action, 2, inst)
    end

    inst.components.timer:StartTimer("duration", TUNING.SARKAZDANCER_HONEY_CRYSTAL_DURATION)
end

local function OnExtended(inst)
    if inst.components.timer:TimerExists("duration") then
        inst.components.timer:SetTimeLeft("duration", TUNING.SARKAZDANCER_HONEY_CRYSTAL_DURATION)
    else
        inst.components.timer:StartTimer("duration", TUNING.SARKAZDANCER_HONEY_CRYSTAL_DURATION)
    end
end

local function OnDetached(inst)
    RemoveBonus(inst)
    inst:Remove()
end

local function OnTimerDone(inst, data)
    if data.name == "duration" then
        inst.components.debuff:Stop()
    end
end

local function fn()
    local inst = CreateEntity()
    inst.entity:AddTransform()

    inst:AddTag("CLASSIFIED")
    inst.persists = false

    inst:AddComponent("debuff")
    inst.components.debuff:SetAttachedFn(OnAttached)
    inst.components.debuff:SetExtendedFn(OnExtended)
    inst.components.debuff:SetDetachedFn(OnDetached)

    inst:AddComponent("timer")
    inst:ListenForEvent("timerdone", OnTimerDone)
    inst.OnRemoveEntity = RemoveBonus

    return inst
end

return Prefab("sarkazdancer_honey_crystal_buff", fn)