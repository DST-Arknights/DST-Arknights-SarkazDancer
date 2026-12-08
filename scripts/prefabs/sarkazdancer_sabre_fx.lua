local assets =
{
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ANIM", "anim/sarkazdancer.zip"),
}

local function fn1()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddFollower()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("sarkazdancer_sabre") --地上动画
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("swap_loop1", true)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    return inst
end

local function fn2()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()
    inst.entity:AddFollower()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("sarkazdancer_sabre") --地上动画
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("swap_loop2", true)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("NOBLOCK")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    return inst
end

return Prefab("sarkazdancer_sabre_fx1", fn1, assets), Prefab("sarkazdancer_sabre_fx2", fn2, assets)
