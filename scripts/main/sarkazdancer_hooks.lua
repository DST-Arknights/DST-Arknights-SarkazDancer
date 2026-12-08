GLOBAL.setmetatable(env, {
    __index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end
})
--萨卡兹减伤 ，目前有：萨卡兹舞者，42，克劳斯，坎普斯，小恶魔
AddComponentPostInit('combat', function(self)
    local oldGetAttacked = self.GetAttacked
    function self:GetAttacked(attacker, damage, weapon, stimuli, spdamage)
        if (self.inst.prefab == "sarkazdancer_chestjoklumarkar" or self.inst.prefab == "sarkazdancer_chestmizuki") then
            --刺箱反伤
            if (attacker and not (attacker:HasTag("has_plant_medal") or attacker.prefab == "wormwood")) then
                local reflectdamage = 0   --反伤数值
                local reflectpercent = .4 --反伤倍率
                --print("damage=", damage, "spdamage=", spdamage)
                if type(damage) == "number" then
                    --print("damage=", damage)
                    reflectdamage = damage * reflectpercent
                    damage = 0
                end
                if type(spdamage) == "number" then
                    reflectdamage = reflectdamage + spdamage * reflectpercent
                    spdamage = 0
                    --print("reflectdamage=", reflectdamage)
                elseif type(spdamage) == "table" then
                    for k, v in pairs(spdamage) do
                        if v and type(v) == "number" then
                            reflectdamage = reflectdamage + v * reflectpercent
                            spdamage[k] = 0
                            --print("reflectdamage=", reflectdamage)
                        end
                    end
                end
                --无来源生命流失
                if attacker.components.health then
                    attacker.components.health:DoDelta(-reflectdamage)
                    --print("attacker=", attacker, "reflectdamage=", reflectdamage)
                    --给个受击硬直
                    if attacker.components.combat then
                        attacker.components.combat:GetAttacked(self.inst, 1, nil, "sarkazdancer_chest_reflect_stun")
                    end
                end
            end
        else
            if (attacker) --舞者，42，泥岩，克劳斯，坎普斯，沃拓克斯
                and self.inst.sarkazreduce then
                if type(damage) == "number" then
                    damage = damage * (1 - self.inst.sarkazdancer_sarkazreduce)
                end
                if type(spdamage) == "number" then
                    spdamage = spdamage * (1 - self.inst.sarkazdancer_sarkazreduce)
                elseif type(spdamage) == "table" then
                    for k, v in pairs(spdamage) do
                        if v and type(v) == "number" then
                            spdamage[k] = v * (1 - self.inst.sarkazdancer_sarkazreduce)
                        end
                    end
                end
            end

            --收到萨卡兹的伤害降低，"inst.sarkazdancer"是减伤倍率
            if attacker then
                if self.inst.prefab == "sarkazdancer" then
                    if (attacker) --舞者，42，泥岩，克劳斯，坎普斯，沃拓克斯
                        and self.inst.sarkazreduce then
                        if type(damage) == "number" then
                            damage = damage * (1 - self.inst.sarkazdancer_sarkazreduce)
                        end
                        if type(spdamage) == "number" then
                            spdamage = spdamage * (1 - self.inst.sarkazdancer_sarkazreduce)
                        elseif type(spdamage) == "table" then
                            for k, v in pairs(spdamage) do
                                if v and type(v) == "number" then
                                    spdamage[k] = v * (1 - self.inst.sarkazdancer_sarkazreduce)
                                end
                            end
                        end
                    end
                    --对泥岩减伤30%
                    if self.inst.prefab == "mudrock" then
                        if (attacker.prefab == "sarkazdancer") then
                            if type(damage) == "number" then
                                damage = damage * (1 - .3)
                            end
                            if type(spdamage) == "number" then
                                spdamage = spdamage * (1 - .3)
                            elseif type(spdamage) == "table" then
                                for k, v in pairs(spdamage) do
                                    if v and type(v) == "number" then
                                        spdamage[k] = v * (1 - .3)
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if attacker and attacker:HasTag("sarkazdancer_crown_equipped") then --带文明的存续
                local true_damage = 0
                if type(damage) == "number" then
                    true_damage = true_damage + damage * 2.5
                    damage = 1
                end
                if type(spdamage) == "number" then
                    true_damage = true_damage + spdamage * 2.5
                    spdamage = 0
                elseif type(spdamage) == "table" then
                    for k, v in pairs(spdamage) do
                        if v and type(v) == "number" then
                            true_damage = true_damage + v * 2.5
                            spdamage[k] = 0.1
                        end
                    end
                end
                if self.inst.components.health then
                    self.inst.components.health:SetVal(
                        self.inst.components.health.currenthealth - true_damage,
                        stimuli or "sarkazdancer_crown_truedamage", attacker)
                    self.inst.components.health:DoDelta(0)
                end
                if self.inst.components.health and self.inst.components.health:IsDead() then
                    --推送死亡事件。击杀者为装备者
                    attacker:PushEvent("killed", { victim = self.inst })
                    if self.inst.components.combat ~= nil and self.inst.components.combat.onkilledbyother ~= nil then
                        self.inst.components.combat.onkilledbyother(self.inst, attacker)
                    end
                end
            end
        end
        return oldGetAttacked(self, attacker, damage, weapon, stimuli, spdamage)
    end
end)

