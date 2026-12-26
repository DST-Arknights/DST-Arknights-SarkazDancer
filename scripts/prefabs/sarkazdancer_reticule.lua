local RETICULE_ANIM = {
    bank = "winona_battery_placement",
    build = "winona_battery_placement",
    anim = "idle_1d6",
}

return ArkMakeReticule("sarkazdancer_shadowstep_reticule", RETICULE_ANIM, true),
    ArkMakePing("sarkazdancer_shadowstep_reticuleping", RETICULE_ANIM, true, 1.125)
