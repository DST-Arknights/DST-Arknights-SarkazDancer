local ORDERS =
{
    { "sarkazdancer", { 0, 200 } },
}
STRINGS.SKILLTREE.PANELS.SARKAZDANCER = "sarkazdancer"
STRINGS.SKILLTREE.PANELS.sarkazdancer_1_1 = '暗影之力1'
STRINGS.SKILLTREE.PANELS.sarkazdancer_1_2 = '暗影之力2'
STRINGS.SKILLTREE.PANELS.sarkazdancer_1_3 = '暗影之力3'
STRINGS.SKILLTREE.PANELS.sarkazdancer_1_4 = '暗影之力4'
STRINGS.SKILLTREE.PANELS.sarkazdancer_1_5 = '暗影之力5'
STRINGS.SKILLTREE.PANELS.sarkazdancer_1_6 = '暗影之力6'
STRINGS.SKILLTREE.PANELS.sarkazdancer_2_1 = '暗影亲和1'
STRINGS.SKILLTREE.PANELS.sarkazdancer_2_2 = '暗影亲和2'
STRINGS.SKILLTREE.PANELS.sarkazdancer_2_3 = '暗影亲和3'
STRINGS.SKILLTREE.PANELS.sarkazdancer_2_4 = '暗影亲和4'
STRINGS.SKILLTREE.PANELS.sarkazdancer_2_5 = '暗影亲和5'
STRINGS.SKILLTREE.PANELS.sarkazdancer_2_6 = '暗影亲和6'
STRINGS.SKILLTREE.PANELS.sarkazdancer_3_1 = '诅咒之谜1'
STRINGS.SKILLTREE.PANELS.sarkazdancer_3_2 = '诅咒之谜2'
STRINGS.SKILLTREE.PANELS.sarkazdancer_3_3 = '诅咒之谜3'
--懒得打表了

local function Jiaxintang_Skilltree_Change(inst)
    local weapon = inst.components.inventory:GetEquippedItem(EQUIPSLOTS.HANDS) or nil
    if weapon then
        weapon:PushEvent("Skilltree_Change")
    end
end

local function oneat(inst, data)
    if data.food.prefab == "petals_evil" then
        inst.components.sanity:DoDelta(10)
        inst.components.health:DoDelta(5)
        inst.components.hunger:DoDelta(5)
    end
end
local function onchangeshadowlevel(inst, data)
    local extradamagemult = 0
    if inst.components.inventory ~= nil then
        for _, v in pairs(inst.components.inventory.equipslots) do
            if v ~= nil and v.components.shadowlevel ~= nil then
                local level = v.components.shadowlevel:GetCurrentLevel()
                if type(level) == "number" then
                    extradamagemult = extradamagemult + level
                end
            end
        end
    end
    if inst.components.combat ~= nil then
        if extradamagemult > 0 then
            inst.components.combat.externaldamagemultipliers:SetModifier(inst, 1 + extradamagemult * .2, "sarkazdancer_skill_2_5")
        else
            inst.components.combat.externaldamagemultipliers:RemoveModifier(inst, "sarkazdancer_skill_2_5")
        end
    end
    if inst.components.planardefense ~= nil then
        if extradamagemult > 0 then
            inst.components.planardefense:AddBonus(inst, extradamagemult, "sarkazdancer_skill_2_5")
        else
            inst.components.planardefense:RemoveBonus(inst, "sarkazdancer_skill_2_5")
        end
    end
end

local function RefreshShadowAffinityBonuses(inst)
    local tier = 0
    if inst.sarkazdancer_skilltree_2_4 then
        tier = 4
    elseif inst.sarkazdancer_skilltree_2_3 then
        tier = 3
    elseif inst.sarkazdancer_skilltree_2_2 then
        tier = 2
    end
    if tier == 0 then
        if inst.components.damagetypebonus ~= nil then
            inst.components.damagetypebonus:RemoveBonus("sarkaz", inst, "sarkazdancer_shadowbonus")
            inst.components.damagetypebonus:RemoveBonus("lunar_aligned", inst, "sarkazdancer_shadowbonus")
        end
        if inst.components.damagetyperesist ~= nil then
            inst.components.damagetyperesist:RemoveResist("shadow_aligned", inst, "sarkazdancer_lunarresist")
        end
        return
    end
    local delta = (tier - 1) * 0.1
    if inst.components.damagetypebonus ~= nil then
        inst.components.damagetypebonus:AddBonus("sarkaz", inst, 1 - delta, "sarkazdancer_shadowbonus")
        inst.components.damagetypebonus:AddBonus("lunar_aligned", inst, 1 + delta, "sarkazdancer_shadowbonus")
    end
    if inst.components.damagetyperesist ~= nil then
        inst.components.damagetyperesist:AddResist("shadow_aligned", inst, .9, "sarkazdancer_lunarresist")
    end
