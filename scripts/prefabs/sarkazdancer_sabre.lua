local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_sabre.tex"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_sabre.xml"),
}

local function SetFxOwner(inst, owner)
    if inst.sarkazdancer_sabre_fx ~= nil and inst.sarkazdancer_sabre_fx:IsValid() then
        inst.sarkazdancer_sabre_fx:Remove()
    end
    inst.sarkazdancer_sabre_fx = nil
    inst._fxowner = owner

    if owner == nil then
        return
    end

    local fx = SpawnPrefab("sarkazdancer_sabre_fx1")
    if fx ~= nil then
        fx.AnimState:SetBank("sarkazdancer_sabre")
        fx.AnimState:SetBuild("sarkazdancer_items")
        fx.AnimState:PlayAnimation("swap_loop1", true)
        fx.entity:SetParent(owner.entity)
        fx.Follower:FollowSymbol(owner.GUID, "swap_object", 0, 0, 0, true)
        inst.sarkazdancer_sabre_fx = fx
    end
end

local function setdamage(inst)
    inst.sarkazdancer_sabre_level = inst.sarkazdancer_sabre_level or 0
    inst.components.planardamage.basedamage = 50 + inst.sarkazdancer_sabre_level * 5
end

local function onkill(inst, data)
    if data ~= nil and data.victim ~= nil and data.victim:HasTag("epic") then
        local victim = data.victim
        local attacker = data.attacker
        local handle = nil
        if inst.components.inventory ~= nil then
            for _, v in pairs(inst.components.inventory.equipslots) do
                if v ~= nil and v.prefab == "sarkazdancer_sabre" then
                    handle = v
                    break
                end
            end
        end
        if handle ~= nil then
            handle.sarkazdancer_sabre_level = handle.sarkazdancer_sabre_level or 0
            if attacker ~= nil and attacker.components.combat ~= nil and victim.components.health:IsDead() then
                if math.random() < .25 then
                    handle.sarkazdancer_sabre_level = handle.sarkazdancer_sabre_level + 1
                end
            end
            handle.sarkazdancer_sabre_level_fixed = (handle.sarkazdancer_sabre_level_fixed or 0) + 1
            if handle.sarkazdancer_sabre_level_fixed >= 4 then
                handle.sarkazdancer_sabre_level_fixed = 0
                handle.sarkazdancer_sabre_level = handle.sarkazdancer_sabre_level + 1
            end
            setdamage(handle)
        end
    end
end

local function DoRegen(inst, owner)
    local rate = 840 / (900 + 600 * owner.components.sanity:GetPercent())
    inst.components.finiteuses:Repair(rate)

    if inst.components.finiteuses:GetPercent() >= 1 then
        inst.regentask:Cancel()
        inst.regentask = nil
    end
end

local function StartRegen(inst, owner)
    if inst.regentask == nil then
        inst.regentask = inst:DoPeriodicTask(1, DoRegen, nil, owner)
    end
end

local function StopRegen(inst)
    if inst.regentask ~= nil then
        inst.regentask:Cancel()
        inst.regentask = nil
    end
end

local function onattack(inst, target, projectile)
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        if inst.regentask == nil and inst.components.equippable:IsEquipped() then
            local owner = inst.components.inventoryitem.owner
            if owner ~= nil and owner.components.sanity ~= nil then
                StartRegen(inst, owner)
            end
        end
    end
end

local function restoresanity(owner)
    if owner ~= nil and owner.components.sanity ~= nil then
        owner.components.sanity:DoDelta(1)
    end
end

local function onequip(inst, owner)
    owner.AnimState:OverrideSymbol("swap_object", "gladiia_trident", "000")
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
    SetFxOwner(inst, owner)
    inst:ListenForEvent("killed", onkill, owner)
    if owner.components.health ~= nil then
        owner.components.health.externalreductionmodifiers:SetModifier(inst, 5, "sarkazdancer_sabre")
    end
    if owner.components.sanity ~= nil then
        owner:ListenForEvent("attacked", restoresanity, owner)
        owner:ListenForEvent("onattackother", restoresanity, owner)
    end
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        if owner.components.sanity ~= nil then
            StartRegen(inst, owner)
        else
            StopRegen(inst)
        end
    end
end

local function onunequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_object")
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    SetFxOwner(inst, nil)
    if owner.components.health ~= nil then
        owner.components.health.externalreductionmodifiers:RemoveModifier(inst, "sarkazdancer_sabre")
    end
    owner:RemoveEventCallback("killed", onkill, owner)
    owner:RemoveEventCallback("attacked", restoresanity, owner)
    owner:RemoveEventCallback("onattackother", restoresanity, owner)
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        StopRegen(inst)
    end
end

local function OnPreLoad(inst, data)
    if data ~= nil and data.sarkazdancer_sabre_level then
        inst.sarkazdancer_sabre_level = data.sarkazdancer_sabre_level
    end
    setdamage(inst)
end

local function onsave(inst, data)
    data.sarkazdancer_sabre_level = inst.sarkazdancer_sabre_level or 0
end

local function OnDischarged(inst)
    if inst.components.sarkazdancer_sabre ~= nil then
        inst:RemoveComponent("sarkazdancer_sabre")
    end
end

local function OnCharged(inst)
    if inst.components.sarkazdancer_sabre == nil then
        inst:AddComponent("sarkazdancer_sabre")
    end
end

local function AcceptTest(inst, item)
    return item.prefab == "shadowheart"
end

local function onupgrade(inst, giver, item)
    inst.sarkazdancer_sabre_level = (inst.sarkazdancer_sabre_level or 0) + 1
    setdamage(inst)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst, "small")

    inst.AnimState:SetBank("sarkazdancer_sabre")
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("sarkazdancer_sabre")
    inst:AddTag("weapon")
    inst:AddTag("rechargeable")

    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_sabre.xml"
    inst:AddComponent("timer")
    inst:AddTag("shadowlevel")

    inst:AddComponent("weapon")
    inst:AddComponent("planardamage")
    inst.components.weapon:SetDamage(0)
    inst.components.weapon:SetRange(2)
    inst.components.planardamage.basedamage = 50
    inst.components.weapon:SetOnAttack(onattack)
    inst:ListenForEvent("sarkazdancer_sabre_onuseskill", onattack)

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(3)
    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader.onaccept = onupgrade

    inst:AddComponent("equippable")
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        inst:AddComponent("finiteuses")
        inst.components.finiteuses:SetMaxUses(500)
        inst.components.finiteuses:SetUses(500)
        inst.components.finiteuses:SetOnFinished(function()
            inst:Remove()
        end)
    end

    inst:AddComponent("sarkazdancer_sabre")
    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
    inst.components.rechargeable:SetOnChargedFn(OnCharged)

    inst:ListenForEvent("onremove", function()
        SetFxOwner(inst, nil)
        StopRegen(inst)
    end)

    inst.OnSave = onsave
    inst.OnPreLoad = OnPreLoad

    return inst
end

return Prefab("sarkazdancer_sabre", fn, assets)
