mod.WeaponData = {
    WeaponStaffSwing = {
        Primary = {
            "WeaponStaffSwing2", "WeaponStaffSwing3", "WeaponStaffSwing5", "WeaponStaffDash"
        },
        Secondary = {
            "WeaponStaffBall"
        },
        PrimaryHammers = {
            "StaffExHealTrait",
            "StaffDoubleAttackTrait",
            "StaffLongAttackTrait",
            "StaffDashAttackTrait",
            "StaffAttackRecoveryTrait",
            "StaffExAoETrait",
            "StaffOneWayAttackTrait",

            "StaffRaiseDeadBigTrait",
            "StaffRaiseDeadDoubleTrait",
        },
        SecondaryHammers = {
            "StaffSecondStageTrait",
            "StaffPowershotTrait",
            "StaffFastSpecialTrait",
            "StaffJumpSpecialTrait",
            "StaffTripleShotTrait",

            "StaffLoneShadeRallyTrait",

            -- aspect young mel
            "StaffDoubleHealTraitYM",
            "StaffSpecialHomingTraitYM"
        },
        CommonHammers = {
            "StaffLoneShadeRespawnTrait",
        }
    },

    WeaponDagger = {
        Primary = {
            "WeaponDagger2", "WeaponDagger5", "WeaponDaggerDash", "WeaponDaggerDouble", "WeaponDaggerMultiStab", "WeaponDaggerBlink"
        },
        Secondary = {
            "WeaponDaggerThrow"
        },
        PrimaryHammers = {
            "DaggerBlinkAoETrait",
            "DaggerDashAttackTripleTrait",
            "DaggerRapidAttackTrait",
            "DaggerAttackFinisherTrait",
            "DaggerFinalHitTrait",
            "DaggerBackstabTrait",
        },
        SecondaryHammers = {
            "DaggerSpecialLineTrait",
            "DaggerSpecialFanTrait",
            "DaggerSpecialConsecutiveTrait",
            "DaggerSpecialJumpTrait",
            "DaggerChargeStageSkipTrait",
            "DaggerSpecialReturnTrait",

            "DaggerTripleHomingSpecialTrait",
        },
        CommonHammers = {
            "DaggerTripleBuffTrait",
            "DaggerTripleRepeatWomboTrait"
        }
    },

    WeaponAxe = {
        Primary = {
            "WeaponAxe2", "WeaponAxe3", "WeaponAxeDash", "WeaponAxeSpin"
        },
        Secondary = {
            "WeaponAxeSpecial", "WeaponAxeSpecialSwing"
        },
        PrimaryHammers = {
            "AxeSturdyTrait",
            "AxeDashAttackTrait",
            "AxeFreeSpinTrait",
            "AxeRangedWhirlwindTrait",
            "AxeSpinSpeedTrait",
            "AxeAttackRecoveryTrait",
            "AxeThirdStrikeTrait",
            "AxeMassiveThirdStrikeTrait",

            "AxeRallyFirstStrikeTrait",
        },
        SecondaryHammers = {
            "AxeSecondStageTrait",
            "AxeBlockEmpowerTrait",
            "AxeArmorTrait",
            "AxeChargedSpecialTrait",

            -- aspect young mel
            "AxeShieldDeflectTraitYM",
            "AxeExtendedRetaliateTraitYM",
        },
        CommonHammers = {
            "AxeRallyFrenzyTrait"
        }
    },

    WeaponTorch = {
        Primary = { },
        Secondary = {
            "WeaponTorchSpecial"
        },
        PrimaryHammers = {
            "TorchEnhancedAttackTrait",
            "TorchDiscountExAttackTrait",
            "TorchSplitAttackTrait",
            "TorchSpinAttackTrait",
            "TorchMoveSpeedTrait",
            "TorchAttackSpeedTrait",
        },
        SecondaryHammers = {
            "TorchSpecialImpactTrait",
            "TorchExSpecialCountTrait",
            "TorchSpecialSpeedTrait",
            "TorchLongevityTrait",
            "TorchOrbitPointTrait",
            "TorchSpecialLineTrait",
        },
        CommonHammers = {
            "TorchAutofireSprintTrait",
        },
    },

    WeaponLob = {
        Primary = {
            "WeaponLobChargedPulse",
        },
        Secondary = {
            "WeaponLobSpecial", "WeaponSkullImpulse"
        },
        PrimaryHammers = {
            "LobAmmoTrait",
            "LobAmmoMagnetismTrait",
            "LobSpreadShotTrait",
            "LobPulseAmmoCollectTrait",
            "LobPulseAmmoTrait", -- funky requirements
            "LobGrowthTrait",
            "LobStraightShotTrait",

            "LobGunBounceTrait",
            "LobGunAttackRangeTrait",
            "LobGunAttackDoublerTrait"
        },
        SecondaryHammers = {
            "LobRushArmorTrait",
            "LobOneSideTrait",
            "LobSturdySpecialTrait",
            "LobSpecialSpeedTrait",
            "LobInOutSpecialExTrait",

            "LobGunSpecialBounceTrait"
        },
        CommonHammers = {
            "LobGunOverheatTrait",
        }
    },

    WeaponSuit = {
        Primary = {
            "WeaponSuit2", "WeaponSuitDouble", "WeaponSuitCharged", "WeaponSuitDash",
        },
        Secondary = {
            "WeaponSuitRanged"
        },
        PrimaryHammers = {
            "SuitArmorTrait",
            "SuitAttackSpeedTrait",
            "SuitAttackSizeTrait",
            "SuitAttackRangeTrait",
            "SuitFullChargeTrait",
            "SuitDashAttackTrait",
            "SuitSpecialBlockTrait",

            "SuitComboBlockBuffTrait",
            "SuitComboDashAttackTrait",
            "SuitPowershotTrait",

        },
        SecondaryHammers = {
            "SuitSpecialJumpTrait",
            "SuitSpecialStartUpTrait",
            "SuitSpecialAutoTrait",
            "SuitSpecialDiscountTrait",
            "SuitSpecialConsecutiveHitTrait",

            "SuitComboForwardRocketTrait",
            "SuitComboDoubleSpecialTrait",
        },
    }
}

