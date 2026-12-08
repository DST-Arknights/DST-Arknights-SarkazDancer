-- Server/host console:
-- require("sarkazdancer_test").Run(AllPlayers[1])
-- require("sarkazdancer_test").PrintManualChecklist()
-- require("sarkazdancer_test").Cleanup()

local M = {}

local PREFIX = "[SarkazDancerTest]"
local TEST_ENTITY_TAG = "sarkazdancer_test_entity"
local LUMINOUS_TURF = "turf_sarkazdancer_luminous_brick"
local LUMINOUS_LIGHT = "sarkazdancer_luminous_turf_light"
local SHADOW_RECIPE = "nightsword"
local PRESTIHATITATOR_RECIPE = "icestaff"
local SHADOW_STRUCTURE_RECIPE = "researchlab4"
local ADDITIONAL_SHADOW_RECIPES = {
    "tophat_magician", "magician_chest", "sarkazdancer_waxwelljournal",
    "armordreadstone", "dreadstonehat", "researchlab4", "townportal", "antlionhat",
}
local DEATH_SANITY_PENALTY_KEY = "sarkazdancer_death_sanity_penalty"
local HANDS = EQUIPSLOTS.HANDS

local active_run = nil

local function Log(message)
    print(string.format("%s %s", PREFIX, tostring(message)))
end

local function CopyBoolSet(source)
    local copy = {}
    for key, value in pairs(source or {}) do
        if value then
            copy[key] = true
        end
    end
    return copy
end

local function CopyTable(source)
    local copy = {}
    for key, value in pairs(source or {}) do
        copy[key] = value
    end
    return copy
end

local function NearlyEqual(left, right)
    return math.abs(left - right) < 0.001
end

local function Expect(condition, message)
    if not condition then
        error(message or "expectation failed", 2)
    end
end

