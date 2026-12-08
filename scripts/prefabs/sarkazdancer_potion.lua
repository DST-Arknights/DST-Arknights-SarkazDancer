local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ANIM", "anim/halloween_potions.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_potion.xml"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_potion.tex"),
}
local prefabs = {}
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("halloween_potions")
    inst.AnimState:SetBuild("halloween_potions")
    inst.AnimState:PlayAnimation("bravery_large")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("stackable") --叠加
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_potion"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_potion.xml"

    inst:AddComponent("edible")
    inst.components.edible.healthvalue = -20
    inst.components.edible.hungervalue = -20
    inst.components.edible.sanityvalue = 200

    inst:AddComponent("inspectable")

    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_potion', fn, assets, prefabs)