function MorosSpecialDetonatePatches()
    local specialWeaponProjectileMap = {
        ["WeaponStaffBall"] = {
            "ProjectileStaffBall",
            "ProjectileStaffBallCharged"
        },
        ["WeaponAxeSpecialSwing"] = {
            "ProjectileAxeBlock2",
        },
        ["WeaponAxeSpecial"] = {
            "ProjectileAxeSpecial",
        },
        ["WeaponDaggerThrow"] = {
            "ProjectileDaggerThrowCharged",
            "ProjectileDaggerThrow"
        },
        ["WeaponSuitRanged"] = {
            "ProjectileSuitRangedGuided",
            "ProjectileSuitRangedUnguided",
            "ProjectileSuitRangedCharged",
            "ProjectileSuitRangedChargedUnguided",
            "ProjectileSuitRangedGuidedSplit",
            "ProjectileSuitRangedChargedSplit",

            "ProjectileSuitGrenade",
            "ProjectileSuitBomb",
            "ProjectileSuitGrenadeStraight",
            "ProjectileSuitBombStraight"
        },
        ["WeaponLobSpecial"] = {
            "ProjectileThrowBlink",
            "ProjectileThrowCharged",
            "ProjectileLobGunRift",
            "ProjectileLobSpecialBounce"
        }
    }
    local detonateSkip = game.ToLookup({
        "ProjectileStaffBallCharged",

        "ProjectileSuitRangedGuided",
        "ProjectileSuitRangedUnguided",
        "ProjectileSuitRangedCharged",
        "ProjectileSuitRangedChargedUnguided",
        "ProjectileSuitRangedGuidedSplit",
        "ProjectileSuitRangedChargedSplit",

        "ProjectileSuitGrenade",
        "ProjectileSuitBomb",
        "ProjectileSuitGrenadeStraight",
        "ProjectileSuitBombStraight"
    })

    for weaponName, projectiles in pairs(specialWeaponProjectileMap) do
        for _, projectileName in ipairs(projectiles) do
            table.insert(game.TraitData.TorchDetonateAspect.PropertyChanges, {
				WeaponName = weaponName,
				ProjectileName = projectileName,
				ProjectileProperty = "CollisionLayer",
				ChangeValue = "Lyre",
				ChangeType = "Absolute",
			})
            table.insert(game.TraitData.TorchDetonateAspect.PropertyChanges, {
				WeaponName = weaponName,
				ProjectileName = projectileName,
				ProjectileProperty = "DetonatesProjectilesOnLayer",
				ChangeValue = true,
				ChangeType = "Absolute",
			})
            if not detonateSkip[projectileName] then
                table.insert(game.TraitData.TorchDetonateAspect.PropertyChanges, {
                    WeaponName = weaponName,
                    ProjectileName = projectileName,
                    ProjectileProperty = "DetonateOnImpact",
                    ChangeValue = false,
                    ChangeType = "Absolute",
                })
            end
        end
    end
end
MorosSpecialDetonatePatches()

