local MakePlayerCharacter = require "prefabs/player_common"

local assets = {
	Asset("ANIM", "anim/sarkazdancer.zip"), Asset("ANIM", "anim/sarkazdancer_items.zip"),
	Asset("ANIM", "anim/sarkazdancer_items.zip"),
	Asset("ANIM", "anim/sarkazdancer_items.zip"),
	Asset("ANIM", "anim/sarkazdancer_mask.zip"),
	Asset("SCRIPT", "scripts/prefabs/player_common.lua"),          -- 通用玩家脚本
	Asset("SOUND", "sound/maxwell.fsb"),                           -- 麦斯威尔的音效
	Asset("ANIM", "anim/swap_books.zip"),                          -- 切换书籍动画
	Asset("ANIM", "anim/waxwell_tophat.zip"),                      -- 麦斯威尔的礼帽动画
	Asset("ANIM", "anim/waxwell_tophat_mounted.zip"),              -- 骑马时戴礼帽的动画
	Asset("ANIM", "anim/player_idles_waxwell.zip"),                -- 麦斯威尔的闲置动画
	Asset("ANIM", "anim/sarkazdancerdance.zip"),                   -- 月下舞步（邀请者）
	Asset("ANIM", "anim/sarkazdancerplayer.zip"),                  -- 月下舞步（受邀者）
	Asset("IMAGE", "images/selectscreen_portraits/sarkazdancer.tex"), --单机选人界面
	Asset("ATLAS", "images/selectscreen_portraits/sarkazdancer.xml"),

	Asset("IMAGE", "images/selectscreen_portraits/sarkazdancer_mask.tex"), --单机选人界面(面具)
	Asset("ATLAS", "images/selectscreen_portraits/sarkazdancer_mask.xml"),

	Asset("IMAGE", "images/selectscreen_portraits/sarkazdancer_silho.tex"), --单机未解锁界面
	Asset("ATLAS", "images/selectscreen_portraits/sarkazdancer_silho.xml"),

	Asset("IMAGE", "images/selectscreen_portraits/sarkazdancer_mask_silho.tex"), --单机未解锁界面（面具）
	Asset("ATLAS", "images/selectscreen_portraits/sarkazdancer_mask_silho.xml"),

	Asset("IMAGE", "bigportraits/sarkazdancer.tex"), --人物大图（方形的那个）
	Asset("ATLAS", "bigportraits/sarkazdancer.xml"),

	Asset("IMAGE", "bigportraits/sarkazdancer_mask.tex"), --人物大图（方形的那个）(面具)
	Asset("ATLAS", "bigportraits/sarkazdancer_mask.xml"),

	Asset("IMAGE", "bigportraits/sarkazdancer_mask_none.tex"), --人物大图(面具)
	Asset("ATLAS", "bigportraits/sarkazdancer_mask_none.xml"),
}

-- 定义预制件列表
local prefabs =
{
	"waxwell_shadowstriker",     -- 影子攻击者
	"shadowdancer",              -- 影子舞者
	"book_fx",                   -- 书籍特效
	"book_fx_mount",             -- 骑马时的书籍特效
	"waxwell_book_fx",           -- 麦斯威尔的书籍特效
	"waxwell_book_fx_mount",     -- 麦斯威尔骑马时的书籍特效
	"waxwell_shadow_book_fx",    -- 麦斯威尔的影子书籍特效
	"waxwell_shadow_book_fx_mount", -- 麦斯威尔骑马时的影子书籍特效
}

-- 初始物品
local start_inv = TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.SARKAZDANCER

-------------------------------------------------------------------
-- 皮肤


-- 原版 --
SARKAZDANCER_SKIN_API.MakeCharacterSkin("sarkazdancer", "sarkazdancer_none", {
	base_prefab = "sarkazdancer",

	name = STRINGS.NAMES.sarkazdancer,
	type = 'base',
	des = STRINGS.CHARACTER_DESCRIPTIONS.sarkazdancer,
	quotes = STRINGS.CHARACTER_QUOTES.sarkazdancer,

	rarity = 'Character',

	share_bigportrait_name = "sarkazdancer_none",
	skins = {
		normal_skin = "sarkazdancer",
		ghost_skin = "ghost_sarkazdancer_build",
	},
	skintags = { "sarkazdancer", "BASE" },
	build_name_override = "sarkazdancer",
	assets = {
		Asset('ANIM', 'anim/sarkazdancer.zip'),
		Asset('ANIM', 'anim/ghost_sarkazdancer_build.zip')
	}
}
)
SARKAZDANCER_SKIN_API.GetSkin("sarkazdancer_none")