--[[AddComponentPostInit("inventory", function(self) --无惧之刃减伤:护甲后-5
    local oldApplyDamage = self.ApplyDamage
    function self:ApplyDamage(damage, attacker, weapon, spdamage, ...)
        local absorb1 = 0
        if self.inst.sarkazdancer_sabre_reduce then
            print("self.equipslots=", self.equipslots)
            for k, v in pairs(self.equipslots) do
                print("v=", v)
                if v and v.components.armor then
                    absorb1 = math.max(absorb1, v.components.armor.absorb_percent)
                end
            end
            print("absorb1=", absorb1)
            damage = math.max(0, damage - (self.inst.sarkazdancer_sabre_reduce / (1 - absorb1)))
        end
        return oldApplyDamage(self, damage, attacker, weapon, spdamage, ...)
    end
end)]]

--不会滑倒（相比之下这种方法更不占用资源，即不会增长脚滑值，拦截脚滑事件会导致事件一直推送）
AddComponentPostInit("slipperyfeet", function(self)
    local olddodelta = self.DoDelta
    function self:DoDelta(delta)
        if self.inst and (self.inst:HasTag("sarkazdancer")) and delta > 0 then
            return
        end
        olddodelta(self, delta)
    end
end)
--增加额外掉落物：无惧之刃蓝图
AddPrefabPostInit(
    "daywalker", --疯猪
    function(inst)
        if TheWorld.ismastersim then
            inst:ListenForEvent("minhealth", function(inst)
                if not inst.spawned_sarkazdancer_blueprint and inst.defeated then
                    inst.spawned_sarkazdancer_blueprint = true
                    local blueprint1 = SpawnPrefab("sarkazdancer_sabre_blueprint")
                    blueprint1.Transform:SetPosition(inst.Transform:GetWorldPosition())
                    Launch(blueprint1, inst, 1)
                end
            end
            )
        end
    end
)
local target_items =
{
    "raincoat",
    "armordragonfly",
    "trunkvest_winter",
    "hawaiianshirt",
    "armor_sanity",
    "armor_voidcloth",
    "amulet",
    "sketch",
    "cane",
}
local function AddTradableToPrefab(prefab_name) -- 添加 Tradable 组件到目标物品
    AddPrefabPostInit(prefab_name, function(inst)
        if not TheWorld.ismastersim then
            return
        end

        if inst.components.tradable == nil then
            inst:AddComponent("tradable")
        end
    end)
end
for _, prefab_name in ipairs(target_items) do --给几个需要的材料加可交易tag
    AddTradableToPrefab(prefab_name)