function PatchHammerAspectRequirement(requirement)
    local newRequirement = requirement
    if requirement.IsAny then
        newRequirement =
        {
            Path = {"CurrentRun", "Hero", "TraitDictionary"},
            HasAny = { }
        }
        for _, traitName in ipairs(requirement.IsAny) do
            table.insert(newRequirement.HasAny, traitName)
            if game.TraitData[traitName.."_Secondary"] then
                table.insert(newRequirement.HasAny, traitName.."_Secondary")
            end
        end
    end
    if requirement.IsNone or requirement.HasNone then
        newRequirement =
        {
            Path = {"CurrentRun", "Hero", "TraitDictionary"},
            HasNone = { },
        }
        for _, traitName in ipairs(requirement.IsNone or requirement.HasNone) do
            table.insert(newRequirement.HasNone, traitName)
            if game.TraitData[traitName.."_Secondary"] then
                table.insert(newRequirement.HasNone, traitName.."_Secondary")
            end
        end
    end
    return newRequirement
end

function PatchSecondaryHammerRequirements(hammerName, weaponName)
    local hammerData = game.TraitData[hammerName]
    if hammerData then
        hammerData.GameStateRequirements[1] =
        {
            Path = { "CurrentRun", "Hero", "Weapons", },
            HasAll = { weaponName, },
        }
        local secondRequirement = hammerData.GameStateRequirements[2]
        if secondRequirement then
            hammerData.GameStateRequirements[2] = PatchHammerAspectRequirement(secondRequirement)
        end
    end
end

function PatchCommonHammerRequirements(hammerName, weaponName, secondWeaponName)
    local hammerData = game.TraitData[hammerName]
    if hammerData then
        hammerData.GameStateRequirements[1] =
        {
            Path = { "CurrentRun", "Hero", "Weapons", },
            HasAny = { weaponName, secondWeaponName},
        }
        local secondRequirement = hammerData.GameStateRequirements[2]
        if secondRequirement then
            hammerData.GameStateRequirements[2] = PatchHammerAspectRequirement(secondRequirement)
        end
    end
end

local secondaryWeaponMinorAspectMap = {}

for weaponName, aspectNameList in pairs(game.ScreenData.WeaponUpgradeScreen.DisplayOrder) do
    if mod.WeaponData[weaponName] then
        local secondaryWeaponName = mod.WeaponData[weaponName].Secondary[1]
        secondaryWeaponMinorAspectMap[secondaryWeaponName] = { }
        for _, aspectName in ipairs(aspectNameList) do
            if mod.AspectTraitData[aspectName .. "_Secondary"] then
                secondaryWeaponMinorAspectMap[secondaryWeaponName][aspectName .. "_Secondary"] = true
            end
        end
        local mapCopy = secondaryWeaponMinorAspectMap[secondaryWeaponName]
        for index, linkedWeaponName in ipairs(mod.WeaponData[weaponName].Secondary) do
            secondaryWeaponMinorAspectMap[linkedWeaponName] = mapCopy
        end
    end
end

function PatchSecondaryHammerPropertyChanges(hammerName, weaponName)
    local traitData = game.TraitData[hammerName]
    if traitData then
        local newPropertyChanges = {}
        local replacePropertyChanges = {}
        for propertyIndex, property in ipairs(traitData.PropertyChanges or {}) do
            local weaponName = property.WeaponName
            local minorAspectMap = secondaryWeaponMinorAspectMap[weaponName]
            if minorAspectMap then
                local duplicate = 0
                if property.TraitName and minorAspectMap[property.TraitName .. "_Secondary"] then
                    local newProperty = game.DeepCopyTable(property)
                    newProperty.TraitName = property.TraitName .. "_Secondary"
                    table.insert(newPropertyChanges, newProperty)
                    duplicate = duplicate + 1
                end
                if property.FalseTraitName and minorAspectMap[property.FalseTraitName .. "_Secondary"] then
                    local newProperty = game.DeepCopyTable(property)
                    newProperty.FalseTraitName = nil
                    newProperty.FalseTraitNames = { property.FalseTraitName, property.FalseTraitName .. "_Secondary" }
                    replacePropertyChanges[propertyIndex] = newProperty
                    duplicate = duplicate + 1
                end
                if property.TraitNames then
                    local newProperty
                    for index, traitName in ipairs(property.TraitNames) do
                        if minorAspectMap[traitName .. "_Secondary"] then
                            newProperty = game.DeepCopyTable(property)
                            newProperty.TraitNames[index] = traitName .. "_Secondary"
                            table.insert(newPropertyChanges, newProperty)
                            duplicate = duplicate + 1
                        end
                    end
                end
                if property.FalseTraitNames then
                    local newProperty = game.DeepCopyTable(property)
                    for _, traitName in ipairs(property.FalseTraitNames) do
                        if minorAspectMap[traitName .. "_Secondary"] then
                            table.insert(newProperty.FalseTraitNames, traitName.."_Secondary")
                            replacePropertyChanges[propertyIndex] = newProperty
                            duplicate = duplicate + 1
                        end
                    end
                end
                if duplicate > 1 then
                    print("multiple property changes detected for", hammerName, propertyIndex, mod.dump(property))
                end
            end
        end
        for index, property in pairs(replacePropertyChanges) do
            traitData.PropertyChanges[index] = property
        end
        for _, property in ipairs(newPropertyChanges) do
            table.insert(traitData.PropertyChanges, property)
        end
    end
