local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"), Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_thron.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_thron.tex")
}
local prefabs = {}
local owner1
local function onputininventory(inst, owner)
    if owner and owner.components.sanity and not owner:HasTag("sarkazdancer") then
        owner.components.sanity.externalmodifiers:SetModifier(inst, -150 / 60, "sarkazdancer_thron")
    end
    owner1 = owner
end

local function OnExitLimbo(inst)
    if owner1 and owner1.components.sanity and owner1.components.sanity.externalmodifiers then
        owner1.components.sanity.externalmodifiers:SetModifier(inst, 0, "sarkazdancer_thron")
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.entity:AddLight() --添加发光
    inst.Light:Enable(true)
    inst.Light:SetFalloff(1)
    inst.Light:SetIntensity(0.5)
    inst.Light:SetRadius(8)
    inst.Light:SetColour(235 / 255, 121 / 255, 12 / 255)
    inst:AddTag("sarkazdancer_thron")

    inst:AddComponent("sanityaura")
    inst.components.sanityaura.aura = -TUNING.SARKAZDANCER_THRON_SANITYAURA

    inst.AnimState:SetBank("sarkazdancer_thron")
    inst.AnimState:SetBuild('sarkazdancer_items')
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

    inst.components.inventoryitem:SetOnPutInInventoryFn(onputininventory)
    inst:ListenForEvent('exitlimbo', OnExitLimbo)

    return inst
end
return Prefab('sarkazdancer_thron', fn, assets, prefabs)
