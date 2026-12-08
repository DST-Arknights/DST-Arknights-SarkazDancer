GLOBAL.setmetatable(
    env,
    {
        __index = function(t, k)
            return GLOBAL.rawget(GLOBAL, k)
        end
    }
)

modimport("scripts/main/sarkazdancer_tunings.lua")
modimport("scripts/main/sarkazdancer_shadow_tech_rpcs.lua")
modimport("scripts/main/sarkazdancer_assets.lua")
modimport("scripts/main/sarkazdancer_prefabfiles.lua")
modimport("scripts/main/sarkazdancer_strings.lua")
modimport("scripts/main/sarkazdancer_hooks.lua")
modimport("scripts/main/sarkazdancer_luminous_turf.lua")
modimport("scripts/main/sarkazdancer_recipes.lua")
modimport("scripts/main/sarkazdancer_tables.lua")
modimport("scripts/main/sarkazdancer_actions.lua")
modimport("scripts/main/sarkazdancer_foods.lua")
modimport("scripts/main/sarkazdancer_upvaluehelper.lua")
modimport("scripts/main/sarkazdancer_skills.lua")
if not TheNet:IsDedicated() then
    modimport("scripts/main/sarkazdancer_ui.lua")
end
modimport("scripts/main/sarkazdancer_containers.lua")
require("main/sarkazdancer_tables")
GLOBAL.SoraAPI = env
modimport('scripts/main/sarkazdancer_skins.lua')



AddMinimapAtlas("images/map_icons/sarkazdancer.xml") --增加小地图图标
AddModCharacter("sarkazdancer", "FEMALE")            --增加人物到mod人物列表的里面 性别为女性（MALE, FEMALE, ROBOT, NEUTRAL, and PLURAL）
