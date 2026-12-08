local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),        Asset("ANIM", "anim/sarkazdancer_items.zip"),  
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_piece.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_piece.tex")
}
local prefabs = {}

local owner1
local function onputininventory(inst, owner)
    if owner and owner.components.sanity and not owner:HasTag("sarkazdancer") then
        owner.components.sanity.externalmodifiers:SetModifier(inst, 9/ 60, "sarkazdancer_thron")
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
    inst.AnimState:SetBank("sarkazdancer_piece")
    inst.AnimState:SetBuild('sarkazdancer_items')
    inst.AnimState:PlayAnimation("idle")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("stackable") --叠加
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_piece"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_piece.xml"
    inst:AddComponent("inspectable")


    inst.components.inventoryitem:SetOnPutInInventoryFn(onputininventory)
    inst:ListenForEvent('exitlimbo', OnExitLimbo)

    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_piece', fn, assets, prefabs)