-- 面具 --
SARKAZDANCER_SKIN_API.MakeCharacterSkin("sarkazdancer", "sarkazdancer_mask", {
	base_prefab = "sarkazdancer",

	name = STRINGS.NAMES.sarkazdancer_mask,
	type = 'base',
	des = STRINGS.CHARACTER_DESCRIPTIONS.sarkazdancer_mask,
	quotes = STRINGS.CHARACTER_QUOTES.sarkazdancer_mask,
	rarity = 'Elegant',
	rarity_modifier = 'CharacterModifier',

	share_bigportrait_name = "sarkazdancer_mask_none",
	bigportrait_anim = {
		build = "bigportraits/sarkazdancer_mask_none.xml",
		symbol = "sarkazdancer_mask_none.tex"
	},
	skins = {
		normal_skin = "sarkazdancer_mask",
		ghost_skin = "ghost_sarkazdancer_mask_build",
	},
	skintags = { "sarkazdancer_mask", "BASE" },
	build_name_override = "sarkazdancer_mask",
	FrameSymbol = "Loyal",
	assets = {
		Asset('ANIM', 'anim/sarkazdancer_mask.zip'),
		Asset('ANIM', 'anim/ghost_sarkazdancer_mask_build.zip'),

		Asset("IMAGE", "bigportraits/sarkazdancer_mask.tex"), --人物大图（方形的那个）(面具)
		Asset("ATLAS", "bigportraits/sarkazdancer_mask.xml"),

		Asset("IMAGE", "bigportraits/sarkazdancer_mask_none.tex"), --人物大图(面具)
		Asset("ATLAS", "bigportraits/sarkazdancer_mask_none.xml"),
	}
})
SARKAZDANCER_SKIN_API.GetSkin("sarkazdancer_mask")

-------------------------------------------------------------------

-- 定义书籍必须的标签和不能有的标签
local BOOK_MUST_TAGS = { "book", "shadowmagic" }
local BOOK_CANT_TAGS = { "INLIMBO", "fueldepleted" }

local function customidleanimfn(inst)
	-- 在附近有符合条件的实体时，播放特定的闲置动画
	local x, y, z = inst.Transform:GetWorldPosition()
	for i, v in ipairs(TheSim:FindEntities(x, y, z, 3, BOOK_MUST_TAGS, BOOK_CANT_TAGS)) do
		if v.isfloating then
			return "idle3_waxwell" -- 播放特定的闲置动画
		end
	end
end

-- 杀死宠物的函数
local function KillPet(pet)
	if pet.components.health:IsInvincible() then
		-- 如果宠物无敌，则重新安排杀死任务
		pet._killtask = pet:DoTaskInTime(.5, KillPet)
	else
		pet.components.health:Kill() -- 杀死宠物
	end
end

local function GetEquippedShadowLevel(inst)
	local level = 0
	if inst.components.inventory ~= nil then
		for _, item in pairs(inst.components.inventory.equipslots) do
			if item.components.shadowlevel ~= nil then
				local itemlevel = item.components.shadowlevel:GetCurrentLevel()
				if type(itemlevel) == "number" then
					level = level + itemlevel
				end
			end
		end
	end
	return level
end

-- 宠物生成时的回调函数
local function OnSpawnPet(inst, pet)
	if pet:HasTag("shadowminion") then
		if not (inst.components.health:IsDead() or inst:HasTag("playerghost")) then
			if pet.prefab == "shadowprotector" and pet.components.health ~= nil then
				local maxhealth = TUNING.SHADOWWAXWELL_LIFE
					+ GetEquippedShadowLevel(inst) * TUNING.SARKAZDANCER_SHADOWDUELIST_HEALTH_PER_LEVEL
				pet.components.health:SetMaxHealth(maxhealth)
			end
			inst.components.sanity:AddSanityPenalty(pet, TUNING.SHADOWWAXWELL_SANITY_PENALTY[string.upper(pet.prefab)]) -- 添加理智惩罚
			inst:ListenForEvent("onremove", inst._onpetlost, pet)                                              -- 监听宠物移除事件
			pet.components.skinner:CopySkinsFromPlayer(inst)                                                   -- 复制玩家的皮肤
		elseif pet._killtask == nil then
			pet._killtask = pet:DoTaskInTime(math.random(), KillPet)                                           -- 安排杀死任务
		end
	elseif inst._OnSpawnPet ~= nil then
		inst:_OnSpawnPet(pet) -- 调用自定义的宠物生成函数
	end
end

-- 宠物消失时的回调函数
local function OnDespawnPet(inst, pet)
	if pet:HasTag("shadowminion") then
		if not inst.is_snapshot_user_session and pet.sg ~= nil then
			pet.sg:GoToState("quickdespawn") -- 快速消失状态
		else
			pet:Remove()            -- 移除宠物
		end
	elseif inst._OnDespawnPet ~= nil then
		inst:_OnDespawnPet(pet) -- 调用自定义的宠物消失函数
	end
end

-- 换肤函数
local function ReskinPet(pet, player, nofx)
	pet._dressuptask = nil
	if player:IsValid() then
		if not nofx then
			local x, y, z = pet.Transform:GetWorldPosition()
			local fx = SpawnPrefab("slurper_respawn") -- 生成换肤特效
			fx.Transform:SetPosition(x, y, z)
		end
		pet.components.skinner:CopySkinsFromPlayer(player) -- 复制玩家的皮肤
	end
