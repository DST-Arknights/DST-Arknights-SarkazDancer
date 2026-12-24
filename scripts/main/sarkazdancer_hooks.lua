GLOBAL.setmetatable(env, {
    __index = function(t, k) return GLOBAL.rawget(GLOBAL, k) end
})

-- 不会滑倒（不增长脚滑值，避免拦截事件导致反复推送）
AddComponentPostInit("slipperyfeet", function(self)
    ArkHookFunction(self, "DoDelta", function(next, self, delta, ...)
        if self.inst ~= nil and self.inst:HasTag("sarkazdancer") and delta > 0 then
            return
        end
        return next(self, delta, ...)
    end)
end)

-- 额外掉落物：无惧之刃蓝图
AddPrefabPostInit("daywalker", function(inst)
    if not TheWorld.ismastersim then
        return
    end
    inst:ListenForEvent("minhealth", function(inst)
        if not inst.spawned_sarkazdancer_blueprint and inst.defeated then
            inst.spawned_sarkazdancer_blueprint = true
            local blueprint1 = SpawnPrefab("sarkazdancer_sabre_blueprint")
            blueprint1.Transform:SetPosition(inst.Transform:GetWorldPosition())
            Launch(blueprint1, inst, 1)
        end
    end)
end)

local target_items = {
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

for _, prefab_name in ipairs(target_items) do
    AddPrefabPostInit(prefab_name, function(inst)
        if TheWorld.ismastersim and inst.components.tradable == nil then
            inst:AddComponent("tradable")
        end
    end)
end

local sarkaz = {
    "sarkazdancer",
    "surtr",
    "mudrock",
    "klaus",
    "krampus",
    "wortox",
}

for _, prefab_name in ipairs(sarkaz) do
    AddPrefabPostInit(prefab_name, function(inst)
        inst:AddTag("sarkaz")
    end)
end

local sarkazdancer_eating = {
    "nightmarefuel",
    "horrorfuel",
}

for _, prefab_name in ipairs(sarkazdancer_eating) do
    AddPrefabPostInit(prefab_name, function(inst)
        if TheWorld.ismastersim then
            inst:AddComponent("sarkazdancer_edible")
        end
    end)
end

local skilltree_defs = require("prefabs/skilltree_defs")
local BuildSkillsData = require("prefabs/sarkazdancer_skilltree")
if BuildSkillsData then
    local data = BuildSkillsData(skilltree_defs.FN)
    if data then
        skilltree_defs.CreateSkillTreeFor("sarkazdancer", data.SKILLS)
        skilltree_defs.SKILLTREE_ORDERS["sarkazdancer"] = data.ORDERS
    end
end

ArkHookFunction(GLOBAL, "GetSkilltreeBG", function(next, imagename, ...)
    if imagename == "sarkazdancer_background.tex" then
        return "images/sarkazdancer/sarkazdancer_skilltreebg.xml"
    end
    return next(imagename, ...)
end)

local SkillTreeBuilder = require("widgets/redux/skilltreebuilder")
ArkHookFunction(SkillTreeBuilder, "CreateTree", function(next, self, prefabname, targetdata, readonly, ...)
    local ret = next(self, prefabname, targetdata, readonly, ...)
    if self.skilltreewidget.target == "sarkazdancer" then
        for _, v in pairs(self.skillgraphics) do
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
    return ret
end)

RegisterSkilltreeIconsAtlas(GLOBAL.resolvefilepath("images/sarkazdancer/sarkazdancer_skillon.xml"),
    "sarkazdancer_skillon.tex")
RegisterSkilltreeIconsAtlas(GLOBAL.resolvefilepath("images/sarkazdancer/sarkazdancer_skilloff.xml"),
    "sarkazdancer_skilloff.tex")

-- 猴子诅咒免疫
AddComponentPostInit("cursable", function(self)
    ArkHookFunction(self, "IsCursable", function(next, self, item, ...)
        if item ~= nil and item.components.curseditem ~= nil and self.inst:HasTag("sarkazdancer") then
            return false
        end
        return next(self, item, ...)
    end)

    ArkHookFunction(self, "ApplyCurse", function(next, self, item, ...)
        if item ~= nil and item.components.curseditem ~= nil and self.inst:HasTag("sarkazdancer") then
            item:RemoveTag("applied_curse")
            item.components.curseditem.cursed_target = nil
            return
        end
        return next(self, item, ...)
    end)

    ArkHookFunction(self, "ForceOntoOwner", function(next, self, item, ...)
        if item ~= nil and item.components.curseditem ~= nil and self.inst:HasTag("sarkazdancer") then
            return
        end
        return next(self, item, ...)
    end)
end)

-- 远古箱自定义献祭配方（通过公开 container.onclosefn Hook 实现，无需访问 upvalue）
local SACRED_CHEST_MIN_LOCK_TIME = 2.5

local function BuildRecipeCounts(prefab_list)
    local counts = {}
    for _, prefab_name in ipairs(prefab_list) do
        counts[prefab_name] = (counts[prefab_name] or 0) + 1
    end
    return counts
end

local CUSTOM_SACRED_OFFERINGS = {
    {
        reward = "sarkazdancer_crown",
        -- 1残片 + 1暗影秘典 + 1饮泣之刺 + 1无惧之刃 + 1暗影伞 + 1暗影槌
        counts = BuildRecipeCounts({
            "sarkazdancer_piece",
            "waxwelljournal",
            "sarkazdancer_thron",
            "sarkazdancer_sabre",
            "voidcloth_umbrella",
            "shadow_battleaxe",
        }),
    },
    {
        reward = "sarkazdancer_chestmizuki_item",
        -- 2弹性空间扩展器 + 2仙人掌 + 2酿夜帽
        counts = BuildRecipeCounts({
            "chestupgrade_stacksize",
            "chestupgrade_stacksize",
            "cactus_meat",
            "cactus_meat",
            "shroombait",
            "shroombait",
        }),
    },
    {
        reward = "sarkazdancer_chestjoklumarkar_item",
        -- 2弹性空间扩展器 + 2仙人掌 + 2酸橘汁腌鱼
        counts = BuildRecipeCounts({
            "chestupgrade_stacksize",
            "chestupgrade_stacksize",
            "cactus_meat",
            "cactus_meat",
            "ceviche",
            "ceviche",
        }),
    },
}

local function MatchCustomSacredOffering(container)
    if container == nil or not container:IsFull() then
        return nil
    end

    local actual = {}
    local total = 0
    for i = 1, container:GetNumSlots() do
        local item = container.slots[i]
        if item == nil then
            return nil
        end
        actual[item.prefab] = (actual[item.prefab] or 0) + 1
        total = total + 1
    end

    if total ~= 6 then
        return nil
    end

    for _, offering in ipairs(CUSTOM_SACRED_OFFERINGS) do
        local matched = true
        for prefab_name, required_count in pairs(offering.counts) do
            if actual[prefab_name] ~= required_count then
                matched = false
                break
            end
        end
        if matched then
            return offering.reward
        end
    end

    return nil
end

AddPrefabPostInit("sacred_chest", function(inst)
    if not TheWorld.ismastersim or inst.components.container == nil then
        return
    end

    ArkHookFunction(inst.components.container, "onclosefn", function(next, chest, doer, ...)
        local reward_prefab = MatchCustomSacredOffering(chest.components.container)
        if reward_prefab ~= nil and chest.components.timer ~= nil then
            local reward = SpawnPrefab(reward_prefab)
            if reward ~= nil then
                chest.AnimState:PlayAnimation("close")
                chest.components.container.canbeopened = false
                chest.lockstarttime = GetTime()
                chest.AnimState:PlayAnimation("hit", true)
                chest.SoundEmitter:PlaySound("dontstarve/common/together/sacred_chest/shake_LP", "loop")
                chest.components.container:DestroyContents()
                chest.components.container:GiveItem(reward)
                chest.components.timer:StartTimer("localoffering", SACRED_CHEST_MIN_LOCK_TIME)
                return
            end
        end
        return next(chest, doer, ...)
    end)
end)

-- 克劳斯宝藏袋增加尖刺宝箱掉落
AddPrefabPostInit("klaus_sack", function(inst)
    if not TheWorld.ismastersim or inst.components.klaussacklock == nil then
        return
    end

    ArkHookFunction(inst.components.klaussacklock, "UseKey", function(next, self, key, doer, ...)
        if key ~= nil and key.prefab == "klaussackkey" and inst.components.entitytracker:GetEntity("klaus") == nil then
            local chesttype = math.random() < 0.5
                and "sarkazdancer_chestjoklumarkar_item"
                or "sarkazdancer_chestmizuki_item"
            inst.components.lootdropper:SpawnLootPrefab(chesttype)
        end
        return next(self, key, doer, ...)
    end)
end)

-- 泰拉瑞亚箱砸毁随机掉落两种尖刺宝箱之一
AddPrefabPostInit("terrariumchest", function(inst)
    if not TheWorld.ismastersim or inst.components.workable == nil then
        return
    end

    ArkHookFunction(inst.components.workable, "onfinish", function(next, self, doer, ...)
        local chesttype = math.random() < 0.5
            and "sarkazdancer_chestjoklumarkar_item"
            or "sarkazdancer_chestmizuki_item"
        local x, y, z = inst.Transform:GetWorldPosition()
        local chest = SpawnPrefab(chesttype)
        if chest ~= nil then
            chest.Transform:SetPosition(x, y, z)
        end
        return next(self, doer, ...)
    end)
end)

-- 文明的存续：地图右键全图传送
local function mapportal(act)
    if act == nil or act.doer == nil or act.pos == nil or act.doer.sarkazdancer_map_portal_cd then
        return false
    end
    local inventory = act.doer.components.inventory
    if not (inventory and inventory:EquipHasTag("sarkazdancer_crown")) then
        return false
    end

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
    local portal = SpawnPrefab("pocketwatch_portal_entrance")
    if portal ~= nil then
        if portal.components.teleporter ~= nil then
            portal.components.teleporter.onActivate = function(_, doer)
                if doer.components.talker ~= nil then
                    doer.components.talker:ShutUp()
                end
            end
        end
        portal.Transform:SetPosition(pt:Get())
        portal:SpawnExit(TheShard:GetShardId(), targetpos.x or pt.x, 0, targetpos.z or pt.z)
        inst.SoundEmitter:PlaySound("wanda1/wanda/portal_entrance_pre")
    end
    return true
end

local SARKAZDANCER_PORTAL = Action({ rmb = true, do_not_locomote = true, map_action = true })
SARKAZDANCER_PORTAL.id = "SARKAZDANCER_PORTAL"
SARKAZDANCER_PORTAL.str = (STRINGS.SARKAZDANCER_UI and STRINGS.SARKAZDANCER_UI.ACTION_MAP_PORTAL) or "全图传送"
SARKAZDANCER_PORTAL.fn = mapportal
AddAction(SARKAZDANCER_PORTAL)
AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.SARKAZDANCER_PORTAL))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.SARKAZDANCER_PORTAL))