end

local sarkaz = {
    "sarkazdancer",
    "surtr",
    "mudrock",
    "klaus",
    "krampus",
    "wortox"
}

local function AddSarkazTagToPrefab(prefab_name) -- 添加 sarkaz的tag 到目标物品
    AddPrefabPostInit(prefab_name, function(inst)
        inst:AddTag("sarkaz")
    end)
end

for _, prefab_name in ipairs(sarkaz) do --给几个人物加萨卡兹tag
    AddSarkazTagToPrefab(prefab_name)
end

local sarkazdancer_eating = {
    "nightmarefuel",
    "horrorfuel",
}

for k, v in pairs(sarkazdancer_eating) do
    AddPrefabPostInit(v, function(inst)
        if not GLOBAL.TheWorld.ismastersim then
            return inst
        end
        inst:AddComponent("sarkazdancer_edible")
    end)
end

local skilltree_defs = require("prefabs/skilltree_defs")
local BuildSkillsData = require("prefabs/sarkazdancer_skilltree")
if BuildSkillsData then --给角色创建一个技能树
    local data = BuildSkillsData(skilltree_defs.FN)

    if data then
        skilltree_defs.CreateSkillTreeFor("sarkazdancer", data.SKILLS)
        skilltree_defs.SKILLTREE_ORDERS["sarkazdancer"] = data.ORDERS
    end
end

local OldGetSkilltreeBG = GLOBAL.GetSkilltreeBG
GLOBAL.GetSkilltreeBG = function(imagename, ...)
    if imagename == "sarkazdancer_background.tex" then
        return "images/sarkazdancer/sarkazdancer_skilltreebg.xml" --重定位到自己的技能背景上，需要去xml里把资源名改成“skilltree_background”
    else
        return OldGetSkilltreeBG(imagename, ...)
    end
end

local SkillTreeBuilder = require("widgets/redux/skilltreebuilder")

local OldCreateTree = SkillTreeBuilder.CreateTree
function SkillTreeBuilder:CreateTree(prefabname, targetdata, readonly, ...)
    OldCreateTree(self, prefabname, targetdata, readonly, ...)
    if self.skilltreewidget.target == "sarkazdancer" then
        for k, v in pairs(self.skillgraphics) do
            local skillbutton = v.button
            if skillbutton ~= nil then
                skillbutton:SetImageNormalColour(1, 1, 1, 0)
                skillbutton.sarkazdancer_skillbutton = skillbutton:AddChild(Image(
                    "images/sarkazdancer/sarkazdancer_skilloff.xml", "sarkazdancer_skillon.tex"))
                skillbutton.sarkazdancer_skillbutton:ScaleToSize(28, 28)
                skillbutton.sarkazdancer_skillbutton:MoveToFront()
            end
        end
    end
end --Icon重定位

RegisterSkilltreeIconsAtlas(GLOBAL.resolvefilepath("images/sarkazdancer/sarkazdancer_skillon.xml"),
    "sarkazdancer_skillon.tex")
RegisterSkilltreeIconsAtlas(GLOBAL.resolvefilepath("images/sarkazdancer/sarkazdancer_skilloff.xml"),
    "sarkazdancer_skilloff.tex")


--猴子诅咒免疫
AddComponentPostInit("cursable", function(self)
    local oldIsCursable = self.IsCursable
    function self:IsCursable(item)
        if item and item.components.curseditem and self.inst:HasTag("sarkazdancer") then --无条件免疫
            return false
        end
        return oldIsCursable(self, item)
    end

    local oldApplyCurse = self.ApplyCurse
    function self:ApplyCurse(item)
        if item and item.components.curseditem and self.inst:HasTag("sarkazdancer") then --bug猴子滚出永恒领域
            item:RemoveTag("applied_curse")
            item.components.curseditem.cursed_target = nil
            return
        end
        return oldApplyCurse(self, item)
    end

    local oldForceOntoOwner = self.ForceOntoOwner
    function self:ForceOntoOwner(item)
        if item and item.components.curseditem and self.inst:HasTag("sarkazdancer") then --从我家里出去
            return
        end
        return oldForceOntoOwner(self, item)
    end
end)