local function ExpectEqual(actual, expected, label)
    if type(actual) == "number" and type(expected) == "number" then
        Expect(NearlyEqual(actual, expected),
            string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
    else
        Expect(actual == expected,
            string.format("%s: expected %s, got %s", label, tostring(expected), tostring(actual)))
    end
end

local function SnapshotPlayer(player)
    local health = player.components.health
    local hunger = player.components.hunger
    local sanity = player.components.sanity
    local inventory = player.components.inventory

    return {
        health_max = health.maxhealth,
        health_current = health.currenthealth,
        health_penalty = health:GetPenaltyPercent(),
        hunger_max = hunger.max,
        hunger_current = hunger.current,
        sanity_max = sanity.max,
        sanity_current = sanity.current,
        sanity_penalties = CopyTable(sanity.sanity_penalties),
        thron_count = player.sarkazdancer_thron_count,
        used_thron = player.used_thron,
        death_penalty_pending = player.sarkazdancer_death_penalty_pending,
        death_sanity_penalty = player.sarkazdancer_death_sanity_penalty,
        shadow_recipes = CopyBoolSet(player.components.sarkazdancer_shadow_tech
            and player.components.sarkazdancer_shadow_tech:GetCraftedRecipes() or nil),
        hand_item = inventory:GetEquippedItem(HANDS),
    }
end

local function SetShadowRecipeState(player, recipes)
    local component = player.components.sarkazdancer_shadow_tech
    if component ~= nil then
        component:SetCraftedRecipes(recipes)
    end
end

local function RestorePlayer(player, snapshot)
    if player == nil or not player:IsValid() then
        return
    end

    local health = player.components.health
    local hunger = player.components.hunger
    local sanity = player.components.sanity
    if health ~= nil then
        health.maxhealth = snapshot.health_max
        health:SetPenalty(snapshot.health_penalty)
        health.currenthealth = snapshot.health_current
        health:ForceUpdateHUD(true)
    end
    if hunger ~= nil then
        hunger.max = snapshot.hunger_max
        hunger:SetCurrent(snapshot.hunger_current, true)
    end
    if sanity ~= nil then
        sanity.max = snapshot.sanity_max
        sanity.sanity_penalties = CopyTable(snapshot.sanity_penalties)
        sanity.current = snapshot.sanity_current
        sanity:RecalculatePenalty()
    end

    player.sarkazdancer_thron_count = snapshot.thron_count
    player.used_thron = snapshot.used_thron
    player.sarkazdancer_death_penalty_pending = snapshot.death_penalty_pending
    player.sarkazdancer_death_sanity_penalty = snapshot.death_sanity_penalty
    SetShadowRecipeState(player, snapshot.shadow_recipes)

    local inventory = player.components.inventory
    if inventory ~= nil and inventory:GetEquippedItem(HANDS) ~= snapshot.hand_item then
        inventory.equipslots[HANDS] = snapshot.hand_item
    end
end

local function SetStats(player, health_max, health_current, hunger_max, hunger_current, sanity_max, sanity_current)
    local health = player.components.health
    local hunger = player.components.hunger
    local sanity = player.components.sanity

    health.maxhealth = health_max
    health.currenthealth = health_current
    health:ForceUpdateHUD(true)
    hunger.max = hunger_max
    hunger:SetCurrent(hunger_current, true)
    sanity.max = sanity_max
    sanity:SetCurrent(sanity_current)
end

local function PreparePlayer(player)
    player.components.health:SetPenalty(0)
    player.components.sanity.sanity_penalties = {}
    player.components.sanity:RecalculatePenalty()
    SetStats(player, 100, 100, 100, 100, 100, 100)
    player.sarkazdancer_thron_count = 0
    player.used_thron = false
    player.sarkazdancer_death_penalty_pending = false
    player.sarkazdancer_death_sanity_penalty = 0
    SetShadowRecipeState(player, {})
end

local function TrackEntity(inst)
    if inst ~= nil and active_run ~= nil then
        inst:AddTag(TEST_ENTITY_TAG)
        table.insert(active_run.entities, inst)
    end
    return inst
end

local function RunCase(name, test_fn)
    local ok, result = pcall(test_fn)
    if ok then
        active_run.passed = active_run.passed + 1
        Log("PASS  " .. name .. (result ~= nil and (" - " .. tostring(result)) or ""))
    else
        active_run.failed = active_run.failed + 1
        Log("FAIL  " .. name .. " - " .. tostring(result))
    end
end

local function GetIngredientAmount(recipe, ingredient_name)
    for _, ingredient in ipairs(recipe.ingredients or {}) do
        if ingredient.type == ingredient_name then
            return ingredient.amount
        end
    end
    return nil
end

local function TechEquals(actual, expected)
    for key, value in pairs(expected or {}) do
        if actual == nil or actual[key] ~= value then
            return false
        end
    end
    for key, value in pairs(actual or {}) do
        if expected == nil or expected[key] ~= value then
            return false
        end
    end
    return true
end

local function TestInitialHealth(player)
    ExpectEqual(TUNING.SARKAZDANCER_HEALTH, 1, "active initial-health configuration")
    ExpectEqual(player._sarkazdancer_base_health, TUNING.SARKAZDANCER_HEALTH, "stored base health")
    return "initial health is configured to 1"
end

local function TestProgression(player)
    PreparePlayer(player)
    SetStats(player, 10, 10, 100, 100, 100, 100)
    Expect(type(player._sarkazdancer_consume_thron) == "function", "thron handler is missing")

    player:_sarkazdancer_consume_thron()
    ExpectEqual(player.components.health.maxhealth, 20, "first thron health")
    ExpectEqual(player.sarkazdancer_thron_count, 1, "first thron count")
    ExpectEqual(player.components.hunger.max,
        100 + TUNING.SARKAZDANCER_UPGRADE_MAXHUNGER, "first thron hunger")
    ExpectEqual(player.components.sanity.max,
        100 + TUNING.SARKAZDANCER_UPGRADE_MAXSANITY, "first thron sanity")

    player:_sarkazdancer_consume_thron()
    local repeat_gain = TUNING.SARKAZDANCER_THRON_REPEAT_HEALTH_GAIN
        * TUNING.SARKAZDANCER_POST_THRON_HEALTH_MULTIPLIER
    ExpectEqual(player.components.health.maxhealth, 20 + repeat_gain, "repeated thron health")
    ExpectEqual(player.sarkazdancer_thron_count, 2, "repeated thron count")

    local evil_petals = TrackEntity(SpawnPrefab("petals_evil"))
    Expect(evil_petals ~= nil, "could not spawn petals_evil")
    local health = player.components.health
    local before_petals_health = health.maxhealth
    local before_petals_penalty = 0.5
    local before_petals_effective_health = before_petals_health * (1 - before_petals_penalty)
    health:SetPenalty(before_petals_penalty)
    health.currenthealth = 5
    health:ForceUpdateHUD(true)
    local before_petals_hunger = player.components.hunger.max
    local before_petals_sanity = player.components.sanity.max
    player:PushEvent("oneat", { food = evil_petals })
    local petal_restore = TUNING.SARKAZDANCER_EVIL_PETALS_BLACK_STAT_RESTORE
        * TUNING.SARKAZDANCER_POST_THRON_HEALTH_MULTIPLIER
    local expected_petals_penalty = math.max(0,
        before_petals_penalty - petal_restore / before_petals_health)
    ExpectEqual(health.maxhealth, before_petals_health,
        "evil petals must not change base health maximum")
    ExpectEqual(health:GetPenaltyPercent(), expected_petals_penalty,
        "evil petals black-health penalty")
    ExpectEqual(health:GetMaxWithPenalty(), before_petals_effective_health + petal_restore,
        "evil petals effective health maximum")
    ExpectEqual(health.currenthealth, 5, "evil petals must not refill current health")
    ExpectEqual(player.components.hunger.max, before_petals_hunger,
        "evil petals must not change hunger maximum")
    ExpectEqual(player.components.sanity.max, before_petals_sanity,
        "evil petals must not change sanity maximum")

    health:SetPenalty(0)
    local no_penalty_health = health.maxhealth
    player:PushEvent("oneat", { food = evil_petals })
    ExpectEqual(health.maxhealth, no_penalty_health,
        "evil petals must not create health penalty recovery beyond zero")
    ExpectEqual(health:GetPenaltyPercent(), 0,
        "evil petals must not create a negative health penalty")

    local recipe = AllRecipes[SHADOW_RECIPE]
    Expect(recipe ~= nil, "vanilla shadow recipe is missing: " .. SHADOW_RECIPE)
    local product = TrackEntity(SpawnPrefab(recipe.product))
    Expect(product ~= nil, "could not spawn shadow recipe product: " .. tostring(recipe.product))
    local before_shadow_health = player.components.health.maxhealth
    player:PushEvent("builditem", { recipe = recipe, item = product })
    local shadow_gain = TUNING.SARKAZDANCER_SHADOW_TECH_HEALTH_GAIN
        * TUNING.SARKAZDANCER_POST_THRON_HEALTH_MULTIPLIER
    ExpectEqual(player.components.health.maxhealth, before_shadow_health + shadow_gain,
        "first shadow-tech craft health")
    local shadow_tech = player.components.sarkazdancer_shadow_tech
    Expect(shadow_tech ~= nil and shadow_tech:HasCrafted(SHADOW_RECIPE),
        "shadow-tech recipe was not recorded")

    for _, recipe_name in ipairs(ADDITIONAL_SHADOW_RECIPES) do
        Expect(AllRecipes[recipe_name] ~= nil,
            "additional shadow recipe is missing: " .. recipe_name)
        Expect(shadow_tech:IsTrackedRecipe(recipe_name),
            "additional shadow recipe is not tracked: " .. recipe_name)
    end

    local after_first_craft = player.components.health.maxhealth
    player:PushEvent("builditem", { recipe = recipe, item = product })
    ExpectEqual(player.components.health.maxhealth, after_first_craft,
        "duplicate shadow-tech craft health")

    local structure_recipe = AllRecipes[SHADOW_STRUCTURE_RECIPE]
    local structure_product = TrackEntity(SpawnPrefab(structure_recipe.product))
    Expect(structure_product ~= nil,
        "could not spawn shadow structure product: " .. tostring(structure_recipe.product))
    local before_structure_health = player.components.health.maxhealth
    player:PushEvent("buildstructure", { recipe = structure_recipe, item = structure_product })
    ExpectEqual(player.components.health.maxhealth, before_structure_health + shadow_gain,
        "first shadow structure craft health")
    Expect(shadow_tech:HasCrafted(SHADOW_STRUCTURE_RECIPE),
        "shadow structure recipe was not recorded")

    local prestihatitator_recipe = AllRecipes[PRESTIHATITATOR_RECIPE]
    Expect(prestihatitator_recipe ~= nil, "vanilla prestihatitator recipe is missing: " .. PRESTIHATITATOR_RECIPE)
    local prestihatitator_product = TrackEntity(SpawnPrefab(prestihatitator_recipe.product))
    Expect(prestihatitator_product ~= nil,
        "could not spawn prestihatitator recipe product: " .. tostring(prestihatitator_recipe.product))
    local before_prestihatitator_health = player.components.health.maxhealth
    player:PushEvent("builditem", { recipe = prestihatitator_recipe, item = prestihatitator_product })
    ExpectEqual(player.components.health.maxhealth, before_prestihatitator_health + shadow_gain,
        "first prestihatitator craft health")
    Expect(shadow_tech:HasCrafted(PRESTIHATITATOR_RECIPE),
        "prestihatitator recipe was not recorded")

    local after_prestihatitator_craft = player.components.health.maxhealth
    player:PushEvent("builditem", { recipe = prestihatitator_recipe, item = prestihatitator_product })
    ExpectEqual(player.components.health.maxhealth, after_prestihatitator_craft,
        "duplicate prestihatitator craft health")

    -- player_classified can only replicate max health values up to 65535.
    local large_health = 60000
    player.components.health.maxhealth = large_health
    player.components.health:ForceUpdateHUD(true)
    local growth_recipe_name = "batbat"
    local growth_recipe = AllRecipes[growth_recipe_name]
    Expect(growth_recipe ~= nil, "vanilla shadow recipe is missing: " .. growth_recipe_name)
    local growth_product = TrackEntity(SpawnPrefab(growth_recipe.product))
    Expect(growth_product ~= nil, "could not spawn shadow recipe product: " .. tostring(growth_recipe.product))
    player:PushEvent("builditem", { recipe = growth_recipe, item = growth_product })
    ExpectEqual(player.components.health.maxhealth, large_health + shadow_gain,
        "health maximum growth near the native network limit")

    return "thron, black-health recovery, shadow craft, duplicate guard, and growth near the native network limit"
end

local function TestDeathPenalty(player)
    PreparePlayer(player)
    SetStats(player, 101, 101, 101, 101, 101, 101)
    player.sarkazdancer_death_penalty_pending = true
    player:PushEvent("ms_respawnedfromghost")

    local penalty = 1 - TUNING.SARKAZDANCER_DEATH_MAX_STAT_MULTIPLIER
    local expected_health_penalty = player.components.health.disable_penalty and 0 or penalty
    ExpectEqual(player.components.health.maxhealth, 101, "death penalty health base maximum")
    ExpectEqual(player.components.hunger.max, 101, "death penalty must not change hunger maximum")
    ExpectEqual(player.components.sanity.max, 101, "death penalty sanity base maximum")
    ExpectEqual(player.components.health:GetPenaltyPercent(), expected_health_penalty,
        "black-health penalty")
    ExpectEqual(player.sarkazdancer_death_sanity_penalty, penalty,
        "saved black-sanity penalty")
    ExpectEqual(player.components.sanity.sanity_penalties[DEATH_SANITY_PENALTY_KEY], penalty,
        "black-sanity penalty source")
    ExpectEqual(player.components.sanity:GetPenaltyPercent(), penalty, "black-sanity total penalty")
    Expect(player.components.health.currenthealth <= player.components.health:GetMaxWithPenalty(),
        "current health exceeds the penalized maximum")
    ExpectEqual(player.components.hunger.current, 101, "death penalty must not change current hunger")
    Expect(player.components.sanity.current <= player.components.sanity:GetMaxWithPenalty(),
        "current sanity exceeds the reduced maximum")
    Expect(player.sarkazdancer_death_penalty_pending == false,
        "pending death penalty was not consumed")

    player.sarkazdancer_death_penalty_pending = true
    player:PushEvent("ms_respawnedfromghost")
    ExpectEqual(player.components.health:GetPenaltyPercent(),
        player.components.health.disable_penalty and 0 or penalty * 2,
        "second-death black-health penalty")
    ExpectEqual(player.components.sanity.sanity_penalties[DEATH_SANITY_PENALTY_KEY], penalty * 2,
        "second-death black-sanity penalty")
    ExpectEqual(player.components.hunger.max, 101, "repeated deaths must not change hunger maximum")
    ExpectEqual(player.components.hunger.current, 101, "repeated deaths must not change current hunger")

    local health_penalty_after_second_death = player.components.health:GetPenaltyPercent()
    local sanity_penalty_after_second_death = player.components.sanity:GetPenaltyPercent()
    player:PushEvent("ms_respawnedfromghost")
    ExpectEqual(player.components.health:GetPenaltyPercent(), health_penalty_after_second_death,
        "black-health penalty was applied twice")
    ExpectEqual(player.components.sanity:GetPenaltyPercent(), sanity_penalty_after_second_death,
        "black-sanity penalty was applied twice")

    for _ = 1, 8 do
        player.sarkazdancer_death_penalty_pending = true
        player:PushEvent("ms_respawnedfromghost")
    end
    ExpectEqual(player.components.health:GetPenaltyPercent(),
        player.components.health.disable_penalty and 0 or TUNING.MAXIMUM_HEALTH_PENALTY,
        "black-health penalty cap")
    ExpectEqual(player.sarkazdancer_death_sanity_penalty, TUNING.MAXIMUM_SANITY_PENALTY,
        "black-sanity saved penalty cap")
    ExpectEqual(player.components.sanity.sanity_penalties[DEATH_SANITY_PENALTY_KEY],
        TUNING.MAXIMUM_SANITY_PENALTY, "black-sanity source cap")
    ExpectEqual(player.components.health.maxhealth, 101, "death penalty health base maximum after cap")
    ExpectEqual(player.components.sanity.max, 101, "death penalty sanity base maximum after cap")
    ExpectEqual(player.components.hunger.max, 101, "death penalty hunger maximum after cap")
    ExpectEqual(player.components.hunger.current, 101, "death penalty current hunger after cap")
    return "stacking and caps use original black-health/black-sanity penalties; hunger is unchanged"
end

local function TestHandItemAttack(player)
    PreparePlayer(player)
    local inventory = player.components.inventory
    local original_hand = inventory:GetEquippedItem(HANDS)
    local tool = TrackEntity(SpawnPrefab("axe"))
    Expect(tool ~= nil and tool.components.tool ~= nil, "could not create a test tool")

    inventory.equipslots[HANDS] = tool
    local health_before = player.components.health.currenthealth
    local hunger_before = player.components.hunger.current
    local sanity_before = player.components.sanity.current
    player:PushEvent("onattackother", { weapon = tool })
    inventory.equipslots[HANDS] = original_hand

    local cost = TUNING.SARKAZDANCER_TOOL_ATTACK_COST
    ExpectEqual(player.components.health.currenthealth, health_before - cost, "tool attack health")
    ExpectEqual(player.components.hunger.current, hunger_before - cost, "tool attack hunger")
    ExpectEqual(player.components.sanity.current, sanity_before - cost, "tool attack sanity")
    ExpectEqual(player.components.health.maxhealth, 100, "tool attack health maximum")

    local weapon = TrackEntity(SpawnPrefab("spear"))
    Expect(weapon ~= nil and weapon.components.weapon ~= nil, "could not create a test weapon")
    inventory.equipslots[HANDS] = weapon
    local weapon_health_before = player.components.health.currenthealth
    local weapon_hunger_before = player.components.hunger.current
    local weapon_sanity_before = player.components.sanity.current
    player:PushEvent("onattackother", { weapon = weapon })
    ExpectEqual(player.components.health.currenthealth, weapon_health_before - cost, "weapon attack health")
    ExpectEqual(player.components.hunger.current, weapon_hunger_before - cost, "weapon attack hunger")
    ExpectEqual(player.components.sanity.current, weapon_sanity_before - cost, "weapon attack sanity")

    inventory.equipslots[HANDS] = nil
    local bare_health_before = player.components.health.currenthealth
    local bare_hunger_before = player.components.hunger.current
    local bare_sanity_before = player.components.sanity.current
    player:PushEvent("onattackother", { weapon = nil })
    ExpectEqual(player.components.health.currenthealth, bare_health_before, "bare-hand attack health")
    ExpectEqual(player.components.hunger.current, bare_hunger_before, "bare-hand attack hunger")
    ExpectEqual(player.components.sanity.current, bare_sanity_before, "bare-hand attack sanity")

    inventory.equipslots[HANDS] = original_hand
    return "configured cost is " .. tostring(cost)
end

local function TestSaveData(player)
    PreparePlayer(player)
    player.sarkazdancer_thron_count = 2
    player.used_thron = true
    player.sarkazdancer_death_penalty_pending = true
    player.sarkazdancer_death_sanity_penalty = .5
    player.components.sanity:AddSanityPenalty(DEATH_SANITY_PENALTY_KEY, .5)
    SetShadowRecipeState(player, { [SHADOW_RECIPE] = true })
    SetStats(player, 321, 300, 222, 200, 444, 400)

    local data = player:GetPersistData()
    Expect(data ~= nil, "player persistence data is missing")
    ExpectEqual(data.sarkazdancer_thron_count, 2, "saved thron count")
    Expect(data.sarkazdancer_death_penalty_pending == true, "pending death penalty was not saved")
    ExpectEqual(data.sarkazdancer_death_sanity_penalty, .5, "saved black-sanity penalty")
    Expect(data.sarkazdancer_shadow_tech
        and data.sarkazdancer_shadow_tech.crafted[SHADOW_RECIPE] == true,
        "crafted shadow recipe was not saved")
    ExpectEqual(data.sarkazdancer_max_stats.health, 321, "saved health maximum")
    ExpectEqual(data.sarkazdancer_max_stats.hunger, 222, "saved hunger maximum")
    ExpectEqual(data.sarkazdancer_max_stats.sanity, 444, "saved sanity maximum")
    return "persistent progression fields are serialized"
end

local function TestStrongAttackAlliance(player)
    PreparePlayer(player)
    local follower = TrackEntity(SpawnPrefab("pigman"))
    Expect(follower ~= nil and follower.components.follower ~= nil, "could not create a test follower")
    follower.components.follower:SetLeader(player)
    Expect(player.components.combat:IsAlly(follower), "Combat:IsAlly did not recognize the follower")
    return "the strong-attack ally predicate recognizes player followers"
end

local function TestChest(player, prefab_name)
    local chest = TrackEntity(SpawnPrefab(prefab_name))
    Expect(chest ~= nil, "could not spawn " .. prefab_name)
    Expect(chest.components.upgradeable ~= nil, "upgradeable component is missing")
    Expect(chest.components.container ~= nil, "container component is missing")

    local upgrade_item = TrackEntity(SpawnPrefab("chestupgrade_stacksize"))
    Expect(upgrade_item ~= nil and upgrade_item.components.upgrader ~= nil,
        "could not spawn chestupgrade_stacksize")
    chest.components.upgradeable:Upgrade(upgrade_item, player)

    Expect(chest.components.container.infinitestacksize == true,
        "infinite stack size was not enabled")
    Expect(chest.components.upgradeable.upgradetype == nil,
        "the upgraded chest still accepts an upgrade type")
    Expect(not chest:HasTag(UPGRADETYPES.CHEST .. "_upgradeable"),
        "the upgraded chest still advertises an upgrade action")

    local record = chest:GetSaveRecord()
    Expect(record ~= nil, "could not create a chest save record")
    chest:Remove()

    local loaded = TrackEntity(SpawnSaveRecord(record))
    Expect(loaded ~= nil and loaded.components.container ~= nil,
        "could not reload the chest save record")
    Expect(loaded.components.container.infinitestacksize == true,
        "infinite stack size was lost after reload")
    Expect(loaded.components.upgradeable.upgradetype == nil,
        "upgrade rejection was lost after reload")
    return prefab_name .. " upgrade and reload"
end

local function TestLuminousTurf()
    local tile_id = WORLD_TILES.SARKAZDANCER_LUMINOUS_BRICK
    Expect(tile_id ~= nil, "luminous tile ID is not registered")

    local ground_tiles = require("worldtiledefs")
    local roadways = false
    for _, entry in ipairs(ground_tiles.ground or {}) do
        if entry[1] == tile_id then
            roadways = entry[2] ~= nil and entry[2].roadways == true
            break
        end
    end
    Expect(roadways, "luminous tile is not registered as a roadway")
    Expect(ground_tiles.turf[tile_id] ~= nil, "luminous turf definition is missing")

    local recipe = AllRecipes[LUMINOUS_TURF]
    Expect(recipe ~= nil, "luminous turf recipe is missing")
    ExpectEqual(GetIngredientAmount(recipe, "cutstone"), 1, "cutstone ingredient")
    ExpectEqual(GetIngredientAmount(recipe, "rock_avocado_fruit"), 1, "stone fruit ingredient")
    ExpectEqual(GetIngredientAmount(recipe, "lightbulb"), 1, "light bulb ingredient")
    ExpectEqual(GetIngredientAmount(recipe, "moonglass"), 1, "moonglass ingredient")
    ExpectEqual(recipe.numtogive, 4, "recipe output count")
    Expect(recipe.nounlock == true, "recipe should require the crafting station")
    ExpectEqual(recipe.station_tag, "celestial_station", "recipe station tag")
    Expect(TechEquals(recipe.level, TECH.CELESTIAL_THREE), "recipe is not celestial tier 3")

    local turf = TrackEntity(SpawnPrefab(LUMINOUS_TURF))
    Expect(turf ~= nil and turf.components.deployable ~= nil,
        "luminous turf prefab or deployable component is missing")
    local light = TrackEntity(SpawnPrefab(LUMINOUS_LIGHT))
    Expect(light ~= nil and light.Light ~= nil, "luminous light prefab is missing")
    Expect(light:HasTag("sarkazdancer_luminous_turf_light"), "luminous light tag is missing")
    return "recipe, tile, roadway, turf prefab, and light prefab"
end

function M.Cleanup()
    if active_run == nil then
        Log("no active test state to clean")
        return
    end

    RestorePlayer(active_run.player, active_run.snapshot)
    for _, inst in ipairs(active_run.entities) do
        if inst ~= nil and inst:IsValid() and inst:HasTag(TEST_ENTITY_TAG) then
            inst:Remove()
        end
    end
    active_run = nil
    Log("player state restored and test entities removed")
end

function M.PrintManualChecklist()
    Log("MANUAL 1: Start a new Sarkaz Dancer with health config 1; verify maximum health is 1.")
    Log("MANUAL 2: Eat two Throns, take death black-health damage, then eat evil petals; verify only black health recovers by 5 (or 10 after the first Thron), without refilling current health.")
    Log("MANUAL 3: Check the diamond in the crafting grid and pin bar after craft, scroll, reopen, and reconnect.")
    Log("MANUAL 4: Die and revive repeatedly; verify +25% black health/sanity per death, one settlement per death, original caps, and unchanged hunger.")
    Log("MANUAL 5: Attack with tools at config values 0, 1, and 2; verify current stats, not maxima, are reduced.")
    Log("MANUAL 6: Strong-attack beside a follower/Abigail and a hostile; only the hostile should take damage.")
    Log("MANUAL 7: Upgrade, over-stack, recycle, redeploy, and reload both chests; a second upgrader must be rejected.")
    Log("MANUAL 8: Place/dig luminous turf at night; check radius, cleanup, 1.3 road speed, and large-road performance.")
    Log("MANUAL 9: Repeat the suite as host and dedicated server in forest/caves, then reconnect and roll back.")
end

function M.Run(player)
    if active_run ~= nil then
        M.Cleanup()
    end

    player = player or (AllPlayers ~= nil and AllPlayers[1] or nil)
    if TheWorld == nil or not TheWorld.ismastersim then
        Log("FAIL  run this command in the server/host console")
        return false
    end
    if player == nil or not player:IsValid() or player.prefab ~= "sarkazdancer" then
        Log("FAIL  pass a valid Sarkaz Dancer, for example AllPlayers[1]")
        return false
    end
    if player.components.health == nil or player.components.hunger == nil
        or player.components.sanity == nil or player.components.inventory == nil then
        Log("FAIL  the selected player is missing required server components")
        return false
    end

    active_run = {
        player = player,
        snapshot = SnapshotPlayer(player),
        entities = {},
        passed = 0,
        failed = 0,
    }

    Log("WARNING: run only in a disposable test world; the suite temporarily changes player state.")
    RunCase("initial health", function() return TestInitialHealth(player) end)
    RunCase("health/stat progression", function() return TestProgression(player) end)
    RunCase("death penalty", function() return TestDeathPenalty(player) end)
    RunCase("hand-item attack cost", function() return TestHandItemAttack(player) end)
    RunCase("player save fields", function() return TestSaveData(player) end)
    RunCase("strong-attack alliance basis", function() return TestStrongAttackAlliance(player) end)
    RunCase("Mizuki chest", function() return TestChest(player, "sarkazdancer_chestmizuki") end)
    RunCase("Joklumarkar chest", function() return TestChest(player, "sarkazdancer_chestjoklumarkar") end)
    RunCase("luminous turf", TestLuminousTurf)

    local passed = active_run.passed
    local failed = active_run.failed
    Log(string.format("SUMMARY: %d passed, %d failed", passed, failed))
    M.PrintManualChecklist()
    M.Cleanup()
    return failed == 0
end

return M
