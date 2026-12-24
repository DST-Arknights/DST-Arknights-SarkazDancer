local shadowassets =
{
    Asset("ANIM", "anim/shadow_fire_fx.zip"),
    Asset("SOUND", "sound/common.fsb"),
}

local prefabs =
{
    "firefx_light",
    "willow_shadow_fire_explode",
}

local shadowfirelevels =
{
    { anim = "anim1", sound = "meta3/willow/shadowflame", radius = 2,     intensity = .8, falloff = .33,                                colour = { 253 / 255, 179 / 255, 179 / 255 }, soundintensity = .1 },
    { anim = "anim2", radius = 2,                         intensity = .8, falloff = .33,  colour = { 253 / 255, 179 / 255, 179 / 255 }, soundintensity = .1 },
    { anim = "anim3", radius = 2,                         intensity = .8, falloff = .33,  colour = { 253 / 255, 179 / 255, 179 / 255 }, soundintensity = .1 },
    { anim = "anim3", radius = 2,                         intensity = .8, falloff = .33,  colour = { 253 / 255, 179 / 255, 179 / 255 }, soundintensity = .1 },
}

local throwfirelevels =
{
    { anim = "pre", sound = "dontstarve/common/campfire", radius = 2, intensity = .8, falloff = .33, colour = { 253 / 255, 179 / 255, 179 / 255 }, soundintensity = .1 },
}

local CLOSERANGE = 1

local TARGETS_MUST = { "_health", "_combat" }
local TARGETS_CANT = { "INLIMBO", "invisible", "noattack", "notarget", "flight" }

local function TargetIsHostile(isplayer, source, target)
    if source.HostileTest then
        return source:HostileTest(target)
    elseif isplayer and target.HostileToPlayerTest then
        return target:HostileToPlayerTest(source)
    else
        return target:HasTag("hostile")
    end
end

local function settarget(inst, target, life, source)
    local maxdeflect = 30

    if life > 0 then
        inst.shadowfire_task = inst:DoTaskInTime(0.1, function()
            local theta = inst.Transform:GetRotation() * DEGREES
            local radius = CLOSERANGE

            if not (source and source.components.combat and source:IsValid()) then
                target = nil
            elseif target == nil or not source.components.combat:CanTarget(target) then
                target = nil

                local isplayer = source:HasTag("player")

                local x, y, z = inst.Transform:GetWorldPosition()
                local ents = TheSim:FindEntities(x, y, z, 20, TARGETS_MUST, TARGETS_CANT)

                if #ents > 0 then
                    local function IsThreat(actor, ent)
                        if isplayer and ent.HostileToPlayerTest and ent.components.shadowsubmissive and not ent:HostileToPlayerTest(actor) then
                            return false
                        end
                        if ent.components.combat:TargetIs(actor) then
                            return true
                        end
                        if not TargetIsHostile(isplayer, actor, ent) then
                            return false
                        end
                        if ent.components.follower ~= nil then
                            local leader = ent.components.follower:GetLeader()
                            if leader ~= nil and leader:HasTag("player") and not leader.components.combat:TargetIs(actor) then
                                return false
                            end
                        end
                        return true
                    end

                    for i = #ents, 1, -1 do
                        local ent = ents[i]
                        local ok
                        if ArkTargeting ~= nil then
                            ok = ArkTargeting.CanAutoTarget(source, ent, { threat = IsThreat })
                        else
                            ok = source.components.combat:CanTarget(ent)
                                and not source.components.combat:IsAlly(ent)
                                and IsThreat(source, ent)
                        end
                        if not ok then
                            table.remove(ents, i)
                        end
                    end
                end

                if #ents > 0 then
                    local anglediffs = {}

                    local lowestdiff = nil
                    local lowestent = nil

                    for i, ent in ipairs(ents) do
                        local ex, ey, ez = ent.Transform:GetWorldPosition()
                        local diff = math.abs(inst:GetAngleToPoint(ex, ey, ez) - inst.Transform:GetRotation())
                        if diff > 180 then diff = math.abs(diff - 360) end

                        if not lowestdiff or lowestdiff > diff then
                            lowestdiff = diff
                            lowestent = ent
                        end
                    end

                    target = lowestent
                end
            end

            if target then
                local dist = inst:GetDistanceSqToInst(target)

                if dist < CLOSERANGE * CLOSERANGE then
                    local blast = SpawnPrefab("willow_shadow_fire_explode")
                    local pos = Vector3(target.Transform:GetWorldPosition())
                    blast.Transform:SetPosition(pos.x, pos.y, pos.z)

                    local weapon = inst

                    source.components.combat.ignorehitrange = true
                    source.components.combat.ignoredamagereflect = true

                    source.components.combat:DoAttack(target, weapon)

                    source.components.combat.ignorehitrange = false
                    source.components.combat.ignoredamagereflect = false

                    theta = nil
                else
                    local pt = Vector3(target.Transform:GetWorldPosition())
                    local angle = inst:GetAngleToPoint(pt.x, pt.y, pt.z)
                    local anglediff = angle - inst.Transform:GetRotation()
                    if anglediff > 180 then
                        anglediff = anglediff - 360
                    elseif anglediff < -180 then
                        anglediff = anglediff + 360
                    end
                    if math.abs(anglediff) > maxdeflect then
                        anglediff = math.clamp(anglediff, -maxdeflect, maxdeflect)
                    end

                    theta = (inst.Transform:GetRotation() + anglediff) * DEGREES
                end
            else
                if not inst.currentdeflection then
                    inst.currentdeflection = {
                        time = math.random(1, 10),
                        deflection = maxdeflect *
                            ((math.random() * 2) - 1)
                    }
                end
                inst.currentdeflection.time = inst.currentdeflection.time - 1
                if inst.currentdeflection.time then
                    inst.currentdeflection = {
                        time = math.random(1, 10),
                        deflection = maxdeflect *
                            ((math.random() * 2) - 1)
                    }
                end

                theta = (inst.Transform:GetRotation() + inst.currentdeflection.deflection) * DEGREES
            end

            if theta then
                local offset = Vector3(radius * math.cos(theta), 0, -radius * math.sin(theta))
                local newpos = Vector3(inst.Transform:GetWorldPosition()) + offset
                local newangle = inst:GetAngleToPoint(newpos.x, newpos.y, newpos.z)

                local fire = SpawnPrefab("sarkazdancer_shadow_flame")
                fire.Transform:SetRotation(newangle)
                fire.Transform:SetPosition(newpos.x, newpos.y, newpos.z)
                fire:settarget(target, life - 1, source)
            end
        end)
    end