end

for weapon, modWeaponData in pairs(mod.WeaponData) do
    for _, hammerName in ipairs(modWeaponData.SecondaryHammers) do
        PatchSecondaryHammerRequirements(hammerName, modWeaponData.Secondary[1])
        PatchSecondaryHammerPropertyChanges(hammerName, modWeaponData.Secondary[1])
    end
    for _, hammerName in ipairs(modWeaponData.CommonHammers or {}) do
        PatchCommonHammerRequirements(hammerName, weapon, modWeaponData.Secondary[1])
    end
end

function mod.PatchBoonVfx()
    local specialBoonList = {
        "ApolloSpecialBoon",
        "AphroditeSpecialBoon",
        "AresSpecialBoon",
        "DemeterSpecialBoon",
        "HeraSpecialBoon",
        "HephaestusSpecialBoon",
        "PoseidonSpecialBoon",
        "ZeusSpecialBoon",
        "HestiaSpecialBoon"
    }
    for _, specialBoon in ipairs(specialBoonList) do
        local traitData = game.TraitData[specialBoon]
        local newPropertyChanges = {}
        local replacePropertyChanges = {}
        for propertyIndex, property in ipairs(traitData.PropertyChanges) do
            local weaponName = property.WeaponName
            local minorAspectMap = secondaryWeaponMinorAspectMap[weaponName]
            if minorAspectMap then
                local duplicate = 0
                if property.TraitName and minorAspectMap[property.TraitName .. "_Secondary"] then
                    local newProperty = game.DeepCopyTable(property)
                    newProperty.TraitName = property.TraitName .. "_Secondary"
                    table.insert(newPropertyChanges, newProperty)
                    duplicate = duplicate + 1
                end
                if property.FalseTraitName and minorAspectMap[property.FalseTraitName .. "_Secondary"] then
                    local newProperty = game.DeepCopyTable(property)
                    newProperty.FalseTraitName = nil
                    newProperty.FalseTraitNames = { property.FalseTraitName, property.FalseTraitName .. "_Secondary" }
                    replacePropertyChanges[propertyIndex] = newProperty
                    duplicate = duplicate + 1
                end
                if property.TraitNames then
                    local newProperty
                    for index, traitName in ipairs(property.TraitNames) do
                        if minorAspectMap[traitName .. "_Secondary"] then
                            newProperty = game.DeepCopyTable(property)
                            newProperty.TraitNames[index] = traitName .. "_Secondary"
                            table.insert(newPropertyChanges, newProperty)
                            duplicate = duplicate + 1
                        end
                    end
                end
                if property.FalseTraitNames then
                    local newProperty = game.DeepCopyTable(property)
                    for _, traitName in ipairs(property.FalseTraitNames) do
                        if minorAspectMap[traitName .. "_Secondary"] then
                            table.insert(newProperty.FalseTraitNames, traitName.."_Secondary")
                            replacePropertyChanges[propertyIndex] = newProperty
                            duplicate = duplicate + 1
                        end
                    end
                end
                if duplicate > 1 then
                    print("multiple property changes detected for", specialBoon, propertyIndex, mod.dump(property))
                end
            end
        end
        for _, property in ipairs(newPropertyChanges) do
            table.insert(traitData.PropertyChanges, property)
        end
        for index, property in pairs(replacePropertyChanges) do
            traitData.PropertyChanges[index] = property
        end
    end
end

mod.PatchBoonVfx()

