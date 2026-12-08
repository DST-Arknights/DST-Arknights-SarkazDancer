local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"),
    Asset("ANIM", "anim/sarkazdancer_items.zip"),
    Asset("ATLAS",
        "images/sarkazdancer/sarkazdancer_gown.xml"),
    Asset("IMAGE",
        "images/sarkazdancer/sarkazdancer_gown.tex")
}

local prefabs = {}

local function OnBlocked(owner, data)
    owner.SoundEmitter:PlaySound("dontstarve/wilson/hit_scalemail")
    --[[ if data.attacker ~= nil and
        not (data.attacker.components.health ~= nil and data.attacker.components.health:IsDead()) and
        (data.weapon == nil or ((data.weapon.components.weapon == nil or data.weapon.components.weapon.projectile == nil) and data.weapon.components.projectile == nil)) and
        data.attacker.components.burnable ~= nil and
        not data.redirected and
        not data.attacker:HasTag("thorny") then
        data.attacker.components.burnable:Ignite(nil, nil, owner)
    end]]
end

local SHIELD_DURATION = 10 * FRAMES
local SHIELD_VARIATIONS = 3
local MAIN_SHIELD_CD = 1.2

local RESISTANCES = -- NOTES(JBK): Keep in sync in skilltree_wortox. [ASRPS]
{
    "_combat",
    "explosive",
    "quakedebris",
    "lunarhaildebris",
    "caveindebris",
    "trapdamage",
}

for j = 0, 3, 3 do
    for i = 1, SHIELD_VARIATIONS do
        table.insert(prefabs, "shadow_shield" .. tostring(j + i))
    end
end


local function PickShield(inst)
    local t = GetTime()
    local flipoffset = math.random() < .5 and SHIELD_VARIATIONS or 0

    --variation 3 is the main shield
    local dt = t - inst.lastmainshield
    if dt >= MAIN_SHIELD_CD then
        inst.lastmainshield = t
        return flipoffset + 3
    end

    local rnd = math.random()
    if rnd < dt / MAIN_SHIELD_CD then
        inst.lastmainshield = t
        return flipoffset + 3
    end

    return flipoffset + (rnd < dt / (MAIN_SHIELD_CD * 2) + .5 and 2 or 1)
end


local function OnShieldOver(inst, OnResistDamage)
    inst.task = nil
    for i, v in ipairs(RESISTANCES) do
        inst.components.resistance:RemoveResistance(v)
    end
    inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
end

local function OnResistDamage(inst) --, damage)
    local owner = inst.components.inventoryitem:GetGrandOwner() or inst
    local fx = SpawnPrefab("shadow_shield" .. tostring(PickShield(inst)))
    fx.entity:SetParent(owner.entity)

    if inst.task ~= nil then
        inst.task:Cancel()
    end
    inst.task = inst:DoTaskInTime(SHIELD_DURATION, OnShieldOver, OnResistDamage)
    inst.components.resistance:SetOnResistDamageFn(nil)
    if inst.components.cooldown.onchargedfn ~= nil then
        inst.components.cooldown:StartCharging()
    end
end

local function OnChargedFn(inst)
    if inst.task ~= nil then
        inst.task:Cancel()
        inst.task = nil
        inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
    end
    for i, v in ipairs(RESISTANCES) do
        inst.components.resistance:AddResistance(v)
    end
end

local function ShouldResistFn(inst)
    if not inst.components.equippable:IsEquipped() then
        return false
    end
    local owner = inst.components.inventoryitem.owner
    return owner ~= nil
        and not (owner.components.inventory ~= nil and
            owner.components.inventory:EquipHasTag("forcefield"))
end

local function onequip(inst, owner) --装备
    inst.components.cooldown.onchargedfn = nil
    if inst.task ~= nil then
        inst.task:Cancel()
        inst.task = nil
        inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
    end
    for i, v in ipairs(RESISTANCES) do
        inst.components.resistance:RemoveResistance(v)
    end
    if owner.components.temperature then
        owner.components.temperature.inherentinsulation =
            owner.components.temperature.inherentinsulation +
            (inst.sarkazdancer_hotprevent and 240 or 0)
        owner.components.temperature.inherentsummerinsulation =
            owner.components.temperature.inherentsummerinsulation +
            (inst.sarkazdancer_coldprevent and 240 or 0)
    end
    if owner.components.health ~= nil then
        owner.components.health.externalfiredamagemultipliers:SetModifier(inst, 1 - TUNING.ARMORDRAGONFLY_FIRE_RESIST)
    end
    inst.components.container.canbeopened = true
    inst.components.container:Open(owner)
    inst.lastmainshield = 0
    inst.components.cooldown.onchargedfn = OnChargedFn
    inst.components.cooldown:StartCharging(math.max(TUNING.ARMOR_SKELETON_FIRST_COOLDOWN,
        inst.components.cooldown:GetTimeToCharged()))
    inst:ListenForEvent("blocked", OnBlocked, owner)
    inst:ListenForEvent("attacked", OnBlocked, owner)
    if inst.sarkazdancer_gown_upgradedprefab and inst.sarkazdancer_gown_upgradedprefab["armor_voidcloth"] then
        owner.components.sanity:SetNegativeAuraImmunity(true)
    end
end

