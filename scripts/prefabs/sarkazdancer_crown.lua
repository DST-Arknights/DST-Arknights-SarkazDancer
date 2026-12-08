--[[“文明的存续”（黑冠）
头部装备，移速＋15％，暗影等级5，
造成的所有伤害改为真伤，且伤害提升150％。
（理论上真伤不吃辣闪和大头2.0）
主动：可以全图传送，CD：150秒
理论上一个档有且只有一个黑冠。
补充彩蛋？
魔王的怒火：检测检查世界上是否只有一个黑冠，如果黑冠＞1，直接崩档
检视描述：“小小的黑色王冠。”
“文明的存续”（黑冠）获取途径：
在远古整塔前面那个远古箱子，首次给里面塞以下6个东西后给予“文明的存续”。
1个未叙魔王残片，1个暗影秘典，1个饮泣之刺，
1个无惧之刃，1个暗影伞，1个暗影槌]]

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
    owner:AddTag("sarkazdancer_crown_equipped")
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
    owner:RemoveTag("sarkazdancer_crown_equipped")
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

    MakeInventoryPhysics(inst)
    inst.AnimState:SetBank("sarkazdancer_crown")  --动画 --SP软件里面动画的总名字
    inst.AnimState:SetBuild("sarkazdancer_items") --smcl文件的名字
    inst.AnimState:PlayAnimation("idle")          --丢地上的动画
    inst.foleysound = "dontstarve/movement/foley/logarmour"
    MakeInventoryFloatable(inst, "small")

    inst:AddComponent("shadowlevel") --暗影等级
    inst.components.shadowlevel:SetDefaultLevel(5)

    inst:AddTag("sarkazdancer_crown")
    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable") --可被检查组件
    inst:AddTag("hide_percentage")   --隐藏耐久

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_crown.xml" --加载物品栏贴图 mod物品必须有
    --[[ inst:AddComponent("waterproofer")                                                         --防雨组件  （括号里面可以直接填数字）
    inst.components.waterproofer:SetEffectiveness(0)                                          --0防雨
]]
    --[[inst:AddComponent("insulator")                                                            --温度隔绝组件（括号里可以直接天数字就是保温多少秒）
    inst.components.insulator:SetInsulation(0)]]

    inst:AddComponent("equippable")                                                    --装备组件
    inst.components.equippable.equipslot = EQUIPSLOTS.HEAD                             --装备的部位是身体
    inst.components.equippable.walkspeedmult = 1 + TUNING.SARKAZDANCER_CROWN_SPEEDMULT --移速加成
    --[[inst:AddComponent("trader")                            --交易组件
    inst.components.trader:SetAcceptTest(AcceptTest)       --检测是否需要
    inst.components.trader.onaccept = upgrade_armor        --需要时属性提升
    inst.components.trader.onrefuse = refuse               --不需要时]]

    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)



    inst.OnLoad = onload
    inst.OnSave = onsave
    -- inst.OnPreLoad = onpreload


    return inst
end

return Prefab("sarkazdancer_crown", fn, assets, { "abigail_vex_shadow_debuff" }) --生成这个预设物  代码为 sarkazdancer_crown
