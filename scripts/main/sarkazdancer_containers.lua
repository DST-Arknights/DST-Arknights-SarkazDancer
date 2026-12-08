local containers = require('containers')
local RiftConfirmScreen = require('screens/redux/riftconfirmscreen')
local params = containers.params
local cooking = require("cooking")

params.sarkazdancer_pocket =
{
    widget =
    {
        slotpos        = {},
        slotbg         = {},
        animbank       = "ui_icepack_2x3",
        animbuild      = "ui_icepack_2x3",
        pos            = Vector3(75, 195, 0),
        side_align_tip = 160,
    },
    type = "chest",
}

for y = 0, 2 do
    for x = 0, 1 do
        table.insert(params.sarkazdancer_pocket.widget.slotpos, Vector3(-163 + (75 * x), -75 * y + 73, 0))
        table.insert(params.sarkazdancer_pocket.widget.slotbg,
            { image = "preparedfood_slot.tex", atlas = "images/hud2.xml" })
    end
end
function params.sarkazdancer_pocket.itemtestfn(container, item, slot)
    if item:HasTag("icebox_valid") then
        return true
    end --“冰箱合法”tag的物品可以放

    --Perishable
    if not (item:HasTag("fresh") or item:HasTag("stale") or item:HasTag("spoiled")) then
        return false
    end --有新鲜值的东西可以放

    if item:HasTag("smallcreature") then
        return true
    end --小生物不可以放

    --Edible
    for k, v in pairs(FOODTYPE) do
        if item:HasTag("edible_" .. v) then
            return true
        end
    end --能吃的可以放

    return false
end

-- 8x8 无背景容器
params.sarkazdancer_grid8 =
{
    widget =
    {
        slotpos        = {},
        pos            = Vector3(0, 200, 0),
        side_align_tip = 160,
    },
    type = "chest",
}


for y = 7, 0, -1 do
    for x = 7, 0, -1 do
        table.insert(params.sarkazdancer_grid8.widget.slotpos, 
        Vector3(80 * x - 80 * 3.5, 80 * y - 80 * 3.5, 0))
        -- 不插入 slotbg 条目，保持无背景
        print("Added slot at ", 80 * x - 80 * 3.5, 80 * y - 80 * 3.5, 0)
    end
end

function params.sarkazdancer_grid8.itemtestfn(container, item, slot)
    return true
end

for k, v in pairs(params) do
    containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS, v.widget.slotpos ~= nil and #v.widget.slotpos or 0)
end