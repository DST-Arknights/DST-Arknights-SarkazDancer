local sarkazdancer_shadow_tech = Class(function(self, inst)
	self.inst = inst
	self.crafted = {}
end)

local function IsTrackedRecipe(recipe_name)
	local recipe_set = TUNING.SARKAZDANCER_SHADOW_TECH_RECIPE_SET
	return type(recipe_name) == "string"
		and recipe_set ~= nil
		and recipe_set[recipe_name] == true
end

function sarkazdancer_shadow_tech:IsTrackedRecipe(recipe_name)
	return IsTrackedRecipe(recipe_name)
end

function sarkazdancer_shadow_tech:HasCrafted(recipe_name)
	return IsTrackedRecipe(recipe_name) and self.crafted[recipe_name] == true
end

function sarkazdancer_shadow_tech:GetCraftedCount()
	local count = 0
	for _, crafted in pairs(self.crafted) do
		if crafted then
			count = count + 1
		end
	end
	return count
end

function sarkazdancer_shadow_tech:GetCraftedRecipes()
	local recipes = {}
	for recipe_name, crafted in pairs(self.crafted) do
		if crafted and IsTrackedRecipe(recipe_name) then
			recipes[recipe_name] = true
		end
	end
	return recipes
end

function sarkazdancer_shadow_tech:MergeCraftedRecipes(recipes)
	if type(recipes) ~= "table" then
		return
	end

	for recipe_name, crafted in pairs(recipes) do
		if crafted and IsTrackedRecipe(recipe_name) then
			self.crafted[recipe_name] = true
		end
	end
end

function sarkazdancer_shadow_tech:SetCraftedRecipes(recipes)
	self.crafted = {}
	self:MergeCraftedRecipes(recipes)
end

function sarkazdancer_shadow_tech:SendRecipeToClient(recipe_name, crafted)
	if self.inst.userid == nil then
		return
	end

	local rpc = GetClientModRPC("sarkazdancer", "update_shadow_tech")
	if rpc ~= nil then
		SendModRPCToClient(rpc, self.inst.userid, recipe_name, crafted == true)
	end
end

function sarkazdancer_shadow_tech:SyncToClient()
	for _, recipe_name in ipairs(TUNING.SARKAZDANCER_SHADOW_TECH_RECIPES or {}) do
		if self.crafted[recipe_name] == true then
			self:SendRecipeToClient(recipe_name, self.crafted[recipe_name] == true)
		end
	end
end

function sarkazdancer_shadow_tech:MarkCrafted(recipe_name)
	if not IsTrackedRecipe(recipe_name) or self.crafted[recipe_name] then
		return false
	end

	self.crafted[recipe_name] = true
	self:SendRecipeToClient(recipe_name, true)
	return true
end

function sarkazdancer_shadow_tech:OnSave()
	local crafted = self:GetCraftedRecipes()
	if next(crafted) ~= nil then
		return { crafted = crafted }
	end
end

function sarkazdancer_shadow_tech:OnLoad(data)
	self.crafted = {}
	if type(data) == "table" then
		self:MergeCraftedRecipes(data.crafted or data)
	end
end

function sarkazdancer_shadow_tech:GetDebugString()
	return string.format("crafted=%d", self:GetCraftedCount())
end

return sarkazdancer_shadow_tech
