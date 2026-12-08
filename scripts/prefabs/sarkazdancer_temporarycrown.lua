local SarkazdancerCurse = require("main/sarkazdancer_curse")

local assets =
{
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ANIM", "anim/sarkazdancer_crown.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_crown.xml"), --加载物品栏贴图
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_crown.tex"),
}

local function OnBlocked(owner, data)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_armour")
end

local function onequip(inst, owner) --装备
    owner.AnimState:OverrideSymbol("swap_hat", "sarkazdancer_crown", "0")
    if owner.equipcoattask then
        owner.equipcoattask:Cancel()
        owner.equipcoattask = nil
    end
    if inst.sarkazdancer_gown_resistfire then
        if owner.components.health ~= nil then
            owner.components.health.externalfiredamagemultipliers:SetModifier(inst, 0)
        end
    end
    owner.AnimState:Show("HAT")
    owner.AnimState:Show("HAIR_HAT")
    owner.AnimState:Hide("HAIR_NOHAT")
    inst:ListenForEvent("blocked", OnBlocked, owner)
    owner:ListenForEvent("onhitother", SarkazdancerCurse.OnHitOther)
end


local function onunequip(inst, owner) --脱下
    if inst.sarkazdancer_gown_resistfire then
        if owner.components.health ~= nil then
            owner.components.health.externalfiredamagemultipliers:SetModifier(inst, 1)
        end
    end
    owner.AnimState:ClearOverrideSymbol("swap_hat")
    owner.AnimState:Hide("HAT")
    owner.AnimState:Hide("HAIR_HAT")
    owner.AnimState:Show("HAIR_NOHAT")
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    owner:RemoveEventCallback("onhitother", SarkazdancerCurse.OnHitOther)
end



local function onload(inst, data, owner)
    if data ~= nil then
    end
end

local function onsave(inst, data)
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    inst:AddTag("hide_percentage")                 --隐藏耐久
    inst:AddTag("sarkazdancer_temporarycrown")    
    inst:AddTag("shadowlevel")

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("sarkazdancer_crown")  --动画 --SP软件里面动画的总名字
    inst.AnimState:SetBuild("sarkazdancer_items") --smcl文件的名字
    inst.AnimState:PlayAnimation("idle")          --丢地上的动画
    inst.foleysound = "dontstarve/movement/foley/logarmour"
    MakeInventoryFloatable(inst, "small")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("shadowlevel") --暗影等级
    inst.components.shadowlevel:SetDefaultLevel(1) --暗影等级1

    inst:AddComponent("inspectable") --可被检查组件

    inst:AddComponent("inventoryitem")
        inst.components.inventoryitem.imagename = "sarkazdancer_crown"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_crown.xml"      --加载物品栏贴图 mod物品必须有
    
    inst:AddComponent("equippable")                                                             --装备组件
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD                                      --装备的部位是头
    inst.components.equippable.walkspeedmult = 1 + TUNING.SARKAZDANCER_TEMPORARYCROWN_SPEEDMULT --移速加成0.1

    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst.OnLoad = onload
    inst.OnSave = onsave

    return inst
end

return Prefab("sarkazdancer_temporarycrown", fn, assets, { "abigail_vex_shadow_debuff" }) --生成这个预设物  代码为 sarkazdancer_crown
