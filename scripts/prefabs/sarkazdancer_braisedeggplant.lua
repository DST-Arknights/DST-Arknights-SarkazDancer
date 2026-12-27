local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"), Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_braisedeggplant.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_braisedeggplant.tex")
}
local prefabs = {}

local function OnEat(inst, eater)
    if eater and eater:HasTag("player") then
        eater:AddDebuff("buff_playerabsorption", "buff_playerabsorption")
        eater:AddDebuff("buff_attack", "buff_attack")
    end
end
local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_braisedeggplant")
    inst.AnimState:SetBuild('sarkazdancer_items')
    inst.AnimState:PlayAnimation("idle")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst:AddTag("preparedfood")
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    inst:AddComponent("inventoryitem") --拾取
    inst.components.inventoryitem.imagename = "sarkazdancer_braisedeggplant"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_braisedeggplant.xml"
    inst:AddComponent("inspectable")

    inst:AddComponent("edible")
    inst.components.edible.healthvalue = 35
    inst.components.edible.hungervalue = 75
    inst.components.edible.sanityvalue = 15
    inst.components.edible:SetOnEatenFn(OnEat)

    inst:AddComponent("perishable")
    inst.components.perishable:SetPerishTime(TUNING.SARKAZDANCER_BRAISEDEGGPLANT_PERISHTIMETIME)
    inst.components.perishable:StartPerishing()
    inst.components.perishable.onperishreplacement = "spoiled_food"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_braisedeggplant', fn, assets, prefabs)