function mod.PatchChargeStageModifiers()
    local boonList = {
        "DoubleExManaBoon"
    }
    for _, boon in ipairs(boonList) do
        local traitData = game.TraitData[boon]
        local newChargeStageModifier = {}
        local replaceChargeStageModifier = {}
        for modifierIndex, modifier in ipairs(traitData.ChargeStageModifiersArray) do
            if game.Contains(modifier.ValidWeapons or {}, "WeaponStaffBall") then
                local duplicate = 0
                if modifier.TraitName == "LobGunAspect" then
                    modifier.ValidWeapons = {"WeaponLobSpecial"}
                    local newModifier = game.DeepCopyTable(modifier)
                    newModifier.TraitName = modifier.TraitName .. "_Secondary"
                    table.insert(newChargeStageModifier, newModifier)
                    duplicate = duplicate + 1
                end
                if ( modifier.FalseTraitName == "LobGunAspect" or (modifier.FalseTraitNames and game.Contains(modifier.FalseTraitNames, "LobGunAspect")) ) then
                    if game.Contains( modifier.ValidWeapons, "WeaponLob" ) then
                        modifier.ValidWeapons = game.DeepCopyTable(modifier.ValidWeapons)
                        game.RemoveValueAndCollapse(modifier.ValidWeapons, "WeaponLobSpecial")
                        game.RemoveValueAndCollapse(modifier.ValidWeapons, "WeaponLob")
                        modifier.FalseTraitName = nil
                        modifier.FalseTraitNames = modifier.FalseTraitNames or {modifier.FalseTraitName}
                        local newModifier = game.DeepCopyTable(modifier)
                        game.RemoveValueAndCollapse(newModifier.FalseTraitNames, "LobGunAspect")
                        if game.IsEmpty(newModifier.FalseTraitNames) then
                            newModifier.FalseTraitNames = nil
                        end
                        replaceChargeStageModifier[modifierIndex] = newModifier
                        duplicate = duplicate + 1

                        newModifier = game.DeepCopyTable(newModifier)
                        newModifier.ValidWeapons = {"WeaponLob"}
                        newModifier.FalseTraitNames = { "LobGunAspect" }
                        table.insert(newChargeStageModifier, newModifier)

                        newModifier = game.DeepCopyTable(newModifier)
                        newModifier.ValidWeapons = {"WeaponLobSpecial"}
                        newModifier.FalseTraitName = nil
                        newModifier.FalseTraitNames = {"LobGunAspect", "LobGunAspect_Secondary"}
                        table.insert(newChargeStageModifier, newModifier)
                    else
                        modifier.FalseTraitNames = modifier.FalseTraitNames or {modifier.FalseTraitName}
                        table.insert(modifier.FalseTraitNames, "LobGunAspect_Secondary")
                        if game.Contains(modifier.FalseTraitNames, "SuitComboAspect") then
                            table.insert(modifier.FalseTraitNames, "SuitComboAspect_Secondary")
                        end
                    end
                end
                if modifier.TraitNames then
                    local newModifier
                    for index, traitName in ipairs(modifier.TraitNames) do
                        if traitName == "LobGunAspect" then
                            modifier.ValidWeapons = {"WeaponLobSpecial"}
                            newModifier = game.DeepCopyTable(modifier)
                            newModifier.TraitNames[index] = "LobGunAspect_Secondary"
                            table.insert(newChargeStageModifier, newModifier)
                            duplicate = duplicate + 1
                        end
                    end
                end
                if duplicate > 1 then
                    print("mulitple ChargeStageModifier patches detected for", boon, modifierIndex, mod.dump(modifier))
                end
            end
        end
        for _, modifier in ipairs(newChargeStageModifier) do
            table.insert(traitData.ChargeStageModifiersArray, modifier)
        end
        for index, modifier in pairs(replaceChargeStageModifier) do
            traitData.ChargeStageModifiersArray[index] = modifier
        end
    end
end

mod.PatchChargeStageModifiers()

function mod.PatchHeroWeaponSets(primarySource, secondarySource)
    local primaryData = mod.WeaponData[primarySource]
    local secondaryData = mod.WeaponData[secondarySource]

    game.WeaponSets.HeroWeaponSets[primarySource] = game.CombineTablesIPairs(primaryData.Primary, secondaryData.Secondary)
    game.WeaponSets.HeroWeaponSets[secondarySource] = game.CombineTablesIPairs(secondaryData.Primary, primaryData.Secondary)
end

function FuseWeapon(primarySource, secondarySource, secondaryAspect)
    mod.PatchHeroWeaponSets(primarySource, secondarySource)

    game.WeaponData[primarySource].SecondaryWeapon, game.WeaponData[secondarySource].SecondaryWeapon = mod.WeaponData[secondarySource].Secondary[1], mod.WeaponData[primarySource].Secondary[1]

    print("Fusing", primarySource, secondarySource, secondaryAspect)

    if mod.AspectTraitData[secondaryAspect] then
        for _, traitName in ipairs(game.ScreenData.WeaponUpgradeScreen.DisplayOrder[primarySource]) do
            game.TraitData[traitName][_PLUGIN.guid .. "SecondaryAspect"] = secondaryAspect
            game.TraitData[traitName][_PLUGIN.guid .. "SubTraits"] = mod.SubTraitMap[traitName]
            print(traitName, mod.dump(game.TraitData[traitName][_PLUGIN.guid .. "SubTraits"]))
        end
    end
