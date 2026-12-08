local DEBUFF_NAME = "abigail_vex_debuff"
local DEBUFF_PREFAB = "abigail_vex_shadow_debuff"

local function RefreshCurseDuration(debuff)
	if debuff.decaytimer ~= nil then
		debuff.decaytimer:Cancel()
	end

	debuff.decaytimer = debuff:DoTaskInTime(TUNING.SARKAZDANCER_CURSE_DURATION, function(inst)
		if inst.components.debuff ~= nil then
			inst.components.debuff:Stop()
		end
	end)
end

local function OnHitOther(owner, data)
	local target = data ~= nil and data.target or nil
	if target == nil
		or not target:IsValid()
		or target.components.combat == nil
		or target.components.health == nil
		or target.components.health:IsDead()
	then
		return
	end

	local debuff = target:GetDebuff(DEBUFF_NAME)
	if debuff and debuff.prefab == DEBUFF_PREFAB then
		RefreshCurseDuration(debuff)
	else
		if debuff ~= nil and debuff.prefab ~= DEBUFF_PREFAB then
			target:RemoveDebuff(DEBUFF_NAME)
		end
		if target:AddDebuff(DEBUFF_NAME, DEBUFF_PREFAB) then
			debuff = target:GetDebuff(DEBUFF_NAME)
			if debuff ~= nil and debuff.prefab == DEBUFF_PREFAB then
				RefreshCurseDuration(debuff)
			end
		end
	end
end

return {
	OnHitOther = OnHitOther,
}