end

local function onattack(inst, attacker, target)
    if target and target:IsValid() and target.components.health and not target.components.health:IsDead() then
        --print("影火击中目标：", target)
        target.components.health:SetVal(
            math.max(0, target.components.health.currenthealth -
                target.components.health.maxhealth * 0.0015),
            attacker)
        if target.components.health and target.components.health:IsDead() then
            --推送死亡事件。击杀者为装备者
            attacker:PushEvent("killed", { victim = target })
            if target.components.combat ~= nil and target.components.combat.onkilledbyother ~= nil then
                target.components.combat.onkilledbyother(target, attacker)
            end
        end
        --像武器一样写onattack就行了，影火本质上也是武器
        --比如你写个命中百分比真伤，就让target的health直接DoDelta
        --抄夕的真伤也行
    end
end

local function shadowfn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    inst.AnimState:SetBank("shadow_fire_fx")
    inst.AnimState:SetBuild("shadow_fire_fx")
    inst.AnimState:PlayAnimation("anim" .. math.random(1, 3), false)

    inst.AnimState:SetMultColour(0, 0, 0, .6)
    inst.AnimState:SetFinalOffset(3)

    inst:AddTag("FX")
    inst:AddTag("NOCLICK")
    inst:AddTag("sarkazdancer_shadow_flame")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst.persists = false

    inst:AddComponent("firefx") --这个不用管
    inst.components.firefx.levels = shadowfirelevels

    inst.components.firefx:SetLevel(math.random(1, 4))

    inst:AddComponent("weapon")
    inst.components.weapon:SetDamage(60) --伤害直接填数值
    inst.components.weapon:SetOnAttack(onattack)

    inst:AddComponent("planardamage")
    inst.components.planardamage:SetBaseDamage(90) --位面伤害直接填数值


    inst:AddComponent("damagetypebonus")
    inst.components.damagetypebonus:AddBonus("lunar_aligned", inst, TUNING.WILLOW_SHADOW_FIRE_BONUS) --阵营增伤，可以去掉


    inst:ListenForEvent("animover", function() --这里不要动，是移除影火的函数
        if inst.AnimState:IsCurrentAnimation("anim1") or inst.AnimState:IsCurrentAnimation("anim2") or inst.AnimState:IsCurrentAnimation("anim3") then
            inst:Remove()
        end
    end)

    inst.settarget = settarget

    return inst
end

return Prefab("sarkazdancer_shadow_flame", shadowfn, shadowassets, prefabs)