end

function UnfuseWeapons()
    for _, aspectList in pairs(game.ScreenData.WeaponUpgradeScreen.DisplayOrder) do
        for _, aspectName in ipairs(aspectList) do
            game.TraitData[aspectName][_PLUGIN.guid .. "SecondaryAspect"] = nil
            game.TraitData[aspectName][_PLUGIN.guid .. "SubTraits"] = nil
        end
    end
    for weapon, _ in pairs(mod.WeaponData) do
        FuseWeapon(weapon, weapon)
    end
end

game.OnAnyLoad
{
    function ()
        if FusionSaveData and not game.IsEmpty(FusionSaveData.ShowMigrationMessage) then
            local len = #FusionSaveData.ShowMigrationMessage
            for i = len, 1, -1 do
                game.thread(game.InCombatText, game.CurrentRun.Hero.ObjectId, FusionSaveData.ShowMigrationMessage[i], 5*len, { OffsetY = -120, UseProgressiveStack = true, PreDelay = 1, SkipRise = true })
            end
            FusionSaveData.ShowMigrationMessage = {}
        end
    end
}

table.insert(game.GlobalSaveWhitelist, _PLUGIN.guid .. "SaveData")

local function loadWrap(wrap, ...)
    wrap()
    return ...
end

local function loadFusionState()
    if not game[_PLUGIN.guid .. "SaveData"] then
        print("Initializing mod savedata")
    else
        print("Loading mod savedata")
    end
    game[_PLUGIN.guid .. "SaveData"] = game[_PLUGIN.guid .. "SaveData"] or { }
    FusionSaveData = game[_PLUGIN.guid .. "SaveData"]
    FusionSaveData.last_primary = FusionSaveData.last_primary or "WeaponStaffSwing"
    FusionSaveData.last_secondary = FusionSaveData.last_secondary or "WeaponStaffSwing"
    FusionSaveData.last_aspect = FusionSaveData.last_aspect or "None"
    FusionSaveData.random_fusion_each_run = FusionSaveData.random_fusion_each_run or false

    if config.last_aspect ~= "MovedToSaveData" and not FusionSaveData.MovedToSaveData then
        local msg = {"WeaponFusion: Old config discovered, migrating config to savedata."}
        print(msg[1])
        FusionSaveData.last_primary = config.last_primary
        FusionSaveData.last_secondary = config.last_secondary
        FusionSaveData.last_aspect = config.last_aspect
        FusionSaveData.random_fusion_each_run = config.random_fusion_each_run

        if not mod.WeaponData[FusionSaveData.last_primary] or not mod.WeaponData[FusionSaveData.last_secondary] then
            table.insert(msg, "Invalid data discovered after migration, restoring to default config.")
            print(msg[2])
            FusionSaveData.last_primary = "WeaponStaffSwing"
            FusionSaveData.last_secondary = "WeaponStaffSwing"
            FusionSaveData.last_aspect = "None"
        end
        table.insert(msg, "Retrigger fusion manually to fix broken fusion, if any.")
        FusionSaveData.ShowMigrationMessage = msg
        FusionSaveData.MovedToSaveData = true

        config.last_primary = "MovedToSaveData"
        config.last_secondary = "MovedToSaveData"
        config.last_aspect = "MovedToSaveData"
    end

    UnfuseWeapons()
    if mod.WeaponData[FusionSaveData.last_primary] and mod.WeaponData[FusionSaveData.last_secondary] then
        FuseWeapon(FusionSaveData.last_primary, FusionSaveData.last_secondary, FusionSaveData.last_aspect)
    end
end

modutil.mod.Path.Wrap("Load", function (base, ...)
    return loadWrap(loadFusionState, base(...))
end)

game.SetupRunData()

modutil.mod.Path.Wrap("SetupMap", function(base, ...)
    game.LoadPackages({Names = {"WeaponStaffSwing", "WeaponAxe", "WeaponDagger", "WeaponTorch", "WeaponSuit", "WeaponLob"}})
    return base(...)
end)

local function equipSubTraits(traitList, rarity)
    if not traitList then
        return
    end
    for index, value in ipairs(traitList) do
        game.AddTraitToHero({ TraitName = value, Rarity = rarity })
    end
