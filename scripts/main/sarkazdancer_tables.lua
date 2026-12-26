local function OnHaunt(inst, haunter)
    if haunter then
        haunter:PushEvent("respawnfromghost", { source = inst })
        inst:DoTaskInTime(3, function(inst)
            inst:RemoveComponent("hauntable")
            inst.sarkazdancer_gown_upgradedprefab["amulet"] = nil
        end)
    end
end

Sarkazdancer_Gown_Data =
{
    raincoat = {
        fn =
            function(inst, giver, isonload)
                inst:AddComponent("waterproofer")                --防雨组件  （括号里面可以直接填数字）
                inst.components.waterproofer:SetEffectiveness(5) --500防雨
                inst.components.equippable.insulated = true
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_raincoat)
                end
            end,
        num = 1
    },
    armordragonfly = {
        fn =
            function(inst, giver, isonload)
                inst.sarkazdancer_gown_resistfire = true
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_armordragonfly)
                end
            end,
        num = 1
    },
    trunkvest_winter = {
        fn =
            function(inst, giver, isonload)
                inst.sarkazdancer_coldprevent = true
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_trunkvest_winter)
                end
            end,
        num = 1
    },
    hawaiianshirt = {
        fn =
            function(inst, giver, isonload)
                inst.sarkazdancer_hotprevent = true
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_hawaiianshirt)
                end
            end,
        num = 1
    },
    armor_sanity = {
        fn =
            function(inst, giver, isonload)
                local shadowlevel = inst.components.shadowlevel:GetCurrentLevel()
                inst.components.shadowlevel:SetDefaultLevel(shadowlevel + 1)
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_armor_sanity)
                end
            end,
        num = 1
    },
    armor_voidcloth = {
        fn =
            function(inst, giver, isonload)
                local shadowlevel = inst.components.shadowlevel:GetCurrentLevel()
                inst.components.shadowlevel:SetDefaultLevel(shadowlevel + 1)

                local owner = inst.components.inventoryitem:GetGrandOwner()
                if owner then
                    owner.components.sanity:SetNegativeAuraImmunity(true)
                end
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_armor_voidcloth)
                end
            end,
        num = 1
    },
    amulet = {
        fn =
            function(inst, giver, isonload)
                if inst.components.hauntable == nil then
                    inst:AddComponent("hauntable")
                end
                inst.components.hauntable:SetOnHauntFn(OnHaunt)
                if (not isonload) and giver then
                    giver.components.talker:Say(STRINGS.sarkazdancer_gown_upgrade_amulet)
                end
            end,
        num = 1
    },
}