end

-- 皮肤变化时的回调函数
local function OnSkinsChanged(inst, data)
	for k, v in pairs(inst.components.petleash:GetPets()) do
		if v:HasTag("shadowminion") then
			if v._dressuptask ~= nil then
				v._dressuptask:Cancel() -- 取消之前的换肤任务
				v._dressuptask = nil
			end
			if data and data.nofx then
				ReskinPet(v, inst, data.nofx)                                    -- 立即换肤
			else
				v._dressuptask = v:DoTaskInTime(math.random() * 0.5 + 0.25, ReskinPet, inst) -- 安排换肤任务
			end
		end
	end
end

-- 玩家死亡时的回调函数
local function OnDeath(inst)
	inst.sarkazdancer_death_penalty_pending = true
	for k, v in pairs(inst.components.petleash:GetPets()) do
		if v:HasTag("shadowminion") and v._killtask == nil then
			v._killtask = v:DoTaskInTime(math.random(), KillPet) -- 安排杀死任务
		end
	end
end

-- 玩家变成鬼魂时的回调函数
local function OnBecameGhost(inst)
	for k, v in pairs(inst.components.petleash:GetPets()) do
		if v:HasTag("shadowminion") then
			inst:RemoveEventCallback("onremove", inst._onpetlost, v) -- 移除宠物移除事件的监听
			inst.components.sanity:RemoveSanityPenalty(v)   -- 移除理智惩罚
			if v._killtask == nil then
				v._killtask = v:DoTaskInTime(math.random(), KillPet) -- 安排杀死任务
			end
		end
	end
	if not GetGameModeProperty("no_sanity") then
		inst.components.sanity.ignore = false
		inst.components.sanity:SetPercent(.5, true) -- 设置理智值为50%
		inst.components.sanity.ignore = true
	end
end

-- 强制移除影子随从的函数
local function ForceDespawnShadowMinions(inst)
	local todespawn = {}
	for k, v in pairs(inst.components.petleash:GetPets()) do
		if v:HasTag("shadowminion") then
			table.insert(todespawn, v) -- 添加到移除列表
		end
	end
	for i, v in ipairs(todespawn) do
		inst.components.petleash:DespawnPet(v) -- 移除宠物
	end
end

-- 玩家消失时的回调函数
local function OnDespawn(inst, migrationdata)
	if migrationdata ~= nil then
		ForceDespawnShadowMinions(inst) -- 强制移除影子随从
	end
end

-- 定义影子生物必须的标签和不能有的标签
local SHADOWCREATURE_MUST_TAGS = { "shadowcreature", "_combat", "locomotor" }
local SHADOWCREATURE_CANT_TAGS = { "INLIMBO", "notaunt" }

-- 读书时的回调函数
local function OnReadFn(inst, book)
	if inst.components.sanity:IsInsane() then
		local x, y, z = inst.Transform:GetWorldPosition()
		local ents = TheSim:FindEntities(x, y, z, 16, SHADOWCREATURE_MUST_TAGS, SHADOWCREATURE_CANT_TAGS)
		if #ents < TUNING.BOOK_MAX_SHADOWCREATURES then
			TheWorld.components.shadowcreaturespawner:SpawnShadowCreature(inst) -- 生成影子生物
		end
	end
end

local MINIMUM_MAX_STAT = 1
local DEATH_SANITY_PENALTY_KEY = "sarkazdancer_death_sanity_penalty"

local function ClampMaxStat(amount)
	return math.max(MINIMUM_MAX_STAT, tonumber(amount) or MINIMUM_MAX_STAT)
end

local function SetDeathSanityPenalty(inst, amount)
	local sanity = inst.components.sanity
	if sanity == nil then
		return
	end

	local max_penalty = TUNING.MAXIMUM_SANITY_PENALTY or .9
	local penalty = math.min(max_penalty, math.max(0, tonumber(amount) or 0))
	inst.sarkazdancer_death_sanity_penalty = penalty
	if penalty > 0 then
		sanity:AddSanityPenalty(DEATH_SANITY_PENALTY_KEY, penalty)
	else
		sanity:RemoveSanityPenalty(DEATH_SANITY_PENALTY_KEY)
	end
end

local HEALTH_ADD_MOD_KEY = "sarkazdancer_progression"
local HEALTH_MULT_MOD_KEY = "sarkazdancer_thron_mult"
local THRON_STAT_MOD_KEY = "sarkazdancer_thron"

local function ClampStatsWithoutRefilling(inst)
	local hunger = inst.components.hunger
	if hunger ~= nil and hunger.current > hunger.max then
		hunger:SetCurrent(hunger.max, true)
	end
	local sanity = inst.components.sanity
	if sanity ~= nil then
		local max_with_penalty = sanity:GetMaxWithPenalty()
		if sanity.current > max_with_penalty then
			sanity.current = max_with_penalty
			sanity:DoDelta(0, true)
		end
	end
end