end

modutil.mod.Path.Wrap("EquipWeaponUpgrade", function (base, hero, args)
    local val = base(hero, args)
    args = args or {}
	local currentWeaponName = game.GetEquippedWeapon()
	local currentWeaponData = game.WeaponData[currentWeaponName]
	local traitName = game.GameState.LastWeaponUpgradeName[currentWeaponName] or game.ScreenData.WeaponUpgradeScreen.DisplayOrder[currentWeaponName][1]
    if traitName then
        local traitData = game.TraitData[traitName]
        local aspectTraitName = traitData[_PLUGIN.guid .. "SecondaryAspect"]
        print("equipping minor aspect", aspectTraitName)
        if traitData and aspectTraitName and (not game.HeroHasTrait( aspectTraitName )) then
            print("adding secondary aspect trait")
            local origAspectTraitName = string.gsub(aspectTraitName, "_Secondary", "")
            local level = game.GetWeaponUpgradeLevel(origAspectTraitName)
            print("applying trait with level", origAspectTraitName, level)
            local rarity = game.GetRarityKey( level, game.TraitRarityData.WeaponRarityUpgradeOrder )
            print("Rarity", rarity)
            equipSubTraits(traitData[_PLUGIN.guid .. "SubTraits"], rarity)
            game.AddTraitToHero({ TraitName = aspectTraitName, Rarity = rarity })
            local aspectTraitData = game.TraitData[aspectTraitName]
            if aspectTraitData.ReplacementGrannyModels ~= nil then
				for originalModel, attachmentModel in pairs(aspectTraitData.ReplacementGrannyModels) do
					game.SetThingProperty({ Property = "GrannyAlternateModelAttachment", Value = attachmentModel, OriginalAttachmentModel = originalModel, DestinationId = game.CurrentRun.Hero.ObjectId })
				end
			end
            if aspectTraitData.LinkedSpell then
                print("equipping Spell", aspectTraitData.LinkedSpell)
                local spellName = aspectTraitData.LinkedSpell
                local spellTraitName = game.SpellData[spellName].TraitName
                local spellTraitData = game.AddTraitToHero({ TraitName = spellTraitName, SkipUIUpdate = args.SkipUIUpdate, SkipNewTraitHighlight = args.SkipTraitHighlight, SkipQuestStatusCheck = args.SkipQuestStatusCheck })
                if spellTraitData.CheckChargeFunctionName then
                    game.thread( game.CallFunctionName, spellTraitData.CheckChargeFunctionName, game.CurrentRun.Hero )
                end
                game.CurrentRun.Hero.SlottedSpell = game.DeepCopyTable( game.SpellData[spellName] )
                game.CurrentRun.Hero.SlottedSpell.Talents = game.DeepCopyTable( game.CreateTalentTree( game.SpellData[spellName] ) )
                local spellData = game.CurrentRun.Hero.SlottedSpell
                game.UpdateTalentPointInvestedCache()
                game.UpdateSpellActiveStatus()
                game.UpdateHeroTraitDictionary()
            end
        end
    end
    return val
end)

modutil.mod.Path.Wrap("UnequipWeaponUpgrade", function (base, args)
    for traitName, _ in pairs(mod.AspectTraitData) do
        print("unequipping minor aspect", traitName)
        local traitData = game.TraitData[traitName]
        if traitData.LinkedSpell and game.HeroHasTrait( traitName ) then
            print("unequipping Spell", traitData.LinkedSpell)
            game.UnequipLinkedSpell( traitData )
        end
        while game.HeroHasTrait( traitName ) do
            game.RemoveTrait( game.CurrentRun.Hero, traitName )
        end
        if traitData.ReplacementGrannyModels ~= nil then
            for originalModel, _ in pairs(traitData.ReplacementGrannyModels) do
                game.SetThingProperty({ Property = "GrannyAlternateModelAttachment", Value = originalModel, OriginalAttachmentModel = originalModel, DestinationId = game.CurrentRun.Hero.ObjectId })
            end
        end
    end
    for _, traitNames in pairs(mod.SubTraitMap) do
        for _, traitName in ipairs(traitNames) do
            while game.HeroHasTrait( traitName ) do
                game.RemoveTrait( game.CurrentRun.Hero, traitName )
            end
        end
    end
    return base(args)
end)

modutil.mod.Path.Wrap("TorchSpecialAutofire", function (base, args)
    if not game.CurrentRun.Hero.Weapons["WeaponTorchSpecial"] then
        return
    end
    return base(args)
end)

