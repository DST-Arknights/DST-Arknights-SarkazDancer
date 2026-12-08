local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_sabre.tex"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_sabre.xml"),
}
local prefabs =
{
} --加载相关预制物

-- 武器装备动画切换
local function SetFxOwner(inst, owner)
    if inst.sarkazdancer_sabre_fx == nil then
        inst.sarkazdancer_sabre_fx = SpawnPrefab("sarkazdancer_sabre_fx1")
    elseif inst.sarkazdancer_sabre_fx ~= nil and inst.sarkazdancer_sabre_fx:IsValid() then
        inst.sarkazdancer_sabre_fx:Remove()
        inst.sarkazdancer_sabre_fx = SpawnPrefab("sarkazdancer_sabre_fx1")
    end
    inst._fxowner = owner
    inst.sarkazdancer_sabre_fx.AnimState:SetBank("sarkazdancer_sabre") --地上动画
    inst.sarkazdancer_sabre_fx.AnimState:SetBuild("sarkazdancer_items")
    inst.sarkazdancer_sabre_fx.AnimState:PlayAnimation("swap_loop1", true)
    if owner ~= nil then
        inst.sarkazdancer_sabre_fx.entity:SetParent(owner.entity)

        inst.sarkazdancer_sabre_fx.Follower:FollowSymbol(owner.GUID, "swap_object", 0, 0, 0, true)
    else
        --pass
    end
end

local function setdamage(inst)
    if not inst.sarkazdancer_sabre_level then
        inst.sarkazdancer_sabre_level = 0
    end
    if inst.sarkazdancer_sabre_level then
        --print("inst.sarkazdancer_sabre_level=", inst.sarkazdancer_sabre_level)
        inst.components.planardamage.basedamage = 50 + inst.sarkazdancer_sabre_level * 5
    end
end


local function onkill(inst, data) --25%概率提升，但每4次有一次固定升级
    if data.victim:HasTag("epic") then
        local victim = data.victim
        local attacker = data.attacker
        local handle = nil
        if inst.components.inventory then
            for _, v in pairs(inst.components.inventory.equipslots) do
                if v and v.prefab == 'sarkazdancer_sabre' then
                    handle = v
                    break
                end
            end
        end
        if handle then
            if not handle.sarkazdancer_sabre_level then
                handle.sarkazdancer_sabre_level = 0
            end
            if attacker and attacker.components.combat and victim.components.health:IsDead() then
                if math.random() < .25 then
                    handle.sarkazdancer_sabre_level = handle.sarkazdancer_sabre_level + 1
                end
            end
            if not handle.sarkazdancer_sabre_level_fixed then
                handle.sarkazdancer_sabre_level_fixed = 0
            end
            handle.sarkazdancer_sabre_level_fixed = handle.sarkazdancer_sabre_level_fixed + 1
            if handle.sarkazdancer_sabre_level_fixed >= 4 then
                handle.sarkazdancer_sabre_level_fixed = 0
                handle.sarkazdancer_sabre_level = handle.sarkazdancer_sabre_level + 1
            end
            setdamage(handle)
        end
    end
end

local function DoRegen(inst, owner)
    local rate = 840 / (900 + 600 * owner.components.sanity:GetPercent())
    inst.components.finiteuses:Repair(rate)

    if inst.components.finiteuses:GetPercent() >= 1 then
        inst.regentask:Cancel()
        inst.regentask = nil
    end
end

local function StartRegen(inst, owner)
    if inst.regentask == nil then
        inst.regentask = inst:DoPeriodicTask(1, DoRegen, nil, owner)
    end
end

local function StopRegen(inst)
    if inst.regentask ~= nil then
        inst.regentask:Cancel()
        inst.regentask = nil
    end
end

local function onattack(inst, target, projectile)
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        if inst.regentask == nil and inst.components.equippable:IsEquipped() then
            local owner = inst.components.inventoryitem.owner
            if owner ~= nil and owner.components.sanity ~= nil then
                StartRegen(inst, owner)
            end
        end
    end
end

local function restoresanity(owner)
    if owner and owner.components.sanity then
        owner.components.sanity:DoDelta(1)
    end
end

local function onequip(inst, owner) --装备
    owner.AnimState:OverrideSymbol("swap_object", "gladiia_trident", "000")
    --替换的动画部件	使用的动画	替换的文件夹（注意这里也是文件夹的名字）
    owner.AnimState:Show("ARM_carry")
    owner.AnimState:Hide("ARM_normal")
    SetFxOwner(inst, owner)
    inst:ListenForEvent("killed", onkill, owner)
    owner.components.health.externalreductionmodifiers:SetModifier(inst, 5, "sarkazdancer_sabre") --5减伤
    if owner.components.sanity then
        owner:ListenForEvent("attacked", restoresanity, owner)
        owner:ListenForEvent("onattackother", restoresanity, owner)
    end
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        if owner.components.sanity ~= nil then
            StartRegen(inst, owner)
        else
            StopRegen(inst)
        end
    end
end