local function onunequip(inst, owner) --脱下
    inst.components.cooldown.onchargedfn = nil
    if inst.task ~= nil then
        inst.task:Cancel()
        inst.task = nil
        inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
    end
    for i, v in ipairs(RESISTANCES) do
        inst.components.resistance:RemoveResistance(v)
    end
    local skin_build = inst:GetSkinBuild()
    owner.components.temperature.inherentinsulation = owner.components.temperature.inherentinsulation - 240
    owner.components.temperature.inherentsummerinsulation = owner.components.temperature.inherentinsulation - 240
    inst.components.container.canbeopened = false
    inst.components.container:Close(owner)
    if owner.components.health ~= nil then
        owner.components.health.externalfiredamagemultipliers:RemoveModifier(inst)
    end
    inst:RemoveEventCallback("blocked", OnBlocked, owner)
    inst:RemoveEventCallback("attacked", OnBlocked, owner)
    if inst.sarkazdancer_gown_upgradedprefab then
        if inst.sarkazdancer_gown_upgradedprefab["armor_voidcloth"] then
            owner.components.sanity:SetNegativeAuraImmunity(false)
        end
    end
end


local function onequiptomodel(inst, owner, from_ground)
    inst.components.cooldown.onchargedfn = nil

    if inst.task ~= nil then
        inst.task:Cancel()
        inst.task = nil
        inst.components.resistance:SetOnResistDamageFn(OnResistDamage)
    end

    for i, v in ipairs(RESISTANCES) do
        inst.components.resistance:RemoveResistance(v)
    end
end

local function AcceptTest(inst, item)
    --print("item.prefab=", item.prefab)
    --print("Sarkazdancer_Gown_Data[item.prefab]=", Sarkazdancer_Gown_Data[item.prefab])
    if not inst.sarkazdancer_gown_upgradedprefab then
        inst.sarkazdancer_gown_upgradedprefab = {}
    end
    if Sarkazdancer_Gown_Data[item.prefab] then
        if inst.sarkazdancer_gown_upgradedprefab[item.prefab] then
            if inst.sarkazdancer_gown_upgradedprefab[item.prefab] <
                Sarkazdancer_Gown_Data[item.prefab]["num"] then
                inst.sarkazdancer_gown_upgradedprefab[item.prefab] =
                    inst.sarkazdancer_gown_upgradedprefab[item.prefab] + 1
                return true
            end
        else
            inst.sarkazdancer_gown_upgradedprefab[item.prefab] = 1
            return true
        end
    else
        return false
    end
end

local function upgrade(inst, giver, item)
    Sarkazdancer_Gown_Data[item.prefab].fn(inst, giver, false)
end

local function refuse(inst, giver, item)
    if giver.components.talker then
        giver.components.talker:Say(STRINGS.sarkazdancer_gown_refuse)
    end
end

local function OnSave(inst, data)
    if inst.sarkazdancer_gown_upgradedprefab then
        data.sarkazdancer_gown_upgradedprefab = inst.sarkazdancer_gown_upgradedprefab
    end
end

local function OnLoad(inst, data)
    if data.sarkazdancer_gown_upgradedprefab then
        inst.sarkazdancer_gown_upgradedprefab = data.sarkazdancer_gown_upgradedprefab
        --print('inst.sarkazdancer_gown_upgradedprefab=', inst.sarkazdancer_gown_upgradedprefab)
        if inst.sarkazdancer_gown_upgradedprefab then
            --print("yes")
            for k, v in pairs(Sarkazdancer_Gown_Data) do
                if inst.sarkazdancer_gown_upgradedprefab[k] then
                    Sarkazdancer_Gown_Data[k]["fn"](inst, nil, true)
                end
            end
        else
            inst.sarkazdancer_gown_upgradedprefab = {}
        end
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_gown")
    inst.AnimState:SetBuild('sarkazdancer_items')
    inst.AnimState:PlayAnimation("idle")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()

    inst:AddTag("fossil")
    inst:AddTag("sarkazdancer_gown")
    inst:AddTag("hide_percentage") --隐藏耐久
    inst:AddTag("shadowlevel")

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup(TUNING.SARKAZDANCER_GOWN_WIDGET)
        end
        return inst
    end
    inst:AddComponent("shadowlevel") --暗影等级
    inst.components.shadowlevel:SetDefaultLevel(2)


    inst:AddComponent("container") --背包组件
    inst.components.container:WidgetSetup(TUNING.SARKAZDANCER_GOWN_WIDGET)
    inst.components.container.canbeopened = false


    inst:AddComponent("equippable") --装备组件
    inst.components.equippable.equipslot = EQUIPSLOTS.BACK or EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)
    inst.components.equippable:SetOnEquipToModel(onequiptomodel)
    inst.components.equippable.walkspeedmult = 1 + TUNING.SARKAZDANCER_GOWN_SPEEDMULT


    inst:AddComponent("cooldown")
    inst.components.cooldown.cooldown_duration = TUNING.ARMOR_SKELETON_COOLDOWN

    inst:AddComponent("resistance") --骨甲免伤效果
    inst.components.resistance:SetShouldResistFn(ShouldResistFn)
    inst.components.resistance:SetOnResistDamageFn(OnResistDamage)

    inst:AddComponent("trader")                      --交易组件
    inst.components.trader:SetAcceptTest(AcceptTest) --检测是否需要
    inst.components.trader.onaccept = upgrade        --需要时属性提升
    inst.components.trader.onrefuse = refuse         --不需要时

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_gown"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_gown.xml"
    inst:AddComponent("inspectable")

    MakeHauntableLaunch(inst)

    inst.OnSave = OnSave
    inst.OnLoad = OnLoad

    inst.task = nil
    inst.lastmainshield = 0

    return inst
end
return Prefab('sarkazdancer_gown', fn, assets, prefabs)