local BLINK_MAP_MUST = { "CLASSIFIED", "globalmapicon", "fogrevealer" }
ACTIONS_MAP_REMAP[ACTIONS.SARKAZDANCER_PORTAL.code] = function(act, targetpos)
    local doer = act.doer
    if doer == nil or doer.sarkazdancer_map_portal_cd then
        return
    end
    local inventory = doer.replica.inventory
    if inventory and inventory:EquipHasTag("sarkazdancer_crown") then
        if not TheWorld.Map:IsVisualGroundAtPoint(targetpos.x, targetpos.y, targetpos.z) then
            local ents = TheSim:FindEntities(targetpos.x, targetpos.y, targetpos.z, PLAYER_REVEAL_RADIUS * 0.4,
                BLINK_MAP_MUST)
            local revealer
            local MAX_WALKABLE_PLATFORM_DIAMETERSQ = TUNING.MAX_WALKABLE_PLATFORM_RADIUS *
                TUNING.MAX_WALKABLE_PLATFORM_RADIUS * 4
            for _, v in ipairs(ents) do
                if doer:GetDistanceSqToInst(v) > MAX_WALKABLE_PLATFORM_DIAMETERSQ then
                    revealer = v
                    break
                end
            end
            if revealer == nil then
                return nil
            end
            targetpos.x, targetpos.y, targetpos.z = revealer.Transform:GetWorldPosition()
            if revealer._target ~= nil then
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

AddComponentPostInit("playercontroller", function(self)
    ArkHookFunction(self, "GetMapActions", function(next, self, position, maptarget, actiondef, ...)
        local LMBaction, RMBaction = next(self, position, maptarget, actiondef, ...)
        local inventory = self.inst.replica.inventory
        if inventory and inventory:EquipHasTag("sarkazdancer_crown") then
            local act = BufferedAction(self.inst, nil, ACTIONS.SARKAZDANCER_PORTAL)
            RMBaction = self:RemapMapAction(act, position)
        end
        return LMBaction, RMBaction
    end)

    ArkHookFunction(self, "OnMapAction", function(next, self, actioncode, position, maptarget, mod_name, ...)
        -- 兼容未透传 mod_name 参数的第三方 mod hook，补全后仅透传执行一次。
        if actioncode == ACTIONS.SARKAZDANCER_PORTAL.code and mod_name == nil then
            mod_name = ACTIONS.SARKAZDANCER_PORTAL.mod_name
        end
        return next(self, actioncode, position, maptarget, mod_name, ...)
    end)
end)
