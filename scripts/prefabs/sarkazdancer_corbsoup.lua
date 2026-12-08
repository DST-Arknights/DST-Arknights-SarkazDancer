local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"), Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_corbsoup.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_corbsoup.tex")
}




local prefabs = {}
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_corbsoup")
    inst.AnimState:SetBuild('sarkazdancer_items')
    inst.AnimState:PlayAnimation("idle")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddTag("preparedfood")
    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem") --拾取
    inst.components.inventoryitem.imagename = "sarkazdancer_corbsoup"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_corbsoup.xml"


    inst:AddComponent("edible")
    inst.components.edible.healthvalue = 10
    inst.components.edible.hungervalue = 90
    inst.components.edible.sanityvalue = 5
    inst.components.edible.temperaturedelta = 15
    inst.components.edible.temperatureduration = 30 --1天


    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.SARKAZDANCER_BRAISEDEGGPLANT_PERISHTIMETIME)
    inst.components.perishable:StartPerishing()
    inst.components.perishable.onperishreplacement = "spoiled_food"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_corbsoup', fn, assets, prefabs)
