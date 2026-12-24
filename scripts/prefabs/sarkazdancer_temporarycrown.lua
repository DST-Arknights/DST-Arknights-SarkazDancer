local SarkazdancerCurse = require("main/sarkazdancer_curse")

local assets =
{
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ANIM", "anim/sarkazdancer_crown.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_crown.xml"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_crown.tex"),
}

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
    inst:ListenForEvent("blocked", OnBlocked, owner)
    owner:ListenForEvent("onhitother", SarkazdancerCurse.OnHitOther)
end

local function onunequip(inst, owner)
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    owner:RemoveEventCallback("onhitother", SarkazdancerCurse.OnHitOther)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst:AddTag("hide_percentage")
    inst:AddTag("sarkazdancer_temporarycrown")
    inst:AddTag("shadowlevel")

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("sarkazdancer_crown")
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("idle")
    inst.foleysound = "dontstarve/movement/foley/logarmour"
    MakeInventoryFloatable(inst, "small")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("shadowlevel")
    inst.components.shadowlevel:SetDefaultLevel(1)

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_crown"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_crown.xml"

    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD
    inst.components.equippable.walkspeedmult = 1 + TUNING.SARKAZDANCER_TEMPORARYCROWN_SPEEDMULT
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    return inst
end

return Prefab("sarkazdancer_temporarycrown", fn, assets, { "abigail_vex_shadow_debuff" })
