local Widget = require "widgets/widget"
local Image = require "widgets/image"
local UIAnim = require "widgets/uianim"
local Text = require "widgets/text"

local ICON_SIZE = 72

local function GetKeyLabel(key)
    if type(key) == "number" and key >= 32 and key <= 126 then
        return string.upper(string.char(key))
    end
    if type(key) == "number" and key >= 282 and key <= 293 then
        return "F" .. tostring(key - 281)
    end
    return tostring(key or "?")
end

local function MakeSkillIcon(parent, name, atlas, image, key, hover)
    local root = parent:AddChild(Widget(name))
    root:SetClickable(true)
    root:SetHoverText(hover)

    local icon = root:AddChild(Image(atlas, image))
    icon:ScaleToSize(ICON_SIZE, ICON_SIZE)

    local shade = root:AddChild(Image(atlas, image))
    shade:ScaleToSize(ICON_SIZE, ICON_SIZE)
    shade:SetTint(0, 0, 0, 0.72)
    shade:SetClickable(false)
    shade:Hide()

    local recharge_frame = root:AddChild(UIAnim())
    recharge_frame:GetAnimState():SetBank("recharge_meter")
    recharge_frame:GetAnimState():SetBuild("recharge_meter")
    recharge_frame:GetAnimState():PlayAnimation("frame")
    recharge_frame:GetAnimState():SetScale(ICON_SIZE / 64, ICON_SIZE / 64)
    recharge_frame:GetAnimState():AnimateWhilePaused(false)
    recharge_frame:SetClickable(false)
    recharge_frame:Hide()

    local recharge = root:AddChild(UIAnim())
    recharge:GetAnimState():SetBank("recharge_meter")
    recharge:GetAnimState():SetBuild("recharge_meter")
    recharge:GetAnimState():SetScale(ICON_SIZE / 64, ICON_SIZE / 64)
    recharge:GetAnimState():SetMultColour(0.16, 0.18, 0.42, 0.72)
    recharge:GetAnimState():AnimateWhilePaused(false)
    recharge:SetClickable(false)
    recharge:Hide()

    local timer = root:AddChild(Text(NEWFONT_OUTLINE, 28))
    timer:SetPosition(0, 0)
    timer:SetClickable(false)

    local key_text = root:AddChild(Text(NEWFONT_OUTLINE, 20))
    key_text:SetString(key)
    key_text:SetPosition(24, -25)
    key_text:SetClickable(false)

    return {
        root = root,
        drag_handle = root,
        shade = shade,
        recharge_frame = recharge_frame,
        recharge = recharge,
        timer = timer,
        end_time = 0,
        duration = 0,
    }
end

local SarkazDancerSkillWidget = Class(Widget, function(self, owner)
    Widget._ctor(self, "SarkazDancerSkillWidget")
    self.owner = owner

    self.shadowstep = MakeSkillIcon(self, "shadowstep",
        "images/sarkazdancer/skill_shadowstep.xml", "skill_shadowstep.tex",
        GetKeyLabel(TUNING.sarkazdancer_skill or 114),
        "暗影舞步")
    self.shadowstep.root:SetPosition(0, 0)

    self.moondance = MakeSkillIcon(self, "moondance",
        "images/sarkazdancer/skill_moondance.xml", "skill_moondance.tex",
        GetKeyLabel(TUNING.SARKAZDANCER_MOONDANCE_KEY or 120),
        "月下舞步")
    self.moondance.root:SetPosition(86, 0)

    self:StartUpdating()
end)

local function UpdateSkill(skill, end_time)
    end_time = end_time or 0
    if end_time ~= skill.end_time then
        skill.end_time = end_time
        skill.duration = math.max(0, end_time - GetTime())
    end

    local remaining = math.max(0, end_time - GetTime())
    if remaining <= 0 then
        skill.timer:SetString("")
        skill.shade:Hide()
        skill.recharge:Hide()
        skill.recharge_frame:Hide()
        return
    end

    local duration = math.max(skill.duration, remaining, FRAMES)
    local percent = math.clamp(1 - remaining / duration, 0, 1)
    skill.recharge:GetAnimState():SetPercent("recharge", percent)
    skill.recharge:Show()
    skill.recharge_frame:Show()
    skill.shade:Show()
    skill.timer:SetString(remaining < 10 and string.format("%.1f", remaining) or tostring(math.ceil(remaining)))
end

function SarkazDancerSkillWidget:OnUpdate()
    if self.owner == nil or not self.owner:IsValid() then
        self:Hide()
        return
    end

    self:Show()
    UpdateSkill(self.shadowstep,
        self.owner._sarkazdancer_shadowstep_cd_end ~= nil
        and self.owner._sarkazdancer_shadowstep_cd_end:value() or 0)
    UpdateSkill(self.moondance,
        self.owner._sarkazdancer_moondance_cd_end ~= nil
        and self.owner._sarkazdancer_moondance_cd_end:value() or 0)
end

return SarkazDancerSkillWidget