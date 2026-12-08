local TILE_CHECK_PERIOD = 0.5

local function IsOnLuminousTurf(inst)
    local tile = WORLD_TILES.SARKAZDANCER_LUMINOUS_BRICK
    return tile ~= nil
        and TheWorld.Map:GetTileAtPoint(inst.Transform:GetWorldPosition()) == tile
end

local function CheckTile(inst)
    if not IsOnLuminousTurf(inst) then
        inst:Remove()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddLight()
    inst.entity:AddNetwork()

    inst.Light:SetRadius(4)
    inst.Light:SetFalloff(0.9)
    inst.Light:SetIntensity(0.3)
    inst.Light:SetColour(0.65, 0.9, 0.75)
    inst.Light:EnableClientModulation(true)
    inst.Light:Enable(true)

    inst:AddTag("NOCLICK")
    inst:AddTag("sarkazdancer_luminous_turf_light")

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:DoPeriodicTask(TILE_CHECK_PERIOD, CheckTile, TILE_CHECK_PERIOD)
    inst.OnEntityWake = CheckTile

    return inst
end

return Prefab("sarkazdancer_luminous_turf_light", fn)
