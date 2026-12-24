local containers = require('containers')
local params = containers.params

-- 8x8 无背景容器（供水月刺箱 / 萨米刺箱使用）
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
    end
end

function params.sarkazdancer_grid8.itemtestfn(container, item, slot)
    return true
end

for k, v in pairs(params) do
    containers.MAXITEMSLOTS = math.max(containers.MAXITEMSLOTS, v.widget.slotpos ~= nil and #v.widget.slotpos or 0)
end
