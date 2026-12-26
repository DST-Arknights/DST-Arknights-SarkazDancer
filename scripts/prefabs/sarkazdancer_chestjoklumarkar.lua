--把这个箱子的建筑形态和物品形态分开，物品形态不能打开，可以种植在地上变成建筑，建筑能被收回，砸掉掉落物为8个绝望恐惧

local assets = {
    Asset("ANIM", "anim/sarkazdancer.zip"), Asset("ANIM", "anim/sarkazdancer_chests.zip"),
    Asset("ATLAS", "images/sarkazdancer/sarkazdancer_chestjoklumarkar.xml"),
    Asset("IMAGE", "images/sarkazdancer/sarkazdancer_chestjoklumarkar.tex"),
    Asset("INV_IMAGE", "sarkazdancer_chestjoklumarkar")
}
local prefabs = {}

local function OnOpen(inst, data)
    local _, num = inst.components.container:HasItemWithTag("_inventoryitem", 1)
    if num and data and data.doer and data.doer.components.health
        and data.doer.components.combat
        and not data.doer.components.health:IsDead()
        and not (data.doer:HasTag("has_plant_medal") or data.doer.prefab == "wormwood") then
        data.doer.components.combat:GetAttacked(inst, 0.08 * num + TUNING.SARKAZDANCER_BASEREFLECT, nil) -- 伤害数值
    end
    if data.doer then
        --打开箱子50%给一个金块并让金块飞起来
        local x, y, z = inst.Transform:GetWorldPosition()
        if math.random() < 0.5 then
            local goldnugget = SpawnPrefab("goldnugget")
            goldnugget.Transform:SetPosition(x, y, z)
            local angle = math.random() * 2 * math.pi
            local speed = math.random() * 2 + 2
            goldnugget.Physics:SetVel(speed * math.cos(angle), speed * math.sin(angle), 0)
        end
    end

    inst.AnimState:PlayAnimation("open")

    if inst._opentask ~= nil then
        inst._opentask:Cancel()
        inst._opentask = nil
    end
    -- 空实现（由 mod 配置调用者自定义）
end

local function OnUpgrade(inst, performer, upgraded_from_item)
    local upgradeable = inst.components.upgradeable
    if (upgradeable.numupgrades or 0) > 0 or (upgradeable.stage or 1) > 1 then
        inst._chestupgrade_stacksize = true
        if inst.components.container ~= nil then -- NOTES(JBK): The container component goes away in the burnt load but we still want to apply builds.
            inst.components.container:Close()
            inst.components.container:EnableInfiniteStackSize(true)
            -- inst.components.inspectable.getstatus = regular_getstatus
        end
        if upgraded_from_item then
            local x, y, z = inst.Transform:GetWorldPosition()
            local fx = SpawnPrefab("chestupgrade_stacksize_fx")
            fx.Transform:SetPosition(x, y, z)
        end
        inst.components.upgradeable.upgradetype = nil --防止有人手残重复升级
    end
end

local function OnLoad(inst)
    local upgradeable = inst.components.upgradeable
    if upgradeable ~= nil and ((upgradeable.numupgrades or 0) > 0 or (upgradeable.stage or 1) > 1) then
        OnUpgrade(inst)
    end
end

local function OnClose(inst, doer)
    inst.AnimState:PlayAnimation("close")
    inst.AnimState:PushAnimation("closed", false)
    -- 空实现（由 mod 配置调用者自定义）
end

local function ondeploy(inst, pt, deployer)
    if inst.savedchest then
        local chest = SpawnSaveRecord(inst.savedchest)
        chest.Transform:SetPosition(pt:Get())
        inst:Remove()
        return
    else
        local chest = SpawnPrefab("sarkazdancer_chestjoklumarkar")
        chest.Transform:SetPosition(pt:Get())
    end
    inst:Remove()
end



local function fn()
    local inst = CreateEntity()

