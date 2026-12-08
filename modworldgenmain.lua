local _G = GLOBAL
local rawget = _G.rawget
local rawset = _G.rawset

local WORLD_TILES = rawget(_G, "WORLD_TILES")
local TILE_RANGE_NAME = "SARKAZDANCER_LAND_TILES"
local TILE_RANGE_MARKER = "SARKAZDANCER_LAND_TILE_RANGE_REGISTERED"
local TILE_NAME = "SARKAZDANCER_LUMINOUS_BRICK"

if WORLD_TILES[TILE_NAME] == nil then
    if rawget(_G, TILE_RANGE_MARKER) ~= true then
        RegisterTileRange(
            TILE_RANGE_NAME,
            rawget(_G, "WORLD_TILES_LAND_START"),
            rawget(_G, "WORLD_TILES_LAND_ONLY_END")
        )
        rawset(_G, TILE_RANGE_MARKER, true)
    end

    AddTile(
        TILE_NAME,
        TILE_RANGE_NAME,
        {
            ground_name = "Sarkazdancer Luminous Brick",
        },
        {
            name = "blocky",
            noise_texture = "sarkazdancer_luminous_brick",
            runsound = "dontstarve/movement/run_dirt",
            walksound = "dontstarve/movement/walk_dirt",
            snowsound = "dontstarve/movement/run_ice",
            mudsound = "dontstarve/movement/run_mud",
            hard = true,
            roadways = true,
        },
        {
            name = "map_edge",
            noise_texture = "sarkazdancer_luminous_brick",
        },
        {
            name = "sarkazdancer_luminous_brick",
            anim = "idle",
            bank_build = "sarkazdancer_luminous_brick",
            invicon_override = "sarkazdancer_luminous_brick",
            pickupsound = "rock",
        }
    )
end

local tile_id = WORLD_TILES[TILE_NAME]
local road_tile_id = WORLD_TILES.ROAD
if tile_id ~= nil and road_tile_id ~= nil then
    ChangeTileRenderOrder(tile_id, road_tile_id)
    ChangeMiniMapTileRenderOrder(tile_id, road_tile_id)
end