local function RestoreBlackHealth(inst, amount)
	local health = inst.components.health
	local restore = math.max(0, tonumber(amount) or 0)
	if health == nil or restore <= 0 or health.maxhealth <= 0 then
		return
	end

	local penalty = health:GetPenaltyPercent()
	if penalty <= 0 then
		return
	end

	-- Health penalties are percentages, so convert the requested absolute amount.
	health:DeltaPenalty(-math.min(penalty, restore / health.maxhealth))
end

local function RestoreBlackSanity(inst, amount)
	local sanity = inst.components.sanity
	local restore = math.max(0, tonumber(amount) or 0)
	if sanity == nil or restore <= 0 or sanity.max <= 0 or sanity.sanity_penalties == nil then
		return
	end

	local remaining = restore / sanity.max
	local penalties = sanity.sanity_penalties
	local sources = {}
	for source, penalty in pairs(penalties) do
		local value = tonumber(penalty)
		if value ~= nil and value > 0 then
			table.insert(sources, source)
		end
	end

	local function ReduceSource(source)
		if remaining <= 0 then
			return
		end

		local penalty = tonumber(penalties[source]) or 0
		if penalty <= 0 then
			return
		end

		local reduction = math.min(penalty, remaining)
		local new_penalty = penalty - reduction
		if new_penalty > 0 then
			penalties[source] = new_penalty
		else
			penalties[source] = nil
		end
		if source == DEATH_SANITY_PENALTY_KEY then
			inst.sarkazdancer_death_sanity_penalty = math.max(0, new_penalty)
		end
		remaining = remaining - reduction
	end

	-- Restore death black sanity first, then any other penalty source.
	ReduceSource(DEATH_SANITY_PENALTY_KEY)
	for _, source in ipairs(sources) do
		if source ~= DEATH_SANITY_PENALTY_KEY then
			ReduceSource(source)
		end
		if remaining <= 0 then
			break
		end
	end
	sanity:RecalculatePenalty()
end

local function CountCraftedShadowTech(inst)
	local component = inst.components ~= nil and inst.components.sarkazdancer_shadow_tech or nil
	return component ~= nil and component:GetCraftedCount() or 0
end

local function GetPostThronHealthGain(inst, amount)
	if (inst.sarkazdancer_thron_count or 0) > 0 then
		return amount * TUNING.SARKAZDANCER_POST_THRON_HEALTH_MULTIPLIER
	end
	return amount
end

local function RefreshMaxStatModifiers(inst)
	local thron_count = math.max(0, math.floor(tonumber(inst.sarkazdancer_thron_count) or 0))
	local crafted_count = CountCraftedShadowTech(inst)
	local health_add = math.max(0, thron_count - 1) * TUNING.SARKAZDANCER_THRON_REPEAT_HEALTH_GAIN
		+ crafted_count * TUNING.SARKAZDANCER_SHADOW_TECH_HEALTH_GAIN
	local health_mult = thron_count > 0 and TUNING.SARKAZDANCER_POST_THRON_HEALTH_MULTIPLIER or 1

	local health = inst.components.health
	if health ~= nil then
		if health_add > 0 then
			health.maxhealthaddmodifiers:SetModifier(inst, health_add, HEALTH_ADD_MOD_KEY)
		else
			health.maxhealthaddmodifiers:RemoveModifier(inst, HEALTH_ADD_MOD_KEY)
		end
		if health_mult ~= 1 then
			health.maxhealthmultmodifiers:SetModifier(inst, health_mult, HEALTH_MULT_MOD_KEY)
		else
			health.maxhealthmultmodifiers:RemoveModifier(inst, HEALTH_MULT_MOD_KEY)
		end
	end

	local hunger = inst.components.hunger
	local sanity = inst.components.sanity
	if thron_count > 0 then
		if hunger ~= nil then
			hunger.maxhungeraddmodifiers:SetModifier(inst, TUNING.SARKAZDANCER_UPGRADE_MAXHUNGER, THRON_STAT_MOD_KEY)
		end
		if sanity ~= nil then
			sanity.maxsanityaddmodifiers:SetModifier(inst, TUNING.SARKAZDANCER_UPGRADE_MAXSANITY, THRON_STAT_MOD_KEY)
		end
	else
		if hunger ~= nil then
			hunger.maxhungeraddmodifiers:RemoveModifier(inst, THRON_STAT_MOD_KEY)
		end
		if sanity ~= nil then
			sanity.maxsanityaddmodifiers:RemoveModifier(inst, THRON_STAT_MOD_KEY)
		end
	end

	ClampStatsWithoutRefilling(inst)
end

local function OnShadowTechCrafted(inst, data)
	local recipe = data ~= nil and data.recipe or nil
	local recipe_name = recipe ~= nil and recipe.name or nil
	local component = inst.components ~= nil and inst.components.sarkazdancer_shadow_tech or nil
	if component == nil or not component:MarkCrafted(recipe_name) then
		return
	end

	RefreshMaxStatModifiers(inst)
end

