local function CanStrongAttackTarget(owner, target)
    if ArkTargeting ~= nil then
        return ArkTargeting.CanHit(owner, target, {
            filter = function(_, ent)
                return not ent:HasAnyTag("noaruadamage", "wall")
            end,
        })
    end
    local combat = owner.components.combat
    return target ~= owner
        and target.components.health ~= nil
        and not target.components.health:IsDead()
        and target.components.combat ~= nil
        and (not target:HasTag("player") or TheNet:GetPVPEnabled())
        and combat ~= nil
        and not combat:IsAlly(target)
end

local function doareaattack(act)
    if act.doer then
        local owner = act.doer
        local multi = 5
        local inst = act.doer.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS) or
            act.doer.replica.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if inst == nil or inst.components.sarkazdancer_sabre == nil then
            return false
        end
        local pos = act:GetActionPoint()
        if owner.sg and owner.sg:HasStateTag("busy") then --如果处于忙碌动作
            owner.sg:GoToState("idle")                    --解控
        end
        local sarkazdancer_castrange = 6
        if owner ~= nil then
            if inst.components.rechargeable == nil or not inst.components.rechargeable:IsCharged() then
                return false
            end
            inst.components.rechargeable:Discharge(TUNING.SARKAZDANCER_SABRE_COLLDOWNTIME)
            owner.AnimState:PlayAnimation("atk_prop") --播放动画横扫
            owner.AnimState:PushAnimation("idle", true)
            local pt1 = owner:GetPosition()           --获取自身位置
            if pos then
                local pt2 = pos                       --获取目标位置
                local x1 = pt2.x
                local y1 = pt2.y
                local z1 = pt2.z --如果目标不是空值则
                owner:ForceFacePoint(x1, 0, z1)
            end
            --特效
            owner.fx = SpawnPrefab("mutatedbearger_swipe_fx")
            owner.fx.entity:SetParent(owner.entity)
            owner.fx.Transform:SetPosition(0, 0, 0)
            owner.fx:Reverse()
            owner.fx.AnimState:SetMultColour(0, 0, 0, 0.7)
            owner.fx.Transform:SetScale(1, 1, 1)
            if inst.components.finiteuses then
                inst.components.finiteuses:Use(10)
                inst:PushEvent('sarkazdancer_sabre_onuseskill')
            end
            --效果
            owner:DoTaskInTime(0, function()
                if not owner:IsValid() or owner.components.combat == nil then
                    return
                end
                local electric_mult = owner.components.electricattacks and 1.5 or 1
                local stimuli = owner.components.electricattacks and "electric" or "fire"
                local x, y, z = owner.Transform:GetWorldPosition()
                local ents = TheSim:FindEntities(x, y, z, sarkazdancer_castrange, { "_combat", "_health" },
                    { "INLIMBO", "noaruadamage", "companion", "wall" }, nil)
                for _, v in ipairs(ents) do
                    if CanStrongAttackTarget(owner, v) then
                        local dmg, spdmg = owner.components.combat:CalcDamage(v, inst, multi * electric_mult)
                        if type(spdmg) == "table" then
                            local scaled_spdmg = {}
                            for kind, amount in pairs(spdmg) do
                                scaled_spdmg[kind] = amount * multi
                            end
                            spdmg = scaled_spdmg
                        end
                        -- CalcDamage 已由源枢完成真伤转换，禁止重复调用 ConvertToTrueDamage
                        v.components.combat:GetAttacked(owner, dmg, inst, stimuli, spdmg)
                    end
                end
            end)
        end
        owner:DoTaskInTime(1, function(owner)
            owner.sg:GoToState("idle") --解控
        end)
    end
    return true
end

----------------------------------------------------------------------------------------
AddAction("SARKAZDANCER_SABRE_AREAATTACK", STRINGS.SARKAZDANCER_BLINK, function(act)
    return doareaattack(act)
end)