modutil.mod.Path.Wrap("TorchPrimaryAutofire", function (base, ...)
    if not game.HeroHasTrait("TorchAutofireAspect") then
        return
    end
    return base(...)
end)

modutil.mod.Path.Wrap("SetupMap", function (base, ...)
    game.LoadPackages({Names = {_PLUGIN.guid}})
    return base(...)
end)

modutil.mod.Path.Wrap("addDamageMultiplier", function (base, data, multiplier)
    if multiplier ~= multiplier and data.SuccessiveProjectileMultiplier then
        if game.SessionMapState[_PLUGIN.guid .. "MomusAxeCurrentProjectileIndex"] then
            return base(data, 1 + ( game.SessionMapState[_PLUGIN.guid .. "MomusAxeCurrentProjectileIndex"] - 1 ) * data.SuccessiveProjectileMultiplier)
        end
        return
    end
    return base(data, multiplier)
end)

modutil.mod.Path.Wrap("InvalidateCheckpoint", function(base, ...)
    if game.CurrentRun and game.CurrentRun.Hero.Weapons["WeaponDagger"] and game.HeroHasTrait("StaffSelfHitAspect_Secondary") then
        return
    end
    return base(...)
end)

modutil.mod.Path.Wrap("BoonInfoPopulateTraits", function (base, screen, ...)
    base(screen, ...)
    local codexWeaponName = nil
	if screen.LootName == "WeaponUpgrade" then
		if screen.CodexScreen ~= nil then
			codexWeaponName = screen.CodexScreen.OpenEntryName
		else
			codexWeaponName = game.GetEquippedWeapon()
		end
	end
    if codexWeaponName and screen.CodexScreen == nil then
        local traitsToRemove = {}
        for _, traitName in ipairs(screen.TraitList) do
            local traitData = game.TraitData[traitName]
            if traitData and not game.IsGameStateEligible(traitData, {
                traitData.GameStateRequirements[1]
            }) then
                table.insert(traitsToRemove, traitName)
            end
        end

        for _, traitName in ipairs(traitsToRemove) do
            game.RemoveValueAndCollapse(screen.TraitList, traitName)
        end

        for i, traitName in ipairs( screen.TraitSortOrder[screen.LootName] ) do
            local traitData = game.TraitData[traitName]
            if traitData ~= nil and game.IsGameStateEligible(traitData, { traitData.GameStateRequirements[1] }) and traitData.CodexWeapon ~= codexWeaponName and
                ( traitData.CodexGameStateRequirements == nil or game.IsGameStateEligible( traitData, traitData.CodexGameStateRequirements ) ) then
                    table.insert(screen.TraitList, traitName)
            end
        end
    end
end)

modutil.mod.Path.Wrap("CheckPoseidonSplash", function (base, victim, functionArgs, triggerArgs)
    if not game.HeroHasTrait("TorchAutofireAspect_Secondary") and game.HeroHasTrait("SuitMarkCritAspect") and triggerArgs.SourceProjectile == "ProjectileTorchOrbit" then
        local conditions = functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile]
        if conditions and conditions.Count then
            conditions.Count = 6
        end
    end
    if game.HeroHasTrait("DaggerDashAttackTripleTrait") and triggerArgs.SourceProjectile == "ProjectileTorchOrbit" then
        local conditions = functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile]
        if conditions and conditions.Count then
            conditions.Count = 5
        end
    end
    if game.HeroHasTrait("DaggerHomingThrowAspect") and triggerArgs.SourceProjectile == "ProjectileTorchOrbitEx" then
        local conditions = functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile]
        if conditions and conditions.Cooldown then
            conditions.Cooldown = 0.07
        end
    end
    return base(victim, functionArgs, triggerArgs)
end)

function UnfuseHelper(weaponName)
    weaponName = weaponName or "WeaponStaffSwing"
    mod.UnequipWeapons()
    FusionSaveData.last_primary = weaponName
    FusionSaveData.last_secondary = weaponName
    FusionSaveData.last_aspect = "None"
    UnfuseWeapons()
    mod.EquipWeapons()
end

modutil.mod.Path.Wrap("PickupWeaponKit", function (base, weaponKit, ...)
    game.EndRamWeapons({ Id = game.CurrentRun.Hero.ObjectId })
    game.wait(0.02)
    UnfuseHelper(weaponKit.Name)
    return base(weaponKit, ...)
end)

modutil.mod.Path.Wrap("OpenWeaponUpgradeScreen", function (base, args)
    game.EndRamWeapons({ Id = game.CurrentRun.Hero.ObjectId })
    game.wait(0.02)
    UnfuseHelper(args.WeaponName)
    return base(args)
end)