local function OnRespawnedFromGhost(inst)
	if not inst.sarkazdancer_death_penalty_pending then
		return
	end

	inst.sarkazdancer_death_penalty_pending = false
	local penalty = 1 - TUNING.SARKAZDANCER_DEATH_MAX_STAT_MULTIPLIER
	inst.components.health:DeltaPenalty(penalty)
	SetDeathSanityPenalty(inst, (inst.sarkazdancer_death_sanity_penalty or 0) + penalty)
end

local function OnHandItemAttack(inst, data)
	local cost = TUNING.SARKAZDANCER_TOOL_ATTACK_COST
	local weapon = data ~= nil and data.weapon or nil
	local hand_item = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
	if cost <= 0 or weapon == nil or weapon ~= hand_item then
		return
	end

	inst.components.hunger:DoDelta(-cost)
	inst.components.sanity:DoDelta(-cost)
	inst.components.health:DoDelta(-cost, false, "sarkazdancer_hand_item_attack")
end

local function OnSave(inst, data)
	data.used_thron = inst.used_thron
	data.sarkazdancer_thron_count = inst.sarkazdancer_thron_count
	data.sarkazdancer_max_stats = {
		health = inst.components.health.maxhealth,
		hunger = inst.components.hunger.max,
		sanity = inst.components.sanity.max,
	}
	data.sarkazdancer_death_penalty_pending = inst.sarkazdancer_death_penalty_pending or nil
	data.sarkazdancer_death_sanity_penalty =
		(inst.sarkazdancer_death_sanity_penalty or 0) > 0 and inst.sarkazdancer_death_sanity_penalty or nil
end
-- 玩家加载时的回调函数
local function OnPreLoad(inst, data)
	inst.components.magician:StopUsing()
	OnSkinsChanged(inst, { nofx = true })

	local saved_thron_count = data ~= nil and tonumber(data.sarkazdancer_thron_count) or nil
	if saved_thron_count == nil or (saved_thron_count < 1 and data ~= nil and data.used_thron) then
		saved_thron_count = data ~= nil and data.used_thron and 1 or 0
	end
	inst.sarkazdancer_thron_count = math.max(0, math.floor(saved_thron_count))
	inst.used_thron = inst.sarkazdancer_thron_count > 0
	inst.sarkazdancer_death_penalty_pending =
		data ~= nil and data.sarkazdancer_death_penalty_pending == true
	local saved_death_sanity_penalty =
		data ~= nil and tonumber(data.sarkazdancer_death_sanity_penalty) or 0
	-- Keep the old top-level field available for saves made before the component.
	inst._sarkazdancer_legacy_shadow_tech_recipes =
		data ~= nil and data.sarkazdancer_shadow_tech_recipes or nil

	SetDeathSanityPenalty(inst, saved_death_sanity_penalty)
end
-- 获取装备物品的风度值函数
local function GetEquippableDapperness(owner, equippable)
	local dapperness = equippable:GetDapperness(owner, owner.components.sanity.no_moisture_penalty) -- 获取基本风度值
	return equippable.inst:HasTag("shadow_item")
		and dapperness * TUNING.WAXWELL_SHADOW_ITEM_RESISTANCE                                   -- 如果是影子物品，则调整风度值
		or dapperness
end

-- 宣布影子等级的函数
local function DoAnnounceShadowLevel(inst, params, item)
	params.task = nil
	if inst.components.health:IsDead() or inst:HasTag("playerghost") then
		return
	end
	local level = item:IsValid() and item.components.shadowlevel ~= nil and item.components.shadowlevel:GetCurrentLevel() or
		0
	if level <= 0 or not (item.components.equippable ~= nil and item.components.equippable:IsEquipped()) or not (item.components.inventoryitem ~= nil and item.components.inventoryitem:IsHeldBy(inst)) then
		return
	end
	level = math.min(4, level)
	local t = GetTime()
	if t < (params.levels[level] or -math.huge) + 600 then
		params.levels[level] = t
		return
	end
	if inst.sg:HasStateTag("talking") or (level <= params.level and t < params.time + 3) then
		return
	end
	params.time = t
	params.level = level
	params.levels[level] = t
	inst.components.talker:Say(GetString(inst, "ANNOUNCE_EQUIP_SHADOWLEVEL_T" .. tostring(level))) -- 宣布影子等级
end

-- 装备物品时的回调函数
local function OnEquip(inst, data)
	if data ~= nil and data.item ~= nil and data.item.components.shadowlevel ~= nil then
		local level = data.item.components.shadowlevel.level
		if level > 0 then
			local params = inst._announceshadowlevel
			if params.task ~= nil then
				params.task:Cancel()
			end
			local t = GetTime()
			if t > inst.spawntime then
				params.task = inst:DoTaskInTime(.5, DoAnnounceShadowLevel, params, data.item) -- 安排宣布影子等级的任务
			else
				params.task = nil
				params.levels[math.min(4, level)] = GetTime()
			end
		end
	end
end