AddComponentPostInit(
    'combat',
    function(self, inst)
        local oldSetTarget = self.SetTarget
        function self:SetTarget(target)
            if inst:HasTag("_health")                                        --仇恨者的标签
                and target ~= nil and target:HasTag("sarkazdancer_notarget") --被仇恨者的标签
            then
                return                                                       --满足条件则返回，即不触发仇恨
            end
            return oldSetTarget(self, target)
        end
    end
)

AddComponentPostInit(
    'sanityaura',
    function(self, inst)
        local oldGetAura = self.GetAura
        function self:GetAura(observer)
            if inst:HasTag("sarkazdancer_thron")                                                                      --自身的标签
                and (observer:HasTag("sarkazdancer") or observer.prefab == "maxwell" or observer.prefab == "waxwell") --收到影响的人的标签
            then
                return 0                                                                                              --满足条件则返回，即不触发仇恨
            end
            return oldGetAura(self, observer)
        end
    end
)


--调用示例 设置upvalue

local sarkazdancer_crown = --文明的存续配方
--1个残片1个暗影秘典1个刺1个剑1个伞1个斧子
{

    "sarkazdancer_piece",
    "waxwelljournal",
    'sarkazdancer_thron',
    "sarkazdancer_sabre",
    "voidcloth_umbrella",
    "shadow_battleaxe",

}

local sarkazdancer_chestmizuki_item = --水月箱子配方
--2个弹性空间扩展器2个仙人掌2个酿夜帽，获得一个水月箱子
{
    "chestupgrade_stacksize",
    "chestupgrade_stacksize",
    "cactus_meat",
    "cactus_meat",
    "shroombait",
    "shroombait",
}

local sarkazdancer_chestjoklumarkar = --萨米箱子配方
--2个弹性空间扩展器2个仙人掌2个酸橘汁腌鱼，获得一个萨米箱子
{

    "chestupgrade_stacksize",
    "chestupgrade_stacksize",
    "cactus_meat",
    "cactus_meat",
    "ceviche",
    "ceviche",

}

local upvaluehelper = require "main/sarkazdancer_upvaluehelper"

AddPrefabPostInit('sacred_chest', function(inst)
    print("hooked")
    if GLOBAL.TheWorld.ismastersim then
        print("sacred_chest post init")
        if inst and inst.components.container and inst.components.container.onclosefn then
            print("get inst!")
            local oldonclosefn = inst.components.container.onclosefn

            if oldonclosefn then
                print("get oldonclosefn!")
                local offering_recipe =
                    upvaluehelper.Get(oldonclosefn, 'offering_recipe')

                if offering_recipe then
                    print('find offering_recipe!')
                    if not table.contains(offering_recipe, 'sarkazdancer_crown') then
                        offering_recipe['sarkazdancer_crown'] = sarkazdancer_crown
                    end
                    if not table.contains(offering_recipe, 'sarkazdancer_chestmizuki') then
                        offering_recipe['sarkazdancer_chestmizuki'] = sarkazdancer_chestmizuki_item
                    end
                    if not table.contains(offering_recipe, 'sarkazdancer_chestjoklumarkar') then
                        offering_recipe['sarkazdancer_chestjoklumarkar'] = sarkazdancer_chestjoklumarkar
                    end
                end
            end
        end
    end
end)