inst:AddTag("sarkazdancer_chestjoklumarkar")

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_chestjoklumarkar")
    inst.AnimState:SetBuild('sarkazdancer_chests')
    inst.AnimState:PlayAnimation("closed")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup("sarkazdancer_grid8")
        end
        return inst
    end

    inst:AddTag("chest")
    inst:AddTag('structure')
    inst:AddTag("sarkazdancer_chest")
    inst:AddTag("sarkazdancer_chestjoklumarkar")
    inst:AddComponent("inspectable")
    inst:AddComponent("container") -- 背包组件
    inst.components.container:WidgetSetup("sarkazdancer_grid8")
    inst.components.container.onopenfn = OnOpen
    inst.components.container.onclosefn = OnClose
    inst.components.container.droponopen = true

    local health = inst:AddComponent("health")
    health:SetMaxHealth(10009)
    health:SetMinHealth(1)
    health:StartRegen(10009, 0.1)
    local combat = inst:AddComponent("combat")
    ArkHookFunction(combat, "GetAttacked", function(next, combat_self, attacker, damage, weapon, stimuli, spdamage, ...)
        if stimuli ~= "sarkazdancer_chest_reflect_stun"
            and attacker ~= nil
            and not (attacker:HasTag("has_plant_medal") or attacker.prefab == "wormwood") then
            local reflectdamage = 0
            local reflectpercent = TUNING.SARKAZDANCER_REFLECTPERCENT or 0.4
            if type(damage) == "number" then
                reflectdamage = damage * reflectpercent
                damage = 0
            end
            if type(spdamage) == "number" then
                reflectdamage = reflectdamage + spdamage * reflectpercent
                spdamage = 0
            elseif type(spdamage) == "table" then
                local copy_sp = shallowcopy(spdamage)
                for k, v in pairs(copy_sp) do
                    if type(v) == "number" then
                        reflectdamage = reflectdamage + v * reflectpercent
                        copy_sp[k] = 0
                    end
                end
                spdamage = copy_sp
            end
            if attacker.components.health ~= nil then
                attacker.components.health:DoDelta(-reflectdamage)
                if attacker.components.combat ~= nil then
                    attacker.components.combat:GetAttacked(combat_self.inst, 1, nil, "sarkazdancer_chest_reflect_stun")
                end
            end
        end
        return next(combat_self, attacker, damage, weapon, stimuli, spdamage, ...)
    end)
    inst:AddTag("cannotmurder")
    local upgradeable = inst:AddComponent("upgradeable")
    upgradeable.upgradetype = UPGRADETYPES.CHEST
    upgradeable:SetOnUpgradeFn(OnUpgrade)
    inst.OnLoad = OnLoad
    inst:AddComponent("lootdropper")
    --增加一个右键收回的功能
    inst:AddComponent("sarkazdancer_chest_recycle")

    inst.components.lootdropper:SetLoot(
        {
            "horrorfuel",
            "horrorfuel",
            "horrorfuel",
            "horrorfuel",
            "horrorfuel",
            "horrorfuel",
            "horrorfuel",
            "horrorfuel",
        }
    )

    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(function(inst, worker)
        local _, num = inst.components.container:HasItemWithTag("_inventoryitem", 1)
        if num and worker and worker.components.health
            and worker.components.combat
            and not worker.components.health:IsDead() then
            worker.components.combat:GetAttacked(inst, 0.08 * num + TUNING.SARKAZDANCER_BASEREFLECT, nil) -- 伤害数值
        end
        inst.components.lootdropper:DropLoot()
        inst:Remove()
    end)

    return inst
end

local function fn2()
    local inst = CreateEntity()

    inst:AddTag("deployedplant") --可以种植
    inst:AddTag("sarkazdancer_chestjoklumarkar_item")

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()
    inst.AnimState:SetBank("sarkazdancer_chestjoklumarkar")
    inst.AnimState:SetBuild('sarkazdancer_chests')
    inst.AnimState:PlayAnimation("closed")

    MakeInventoryFloatable(inst, "med", nil, 0.75)
    MakeInventoryPhysics(inst)
    inst.entity:SetPristine()
    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "sarkazdancer_chestjoklumarkar"
    inst.components.inventoryitem.atlasname = "images/sarkazdancer/sarkazdancer_chestjoklumarkar.xml"
    inst:AddComponent("deployable")
    inst.components.deployable:SetDeploySpacing(DEPLOYSPACING.DEFAULT)
    inst.components.deployable.ondeploy = ondeploy
    inst:AddComponent("inspectable")

    inst.OnSave = function(inst, data)
        if inst.savedchest then
            data.savedchest = inst.savedchest
        end
    end
    inst.OnLoad = function(inst, data)
        if data and data.savedchest then
            inst.savedchest = data.savedchest
        end
    end


    MakeHauntableLaunch(inst)

    return inst
end
return Prefab('sarkazdancer_chestjoklumarkar', fn, assets, prefabs),
    Prefab('sarkazdancer_chestjoklumarkar_item', fn2, assets, prefabs),
    MakePlacer('sarkazdancer_chestjoklumarkar_item_placer', "sarkazdancer_chestjoklumarkar", "sarkazdancer_chests",
        "closed", nil, nil, nil, nil);