-- 卸下物品时的回调函数
local function OnUnequip(inst, data)
	if data ~= nil and data.item ~= nil and data.item.components.equippable and data.item:HasTag("shadowdominance") and not inst.components.health:IsDead() then
		inst:AddTag("shadowdominance")
	end
	if data ~= nil and data.item ~= nil and data.item.components.shadowlevel ~= nil then
		local level = data.item.components.shadowlevel.level
		if level > 0 then
			inst._announceshadowlevel.levels[math.min(4, level)] = GetTime()
		end
	end
	if not inst:HasTag("shadowdominance") then
		inst:AddTag("shadowdominance")
	end
end

local function oneat(inst, data) --吃生鲜萨尔萨酱回15san
	local food = data ~= nil and data.food or nil
	if food == nil then
		return
	end

	if food.prefab == "salsa" then
		inst.components.sanity:DoDelta(10)
	elseif food.prefab == "petals_evil" then
		local restore = GetPostThronHealthGain(inst, TUNING.SARKAZDANCER_EVIL_PETALS_BLACK_STAT_RESTORE)
		RestoreBlackHealth(inst, restore)
		RestoreBlackSanity(inst, restore)
	end
end

local function sarkazdancer_recipe_remove(item, timer_name)
	--print("sword=", item)
	if timer_name == "sarkazdancer_fake_remove" then
		item:Remove()
	end
end

local function sarkazdancer_recipe_getsanityback_sword(item)
	local owner = item.sarkazdancer_owner
	if owner and not item:HasTag('sarkazdancer_dontremovepenalty') then
		owner.components.sanity:RemoveSanityPenalty('sarkazdancer_sword_penalty')
	end
end

local function sarkazdancer_recipe_getsanityback_crown(item)
	local owner = item.sarkazdancer_owner
	if owner and not item:HasTag('sarkazdancer_dontremovepenalty') then
		owner.components.sanity:RemoveSanityPenalty('sarkazdancer_crown_penalty')
	end
end

local function onunequipped(sword)
	--print("unequipped!")
	--print("sword=", sword)
	sword:DoTaskInTime(0.05, function(sword)
		--print("sword=", sword)
		sword:Remove()
	end)
	--print("sword=", sword)
end

local function onbuilditem(inst, data)
	OnShadowTechCrafted(inst, data)
	--print("data.recipe.name=", data.recipe.name)
	--print("STRINGS.SARKAZDANCER_FAKESWORD=", STRINGS.SARKAZDANCER_FAKESWORD)
	if data.recipe and data.recipe.name and (data.recipe.name == "sarkazdancer_nightsword_1"
			or data.recipe.name == "sarkazdancer_temporarycrown_1") then
		local item = data.item
		local name = item.prefab
		item.sarkazdancer_owner = inst
		item:AddTag("sarkazdancer_fakeitems")
		item:AddComponent("named")

		item:DoTaskInTime(0.05, function()
			if not item.components.equippable:IsEquipped() then
				for _, v in pairs(inst.components.inventory.equipslots) do
					if v and v.prefab == name then
						v:AddTag('sarkazdancer_dontremovepenalty')
						break
					end
				end
				inst.components.inventory:Equip(item)
			end
			item:DoTaskInTime(0.05, function()
				item.persists = false
				if data.recipe.name == "sarkazdancer_nightsword_1" then
					item.components.named:SetName("契约影刀")
					inst.components.sanity:AddSanityPenalty('sarkazdancer_sword_penalty',
						TUNING.SARKAZDANCER_FAKESWORD_PENALTY)
					item:AddComponent("timer")
					item.components.timer:StartTimer('sarkazdancer_fake_remove', 600)
					item:ListenForEvent("timerdone", sarkazdancer_recipe_remove)
					item:ListenForEvent("unequipped", onunequipped)
					item:ListenForEvent("onremove", sarkazdancer_recipe_getsanityback_sword)
				else
					item.components.named:SetName("或然面纱")
					inst.components.sanity:AddSanityPenalty('sarkazdancer_crown_penalty',
						TUNING.SARKAZDANCER_FAKECROWN_PENALTY)
					item:AddComponent("timer")
					item.components.timer:StartTimer('sarkazdancer_fake_remove', 600)
					item:ListenForEvent("timerdone", sarkazdancer_recipe_remove)
					item:ListenForEvent("unequipped", onunequipped)
					item:ListenForEvent("onremove", sarkazdancer_recipe_getsanityback_crown)
				end
			end)
		end)
	elseif data.recipe and data.recipe.name and data.recipe.name == "sarkazdancer_armor_sanity_1" then
		local item = data.item
		local name = item.prefab
		local equiped = false
		item.components.armor:SetCondition(inst.components.sanity.current + 30)
		inst.components.sanity.current = 0
		inst:DoTaskInTime(0.1, function()
			for _, v in pairs(inst.components.inventory.equipslots) do
				if v and v.prefab == name then
					equiped = true
					break
				end
			end
			if not equiped then
				inst.components.inventory:Equip(item)
			end
		end)
	elseif data.recipe and data.recipe.name and data.recipe.name == "sarkazdancer_amulet" then
		inst.components.hunger:DoDelta(-TUNING.SARKAZDANCER_AMULET_HUNGER)
	end
