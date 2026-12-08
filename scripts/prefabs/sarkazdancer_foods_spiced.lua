require('tuning')

local function foodfn(mc, nc, ms, hs)
    STRINGS.NAMES[string.upper(mc)] = nc
    STRINGS.CHARACTERS.GENERIC.DESCRIBE[string.upper(mc)] = ms
    return Prefab(
        mc,
        function()
            local inst = CreateEntity()
            inst.entity:AddTransform()
            inst.entity:AddAnimState()
            inst.entity:AddNetwork()

            if not TheWorld.ismastersim then
                return inst
            end

            MakeInventoryPhysics(inst)

            inst.AnimState:SetBank(mc)
            inst.AnimState:SetBuild(mc)
            inst.AnimState:PlayAnimation('idle')

            if hs then
                hs(inst)
            end

            inst:AddComponent('stackable')
            --可堆叠组件
            inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM
            --堆叠上限40

            inst:AddComponent('inspectable')
            --可检查组件

            inst:AddComponent('inventoryitem')
            --物品组件
            inst.components.inventoryitem.atlasname = 'images/' .. mc .. '.xml'
            --物品贴图
            return inst
        end,
        {
            Asset('ANIM', 'anim/' .. mc .. '.zip'),
            Asset('ATLAS', 'images/' .. mc .. '.xml')
        }
    )
end

local prefs = {}

local prefabs = {
    'spoiled_food'
}

local function MakeFoodFloatable(inst, float)
    if float ~= nil then
        MakeInventoryFloatable(inst, float[2], float[3], float[4])
        if float[1] ~= nil then
            local OnLandedClient_old = inst.components.floater.OnLandedClient
            inst.components.floater.OnLandedClient = function(self)
                OnLandedClient_old(self)
                self.inst.AnimState:SetFloatParams(float[1], 1, self.bob_percent)
            end
        end
    end
end

local function MakePreparedFood(data)
    local realname = data.basename or data.name
    --print("42料理真实名字：", realname)
    local assets = {
        Asset('ANIM', 'anim/' .. (data.overridebuild or realname) .. '.zip'),
        Asset('ATLAS', 'images/sarkazdancer/' .. realname .. '.xml'),
        Asset('IMAGE', 'images/sarkazdancer/' .. realname .. '.tex')
    }

    local spicename = data.spice ~= nil and string.lower(data.spice) or nil
    if spicename ~= nil then
        table.insert(assets, Asset('ANIM', 'anim/spices.zip'))
        table.insert(assets, Asset('ANIM', 'anim/plate_food.zip'))
        table.insert(assets, Asset('INV_IMAGE', spicename .. '_over'))
    end

    local foodprefabs = prefabs
    if data.prefabs ~= nil then
        foodprefabs = shallowcopy(prefabs)
        for i, v in ipairs(data.prefabs) do
            if not table.contains(foodprefabs, v) then
                table.insert(foodprefabs, v)
            end
        end
    end

    local function fn()
        local inst = CreateEntity()

        inst.entity:AddTransform()
        inst.entity:AddAnimState()
        inst.entity:AddNetwork()

        MakeInventoryPhysics(inst)

        if spicename ~= nil then
            inst.AnimState:SetBuild('plate_food')
            inst.AnimState:SetBank('plate_food')
            inst.AnimState:OverrideSymbol('swap_garnish', 'spices', spicename)

            inst:AddTag('spicedfood')

            --设置作为背景的料理图
            inst.inv_image_bg = {atlas = 'images/sarkazdancer/' .. realname .. '.xml', image = realname .. '.tex'}
        else
            inst.AnimState:SetBuild(data.overridebuild or realname)
            inst.AnimState:SetBank(data.overridebuild or realname)
        end
        inst.AnimState:PlayAnimation('idle')
        inst.AnimState:OverrideSymbol('swap_food', data.overridebuild or realname, realname)

        inst:AddTag('preparedfood')
        if data.tags then
            for i, v in pairs(data.tags) do
                inst:AddTag(v)
            end
        end

        if data.basename ~= nil then
            inst:SetPrefabNameOverride(data.basename)
            if data.spice ~= nil then
                inst.displaynamefn = function(inst)
                    return subfmt(
                        STRINGS.NAMES[data.spice .. '_FOOD'],
                        {food = STRINGS.NAMES[string.upper(data.basename)]}
                    )
                end
            end
        end

        MakeFoodFloatable(inst, data.float)

        if data.fn_common ~= nil then
            data.fn_common(inst)
        end

        inst.entity:SetPristine()
        if not TheWorld.ismastersim then
            return inst
        end

        inst.food_symbol_build = data.overridebuild or realname
        inst.food_basename = data.basename

        inst:AddComponent('edible')
        inst.components.edible.healthvalue = data.health
        inst.components.edible.hungervalue = data.hunger
        inst.components.edible.foodtype = data.foodtype or FOODTYPE.GENERIC
        inst.components.edible.secondaryfoodtype = data.secondaryfoodtype or nil
        inst.components.edible.sanityvalue = data.sanity or 0
        inst.components.edible.temperaturedelta = data.temperature or 0
        inst.components.edible.temperatureduration = data.temperatureduration or 0
        inst.components.edible.nochill = data.nochill or nil
        inst.components.edible.spice = data.spice
        inst.components.edible:SetOnEatenFn(data.oneatenfn)

        inst:AddComponent('inspectable')
        inst.wet_prefix = data.wet_prefix

        inst:AddComponent('inventoryitem')
        if data.OnPutInInventory then
            inst:ListenForEvent('onputininventory', data.OnPutInInventory)
        end
        inst.components.inventoryitem.imagename = realname
        if spicename ~= nil then --官方调料过的料理
            inst.components.inventoryitem:ChangeImageName(spicename .. '_over')
        elseif data.basename ~= nil then --不想用官方调料贴图的调料过的料理
            inst.components.inventoryitem:ChangeImageName(data.basename)
        else --普通料理
            --因为作为前景图的香料是官方的，所以只有这里需要设置自己的料理atlas
            inst.components.inventoryitem.atlasname = 'images/sarkazdancer/' .. realname .. '.xml'
        end
        if data.float == nil then
            inst.components.inventoryitem:SetSinks(true)
        end

        inst:AddComponent('stackable')
        inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

        if data.perishtime ~= nil and data.perishtime > 0 then
            inst:AddComponent('perishable')
            inst.components.perishable:SetPerishTime(data.perishtime)
            inst.components.perishable:StartPerishing()
            inst.components.perishable.onperishreplacement = 'spoiled_food'
        end

        if not data.noburnable then
            MakeSmallBurnable(inst)
            MakeSmallPropagator(inst)
        end

        MakeHauntableLaunchAndPerish(inst)

        inst:AddComponent('bait')

        inst:AddComponent('tradable')

        if data.fn_server ~= nil then
            data.fn_server(inst)
        end

        return inst
    end

    return Prefab(data.name, fn, assets, foodprefabs)
end

if TUNING.SARKAZDANCER_FOODS_SPICED then
    for k, v in pairs(TUNING.SARKAZDANCER_FOODS_SPICED) do
        table.insert(prefs, MakePreparedFood(v))
    end
end

return unpack(prefs)

