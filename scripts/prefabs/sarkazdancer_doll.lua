local function MigrateDoll(inst)
    if not inst:IsValid() then
        return
    end
    if not PrefabExists("ark_skadi_doll") then
        print("[SarkazDancer] Warning: ark_skadi_doll not loaded; removing legacy sarkazdancer_doll.")
        inst:Remove()
        return
    end

    local replacement = SpawnPrefab("ark_skadi_doll")
    if replacement == nil then
        return
    end

    if inst._migrated_cane and replacement.SetUpgradedCane ~= nil then
        replacement:SetUpgradedCane(true)
    end

    local invitem = inst.components.inventoryitem
    local equipped = inst.components.equippable ~= nil and inst.components.equippable:IsEquipped()
    local owner = invitem ~= nil and invitem.owner or nil

    if equipped and owner ~= nil and owner.components.inventory ~= nil then
        inst:Remove()
        owner.components.inventory:Equip(replacement)
    else
        local parent = invitem ~= nil and invitem:GetContainer() or nil
        if parent ~= nil then
            local slot = parent:GetItemSlot(inst)
            inst:Remove()
            parent:GiveItem(replacement, slot)
        else
            local x, y, z = inst.Transform:GetWorldPosition()
            inst:Remove()
            replacement.Transform:SetPosition(x, y, z)
        end
    end
end

local function OnLoad(inst, data)
    if data ~= nil and data.sarkazdancer_cane_given then
        inst._migrated_cane = true
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst._migrated_cane = false

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("equippable")

    inst.OnLoad = OnLoad
    inst:DoTaskInTime(0, MigrateDoll)

    return inst
end

return Prefab("sarkazdancer_doll", fn)