end

local function OnLoad(inst, data)
	local component = inst.components ~= nil and inst.components.sarkazdancer_shadow_tech or nil
	if component ~= nil and inst._sarkazdancer_legacy_shadow_tech_recipes ~= nil then
		component:MergeCraftedRecipes(inst._sarkazdancer_legacy_shadow_tech_recipes)
	end

	RefreshMaxStatModifiers(inst)
	if inst._sarkazdancer_ensure_builtin_skills ~= nil then
		inst:_sarkazdancer_ensure_builtin_skills()
	end

	inst._sarkazdancer_legacy_shadow_tech_recipes = nil
end


local function ApplyNightVisionVisual(inst)
	if inst.components.playervision == nil then
		return
	end
	local enabled = inst._sarkazdancer_nightvision ~= nil and inst._sarkazdancer_nightvision:value() == true
	if enabled then
		inst.components.playervision:ForceNightVision(true)
		inst.components.playervision:SetCustomCCTable("images/colour_cubes/purple_moon_cc.tex")
	else
		inst.components.playervision:ForceNightVision(false)
		inst.components.playervision:SetCustomCCTable(nil)
	end
end

local function UpdateNightVision(inst)
	if not TheWorld.ismastersim or inst._sarkazdancer_nightvision == nil then
		return
	end
	local active = inst:HasTag("sarkazdancer_2_6") and (TheWorld.state.isnight or TheWorld:HasTag("cave"))
	if inst._sarkazdancer_nightvision:value() ~= active then
		inst._sarkazdancer_nightvision:set(active)
		ApplyNightVisionVisual(inst)
	end
end

local common_postinit = function(inst)
	-- Minimap icon
	inst.MiniMapEntity:SetIcon("sarkazdancer.tex")
	inst:AddTag("sarkaz")
	inst:AddTag("sarkazdancer")                          --是萨卡兹舞者
	inst:AddTag("shadowmagic")                           -- 添加影子魔法标签
	inst:AddTag("dappereffects")                         -- 添加风度效果标签
	inst.AnimState:AddOverrideBuild("player_idles_waxwell") -- 添加闲置动画覆盖
	inst:AddTag("magician")                              -- 添加魔术师标签
	inst:AddTag("reader")                                -- 添加读者标签
	inst:AddTag("monster")                               -- 添加怪物标签

	-- Preserve an early RPC snapshot if it arrived during entity creation.
	inst._sarkazdancer_nightvision = net_bool(inst.GUID,
		"sarkazdancer.nightvision", "sarkazdancer_nightvision_dirty")
	inst._sarkazdancer_shadow_tech_recipe_state = inst._sarkazdancer_shadow_tech_recipe_state or {}

	if not TheNet:IsDedicated() then
		inst:ListenForEvent("sarkazdancer_nightvision_dirty", ApplyNightVisionVisual)
	end
	--[[    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(inst)
            inst.replica.container:WidgetSetup(TUNING.SARKAZDANCER_GOWN_WIDGET)
        end
        return inst
    end

    inst:AddComponent("container") --背包组件
    inst.components.container:WidgetSetup(TUNING.SARKAZDANCER_GOWN_WIDGET)
    inst.components.container.canbeopened = true
    inst.components.container:Open(inst)
    inst.components.container.canbeopened = function(opener)
        if opener.prefab == 'sarkazdancer' then
            return true
        else
            return false
        end
    end]]
end