end

local decorations = {
    init = function(button, root, fromfrontend)
        --button:SetTexture("images/sarkazdancer/sarkazdancer_skillon.xml", 'sarkazdancer_skillon.tex')
        --[[print("button=", button)
        for k, v in pairs(button.children) do
            print("k,v=", k, v)
            if v.texture == 'sarkazdancer_skillon.tex' then
                v:Hide()
            end
        end
        local skillbutton1 = button:AddChild(Image(
            "images/sarkazdancer/sarkazdancer_skillon.xml", 'sarkazdancer_skillon.tex'))
        skillbutton1:ScaleToSize(28, 28)
        skillbutton1:SetPosition(0, 0, 0)
        skillbutton1:MoveToFront()]]
    end,
}


local function GetNodeText(node_id, field, fallback)
    local st = STRINGS.SKILLTREE and STRINGS.SKILLTREE.SARKAZDANCER
    if st ~= nil then
        local val = st["NODE_" .. node_id .. "_" .. field]
        if val ~= nil and val ~= "" then
            return val
        end
    end
    return fallback
end

local function BuildSkillsData(SkillTreeFns)
    local skills = {
        --[[		范例
    local function b(skills,group,n,pos,b)
            local v = STRINGS.YYXK.SKILLTREE[n]
            skills[n] = {
                title = v[1], --标题
                  desc = v[2], --描述
                  icon = v[3],--图标，回去找xml里的同名，也一定要写同名
        pos = pos,  --坐标
        root = b==nil, --true表示一开始就可以选择，作为分支的根部，如果需要
        -- onactivate = function(inst) --激活
        -- end ,
        -- ondeactivate = function(inst) --停止
        -- end,
        button_decorations = {
            init = function(button, root, fromfrontend)
                local Text = require("widgets/text")
                button.yyxk_skill_lv = button:AddChild(Text(HEADERFONT, 20,
                button.yyxk_skill_lv:SetPosition(12,-10,0)
            end,
        },
        ]]
        sarkazdancer_1_1 = {
            title = GetNodeText("1_1", "TITLE", "暗影之力Ⅰ"), --标题
            desc = GetNodeText("1_1", "DESC", "可以将花瓣1：1互相转化为恶魔花瓣"),
            group = "sarkazdancer",
            root = true,
            defaultfocus = true,
            tags = { "skill", "sarkazdancer_1_1" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_1_1 = true
            end,
            ondeactivate = function(inst) --停止
            end,
            pos = { -39, -4 },
            connects = {
                "sarkazdancer_1_2"
            },
            button_decorations = decorations
        },
        sarkazdancer_1_2 = {
            title = GetNodeText("1_2", "TITLE", "暗影之力Ⅱ"),
            desc = GetNodeText("1_2", "DESC", "可以吃深色花瓣、噩梦燃料、纯粹恐惧,\n分别回复5,10,50点三维。"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_1_2" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst)             --激活
                inst:AddTag('sarkazdancer_skilltree_1_2')
                inst:RemoveEventCallback("oneat", oneat)
                inst:ListenForEvent("oneat", oneat) -- 吃深色花瓣回三维
            end,
            ondeactivate = function(inst)           --停止
                inst:RemoveTag('sarkazdancer_skilltree_1_2')
                inst:RemoveEventCallback("oneat", oneat)
            end,
            pos = { -69, 46 },
            connects = {
                "sarkazdancer_1_3"
            },
            button_decorations = decorations
        },
        sarkazdancer_1_3 = {
            title = GetNodeText("1_3", "TITLE", "暗影之力Ⅲ"),
            desc = GetNodeText("1_3", "DESC", "消耗15理智和5%理智上限，\n获得一个持续10分钟的临时或然面纱,持续时间结束/卸下临时面纱后消失并返还理智上限。"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_1_3" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_1_3 = true
            end,
            ondeactivate = function(inst) --停止
            end,
            pos = { -84, -4 },
            connects = {
                "sarkazdancer_1_4"
            },
            button_decorations = decorations
        },
        sarkazdancer_1_4 = {
            title = GetNodeText("1_4", "TITLE", "暗影之力Ⅳ"),
            desc = GetNodeText("1_4", "DESC", "消耗30理智和30%理智上限，\n获得一个持续10分钟的临时影刀，影刀耐久结束/持续时间结束/卸下临时影刀后消失并返还理智上限。"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_1_4" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_1_4 = true
            end,
            ondeactivate = function(inst) --停止
            end,
            pos = { -119, 16 },
            connects = {
                "sarkazdancer_1_5"
            },
            button_decorations = decorations
        },
        sarkazdancer_1_5 = {
            title = GetNodeText("1_5", "TITLE", "暗影之力Ⅴ"),
            desc = GetNodeText("1_5", "DESC", "可以制作且使用饮泣之刺。"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_1_5" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_1_5 = true
                inst:AddTag("sarkazdancer_skilltree_1_5")
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_1_5 = false
                inst:RemoveTag("sarkazdancer_skilltree_1_5")
            end,
            pos = { -144, 96 },
            connects = {
                "sarkazdancer_1_6"
            },
            button_decorations = decorations
        },
        sarkazdancer_1_6 = {
            title = GetNodeText("1_6", "TITLE", "暗影之力MAX"),
            desc = GetNodeText("1_6", "DESC", "消耗200理智并扣除50饱食度，获得一个重生护符。"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_1_6" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_1_6 = true
            end,
            ondeactivate = function(inst) --停止
            end,
            pos = { -50, 61 },
            button_decorations = decorations
        },
        sarkazdancer_2_1 = {
            title = GetNodeText("2_1", "TITLE", "暗影亲和Ⅰ"),
            desc = GetNodeText("2_1", "DESC", "获得绝望道具的转化配方。（威尔逊暗影线那个转化配方）"),
            group = "sarkazdancer",
            root = true,
            tags = { "skill", "sarkazdancer_2_1" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_2_1 = true
                inst:AddTag("player_shadow_aligned")
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_2_1 = false
                inst:RemoveTag("player_shadow_aligned")
            end,
            pos = { 31, -4 },
            connects = {
                "sarkazdancer_2_2"
            },
            button_decorations = decorations
        },
        sarkazdancer_2_2 = {
            title = GetNodeText("2_2", "TITLE", "暗影亲和Ⅱ"),
            desc = GetNodeText("2_2", "DESC", "对萨卡兹造成伤害减少10％，\n对月亮阵营生物造成的伤害提升10%，\n受到来自暗影阵营生物的伤害降低10%"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_2_2" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_2_2 = true
                RefreshShadowAffinityBonuses(inst)
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_2_2 = false
                RefreshShadowAffinityBonuses(inst)
            end,
            pos = { 66, 46 },
            connects = {
                "sarkazdancer_2_3"
            },
            button_decorations = decorations
        },
        sarkazdancer_2_3 = {
            title = GetNodeText("2_3", "TITLE", "暗影亲和Ⅲ"),
            desc = GetNodeText("2_3", "DESC", "对萨卡兹造成伤害减少20％，\n对月亮阵营生物造成的伤害提升20%，\n受到来自暗影阵营生物的伤害降低10%"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_2_3" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_2_3 = true
                RefreshShadowAffinityBonuses(inst)
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_2_3 = false
                RefreshShadowAffinityBonuses(inst)
            end,
            pos = { 76, -4 },
            connects = {
                "sarkazdancer_2_4"
            },
            button_decorations = decorations
        },
        sarkazdancer_2_4 = {
            title = GetNodeText("2_4", "TITLE", "暗影亲和Ⅳ"),
            desc = GetNodeText("2_4", "DESC", "对萨卡兹造成伤害减少30％，\n对月亮阵营生物造成的伤害提升30%，\n受到来自暗影阵营生物的伤害降低10%"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_2_4" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_2_4 = true
                RefreshShadowAffinityBonuses(inst)
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_2_4 = false
                RefreshShadowAffinityBonuses(inst)
            end,
            pos = { 111, 16 },
            connects = {
                "sarkazdancer_2_5"
            },
            button_decorations = decorations
        },
        sarkazdancer_2_5 = {
            title = GetNodeText("2_5", "TITLE", "暗影亲和Ⅴ"),
            desc = GetNodeText("2_5", "DESC", "每有一点暗影等级，获得1点位面防御，攻击倍率提升0.1"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_2_5" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_2_5 = true
                inst:RemoveEventCallback("equip", onchangeshadowlevel)
                inst:RemoveEventCallback("unequip", onchangeshadowlevel)
                inst:ListenForEvent("equip", onchangeshadowlevel)
                inst:ListenForEvent("unequip", onchangeshadowlevel)
                onchangeshadowlevel(inst)
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_2_5 = false
                inst:RemoveEventCallback("equip", onchangeshadowlevel)
                inst:RemoveEventCallback("unequip", onchangeshadowlevel)
                if inst.components.combat ~= nil then
                    inst.components.combat.externaldamagemultipliers:RemoveModifier(inst, "sarkazdancer_skill_2_5")
                end
                if inst.components.planardefense ~= nil then
                    inst.components.planardefense:RemoveBonus(inst, "sarkazdancer_skill_2_5")
                end
            end,
            pos = { 141, 96 },
            connects = {
                "sarkazdancer_2_6"
            },
            button_decorations = decorations
        },
        sarkazdancer_2_6 = {
            title = GetNodeText("2_6", "TITLE", "暗影亲和MAX"),
            desc = GetNodeText("2_6", "DESC", "获得夜视且不受查理攻击。\n暗影生物不会主动仇恨舞者。"),
            group = "sarkazdancer",
            root = false,
            tags = { "skill", "sarkazdancer_2_6" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst)        --激活
                inst.sarkazdancer_skilltree_2_6 = true
                inst:AddTag("shadowdominance") --免疫影怪仇恨tag
                inst:AddTag("sarkazdancer_2_6")
                if inst._sarkazdancer_update_nightvision ~= nil then
                    inst:_sarkazdancer_update_nightvision()
                end
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_2_6 = false
                inst:RemoveTag("shadowdominance")
                inst:RemoveTag("sarkazdancer_2_6")
                if inst._sarkazdancer_update_nightvision ~= nil then
                    inst:_sarkazdancer_update_nightvision()
                end
            end,
            pos = { 36, 61 },
            button_decorations = decorations
        },
        sarkazdancer_3_1 = {
            title = GetNodeText("3_1", "TITLE", "诅咒之谜α"),
            desc = GetNodeText("3_1", "DESC", "可以主动捡起诅咒饰品且将诅咒饰品1：1制作成纯粹恐惧。"),
            group = "sarkazdancer",
            root = true,
            tags = { "skill", "sarkazdancer_3_1" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_3_1 = true
            end,
            ondeactivate = function(inst) --停止
            end,
            pos = { -4, -14 },
            button_decorations = decorations
        },
        sarkazdancer_3_2 = {
            title = GetNodeText("3_2", "TITLE", "诅咒之谜β"),
            desc = GetNodeText("3_2", "DESC", "可以制作树精守卫雕像。"),
            group = "sarkazdancer",
            root = true,
            tags = { "skill", "sarkazdancer_3_2" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_3_2 = true
            end,
            ondeactivate = function(inst) --停止
            end,
            pos = { -4, 100 },
            button_decorations = decorations
        },
        sarkazdancer_3_3 = {
            title = GetNodeText("3_3", "TITLE", "诅咒之谜γ"),
            desc = GetNodeText("3_3", "DESC", "自带魔法2本科技"),
            group = "sarkazdancer",
            root = true,
            tags = { "skill", "sarkazdancer_3_3" },
            icon = "sarkazdancer_skillon",
            onactivate = function(inst) --激活
                inst.sarkazdancer_skilltree_3_3 = true
                if inst.components.builder ~= nil then
                    if inst._sarkazdancer_base_magic_bonus == nil then
                        inst._sarkazdancer_base_magic_bonus = inst.components.builder.magic_bonus
                    end
                    inst.components.builder.magic_bonus = 4
                end
            end,
            ondeactivate = function(inst) --停止
                inst.sarkazdancer_skilltree_3_3 = false
                if inst.components.builder ~= nil and inst._sarkazdancer_base_magic_bonus ~= nil then
                    inst.components.builder.magic_bonus = inst._sarkazdancer_base_magic_bonus
                end
            end,
            pos = { -4, 166 },
            button_decorations = decorations
        },
    }
    return { SKILLS = skills, ORDERS = ORDERS }
end
return BuildSkillsData
