local SkillWidget = require "widgets/sarkazdancer_skill_widget"
local json = require "json"
local Text = require "widgets/text"

local SKILL_UI_POSITION_FILE = "sarkazdancer_skill_ui_position_v3"
local DEFAULT_FIRST_SLOT_X = -704
local SKILL_OFFSET_FROM_FIRST_SLOT = 318

local function GetDefaultSkillPosition(inventorybar)
    local first_slot = inventorybar.inv ~= nil and inventorybar.inv[1] or nil
    local first_slot_x = first_slot ~= nil and first_slot:GetPosition().x or DEFAULT_FIRST_SLOT_X
    return Vector3(first_slot_x - SKILL_OFFSET_FROM_FIRST_SLOT, 0, 0)
end

local function Sark_ActivateUIDraggable(UI, isleft, func_stop, UI_follow)
    UI_follow = UI_follow or UI
    local pos_last = UI:GetPosition()
    local followhandler

    local function StopFollowMouse()
        if followhandler == nil then
            return
        end
        followhandler:Remove()
        followhandler = nil
        UI:SetPosition(pos_last)
        if type(func_stop) == "function" then
            func_stop(pos_last)
        end
    end

    local function FollowMouse(ui)
        if followhandler == nil then
            local cur_pos = TheInput:GetScreenPosition()
            local scale = 1 / ui.parent:GetScale().x
            local ori_pos = pos_last
            followhandler = TheInput:AddMoveHandler(function(x, y)
                pos_last = (Vector3(x, y, 0) - cur_pos) * scale + ori_pos
                ui:SetPosition(pos_last)
            end)
        end
    end

    local old_on_mouse_button = UI_follow.OnMouseButton
    UI_follow.OnMouseButton = function(ui, press, down, ...)
        local result = old_on_mouse_button(ui, press, down, ...)
        if ui.focus then
            local drag_button = isleft == "middle" and MOUSEBUTTON_MIDDLE
                or isleft and MOUSEBUTTON_LEFT or MOUSEBUTTON_RIGHT
            if press == drag_button then
                if down then
                    UI:MoveToFront()
                    pos_last = UI:GetPosition()
                    return FollowMouse(UI)
                else
                    StopFollowMouse()
                end
            end
        end
        StopFollowMouse()
        return result
    end

    local onlosefocusfn = UI_follow.onlosefocusfn
    UI_follow:SetOnLoseFocus(function(...)
        StopFollowMouse()
        if onlosefocusfn ~= nil then
            return onlosefocusfn(...)
        end
    end)
end

local function LoadSkillPosition(self)
    if self.sarkazdancer_skill_pos_load_started then
        return
    end
    self.sarkazdancer_skill_pos_load_started = true
    TheSim:GetPersistentString(SKILL_UI_POSITION_FILE, function(load_success, data)
        if not load_success or self.sarkazdancer_skill_pos_changed then
            return
        end
        local decode_success, saved_pos = pcall(json.decode, data)
        if decode_success and type(saved_pos) == "table"
            and type(saved_pos.x) == "number" and type(saved_pos.y) == "number" then
            self.sarkazdancer_skill_pos = Vector3(saved_pos.x, saved_pos.y, 0)
            if self.sarkazdancer_skill_widget ~= nil then
                self.sarkazdancer_skill_widget:SetPosition(self.sarkazdancer_skill_pos)
            end
        end
    end)
end

local function SaveSkillPosition(self, pos)
    self.sarkazdancer_skill_pos = Vector3(pos.x, pos.y, 0)
    self.sarkazdancer_skill_pos_changed = true
    TheSim:SetPersistentString(SKILL_UI_POSITION_FILE, json.encode({
        x = pos.x,
        y = pos.y,
    }), false)
end

local function RemoveSkillWidget(self)
    if self.sarkazdancer_skill_widget ~= nil then
        self.sarkazdancer_skill_widget:Kill()
        self.sarkazdancer_skill_widget = nil
    end
end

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

local function BuildSkillWidget(self)
    if self.toprow == nil or self.owner == nil or not self.owner:HasTag("sarkazdancer") then
        return
    end

    local widget = self.toprow:AddChild(SkillWidget(self.owner))
    self.sarkazdancer_skill_widget = widget
    widget:SetCanFadeAlpha(false, true)
    widget:SetPosition(self.sarkazdancer_skill_pos or GetDefaultSkillPosition(self))

    local function save_position(pos)
        SaveSkillPosition(self, pos)
    end
    Sark_ActivateUIDraggable(widget, true, save_position, widget.shadowstep.drag_handle)
    Sark_ActivateUIDraggable(widget, true, save_position, widget.moondance.drag_handle)

    self.owner:DoTaskInTime(0, function()
        if MOD_RPC.sarkazdancer ~= nil and MOD_RPC.sarkazdancer.request_skill_cooldowns ~= nil then
            SendModRPCToServer(MOD_RPC.sarkazdancer.request_skill_cooldowns)
        end
    end)
end

AddClassPostConstruct("widgets/inventorybar", function(self)
    if self.owner ~= nil and self.owner:HasTag("sarkazdancer") then
        LoadSkillPosition(self)
        local old_rebuild = self.Rebuild
        function self:Rebuild(...)
            RemoveSkillWidget(self)
            old_rebuild(self, ...)
            BuildSkillWidget(self)
		end

		BuildSkillWidget(self)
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
	if pin_slot.sarkazdancer_shadow_tech_marker == nil and
		pin_slot.craft_button ~= nil and pin_slot.craft_button.image ~= nil and pin_slot.fg ~= nil then
		local marker = pin_slot.craft_button.image:AddChild(
			Text(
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

	local old_refresh_view = self.recipe_grid.RefreshView
	self.recipe_grid.RefreshView = function(grid, ...)
		old_refresh_view(grid, ...)
		UpdateCraftingGridMarkers(self)
	end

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

	local old_refresh = self.Refresh
	self.Refresh = function(pin_slot, ...)
		old_refresh(pin_slot, ...)
		UpdatePinMarker(pin_slot)
	end
	UpdatePinMarker(self)
end)