-- 这里的的函数只在主机执行  一般组件之类的都写在这里
local master_postinit = function(inst)
	-- inst.refusestobowtoroyalty = true     -- 拒绝向皇室鞠躬
	-- 人物音效
	inst.soundsname = "wendy"
	inst.sarkazdancer_sarkazreduce = 0
	inst:AddComponent("sarkazdancer_shadow_tech")

	local DEFAULT_SKILL_IDS = { "sarkazdancer_shadowstep", "sarkazdancer_moondance" }
	if inst.components.ark_skill == nil then
		inst:AddComponent("ark_skill")
	end
	for _, skill_id in ipairs(DEFAULT_SKILL_IDS) do
		inst.components.ark_skill:DeclareBuiltin(skill_id, { requiredElite = 1 })
	end
	inst._sarkazdancer_ensure_builtin_skills = function(player)
		local ark_skill = player.components.ark_skill
		if ark_skill == nil then
			return
		end
		for _, skill_id in ipairs(DEFAULT_SKILL_IDS) do
			if ark_skill:GetSkill(skill_id) == nil then
				local skill = ark_skill:AddSkill(skill_id)
				if skill ~= nil then
					if not skill:IsUnlocked() then
						skill:Unlock()
					end
					local lvl = skill:GetLevelConfig()
					if lvl ~= nil and (lvl.activationEnergy or 0) > 0 and (skill.data.activationStacks or 0) < (lvl.maxActivationStacks or 1) then
						skill:AddEnergyProgress(lvl.activationEnergy)
					end
				end
			end
		end
	end
	inst.OnNewSpawn = inst._sarkazdancer_ensure_builtin_skills

	inst.customidleanim = customidleanimfn                                             -- 设置自定义闲置动画函数
	inst.customidlestate = "waxwell_funnyidle"                                         -- 设置默认闲置动画状态

	inst:AddComponent("magician")                                                      -- 添加魔术师组件

	inst:AddComponent("reader")                                                        -- 添加读者组件
	inst.components.reader:SetSanityPenaltyMultiplier(TUNING.MAXWELL_READING_SANITY_MULT) -- 设置读书理智惩罚倍数
	inst.components.reader:SetOnReadFn(OnReadFn)                                       -- 设置读书回调函数

	if inst.components.petleash ~= nil then
		inst._OnSpawnPet = inst.components.petleash.onspawnfn
		inst._OnDespawnPet = inst.components.petleash.ondespawnfn
		inst.components.petleash:SetMaxPets(inst.components.petleash:GetMaxPets() + 6) -- 增加最大宠物数量
	else
		inst:AddComponent("petleash")
		inst.components.petleash:SetMaxPets(6)                                       -- 设置最大宠物数量
	end
	inst.components.petleash:SetOnSpawnFn(OnSpawnPet)                                -- 设置宠物生成回调函数
	inst.components.petleash:SetOnDespawnFn(OnDespawnPet)                            -- 设置宠物消失回调函数

	inst:ListenForEvent("onskinschanged", OnSkinsChanged)                            -- 监听皮肤变化事件
	inst.components.health:SetMaxHealth(TUNING.SARKAZDANCER_HEALTH)                  --最大生命值
	inst.components.hunger:SetMax(TUNING.SARKAZDANCER_HUNGER)                        --最大饱食度
	inst.components.sanity:SetMax(TUNING.SARKAZDANCER_SANITY)                        --最大精神
	inst.components.sanity.dapperness = TUNING.DAPPERNESS_LARGE                      -- 设置回san速度
	inst.components.sanity.get_equippable_dappernessfn = GetEquippableDapperness     -- 设置获取装备物品风度值的函数

	inst._onpetlost = function(pet) inst.components.sanity:RemoveSanityPenalty(pet) end -- 设置宠物丢失时的理智惩罚移除函数
	inst:ListenForEvent("death", OnDeath)                                            -- 监听死亡事件
	inst:ListenForEvent("ms_becameghost", OnBecameGhost)                             -- 监听变成鬼魂事件
	inst:ListenForEvent("ms_respawnedfromghost", OnRespawnedFromGhost)               -- 复活后追加原版黑血与黑理智惩罚
	inst:ListenForEvent("ms_playerreroll", ForceDespawnShadowMinions)                -- 监听玩家重选事件
	inst:ListenForEvent("equip", OnEquip)                                            -- 监听装备事件
	inst:ListenForEvent("unequip", OnUnequip)                                        -- 监听卸下事件
	inst:ListenForEvent("oneat", oneat)                                              -- 吃生鲜萨尔萨酱回15san
	inst:ListenForEvent("onattackother", OnHandItemAttack)                           -- 手持物品攻击消耗三维
	inst:ListenForEvent("builditem", onbuilditem)
	inst:ListenForEvent("buildstructure", onbuilditem)

	inst._announceshadowlevel = { task = nil, time = -math.huge, level = 0, levels = {} } -- 初始化影子等级宣布参数
	inst.OnSave = OnSave
	inst.OnLoad = OnLoad
	inst.OnPreLoad = OnPreLoad -- 设置加载回调函数
	inst.OnDespawn = OnDespawn -- 设置消失回调函数

	inst.components.foodaffinity:AddPrefabAffinity("salsa", 1)
	inst.components.foodaffinity:AddPrefabAffinity("petals_evil", 1)

	inst.sarkazdancer_thron_count = 0
	inst.used_thron = false
	inst.sarkazdancer_death_penalty_pending = false
	inst.sarkazdancer_death_sanity_penalty = 0
	inst._sarkazdancer_update_nightvision = UpdateNightVision
	inst:WatchWorldState("isnight", UpdateNightVision)
	inst:DoTaskInTime(0, UpdateNightVision)
	inst._sarkazdancer_consume_thron = function(player)
		local thron_count = math.max(0, math.floor(tonumber(player.sarkazdancer_thron_count) or 0))
		player.sarkazdancer_thron_count = thron_count + 1
		player.used_thron = true
		RefreshMaxStatModifiers(player)
	end

	-- 伤害系数
	inst.components.combat.damagemultiplier = 0.5
	-- 饥饿速度
	inst.components.hunger.hungerrate = 1 * TUNING.WILSON_HUNGER_RATE
	-- 移动速度
	inst.components.locomotor:SetExternalSpeedMultiplier(inst, "sarkazdancer_speed_mod", 1.25) --1.5倍速
end


return MakePlayerCharacter("sarkazdancer", prefabs, assets, common_postinit, master_postinit, start_inv)
