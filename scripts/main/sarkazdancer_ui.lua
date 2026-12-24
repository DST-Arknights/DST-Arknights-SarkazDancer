local Text = require "widgets/text"

local function RequestShadowTechState(owner)
    if owner == nil or owner._sarkazdancer_shadow_tech_sync_requested then
        return
    end

    owner._sarkazdancer_shadow_tech_sync_requested = true
    owner:DoTaskInTime(0, function()
        if owner:IsValid()
            and MOD_RPC.sarkazdancer ~= nil
            and MOD_RPC.sarkazdancer.ask_shadow_tech ~= nil then
            SendModRPCToServer(MOD_RPC.sarkazdancer.ask_shadow_tech)
        end
    end)
end

AddClassPostConstruct("widgets/inventorybar", function(self)
    if self.owner ~= nil and self.owner:HasTag("sarkazdancer") then
        RequestShadowTechState(self.owner)
    end
end)

local SARKAZDANCER_SHADOW_TECH_MARKER = string.char(226, 151, 135)
local SARKAZDANCER_SHADOW_TECH_MARKER_FONT_SIZE = 44
-- Visible bounds of the lock artwork inside the original 127x127 foreground texture.
local SARKAZDANCER_SHADOW_TECH_LOCK_WIDTH = 36
local SARKAZDANCER_SHADOW_TECH_LOCK_HEIGHT = 44
local SARKAZDANCER_SHADOW_TECH_LOCK_X = -35.5
local SARKAZDANCER_SHADOW_TECH_LOCK_Y = 33.5

local function PositionShadowTechMarkerLikeLock(marker, lock_image)
    if marker == nil or lock_image == nil or marker.GetRegionSize == nil or lock_image.GetLooseScale == nil then
        return
    end

    local marker_width, marker_height = marker:GetRegionSize()
    if marker_width <= 0 or marker_height <= 0 then
        return
    end

    local lock_scale_x, lock_scale_y = lock_image:GetLooseScale()
    local lock_x, lock_y = lock_image:GetPositionXYZ()
    local marker_scale = math.min(
        SARKAZDANCER_SHADOW_TECH_LOCK_WIDTH * math.abs(lock_scale_x) / marker_width,
        SARKAZDANCER_SHADOW_TECH_LOCK_HEIGHT * math.abs(lock_scale_y) / marker_height)

    marker:SetScale(marker_scale)
    marker:SetPosition(
        lock_x + SARKAZDANCER_SHADOW_TECH_LOCK_X * lock_scale_x,
        lock_y + SARKAZDANCER_SHADOW_TECH_LOCK_Y * lock_scale_y)
end

local function IsShadowTechRecipeCrafted(owner, recipe_name)
    local state = owner ~= nil and owner._sarkazdancer_shadow_tech_recipe_state or nil
    return state ~= nil and recipe_name ~= nil and state[recipe_name] == true
end

local function UpdateShadowTechMarker(marker, owner, recipe_name)
    if IsShadowTechRecipeCrafted(owner, recipe_name) then
        marker:Show()
    else
        marker:Hide()
    end
end

local function EnsureGridMarker(widget)
    if widget.sarkazdancer_shadow_tech_marker == nil and widget.bg ~= nil and widget.fg ~= nil then
        local marker = widget.bg:AddChild(Text(
            UIFONT,
            SARKAZDANCER_SHADOW_TECH_MARKER_FONT_SIZE,
            SARKAZDANCER_SHADOW_TECH_MARKER,
            { 1, 1, .25, 1 }))
        PositionShadowTechMarkerLikeLock(marker, widget.fg)
        marker:SetClickable(false)
        marker:Hide()
        widget.sarkazdancer_shadow_tech_marker = marker
    end
    return widget.sarkazdancer_shadow_tech_marker
end

local function UpdateCraftingGridMarkers(crafting_menu)
    local owner = crafting_menu.owner
    local grid = crafting_menu.recipe_grid
    if owner == nil or grid == nil or grid.GetListWidgets == nil then
        return
    end

    for _, widget in ipairs(grid:GetListWidgets()) do
        local marker = EnsureGridMarker(widget)
        if marker ~= nil then
            local recipe = widget.data ~= nil and widget.data.recipe or nil
            UpdateShadowTechMarker(marker, owner, recipe ~= nil and recipe.name or nil)
        end
    end
end

local function EnsurePinMarker(pin_slot)
    if pin_slot.sarkazdancer_shadow_tech_marker == nil
        and pin_slot.craft_button ~= nil and pin_slot.craft_button.image ~= nil and pin_slot.fg ~= nil then
        local marker = pin_slot.craft_button.image:AddChild(Text(
            UIFONT,
            SARKAZDANCER_SHADOW_TECH_MARKER_FONT_SIZE,
            SARKAZDANCER_SHADOW_TECH_MARKER,
            { 1, 1, .25, 1 }))
        PositionShadowTechMarkerLikeLock(marker, pin_slot.fg)
        marker:SetClickable(false)
        marker:Hide()
        pin_slot.sarkazdancer_shadow_tech_marker = marker
    end
    return pin_slot.sarkazdancer_shadow_tech_marker
end

local function UpdatePinMarker(pin_slot)
    local marker = EnsurePinMarker(pin_slot)
    if marker ~= nil then
        UpdateShadowTechMarker(marker, pin_slot.owner, pin_slot.recipe_name)
    end
end

AddClassPostConstruct("widgets/redux/craftingmenu_widget", function(self)
    if self.owner == nil or not self.owner:HasTag("sarkazdancer") or self.recipe_grid == nil then
        return
    end
    if self.sarkazdancer_shadow_tech_refresh_hooked then
        return
    end
    self.sarkazdancer_shadow_tech_refresh_hooked = true

    ArkHookFunction(self.recipe_grid, "RefreshView", function(next, grid, ...)
        local ret = next(grid, ...)
        UpdateCraftingGridMarkers(self)
        return ret
    end)

    UpdateCraftingGridMarkers(self)
    RequestShadowTechState(self.owner)
end)

AddClassPostConstruct("widgets/redux/craftingmenu_pinslot", function(self)
    if self.owner == nil or not self.owner:HasTag("sarkazdancer") then
        return
    end
    if self.sarkazdancer_shadow_tech_refresh_hooked then
        return
    end
    self.sarkazdancer_shadow_tech_refresh_hooked = true

    ArkHookFunction(self, "Refresh", function(next, pin_slot, ...)
        local ret = next(pin_slot, ...)
        UpdatePinMarker(pin_slot)
        return ret
    end)
    UpdatePinMarker(self)
end)
