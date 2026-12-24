local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_thron.xml"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_thron.tex"),
}

local SANITY_MOD_KEY = "sarkazdancer_thron"

local function GetSanityAura(inst, observer)
    if observer ~= nil and (observer:HasTag("sarkazdancer") or observer.prefab == "maxwell" or observer.prefab == "waxwell") then
        return 0
    end
    return -TUNING.SARKAZDANCER_THRON_SANITYAURA
end

local function ClearSanityModifier(inst)
    local owner = inst._sanity_owner
    inst._sanity_owner = nil
    if owner ~= nil and owner:IsValid() and owner.components.sanity ~= nil and owner.components.sanity.externalmodifiers ~= nil then
        owner.components.sanity.externalmodifiers:RemoveModifier(inst, SANITY_MOD_KEY)
    end
end

local function OnPutInInventory(inst, owner)
    ClearSanityModifier(inst)
    if owner ~= nil and owner.components.sanity ~= nil and owner.components.sanity.externalmodifiers ~= nil
        and not owner:HasTag("sarkazdancer") then
        owner.components.sanity.externalmodifiers:SetModifier(inst, -150 / 60, SANITY_MOD_KEY)
        inst._sanity_owner = owner
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:AddLight()
    inst.Light:Enable(true)
    inst.Light:SetFalloff(1)
    inst.Light:SetIntensity(0.5)
    inst.Light:SetRadius(8)
    inst.Light:SetColour(235 / 255, 121 / 255, 12 / 255)
    inst:AddTag("sarkazdancer_thron")

    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aura = -TUNING.SARKAZDANCER_THRON_SANITYAURA
    inst.components.sanityaura.aurafn = GetSanityAura

    inst.AnimState:SetBank("sarkazdancer_thron")
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("idle")
    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_thron"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_thron.xml"
    inst:AddComponent("inspectable")
    inst:AddComponent("sarkazdancer_thron")

    MakeHauntableLaunch(inst)

    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst:ListenForEvent("exitlimbo", ClearSanityModifier)
    inst:ListenForEvent("onremove", ClearSanityModifier)

    return inst
end

return Prefab("sarkazdancer_thron", fn, assets)