local function onunequip(inst, owner) --解除装备
    owner.AnimState:Hide("ARM_carry")
    owner.AnimState:Show("ARM_normal")
    SetFxOwner(inst, nil)
    owner.components.health.externalreductionmodifiers:SetModifier(inst, 0, "sarkazdancer_sabre") --5减伤
    owner:RemoveEventCallback("killed", onkill, owner)
    owner:RemoveEventCallback("attacked", restoresanity, owner)
    owner:RemoveEventCallback("onattackother", restoresanity, owner)
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        StopRegen(inst)
    end
end

local function OnPreLoad(inst, data)
    if data.sarkazdancer_sabre_level then
        inst.sarkazdancer_sabre_level = data.sarkazdancer_sabre_level
    end
    setdamage(inst)
end


local function onsave(inst, data)
    data.sarkazdancer_sabre_level = inst.sarkazdancer_sabre_level or 0
end

local function OnDischarged(inst)
    if inst.components.sarkazdancer_sabre ~= nil then
        inst:RemoveComponent("sarkazdancer_sabre")
    end
end

local function OnCharged(inst)
    if inst.components.sarkazdancer_sabre == nil then
        inst:AddComponent("sarkazdancer_sabre")
    end
end

local function AcceptTest(inst, item)
    if item.prefab == "shadowheart" then
        return true
    end
    return false
end

local function onupgrade(inst, giver, item)
    if inst then
        if not inst.sarkazdancer_sabre_level then
            inst.sarkazdancer_sabre_level = 0
        end
        inst.sarkazdancer_sabre_level = inst.sarkazdancer_sabre_level + 1

        setdamage(inst)
    end
end

local function fn()
    local inst = CreateEntity() -- 创建一个游戏实体实例

    -- 为实体添加变换组件，使其能够进行位置、旋转等变换操作
    inst.entity:AddTransform()
    -- 为实体添加动画状态组件，以便其可以播放动画
    inst.entity:AddAnimState()
    -- 为实体添加声音发射器组件，使其能够播放音效
    inst.entity:AddSoundEmitter()
    -- 为实体添加网络组件，以支持网络同步功能
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)            --物理
    MakeInventoryFloatable(inst, "small") --漂浮

    ------------------------------------------------------------------------------
    inst.AnimState:SetBank("sarkazdancer_sabre")
    inst.AnimState:SetBuild("sarkazdancer_items")
    inst.AnimState:PlayAnimation("idle")
    -- 设置动画
    ------------------------------------------------------------------------------
    inst:AddTag("sarkazdancer_sabre")
    inst:AddTag("weapon")
    inst:AddTag("rechargeable")

    -- 设置实体为原始状态，这通常是在实体创建时进行的初始化设置
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end
    ------------------------------------------------------------------------------
    -- 添加“可检查”组件，使实体具有被玩家检查的能力
    inst:AddComponent("inspectable")
    -- 添加“库存物品”组件，使实体能够被放入库存中
    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_sabre.xml" --物品图标
    ------------------------------------------------------------------------------
    inst:AddComponent("timer")
    inst:AddTag("shadowlevel")

    -- 给实体添加武器组件
    inst:AddComponent("weapon")
    inst:AddComponent("planardamage")
    inst.components.weapon:SetDamage(0)          --初始基础伤害
    inst.components.weapon:SetRange(2)           --攻击距离
    inst.components.planardamage.basedamage = 50 --初始位面伤害
    inst.components.weapon:SetOnAttack(onattack)
    inst:ListenForEvent("sarkazdancer_sabre_onuseskill", onattack)
    ------------------------------------------------------------------------------

    inst:AddComponent("shadowlevel") --暗影等级
    inst.components.shadowlevel:SetDefaultLevel(3)
    inst:AddComponent("trader")
    inst.components.trader:SetAcceptTest(AcceptTest)
    inst.components.trader.onaccept = onupgrade
    -- 添加装备组件

    inst:AddComponent("equippable")
    -- 设置装备时的回调函数
    inst.components.equippable:SetOnEquip(onequip)
    -- 设置卸载装备时的回调函数
    inst.components.equippable:SetOnUnequip(onunequip)
    if TUNING.SARKAZDANCER_SABRE_FINITEUSE then
        inst:AddComponent("finiteuses") --使用次数（叫耐久也可以）
        inst.components.finiteuses:SetMaxUses(500)
        inst.components.finiteuses:SetUses(500)
        inst.components.finiteuses:SetOnFinished(function()
            inst:Remove()
        end) --没有耐久了移除武器
    end

    ------------------------------------------------------------------------------
    --inst:AddComponent("useableitem")

    inst:AddComponent("sarkazdancer_sabre")
    inst:AddComponent("rechargeable")
    inst.components.rechargeable:SetOnDischargedFn(OnDischarged)
    inst.components.rechargeable:SetOnChargedFn(OnCharged)
    ------------------------------------------------------------------------------

    inst.OnSave = onsave
    inst.OnPreLoad = OnPreLoad

    return inst --返回物品
end

return Prefab("sarkazdancer_sabre", fn, assets)
-- Prefab("预制体名",创建预制体的函数fn,美术资源assets,其他预制体的引用prefabs)
