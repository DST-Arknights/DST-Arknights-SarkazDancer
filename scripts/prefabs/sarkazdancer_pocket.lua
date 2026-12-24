local containers = require("containers")

local function HasPocketLayout()
    return containers ~= nil and containers.params ~= nil and containers.params.ark_pocket ~= nil
end

local function ReturnRejectedItems(rejected, parent, fallback_pos)
    if #rejected == 0 then
        return
    end
    for _, item in ipairs(rejected) do
        if item:IsValid() then
            local placed = parent ~= nil and parent:GiveItem(item) or false
            if not placed then
                item.Transform:SetPosition(fallback_pos[1], fallback_pos[2], fallback_pos[3])
            end
        end
    end
end

local function MigratePocket(inst)
    if not inst:IsValid() then
        return
    end
    if not PrefabExists("ark_pocket") then
        print("[SarkazDancer] Warning: ark_pocket not loaded; removing legacy sarkazdancer_pocket.")
        inst:Remove()
        return
    end

    local replacement = SpawnPrefab("ark_pocket")
    if replacement == nil then
        return
    end

    local rejected = {}
    local src_container = inst.components.container
    local dst_container = replacement.components.container
    if src_container ~= nil and dst_container ~= nil then
        for slot = 1, src_container:GetNumSlots() do
            local item = src_container:RemoveItemBySlot(slot)
            if item ~= nil and not dst_container:GiveItem(item, slot) then
                table.insert(rejected, item)
            end
        end
    end

    local x, y, z = inst.Transform:GetWorldPosition()
    local parent = inst.components.inventoryitem ~= nil and inst.components.inventoryitem:GetContainer() or nil
    if parent ~= nil then
        local owner_ent = parent.inst
        if owner_ent ~= nil and owner_ent:IsValid() then
            x, y, z = owner_ent.Transform:GetWorldPosition()
        end
        local slot = parent:GetItemSlot(inst)
        inst:Remove()
        if not parent:GiveItem(replacement, slot) then
            replacement.Transform:SetPosition(x, y, z)
        end
    else
        inst:Remove()
        replacement.Transform:SetPosition(x, y, z)
    end

    ReturnRejectedItems(rejected, parent, { x, y, z })
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        inst.OnEntityReplicated = function(ent)
            if ent.replica.container ~= nil and HasPocketLayout() then
                ent.replica.container:WidgetSetup("ark_pocket")
            end
        end
        return inst
    end

    inst:AddComponent("inspectable")
    inst:AddComponent("inventoryitem")
    inst:AddComponent("container")
    if HasPocketLayout() then
        inst.components.container:WidgetSetup("ark_pocket")
    end

    inst:DoTaskInTime(0, MigratePocket)

    return inst
end

return Prefab("sarkazdancer_pocket", fn)
