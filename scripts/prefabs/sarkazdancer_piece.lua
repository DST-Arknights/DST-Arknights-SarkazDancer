local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_piece.xml"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_piece.tex"),
}

local SANITY_MOD_KEY = "sarkazdancer_piece"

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
        owner.components.sanity.externalmodifiers:SetModifier(inst, 9 / 60, SANITY_MOD_KEY)
        inst._sanity_owner = owner
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_piece")
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("idle")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_piece"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_piece.xml"
    inst:AddComponent("inspectable")

    inst.components.inventoryitem:SetOnPutInInventoryFn(OnPutInInventory)
    inst:ListenForEvent("exitlimbo", ClearSanityModifier)
    inst:ListenForEvent("onremove", ClearSanityModifier)

    MakeHauntableLaunch(inst)

    return inst
end

return Prefab("sarkazdancer_piece", fn, assets)
