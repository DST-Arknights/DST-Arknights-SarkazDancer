local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ANIM", "anim/sarkazdancer_doll.zip"),
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_doll.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_doll.tex"),
    Asset("SOUNDPACKAGE", "sound/sarkazdancer_doll.fev"), --bgm音效
    Asset("SOUND", "sound/sarkazdancer_doll.fsb"),
}
local prefabs = {}
local function OnEquip(inst, owner)
    owner.AnimState:Show("ARM_carry")  --装备武器后，持有者 持有之手 显示出来
    owner.AnimState:Hide("ARM_normal") --装备武器后，持有者 空闲之手 隐藏 （在动画里，持有手 和 空闲手 是 在一起的，根据不同的情况 来选择 谁隐藏 谁显示）
    owner.AnimState:SetMultiSymbolExchange("swap_object", "hand")
    owner.AnimState:OverrideSymbol("swap_object", "sarkazdancer_doll", "0")
    owner:AddTag("sarkazdancer_notarget") --装备时，给持有者 添加 不被仇恨的标签
    owner:AddTag("notarget")              --装备时，给持有者 添加 不被仇恨的标签
    if inst.sarkazdancer_doll_given then
        if owner.components.drownable and owner.components.drownable.enabled then
            owner.components.drownable.enabled = false
            owner.Physics:ClearCollisionMask()
            owner.Physics:CollidesWith(COLLISION.GROUND)
            owner.Physics:CollidesWith(COLLISION.OBSTACLES)
            owner.Physics:CollidesWith(COLLISION.SMALLOBSTACLES)
            owner.Physics:CollidesWith(COLLISION.CHARACTERS)
            owner.Physics:CollidesWith(COLLISION.GIANTS)
        else
            inst.owner_cant_drown = true
        end
    end
end


local function OnUnequip(inst, owner)
    owner.AnimState:ClearSymbolExchanges()
    owner.AnimState:ClearOverrideSymbol("swap_object")
    owner.AnimState:Hide("ARM_carry")            --卸下武器后，持有者 持有之手 隐藏
    owner.AnimState:Show("ARM_normal")           --卸下武器后，持有者 空闲之手 显示（原理同上）
    if owner:HasTag("sarkazdancer_notarget") then
        owner:RemoveTag("sarkazdancer_notarget") --卸下时，移除 不被仇恨的标签
        owner:RemoveTag("notarget")              --卸下时，移除 不被仇恨的标签
    end
    inst.SoundEmitter:KillSound("sarkazdancer_doll_undertide")
    inst.sarkazdancer_doll_playing = false
    if inst.sarkazdancer_doll_given then
        if (not inst.owner_cant_drown) and owner.components.drownable then
            owner.Physics:ClearCollisionMask()
            owner.components.drownable.enabled = true
            owner.Physics:CollidesWith(COLLISION.GROUND)
            owner.Physics:CollidesWith(COLLISION.WORLD)
            owner.Physics:CollidesWith(COLLISION.OBSTACLES)
            owner.Physics:CollidesWith(COLLISION.SMALLOBSTACLES)
            owner.Physics:CollidesWith(COLLISION.CHARACTERS)
            owner.Physics:CollidesWith(COLLISION.GIANTS)
        else
            inst.owner_cant_drown = false
        end
    end
end

local function onuse(inst)
    if inst.sarkazdancer_doll_playing then
        inst.sarkazdancer_doll_playing = false
        inst.SoundEmitter:KillSound("sarkazdancer_doll_undertide")
    else
        inst.sarkazdancer_doll_playing = true
        inst.SoundEmitter:PlaySound("sarkazdancer_doll/undertide/undertide", "sarkazdancer_doll_undertide", 0.5)
    end
    return false
end

local function AcceptTest(inst, item)
    --print('item.prefab=', item.prefab)
    --print('item.prefabname=', item.prefabname)
    --print("item.replica.named._name:value()", item.replica.named and item.replica.named._name:value() or "nil")
    local sketchname = item.GetSpecificSketchPrefab and item:GetSpecificSketchPrefab() or nil
    if sketchname and sketchname == "chesspiece_crabking_sketch" then
        return true
    elseif item.prefab == "cane" then
        return true
    else
        return false
    end
end

local function upgrade(inst, giver, item)
    if item.prefab == "cane" then
        inst.sarkazdancer_cane_given = true
        inst.components.equippable.walkspeedmult = 1 + 0.25 --移速加成
    else
        inst.sarkazdancer_doll_given = true
    end
end

local function refuse(inst, giver, item)
    if giver.components.talker then
        giver.components.talker:Say(STRINGS.sarkazdancer_gown_refuse)
    end
end
local OnLoad = function(inst, data)
    if data ~= nil then
        inst.sarkazdancer_doll_given = data.sarkazdancer_doll_given
        inst.sarkazdancer_cane_given = data.sarkazdancer_cane_given
    end
    if inst.sarkazdancer_cane_given then
        inst.components.equippable.walkspeedmult = 1 + 0.25 --移速加成
    end
end
local OnSave = function(inst, data)
    data.sarkazdancer_doll_given = inst.sarkazdancer_doll_given
    data.sarkazdancer_cane_given = inst.sarkazdancer_cane_given
end


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_doll")
    inst.AnimState:SetBuild('sarkazdancer_items')
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("sarkazdancer_doll")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("useableitem")
    inst.components.useableitem:SetOnUseFn(onuse)

    inst:AddComponent("trader")                      --交易组件
    inst.components.trader:SetAcceptTest(AcceptTest) --检测是否需要
    inst.components.trader.onaccept = upgrade        --需要时属性提升
    inst.components.trader.onrefuse = refuse         --不需要时

    inst:AddComponent("equippable")
    inst.components.equippable.dapperness = TUNING.SARKAZDANCER_DARPERNESS
    inst.components.equippable:SetOnEquip(OnEquip)
    inst.components.equippable:SetOnUnequip(OnUnequip)

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_doll"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_doll.xml"
    inst:AddComponent("inspectable")

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_doll', fn, assets, prefabs)