--克劳斯宝藏带增加尖刺宝箱掉落
AddPrefabPostInit("klaus_sack", function(inst)
    if not TheWorld.ismastersim then
        return inst
    end

    local UseKey = inst.components.klaussacklock.UseKey
    inst.components.klaussacklock.UseKey = function(self, key, doer)
        if key and key.prefab == "klaussackkey" and inst.components.entitytracker:GetEntity("klaus") == nil then
            local chesttype = 'sarkazdancer_chestmizuki_item'
            --50%概率生成另一个宝箱
            if math.random() < 0.5 then
                chesttype = 'sarkazdancer_chestjoklumarkar'
            end
            inst.components.lootdropper:SpawnLootPrefab(chesttype)
        end
        return UseKey(self, key, doer)
    end
end)

AddPrefabPostInit("terrariumchest", function(inst)
    if not TheWorld.ismastersim then
        return inst
    end
    --砸掉等概率随机掉落两种宝箱其中一个

    local oldononfinish = inst.components.workable.onfinish
    inst.components.workable.onfinish = function(self, doer, ...)
        print ("workable onfinish hooked")
        local chesttype = 'sarkazdancer_chestmizuki_item'
        --50%概率生成另一个宝箱
        if math.random() < 0.5 then
            chesttype = 'sarkazdancer_chestjoklumarkar_item'
        end
        local x, y, z = inst.Transform:GetWorldPosition()
        local chest = SpawnPrefab(chesttype)
        chest.Transform:SetPosition(x, y, z)

        return oldononfinish(self, doer, ...)
    end
end)

AddComponentPostInit('playercontroller', function(self, inst)
    --这里是参考夕的全图传送（
    local oldGetMapActions = self.GetMapActions
    function self:GetMapActions(position, maptarget, actiondef)
        local LMBaction, RMBaction = oldGetMapActions(self, position, maptarget, actiondef)
        local inventory = self.inst.replica.inventory
        if inventory and inventory:EquipHasTag('sarkazdancer_crown') then
            local act = BufferedAction(self.inst, nil, ACTIONS.SARKAZDANCER_PORTAL)
            RMBaction = self:RemapMapAction(act, position)
        end
        return LMBaction, RMBaction
    end

    local oldOnMapAction = self.OnMapAction
    function self:OnMapAction(actioncode, position, maptarget, mod_name, ...)
        -- 因为有mod会hook这个函数，但是没有跟着官方更新，会少传一个mod_name参数导致自己的传送不能生效，所以这里做一个兼容性处理
        -- 复制一遍官方的逻辑，指定动作，保证自己的逻辑一定能执行，然后加上cd和各种检测
        local act = MOD_ACTIONS_BY_ACTION_CODE[ACTIONS.SARKAZDANCER_PORTAL.mod_name][actioncode]
        if act and act.map_action then
            act.target = maptarget -- Optional.
            if self.ismastersim then
                local LMBaction, RMBaction = self:GetMapActions(position, maptarget, act)
                if act.rmb then
                    if RMBaction then
                        self.locomotor:PushAction(RMBaction, true)
                    end
                else
                    if LMBaction then
                        self.locomotor:PushAction(LMBaction, true)
                    end
                end
            elseif self.locomotor == nil then
                -- TODO(JBK): Hook up pre_action_cb here.
                SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z, maptarget, mod_name)
            elseif self:CanLocomote() then
                local LMBaction, RMBaction = self:GetMapActions(position, maptarget, act)
                if act.rmb then
                    RMBaction.preview_cb = function()
                        SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z, maptarget, mod_name)
                    end
                    self.locomotor:PreviewAction(RMBaction, true)
                else
                    LMBaction.preview_cb = function()
                        SendRPCToServer(RPC.DoActionOnMap, actioncode, position.x, position.z, maptarget, mod_name)
                    end
                    self.locomotor:PreviewAction(LMBaction, true)
                end
            end
        end
        return oldOnMapAction(self, actioncode, position, maptarget, mod_name, ...)
    end
end)