ACTIONS.SARKAZDANCER_SABRE_AREAATTACK.distance = 20
ACTIONS.SARKAZDANCER_SABRE_AREAATTACK.rmb = true
ACTIONS.SARKAZDANCER_SABRE_AREAATTACK.canforce = true
--[[AddComponentAction("EQUIPPED", "componentname", function(inst, doer, target, actions, right)
    if right then
        table.insert(actions, ACTIONS.xxx)
    end
end)]]
AddComponentAction(
    'EQUIPPED',
    'sarkazdancer_sabre',
    function(inst, doer, target, actions, right)
        if right
            and doer ~= nil
            and inst:HasTag('sarkazdancer_sabre')
            and target ~= nil
            and target:IsValid()
            and target ~= doer
            and not doer:HasTag("sarkazdancer_moondance_waiting")
        then
            table.insert(actions, ACTIONS.SARKAZDANCER_SABRE_AREAATTACK)
        end
    end
)
AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SARKAZDANCER_SABRE_AREAATTACK, "veryquickcastspell"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SARKAZDANCER_SABRE_AREAATTACK, "veryquickcastspell"))
----------------------------------------------------------------------------------------
AddAction("SARKAZDANCER_CHEST_RECYCLE", STRINGS.SARKAZDANCER_CHEST_RECYCLE, function(act)
    --回收箱子
    --生成一个物品形态的箱子，然后把自身打包带进物品箱子里
    local item = SpawnPrefab(act.target.prefab .. "_item")
    local structure = act.target:GetSaveRecord(act.target)
    item.savedchest = structure
    act.doer.components.inventory:GiveItem(item)
    act.target:Remove()
    return true
end)

AddComponentAction("SCENE", "sarkazdancer_chest_recycle", function(inst, doer, actions, right)
    if doer ~= nil and inst ~= nil and right
        and inst:HasTag("sarkazdancer_chest") then
        ACTIONS.SARKAZDANCER_CHEST_RECYCLE.priority = 1
        table.insert(actions, ACTIONS.SARKAZDANCER_CHEST_RECYCLE)
    end
end)
AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SARKAZDANCER_CHEST_RECYCLE, "dolongaction"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SARKAZDANCER_CHEST_RECYCLE, "dolongaction"))
----------------------------------------------------------------------------------------
AddAction("SARKAZDANCER_SABRE_AREAATTACK_1", STRINGS.SARKAZDANCER_BLINK, function(act)
    return doareaattack(act)
end)

ACTIONS.SARKAZDANCER_SABRE_AREAATTACK_1.distance = 20
ACTIONS.SARKAZDANCER_SABRE_AREAATTACK_1.rmb = true
ACTIONS.SARKAZDANCER_SABRE_AREAATTACK_1.canforce = true

AddComponentAction(
    'POINT',
    'sarkazdancer_sabre',
    function(inst, doer, pos, actions, right, target)
        local x, y, z = pos:Get()
        if right and (TheWorld.Map:IsAboveGroundAtPoint(x, y, z) or TheWorld.Map:GetPlatformAtPoint(x, z) ~= nil) and not TheWorld.Map:IsGroundTargetBlocked(pos) and not doer:HasTag("steeringboat") and not doer:HasTag("rotatingboat") then
            local doerx, doery, doerz = doer.Transform:GetWorldPosition()
            if TheWorld.Map:IsPointInWagPunkArenaAndBarrierIsUp(x, y, z) == TheWorld.Map:IsPointInWagPunkArenaAndBarrierIsUp(doerx, doery, doerz) then
                table.insert(actions, ACTIONS.SARKAZDANCER_SABRE_AREAATTACK_1)
            end
        end
    end
)

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SARKAZDANCER_SABRE_AREAATTACK_1, "veryquickcastspell"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SARKAZDANCER_SABRE_AREAATTACK_1, "veryquickcastspell"))
----------------------------------------------------------------------------------------

