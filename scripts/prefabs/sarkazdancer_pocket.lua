local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"), Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_pocket.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_pocket.tex"),
    Asset("INV_IMAGE", "sarkazdancer_pocket_open")
}
local prefabs = {}

local function OnOpen(inst)
    if not inst.components.inventoryitem:IsHeld() then
        inst.AnimState:PlayAnimation("open")
        inst.AnimState:PushAnimation("opend", false)
    else
        inst.AnimState:PlayAnimation("opend", false)
    end
    if inst._opentask ~= nil then
        inst._opentask:Cancel()
        inst._opentask = nil
    end
end

local function OnClose(inst)
    if not inst.components.inventoryitem:IsHeld() then
        inst.AnimState:PlayAnimation("close")
        inst.AnimState:PushAnimation("closed", false)
    else
        inst.AnimState:PlayAnimation("closed", false)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_pocket")
    inst.AnimState:SetBuild('sarkazdancer_items')
    inst.AnimState:PlayAnimation("closed")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup(TUNING.SARKAZDANCER_POCKET_WIDGET)
        end
        return inst
    end

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_pocket"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_pocket.xml"
    inst:AddComponent("inspectable")
    inst:AddComponent("container") --背包组件
    inst.components.container:WidgetSetup(TUNING.SARKAZDANCER_POCKET_WIDGET)
    inst.components.container.canbeopened = true
    inst.components.container.onopenfn = OnOpen
    inst.components.container.onclosefn = OnClose
    inst:AddComponent("preserver")
    inst.components.preserver:SetPerishRateMultiplier(0)

    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_pocket', fn, assets, prefabs)
