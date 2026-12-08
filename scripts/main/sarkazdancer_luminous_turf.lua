local LIGHT_PREFAB = "sarkazdancer_luminous_turf_light"
local LIGHT_MUST_TAGS = { "sarkazdancer_luminous_turf_light" }

local function EnsureLuminousTurfLight(pt)
    local tile = WORLD_TILES.SARKAZDANCER_LUMINOUS_BRICK
    if tile == nil then
        return
    end

    local map = TheWorld.Map
    local x, y, z = map:GetTileCenterPoint(pt:Get())
    if map:GetTileAtPoint(x, 0, z) ~= tile
        or #TheSim:FindEntities(x, y, z, 0.25, LIGHT_MUST_TAGS) > 0 then
        return
    end

    local light = SpawnPrefab(LIGHT_PREFAB)
    if light ~= nil then
        light.Transform:SetPosition(x, y, z)
    end
end

AddPrefabPostInit("turf_sarkazdancer_luminous_brick", function(inst)
    if not TheWorld.ismastersim then
        return
    end

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName("turf_sarkazdancer_luminous_brick")
    end

    if inst.components.deployable ~= nil and inst.components.deployable.ondeploy ~= nil then
        local old_ondeploy = inst.components.deployable.ondeploy
        inst.components.deployable.ondeploy = function(turf, pt, deployer)
            old_ondeploy(turf, pt, deployer)
            EnsureLuminousTurfLight(pt)
        end
    end
end)