local function ForceMoonlessNight(doer)
    if TheWorld and TheWorld.state then
        if TheWorld:HasTag("forest") then
            -- 设置月黑相位并触发相位变化事件
            TheWorld.state.moonphase = "new"
            TheWorld:PushEvent("ms_moonphasechanged", { moonphase = "new" })

            -- 强制当前剩余时间转为夜晚（移除冲突的ms_setclock调用）
            local time_left = TUNING.TOTAL_DAY_TIME - TheWorld.state.time
            TheWorld:PushEvent("ms_forcenight", { duration = time_left })
            TheNet:Announce(STRINGS.SARKAZDANCER_CHANGEMOON)
        else
            if doer ~= nil then
                if doer.components.debuffable ~= nil then
                    doer.components.debuffable:AddDebuff("sarkazdancer_moonnew_buff", "sarkazdancer_moonnew_buff")
                end
                if doer.components.talker ~= nil then
                    doer.components.talker:Say(STRINGS.SARKAZDANCER_CHANGEMOON_UNDERGROUND)
                end
            end
        end
    end
end

AddAction("SARKAZDANCER_USETHRON", STRINGS.SARKAZDANCER_USETHRON, function(act) --使用刺
    if act.invobject and act.doer:HasTag('sarkazdancer_skilltree_1_5') then
        --if act.invobject.components.stackable then
        ForceMoonlessNight(act.doer)
        if act.invobject.prefab == "sarkazdancer_thron" then
            if act.doer._sarkazdancer_consume_thron ~= nil then
                act.doer:_sarkazdancer_consume_thron()
            end
        end

        if act.invobject.components.stackable then
            act.invobject.components.stackable:Get():Remove()
        else
            act.invobject:Remove()
        end

        --end
        return true
    else
        if act.doer.components.talker then
            act.doer.components.talker:Say(STRINGS.SARKAZDANCER_NOSKILLTREE)
        end
        return true
    end
end)

AddComponentAction("INVENTORY", "sarkazdancer_thron", function(inst, doer, actions, right)
    if doer ~= nil and doer:HasTag("sarkazdancer") and inst ~= nil then
        ACTIONS.SARKAZDANCER_USETHRON.priority = 1
        table.insert(actions, ACTIONS.SARKAZDANCER_USETHRON)
    end
end)

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SARKAZDANCER_USETHRON, "eat"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SARKAZDANCER_USETHRON, "eat"))


AddAction("SARKAZDANCER_EAT", STRINGS.SARKAZDANCER_EAT, function(act) --吃噩梦燃料和纯粹恐惧
    if act.invobject and act.doer:HasTag('sarkazdancer_skilltree_1_2') then
        if act.invobject.prefab == "nightmarefuel" then
            act.doer.components.hunger:DoDelta(10)
            act.doer.components.sanity:DoDelta(10)
            act.doer.components.health:DoDelta(10)
        end
        if act.invobject.prefab == "horrorfuel" then
            act.doer.components.hunger:DoDelta(50)
            act.doer.components.sanity:DoDelta(50)
            act.doer.components.health:DoDelta(50)
        end
        if act.invobject.components.stackable then
            act.invobject.components.stackable:Get():Remove()
        else
            act.invobject:Remove()
        end
        return true
    else
        if act.doer.components.talker then
            act.doer.components.talker:Say(STRINGS.SARKAZDANCER_NOSKILLTREE)
        end
        return true
    end
end)

AddComponentAction("INVENTORY", "sarkazdancer_edible", function(inst, doer, actions, right)
    if doer ~= nil and doer:HasTag("sarkazdancer") and inst ~= nil then
        ACTIONS.SARKAZDANCER_EAT.priority = 1
        table.insert(actions, ACTIONS.SARKAZDANCER_EAT)
    end
end)

AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SARKAZDANCER_EAT, "quickeat"))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SARKAZDANCER_EAT, "quickeat"))
