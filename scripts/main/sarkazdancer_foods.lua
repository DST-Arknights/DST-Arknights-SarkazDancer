RegisterInventoryItemAtlas("images/sarkazdancer/sarkazdancer_braisedeggplant.xml", "sarkazdancer_braisedeggplant.tex")
RegisterInventoryItemAtlas("images/sarkazdancer/sarkazdancer_corbsoup.xml", "sarkazdancer_corbsoup.tex")
Asset("ANIM", "anim/sarkazdancer.zip")
Asset("ANIM", "anim/sarkazdancer_items.zip")
Asset("ANIM", "anim/sarkazdancer_items1.zip")
Asset("ATLAS",
    "images/sarkazdancer/sarkazdancer_braisedeggplant.xml")
Asset("IMAGE",
    "images/sarkazdancer/sarkazdancer_braisedeggplant.tex")
Asset("INV_IMAGE", "halloweenpotion_bravery_large")
local cookers = {
    "cookpot",
    "portablecookpot",
    "archive_cookpot"
}
local foods = {
    sarkazdancer_braisedeggplant = {
        test = function(cooker, names, tags)
            return (names.eggplant == 2) and (names.garlic) and ((names.pepper) or (names.pepper_cooked))
        end,
        name = "sarkazdancer_braisedeggplant",
        weight = 1,
        priority = 99,
        foodtype = FOODTYPE.VEGGIE,
        health = 35,
        hunger = 75,
        sanity = 15,
        perishtime = TUNING.SARKAZDANCER_BRAISEDEGGPLANT_PERISHTIMETIME,
        cooktime = 15 / 20,
        card_def = { ingredients = { { "eggplant", 2 }, { "garlic", 1 }, { "pepper", 1 } } },
        potlevel = "high",
        overridebuild = "sarkazdancer_items",
        overridesymbolname = "0000000000000000000",
        oneatenfn = function(inst, eater)
            if eater and eater:HasTag("player") then
                eater:AddDebuff("buff_playerabsorption", 'buff_playerabsorption')
                eater:AddDebuff("buff_attack", 'buff_attack')
            end
        end,
    },
    sarkazdancer_corbsoup = {
        test = function(cooker, names, tags)
            return (names.corn == 2) and (names.carrot) and (tags.meat >= 1) and not (tags.monster)
        end,
        name = "sarkazdancer_corbsoup",
        weight = 1,
        priority = 99,
        foodtype = FOODTYPE.MEAT,
        health = 10,
        hunger = 90,
        sanity = 5,
        perishtime = TUNING.SARKAZDANCER_CORBSOUP_PERISHTIMETIME,
        cooktime = 15 / 20,
        card_def = { ingredients = { { "corn", 2 }, { "carrot", 1 }, { "trunk_summer", 1 } }, { "pepper", 1 } },
        potlevel = "low",
        overridebuild = "sarkazdancer_items",
        overridesymbolname = "00000000000000000000",
        oneatenfn = nil
    },
    sarkazdancer_potion = {
        test = function(cooker, names, tags)
            return (names.durian) and (names.nightmarefuel) and (names.petals_evil) and not (names.kelp)
        end,
        name = "sarkazdancer_potion",
        weight = 1,
        priority = 100,
        foodtype = FOODTYPE.GOODIES,
        health = -20,
        hunger = -20,
        sanity = 200,
        cooktime = 15 / 20,
        card_def = { ingredients = { { "durian", 1 }, { "nightmarefuel", 1 }, { "petals_evil", 1 } }, { "kelp", 1 } },
        potlevel = "low",
        overridebuild = "sarkazdancer_potion",
        overridesymbolname = "idle",
        oneatenfn = nil
    }
}

AddIngredientValues({
    "petals_evil"
}, {})



for _, cooker in ipairs(cookers) do --普通料理
    for _, recipe in pairs(foods) do
        --print("return foods1!")
        AddCookerRecipe(cooker, recipe, true)
    end
end

require('tuning')

TUNING.SARKAZDANCER_FOODS_SPICED = {}
local function oneaten_garlic(inst, eater)
    eater:AddDebuff('buff_playerabsorption', 'buff_playerabsorption')
end
local function oneaten_sugar(inst, eater)
    eater:AddDebuff('buff_workeffectiveness', 'buff_workeffectiveness')
end
local function oneaten_chili(inst, eater)
    eater:AddDebuff('buff_attack', 'buff_attack')
end

local SPICES = {
    SPICE_GARLIC = { oneatenfn = oneaten_garlic, prefabs = { 'buff_playerabsorption' } },
    SPICE_SUGAR = { oneatenfn = oneaten_sugar, prefabs = { 'buff_workeffectiveness' } },
    SPICE_CHILI = { oneatenfn = oneaten_chili, prefabs = { 'buff_attack' } },
    SPICE_SALT = {}
}

local function GenerateSpicedFoods(foods)
    for foodname, fooddata in pairs(foods) do
        for spicenameupper, spicedata in pairs(SPICES) do
            local newdata = shallowcopy(fooddata)
            local spicename = string.lower(spicenameupper)
            -- if foodname == "wetgoop" then
            --     newdata.test = function(cooker, names, tags) return names[spicename] end
            --     newdata.priority = -10
            -- else
            newdata.test = function(cooker, names, tags)
                return names[foodname] and names[spicename]
            end
            newdata.priority = 100
            -- end
            newdata.cooktime = .12
            newdata.stacksize = nil
            newdata.spice = spicenameupper
            newdata.basename = foodname
            newdata.name = foodname .. '_' .. spicename

            --这两个设置应该没用吧
            -- newdata.official = true
            -- newdata.cookbook_category = fooddata.cookbook_category ~= nil and ("spiced_"..fooddata.cookbook_category) or nil

            ------------

            if newdata.float ~= nil then --原本就会沉的料理，即使加了调料一样会沉
                newdata.float = { nil, 'med', 0.05, { 0.8, 0.7, 0.8 } }
            end
            TUNING.SARKAZDANCER_FOODS_SPICED[newdata.name] = newdata

            ------------

            if spicename == 'spice_chili' then
                if newdata.temperature == nil then
                    --Add permanent "heat" to regular food
                    newdata.temperature = TUNING.HOT_FOOD_BONUS_TEMP
                    newdata.temperatureduration = TUNING.FOOD_TEMP_LONG
                    newdata.nochill = true
                elseif newdata.temperature > 0 then
                    --Upgarde "hot" food to permanent heat
                    newdata.temperatureduration = math.max(newdata.temperatureduration, TUNING.FOOD_TEMP_LONG)
                    newdata.nochill = true
                end
            end

            if spicedata.prefabs ~= nil then
                --make a copy (via ArrayUnion) if there are dependencies from the original food
                newdata.prefabs =
                    newdata.prefabs ~= nil and ArrayUnion(newdata.prefabs, spicedata.prefabs) or spicedata.prefabs
            end

            if spicedata.oneatenfn ~= nil then
                if newdata.oneatenfn ~= nil then
                    local oneatenfn_old = newdata.oneatenfn
                    newdata.oneatenfn = function(inst, eater)
                        spicedata.oneatenfn(inst, eater)
                        oneatenfn_old(inst, eater)
                    end
                else
                    newdata.oneatenfn = spicedata.oneatenfn
                end
            end
        end
    end
end

GenerateSpicedFoods(foods)

for k, recipe in pairs(TUNING.SARKAZDANCER_FOODS_SPICED) do
    AddCookerRecipe('portablespicer', recipe)
end
