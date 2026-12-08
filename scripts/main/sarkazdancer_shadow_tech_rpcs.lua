local function IsValidSarkazDancer(player)
    return player ~= nil
        and player:IsValid()
        and player:HasTag("sarkazdancer")
end

-- The server owns the component state. Clients request a snapshot when their
-- crafting UI is ready, because an earlier push can be missed during spawn.
AddModRPCHandler("sarkazdancer", "ask_shadow_tech", function(player)
    if not IsValidSarkazDancer(player) then
        return
    end

    local component = player.components.sarkazdancer_shadow_tech
    if component ~= nil then
        component:SyncToClient()
    end
end)

-- Register this on every side so the server can resolve GetClientModRPC.
AddClientModRPCHandler("sarkazdancer", "update_shadow_tech", function(recipe_name, crafted)
    if TheNet:IsDedicated() then
        return
    end

    local player = ThePlayer
    local recipe_set = TUNING.SARKAZDANCER_SHADOW_TECH_RECIPE_SET
    if player == nil or not player:IsValid() or not player:HasTag("sarkazdancer")
        or type(recipe_name) ~= "string"
        or recipe_set == nil or not recipe_set[recipe_name] then
        return
    end

    local state = player._sarkazdancer_shadow_tech_recipe_state
    if state == nil then
        state = {}
        player._sarkazdancer_shadow_tech_recipe_state = state
    end
    local new_value = crafted == true
    local old_value = state[recipe_name]
    state[recipe_name] = new_value
    -- A fresh false snapshot needs no redraw; true or changed values do.
    if old_value ~= new_value and (new_value or old_value ~= nil) then
        player:PushEvent("refreshcrafting")
    end
end)