local function mapportal(act)
    if act == nil or act.doer == nil or act.pos == nil or act.doer.sarkazdancer_map_portal_cd then
        return false
    end
    local inventory = act.doer.components.inventory
    if not (inventory and inventory:EquipHasTag('sarkazdancer_crown')) then
        return false
    end

    -- cd，防止多个传送洞
    act.doer.sarkazdancer_map_portal_cd = true
    if act.doer.sarkazdancer_map_portal_cd_task == nil then
        act.doer.sarkazdancer_map_portal_cd_task = act.doer:DoTaskInTime(5, function()
            act.doer.sarkazdancer_map_portal_cd = false
            act.doer.sarkazdancer_map_portal_cd_task = nil
        end)
    end
    local inst = act.doer
    local targetpos = act.pos:GetPosition()
    local pt = inst:GetPosition()
    local offset = nil
    for i = 3, 7, 1 do
        offset = FindWalkableOffset(pt, math.random() * 2 * PI, i + math.random(), 16, false, true, nil, true, true)
        if offset then
            break
        end
    end
    if offset ~= nil then
        pt = pt + offset
    end
    local portal = SpawnPrefab('pocketwatch_portal_entrance')
    if portal then
        if portal and portal.components.teleporter then
            portal.components.teleporter.onActivate = function(_, doer)
                if doer.components.talker ~= nil then
                    doer.components.talker:ShutUp()
                end
            end
        end
        portal.Transform:SetPosition(pt:Get())
        portal:SpawnExit(TheShard:GetShardId(), targetpos.x or pt.x, 0, targetpos.z or pt.z)
        inst.SoundEmitter:PlaySound('wanda1/wanda/portal_entrance_pre')
    end
    return true
end

local SARKAZDANCER_PORTAL = Action({ rmb = true, do_not_locomote = true, map_action = true })
SARKAZDANCER_PORTAL.id = "SARKAZDANCER_PORTAL"
SARKAZDANCER_PORTAL.str = "全图传送" --显示在动作提示上的文字
SARKAZDANCER_PORTAL.fn = mapportal
AddAction(SARKAZDANCER_PORTAL)
AddStategraphActionHandler('wilson', ActionHandler(ACTIONS.SARKAZDANCER_PORTAL))
AddStategraphActionHandler('wilson_client', ActionHandler(ACTIONS.SARKAZDANCER_PORTAL))

local BLINK_MAP_MUST = { "CLASSIFIED", "globalmapicon", "fogrevealer" }
ACTIONS_MAP_REMAP[ACTIONS.SARKAZDANCER_PORTAL.code] = function(act, targetpos)
    local doer = act.doer
    if doer == nil or doer.sarkazdancer_map_portal_cd then
        return
    end
    local inventory = doer.replica.inventory
    if (inventory and inventory:EquipHasTag('sarkazdancer_crown')) then
        if not TheWorld.Map:IsVisualGroundAtPoint(targetpos.x, targetpos.y, targetpos.z) then
            local ents = TheSim:FindEntities(targetpos.x, targetpos.y, targetpos.z, PLAYER_REVEAL_RADIUS * 0.4,
                BLINK_MAP_MUST)
            local revealer
            local MAX_WALKABLE_PLATFORM_DIAMETERSQ = TUNING.MAX_WALKABLE_PLATFORM_RADIUS *
                TUNING.MAX_WALKABLE_PLATFORM_RADIUS * 4 -- Diameter.
            for _, v in ipairs(ents) do
                if doer:GetDistanceSqToInst(v) > MAX_WALKABLE_PLATFORM_DIAMETERSQ then
                    -- Ignore close boats because the range for aim assist is huge.
                    revealer = v
                    break
                end
            end
            if revealer == nil then
                return nil
            end
            targetpos.x, targetpos.y, targetpos.z = revealer.Transform:GetWorldPosition()
            if revealer._target ~= nil then
                -- Server only code.
                local boat = revealer._target:GetCurrentPlatform()
                if boat == nil then
                    return nil
                end
                targetpos.x, targetpos.y, targetpos.z = boat.Transform:GetWorldPosition()
            end
        end
        return BufferedAction(doer, nil, ACTIONS.SARKAZDANCER_PORTAL, act.invobject, targetpos)
    end
end
