local SarkazdancerCurse = require("main/sarkazdancer_curse")

local assets =
{
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ANIM", "anim/sarkazdancer_crown.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_crown.xml"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_crown.tex"),
}

local CROWN_MODIFIER_KEY = "sarkazdancer_crown"
local CROWN_DAMAGE_MULT = 2.5

local function OnBlocked(owner, data)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_armour")
end

local function onequip(inst, owner)
    owner.AnimState:OverrideSymbol("swap_hat", "sarkazdancer_crown", "0")
    if owner.equipcoattask then
        owner.equipcoattask:Cancel()
        owner.equipcoattask = nil
    end
    owner.AnimState:Show("HAT")
    owner.AnimState:Show("HAIR_HAT")
    owner.AnimState:Hide("HAIR_NOHAT")
    if owner.components.combat ~= nil then
        owner.components.combat.truedamagemultipliers:SetModifier(inst, 1, CROWN_MODIFIER_KEY)
        owner.components.combat.externaldamagemultipliers:SetModifier(inst, CROWN_DAMAGE_MULT, CROWN_MODIFIER_KEY)
        if inst._crown_spmult_hook == nil then
            inst._crown_spmult_hook = function(next, combat_inst, target, weapon, multiplier, mount)
                return (next(combat_inst, target, weapon, multiplier, mount) or 1) * CROWN_DAMAGE_MULT
            end
        end
        ArkHookFunction(owner.components.combat, "customspdamagemultfn", inst._crown_spmult_hook)
    end
    inst:ListenForEvent("blocked", OnBlocked, owner)
    owner:ListenForEvent("onhitother", SarkazdancerCurse.OnHitOther)
    owner:AddTag("sarkazdancer_crown_equipped")
end

local function onunequip(inst, owner)
    if owner.components.combat ~= nil then
        owner.components.combat.truedamagemultipliers:RemoveModifier(inst, CROWN_MODIFIER_KEY)
        owner.components.combat.externaldamagemultipliers:RemoveModifier(inst, CROWN_MODIFIER_KEY)
        if inst._crown_spmult_hook ~= nil then
            ArkUnhookFunction(owner.components.combat, "customspdamagemultfn", inst._crown_spmult_hook)
            inst._crown_spmult_hook = nil
        end
    end
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    owner:RemoveEventCallback("onhitother", SarkazdancerCurse.OnHitOther)
    owner:RemoveTag("sarkazdancer_crown_equipped")
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("sarkazdancer_crown")
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("idle")
    inst.foleysound = "dontstarve/movement/foley/logarmour"
    MakeInventoryFloatable(inst, "small")

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(5)

    inst:AddTag("sarkazdancer_crown")
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddTag("hide_percentage")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_crown.xml"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable.walkspeedmult = 1 + TUNING.SARKAZDANCER_CROWN_SPEEDMULT
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    return inst
end

return Prefab("sarkazdancer_crown", fn, assets, { "abigail_vex_shadow_debuff" })
