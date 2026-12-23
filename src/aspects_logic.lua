
local function checkFrenzyCount_common(victim, functionArgs, triggerArgs, rallyTraitName)
	if game.IsEmpty( game.CurrentRun.Hero.ActiveEffects ) or not game.CurrentRun.Hero.ActiveEffects.Frenzy then
		game.IncrementTableValue( game.MapState, "FrenzyHits" )
		local requiredCount = 21
		local traitData = game.GetHeroTrait(rallyTraitName)
		if traitData.OnEnemyDamagedAction and traitData.OnEnemyDamagedAction.Args then
			requiredCount = traitData.OnEnemyDamagedAction.Args.RequiredCount or requiredCount
		end
		local anchor_id = game.ScreenAnchors.AxeUIChargeAmount
		if game.HeroHasTrait("AxeRallyAspect_Secondary") then
			anchor_id = game.ScreenAnchors.AxeUIChargeAmount_Secondary
		end
		if anchor_id then
			game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = anchor_id, Fraction = game.MapState.FrenzyHits / requiredCount, Instant = true })
		end
	end

	if game.MapState.FrenzyHits >= functionArgs.RequiredCount then
		game.MapState.FrenzyHits = 0
		local dataProperties = game.MergeTables(game.EffectData[functionArgs.EffectName].DataProperties, functionArgs.DataProperties)
		dataProperties.Duration = dataProperties.Duration + game.GetTotalHeroTraitValue("FrenzyDurationBonus")
		game.ApplyEffect( game.MergeTables({ DestinationId = game.CurrentRun.Hero.ObjectId, Id = game.CurrentRun.Hero.ObjectId, EffectName = functionArgs.EffectName, DataProperties = dataProperties }))
	end
end

function mod.CheckFrenzyCount(victim, functionArgs, triggerArgs)

	local passesHitCheck = functionArgs.FirstHitOnly == nil or (functionArgs.FirstHitOnly and not game.ProjectileHasUnitHit( triggerArgs.ProjectileId, "CheckFrenzyCount_Secondary" ))

	if triggerArgs.SourceProjectile ~= nil and functionArgs.MultihitProjectileWhitelistLookup and functionArgs.MultihitProjectileWhitelistLookup[triggerArgs.SourceProjectile] and functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile] then
		local conditions = functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile]
		passesHitCheck = true
		if conditions.Cooldown and not game.CheckCooldown( "CheckFrenzyCount_Secondary", conditions.Cooldown ) then
			passesHitCheck = false
		end
	end
	if passesHitCheck then
		game.ProjectileRecordUnitHit( triggerArgs.ProjectileId, "CheckFrenzyCount_Secondary")
		checkFrenzyCount_common(victim, functionArgs, triggerArgs, "AxeRallyAspect_Secondary")
	end
end

local checkFrenzyCount_MultihitData = {
	MultihitProjectileWhitelistLookup = game.ToLookup({
		"ProjectileDaggerThrow",
		"ProjectileDaggerThrowCharged",
		"ProjectileTorchOrbitEx",
		"ProjectileTorchSupayBallEx"
	}),
	MultihitProjectileConditions = {
		ProjectileDaggerThrow = {
			TraitNameRequirements  =
			{
				{
					TraitName = "DaggerTripleAspect_Secondary",
					Cooldown = 0.2,
				},
			},
		},
		ProjectileDaggerThrowCharged = {
			TraitNameRequirements  =
			{
				{
					TraitName = "DaggerTripleAspect_Secondary",
					Cooldown = 0.25,
				},
			},
		},
		ProjectileTorchOrbitEx = {
			Cooldown = 0.7,
		},
		ProjectileTorchSupayBallEx = {
			Cooldown = 0.7,
		}
	}
}

modutil.mod.Path.Wrap("CheckFrenzyCount", function (base, victim, functionArgs, triggerArgs)
	local sourceProjectile = triggerArgs.SourceProjectile
	local cooldownName = _PLUGIN.guid .. "CheckFrenzyCount_Custom"
	if checkFrenzyCount_MultihitData.MultihitProjectileWhitelistLookup[sourceProjectile] then
		-- reset FirstHitRecord for custom multihits
		game.SessionMapState.FirstHitRecord[triggerArgs.ProjectileId] = game.SessionMapState.FirstHitRecord[triggerArgs.ProjectileId] or {}
		game.SessionMapState.FirstHitRecord[triggerArgs.ProjectileId]["CheckFrenzyCount"] = nil

		local conditions = game.ShallowCopyTable(checkFrenzyCount_MultihitData.MultihitProjectileConditions[triggerArgs.SourceProjectile])
		if conditions.TraitNameRequirements then
			for _, traitConditions in pairs( conditions.TraitNameRequirements ) do
				if traitConditions.TraitName and game.HeroHasTrait(traitConditions.TraitName) then
					conditions = game.ShallowCopyTable(traitConditions)
					break
				end
			end
		end
		if not conditions.Cooldown or game.CheckCooldown( cooldownName .. triggerArgs.ProjectileId, conditions.Cooldown ) then
			checkFrenzyCount_common(victim, functionArgs, triggerArgs, "AxeRallyAspect")
		end
		return
	end
	return base(victim, functionArgs, triggerArgs)
end)

function mod.CheckPerfectAxeCrit( victim, args, triggerArgs )
	if game.IsExWeapon( triggerArgs.SourceWeapon, { Combat = true }, triggerArgs ) then
		return
	end
	if triggerArgs.SourceProjectile and game.ProjectileData[triggerArgs.SourceProjectile] and game.ProjectileData[triggerArgs.SourceProjectile].IsAdditionalCastProjectile then
		return
	end

	local passesHitCheck = args.FirstHitOnly == nil or (args.FirstHitOnly and not game.ProjectileHasUnitHit( triggerArgs.ProjectileId, "CheckPerfectAxeCrit_Secondary" ))

	if triggerArgs.SourceProjectile ~= nil and args.MultihitProjectileWhitelistLookup and args.MultihitProjectileWhitelistLookup[triggerArgs.SourceProjectile] and args.MultihitProjectileConditions[triggerArgs.SourceProjectile] then
		local conditions = args.MultihitProjectileConditions[triggerArgs.SourceProjectile]
		passesHitCheck = true
		if conditions.Cooldown and not game.CheckCooldown( "CheckPerfectAxeCrit_Secondary", conditions.Cooldown ) then
			passesHitCheck = false
		end
	end

	if passesHitCheck then
		game.ProjectileRecordUnitHit( triggerArgs.ProjectileId, "CheckPerfectAxeCrit_Secondary")
		local trait = game.GetHeroTrait( "AxePerfectCriticalAspect_Secondary")

		local prevCritChance = game.round(trait.PerfectCritChance * 100, 1)
		local maxCritChance = game.round(args.MaxCrit * 100, 1)

		trait.PerfectCritChance = math.min( args.MaxCrit,  trait.PerfectCritChance + args.Increment )

		local currCritChance = game.round(trait.PerfectCritChance * 100, 1)

		if prevCritChance < maxCritChance and currCritChance == maxCritChance then
			game.PlaySound({ Name = "/SFX/ThanatosCreepyBellStart", Id = game.CurrentRun.Hero.ObjectId })
			game.CreateAnimation({ Name = "ThanatosMaxMortalityFx", DestinationId = game.CurrentRun.Hero.ObjectId, Group = "FX_Standing_Add" })
		end

		game.UpdateAxeUI( trait )
	end
end

modutil.mod.Path.Wrap("SetupPerfectCritUI", function (base)
	base()
	if game.SessionMapState.WeaponsDisabled then
		return
	end
	if game.HeroHasTrait("AxePerfectCriticalAspect_Secondary") then
		game.wait(0.05)
		local trait = game.GetHeroTrait("AxePerfectCriticalAspect_Secondary")
    	local currentCrit = game.round(trait.PerfectCritChance * 100, 1)
    	local maxCrit = trait.ReportedMaxCrit * 100
    	if currentCrit == maxCrit then
    		game.CreateAnimation({ Name = "ThanatosMaxMortalityFx", DestinationId = game.CurrentRun.Hero.ObjectId })
    	end
	end
end)

modutil.mod.Path.Wrap("ShowAxeUI", function (base)
	base()

	if (not game.HeroHasTrait("AxePerfectCriticalAspect_Secondary") and not game.HeroHasTrait("AxeRallyAspect_Secondary")) or not game.ShowingCombatUI then
		return
	end

	if game.ScreenAnchors.AxeUI_Secondary ~= nil then
		return
	end

	game.ScreenAnchors.AxeUI_Secondary = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = "Combat_Menu_TraitTray_Overlay_Additive", X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset})
	game.ScreenAnchors.AxeUIChargeAmount_Secondary = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = game.HUDScreen.ComponentData.DefaultGroup, X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset})

	if game.HeroHasTrait("AxeRallyAspect_Secondary") then
		game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.AxeUIChargeAmount_Secondary })
		local currentHits = game.MapState.FrenzyHits or 0
		local requiredCount = 12
		local traitData = game.GetHeroTrait("AxeRallyAspect_Secondary")
		if traitData.OnWeaponFiredFunctions and traitData.OnWeaponFiredFunctions.FunctionArgs then
			requiredCount = traitData.OnWeaponFiredFunctions.FunctionArgs.RequiredCount or requiredCount
		end
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.AxeUIChargeAmount_Secondary, Fraction = currentHits / requiredCount, Instant = true })
		if currentHits >= requiredCount then
			game.SetAnimation({Name = "StaffReloadTimerReady", SuppressSounds = true, DestinationId = game.ScreenAnchors.AxeUI_Secondary })
		end
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUI_Secondary, Duration = 0, Fraction = 0 })
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUI_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUIChargeAmount_Secondary, Duration = 0, Fraction = 0 })
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUIChargeAmount_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
	elseif game.HeroHasTrait("AxePerfectCriticalAspect_Secondary") then
		local trait = game.GetHeroTrait("AxePerfectCriticalAspect_Secondary")
		local currentCrit = game.round(trait.PerfectCritChance * 100 * game.GetTotalHeroTraitValue( "LuckMultiplier", { IsMultiplier = true } ))
		local maxCrit = game.round(trait.ReportedMaxCrit * 100 * game.GetTotalHeroTraitValue( "LuckMultiplier", { IsMultiplier = true } ))
		game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.AxeUIChargeAmount_Secondary })
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.AxeUIChargeAmount_Secondary, Fraction = currentCrit/ maxCrit, Instant = true })

		game.SetAlpha({ Id = game.ScreenAnchors.AxeUI_Secondary, Duration = 0, Fraction = 0 })
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUI_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUIChargeAmount_Secondary, Duration = 0, Fraction = 0 })
		game.SetAlpha({ Id = game.ScreenAnchors.AxeUIChargeAmount_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
		game.CreateTextBox({
			Id = game.ScreenAnchors.AxeUI_Secondary,
			OffsetX = 26, OffsetY = -2,
			Text = "UI_CritText",
			TextSymbolScale = 0.88,
			Font = "NumericP22UndergroundSCHeavy", FontSize = 24,
			ShadowRed = 0.1, ShadowBlue = 0.1, ShadowGreen = 0.1,
			OutlineColor = {0.113, 0.113, 0.113, 1}, OutlineThickness = 1,
			ShadowAlpha = 1.0, ShadowBlur = 0, ShadowOffsetY = 2, ShadowOffsetX = 0,
			Justification = "Left",LuaKey = "TempTextData", LuaValue = { Amount = currentCrit }
		})
	end
end)

modutil.mod.Path.Wrap("HideAxeUI", function (base, args)
	base(args)
	if game.ScreenAnchors.AxeUI_Secondary == nil then
		return
	end
	args = args or {}
	local ids = { game.ScreenAnchors.AxeUI_Secondary, game.ScreenAnchors.AxeUIChargeAmount_Secondary }
	game.SetAlpha({ Ids = ids, Duration = args.FadeDuration or game.HUDScreen.FadeOutDuration, Fraction = 0.0 })
	game.ScreenAnchors.AxeUI_Secondary = nil
	game.ScreenAnchors.AxeUIChargeAmount_Secondary = nil
	game.wait( game.HUDScreen.FadeOutDuration )
	game.Destroy({ Ids = ids })
end)

modutil.mod.Path.Wrap("ShowSuitUI", function (base, args)
	base(args)
	args = args or {}
	if (not game.HeroHasTrait("SuitMarkCritAspect_Secondary") and not game.HeroHasTrait("SuitComboAspect_Secondary")) or not game.ShowingCombatUI then
		return
	end
	if game.ScreenAnchors.SuitUI_Secondary ~= nil then
		game.SetAlpha({ Ids = { game.ScreenAnchors.SuitUI_Secondary, game.ScreenAnchors.SuitUIChargeAmount_Secondary }, Duration = args.FadeDuration or game.HUDScreen.FadeInDuration, Fraction = args.Fraction or game.ConfigOptionCache.HUDOpacity })
		return
	end

	game.ScreenAnchors.SuitUI_Secondary = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = "Combat_Menu_TraitTray_Overlay_Additive", X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset})
	game.ScreenAnchors.SuitUIChargeAmount_Secondary = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = game.HUDScreen.ComponentData.DefaultGroup, X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset})
	game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.SuitUIChargeAmount_Secondary })
	game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.SuitUIChargeAmount_Secondary, Fraction = 0, Instant = true })
	game.SetAlpha({ Id = game.ScreenAnchors.SuitUI_Secondary, Duration = 0, Fraction = 0 })
	game.SetAlpha({ Id = game.ScreenAnchors.SuitUI_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
	game.SetAlpha({ Id = game.ScreenAnchors.SuitUIChargeAmount_Secondary, Duration = 0, Fraction = 0 })
	game.SetAlpha({ Id = game.ScreenAnchors.SuitUIChargeAmount_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
	game.CreateTextBox({
		Id = game.ScreenAnchors.SuitUI_Secondary,
		OffsetX = 26, OffsetY = -2,
		TextSymbolScale = 0.88,
		Font = "NumericP22UndergroundSCHeavy", FontSize = 24,
		ShadowRed = 0.1, ShadowBlue = 0.1, ShadowGreen = 0.1,
		OutlineColor = {0.113, 0.113, 0.113, 1}, OutlineThickness = 1,
		ShadowAlpha = 1.0, ShadowBlur = 0, ShadowOffsetY = 2, ShadowOffsetX = 0,
		Justification = "Left",
		})
	game.UpdateSuitUI()
end)

modutil.mod.Path.Wrap("UpdateSuitUI", function (base)
	base()
	if game.ScreenAnchors.SuitUI_Secondary == nil then
		return
	end
	if game.HeroHasTrait("SuitComboAspect_Secondary") then
		local trait = game.GetHeroTrait("SuitComboAspect_Secondary")
		local effectName = trait.OnWeaponFiredFunctions.FunctionArgs.EffectName
		local stacks = 0
		local maxStacks = trait.OnWeaponFiredFunctions.FunctionArgs.SelfEffectMaxStacks

		if not game.IsEmpty(game.CurrentRun.Hero.ActiveEffects) and game.CurrentRun.Hero.ActiveEffects[effectName] then
			stacks = game.CurrentRun.Hero.ActiveEffects[effectName]
		end

		local text = "UI_StackText"
		local font = "NumericP22UndergroundSCHeavy"
		if stacks >= trait.OnWeaponFiredFunctions.FunctionArgs.SelfEffectMaxStacks then
			text = "UI_StackText_Max"
			font = "P22UndergroundSCHeavy"
		end
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.SuitUIChargeAmount_Secondary, Fraction = stacks/maxStacks, Instant = true })
		if stacks >= maxStacks then
			game.SetAnimation({ Name = "StaffReloadTimerReady", DestinationId = game.ScreenAnchors.SuitUI_Secondary })
		else
			game.StopAnimation({ Name = "StaffReloadTimerReady", DestinationId = game.ScreenAnchors.SuitUI_Secondary })
		end
		game.ModifyTextBox({ Id = game.ScreenAnchors.SuitUI_Secondary, Text =  text, Font = font, LuaKey = "TempTextData", LuaValue = { Amount = stacks}})
	end
end)

modutil.mod.Path.Wrap("HideSuitUI", function (base, args)
	base(args)
	if game.ScreenAnchors.SuitUI_Secondary == nil then
		return
	end
	args = args or {}
	local ids = { game.ScreenAnchors.SuitUI_Secondary, game.ScreenAnchors.SuitUIChargeAmount_Secondary }
	game.SetAlpha({ Ids = ids, Duration = args.FadeDuration or game.HUDScreen.FadeOutDuration, Fraction = 0.0 })
	game.ScreenAnchors.SuitUI_Secondary = nil
	game.ScreenAnchors.SuitUIChargeAmount_Secondary = nil
	game.wait( game.HUDScreen.FadeOutDuration )
	game.Destroy({ Ids = ids })
end)

modutil.mod.Path.Wrap("ShivaAttackBoostApply", function (base, triggerArgs)
	base(triggerArgs)
	if not game.HeroHasTrait("SuitComboAspect_Secondary") then
		return
	end
	local victim = triggerArgs.Victim
	game.IncrementTableValue( victim.ActiveEffects, triggerArgs.EffectName )

	game.UpdateSuitUI()

	local trait = game.GetHeroTrait("SuitComboAspect_Secondary")
	local maxStacks = trait.OnWeaponFiredFunctions.FunctionArgs.SelfEffectMaxStacks
	game.PlaySound({ Name = "/SFX/Player Sounds/ShivaPowerUp", Id = game.CurrentRun.Hero.ObjectId })
	game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.SuitUIChargeAmount_Secondary, Fraction = victim.ActiveEffects[triggerArgs.EffectName]/maxStacks, Instant = true })
	if victim.ActiveEffects[triggerArgs.EffectName] >= maxStacks then
		game.SessionMapState.ShivaMaxStackPresentation = true
		game.SetAnimation({ Name = "StaffReloadTimerReady", DestinationId = game.ScreenAnchors.SuitUI_Secondary })
	end
end)

modutil.mod.Path.Wrap("ShivaAttackBoostClear", function (base, triggerArgs)
	base(triggerArgs)
	if not game.HeroHasTrait("SuitComboAspect_Secondary") then
		return
	end

	local victim = triggerArgs.Victim
	local trait = game.GetHeroTrait("SuitComboAspect_Secondary")

	game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.SuitUIChargeAmount_Secondary, Fraction = 0, Instant = true })
	if game.SessionMapState.ShivaMaxStackPresentation then
		game.SetAnimation({ Name = "StaffReloadTimerOut", DestinationId = game.ScreenAnchors.SuitUI_Secondary })
		game.SessionMapState.ShivaMaxStackPresentation = nil
	end
	game.UpdateSuitUI()
end)

modutil.mod.Path.Wrap("CheckSuitComboAttackBuff", function (base, weaponData, functionArgs, triggerArgs)
	if game.Contains({"WeaponStaffSwing5", "WeaponLob", "WeaponTorch"}, weaponData.Name) and game.IsExWeapon( weaponData.Name, { Combat = true }, triggerArgs ) then
		if weaponData.Name == "WeaponStaffSwing5" then
			game.waitUntil(_PLUGIN.guid .. "ProjectileCreation")
			if not game.HeroHasTrait("StaffRaiseDeadAspect") then
				game.waitUntil(_PLUGIN.guid .. "ProjectileCreation")
			end
			if game.HeroHasTrait("StaffExAoETrait") then
				game.waitUntil(_PLUGIN.guid .. "ProjectileCreation")
				game.waitUntil(_PLUGIN.guid .. "ProjectileCreation")
			end
		elseif weaponData.Name == "WeaponTorch" then
			game.wait(0.01)
		elseif weaponData.Name == "WeaponLob" then

		end

		local projectileIds = game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] or {}
		local stacks = game.CurrentRun.Hero.ActiveEffects[functionArgs.EffectName]
		if not stacks then
			game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] = nil
			return
		end
		if functionArgs.SelfEffectMaxStacks and stacks > functionArgs.SelfEffectMaxStacks then
			stacks = functionArgs.SelfEffectMaxStacks
		end
		for _, id in ipairs(projectileIds) do
			game.SessionMapState.SuitBonusProjectileId[id] = 1 + functionArgs.SelfEffectStackMultiplier * stacks
		end
		game.ClearEffect({Id = game.CurrentRun.Hero.ObjectId, Name = "ShivaAttackBoost"})
		game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] = nil
		return
	elseif game.Contains({"WeaponStaffSwing5", "WeaponLob", "WeaponTorch"}, weaponData.Name) then
		game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] = nil
		return
	elseif weaponData.Name == "WeaponAxeSpin" then
		local stacks = game.CurrentRun.Hero.ActiveEffects[functionArgs.EffectName]
		if not stacks then
			return
		end
		if functionArgs.SelfEffectMaxStacks and stacks > functionArgs.SelfEffectMaxStacks then
			stacks = functionArgs.SelfEffectMaxStacks
		end
		game.SessionMapState.SuitBonusProjectileVolley = game.SessionMapState.SuitBonusProjectileVolley or {}
		game.SessionMapState.SuitBonusProjectileVolley["ProjectileAxeSpin"] = game.SessionMapState.SuitBonusProjectileVolley["ProjectileAxeSpin"] or {}
		if triggerArgs.ProjectileVolley then
			game.SessionMapState.SuitBonusProjectileVolley["ProjectileAxeSpin"][triggerArgs.ProjectileVolley] = 1 + functionArgs.SelfEffectStackMultiplier * stacks
		end
		game.ClearEffect({Id = game.CurrentRun.Hero.ObjectId, Name = "ShivaAttackBoost"})
		return
	end
	game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] = nil
	return base(weaponData, functionArgs, triggerArgs)
end)

function mod.CheckSuitComboAttackBuff(triggerArgs, functionArgs)
	game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] = game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"] or {}
	table.insert(game.SessionMapState[_PLUGIN.guid .. "ProjectileIds"], triggerArgs.ProjectileId)
	game.notifyExistingWaiters(_PLUGIN.guid .. "ProjectileCreation")
end

function mod.StopThanatosMaxMortalityFx()
	game.StopAnimation({ Name = "ThanatosMaxMortalityFx", DestinationId = game.CurrentRun.Hero.ObjectId})
end

modutil.mod.Path.Wrap("ShowDaggerUI", function (base, args)
	base(args)

	if game.HeroHasTrait("DaggerBlockAspect") then
		return
	end

	args = args or {}
	if not game.ShowingCombatUI  and not args.Force then
		return
	end
	if not game.HeroHasTrait("DaggerBlockAspect_Secondary") then
		return
	end

	if game.ScreenAnchors.DaggerUI ~= nil then
		game.SetAlpha({ Ids = { game.ScreenAnchors.DaggerUI, game.ScreenAnchors.DaggerUIChargeAmount }, Duration = args.FadeDuration or game.HUDScreen.FadeInDuration, Fraction = args.Fraction or game.ConfigOptionCache.HUDOpacity })
		return
	end
	if game.ScreenAnchors.DaggerUIChargeAmount then
		game.Destroy({ Id = game.ScreenAnchors.DaggerUIChargeAmount })
	end

	game.ScreenAnchors.DaggerUI = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = "Combat_Menu_TraitTray_Overlay_Additive", X = game.HUDScreen.AmmoX + 150 , Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset })
	game.ScreenAnchors.DaggerUIChargeAmount = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = game.HUDScreen.ComponentData.DefaultGroup, X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset })

	local trait = game.GetHeroTrait("DaggerBlockAspect_Secondary")
	local totalTime = trait.OnWeaponChargeFunctions.FunctionArgs.Cooldown

	if not game.CheckCooldownNoTrigger("DaggerBlockShield", totalTime) and game.SessionState.GlobalCooldowns.DaggerBlockShield then
		local remainingTime = totalTime - ( game._worldTime - game.SessionState.GlobalCooldowns.DaggerBlockShield)			
		game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.DaggerUIChargeAmount, PlaySpeed = game.ScreenData.HUD.ReloadTimerFrames / totalTime })
		game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.DaggerUIChargeAmount, StartFrameFraction = 1 - remainingTime / totalTime })
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.DaggerUIChargeAmount, Fraction = 1 })
	else
		game.SetAnimation({ Name = "StaffReloadTimerReady",SuppressSounds = true, DestinationId = game.ScreenAnchors.DaggerUI })
		game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.DaggerUIChargeAmount})
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.DaggerUIChargeAmount, Fraction = 1, Instant = true })
	end
	game.SetAlpha({ Id = game.ScreenAnchors.DaggerUI, Duration = 0, Fraction = 0 })
	game.SetAlpha({ Id = game.ScreenAnchors.DaggerUI, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
	game.SetAlpha({ Id = game.ScreenAnchors.DaggerUIChargeAmount, Duration = 0, Fraction = 0 })
	game.SetAlpha({ Id = game.ScreenAnchors.DaggerUIChargeAmount, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
end)

modutil.mod.Path.Wrap("ShowLobUI", function (base)
	base()
	if (not game.HeroHasTrait("LobImpulseAspect_Secondary") and not game.HeroHasTrait("LobGunAspect_Secondary")) or not game.ShowingCombatUI then
		return
	end

	if game.ScreenAnchors.LobUI_Secondary ~= nil then
		return
	end
	game.ScreenAnchors.LobUI_Secondary = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = "Combat_Menu_TraitTray_Overlay_Additive", X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset })
	game.ScreenAnchors.LobUIChargeAmount_Secondary = game.CreateScreenObstacle({ Name = "BlankObstacle", Group = game.HUDScreen.ComponentData.DefaultGroup, X = game.HUDScreen.AmmoX + 150, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset })
	game.SetAnimation({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.LobUIChargeAmount_Secondary })
	if game.HeroHasTrait("LobImpulseAspect_Secondary") then
		local trait = game.GetHeroTrait("LobImpulseAspect_Secondary")
		local currentCharge = trait.Charge
		local maxCharge = trait.OnEnemyDamagedAction.Args.MaxCharge
		local currentChargeText = game.round( currentCharge, 1)
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.LobUIChargeAmount_Secondary, Fraction = currentCharge/ maxCharge, Instant = true })

		if trait.Charge >= trait.OnEnemyDamagedAction.Args.MaxCharge then
			game.SetAnimation({ Name = "StaffReloadTimerReady", SuppressSounds = true, DestinationId = game.ScreenAnchors.LobUI_Secondary })
		end
	elseif game.HeroHasTrait("LobGunAspect_Secondary") then
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.LobUIChargeAmount_Secondary, Fraction = 0, Instant = true })
	end
	game.SetAlpha({ Id = game.ScreenAnchors.LobUI_Secondary, Duration = 0, Fraction = 0 })
	game.SetAlpha({ Id = game.ScreenAnchors.LobUI_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
	game.SetAlpha({ Id = game.ScreenAnchors.LobUIChargeAmount_Secondary, Duration = 0, Fraction = 0 })
	game.SetAlpha({ Id = game.ScreenAnchors.LobUIChargeAmount_Secondary, Duration = game.HUDScreen.FadeInDuration, Fraction = game.ConfigOptionCache.HUDOpacity })
end)

modutil.mod.Path.Wrap("UpdateLobUI", function (base, trait)
	base(trait)
	if not trait then
		return
	end
	if game.HeroHasTrait("LobImpulseAspect_Secondary") then
		local currentCharge = trait.Charge
		local maxCharge = trait.OnEnemyDamagedAction.Args.MaxCharge
		game.SetAnimationFrameTarget({ Name = "StaffReloadTimer", DestinationId = game.ScreenAnchors.LobUIChargeAmount_Secondary, Fraction = currentCharge/ maxCharge, Instant = true })
	end
end)

modutil.mod.Path.Wrap("HideLobUI", function (base, args)
	base(args)
	if game.ScreenAnchors.LobUI_Secondary == nil then
		return
	end
	args = args or {}
	local ids = { game.ScreenAnchors.LobUI_Secondary, game.ScreenAnchors.LobUIChargeAmount_Secondary }
	game.SetAlpha({ Ids = ids, Duration = args.FadeDuration or game.HUDScreen.FadeOutDuration, Fraction = 0.0 })
	game.ScreenAnchors.LobUI_Secondary = nil
	game.ScreenAnchors.LobUIChargeAmount_Secondary = nil
	game.wait( game.HUDScreen.FadeOutDuration )
	game.Destroy({ Ids = ids })
end)

game.OnWeaponChargeCanceled{ "WeaponAxeSpin",
	function( triggerArgs )
		if game.MapState.DaggerBlockShieldActive then
			game.MapState.DaggerBlockShieldActive = false
			game.SetThingProperty({ Property = "AllowDodge", Value = true, DestinationId = game.CurrentRun.Hero.ObjectId, DataValue = false })
			game.SetPlayerInterruptible("DaggerBlock")
			local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
			local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
			if chargeFunctionArgs.Vfx then
				game.StopAnimation({ Name = chargeFunctionArgs.Vfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
			if chargeFunctionArgs.BackVfx then
				game.StopAnimation({ Name = chargeFunctionArgs.BackVfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
		end
	end
}

game.OnWeaponChargeCanceled{ "WeaponTorch",
	function( triggerArgs )
		if game.MapState.DaggerBlockShieldActive then
			game.MapState.DaggerBlockShieldActive = false
			game.SetThingProperty({ Property = "AllowDodge", Value = true, DestinationId = game.CurrentRun.Hero.ObjectId, DataValue = false })
			game.SetPlayerInterruptible("DaggerBlock")
			local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
			local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
			if chargeFunctionArgs.Vfx then
				game.StopAnimation({ Name = chargeFunctionArgs.Vfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
			if chargeFunctionArgs.BackVfx then
				game.StopAnimation({ Name = chargeFunctionArgs.BackVfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
		end
	end
}

game.OnWeaponChargeCanceled{ "WeaponStaffSwing5",
	function( triggerArgs )
		if game.MapState.DaggerBlockShieldActive then
			game.MapState.DaggerBlockShieldActive = false
			game.SetThingProperty({ Property = "AllowDodge", Value = true, DestinationId = game.CurrentRun.Hero.ObjectId, DataValue = false })
			game.SetPlayerInterruptible("DaggerBlock")
			local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
			local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
			if chargeFunctionArgs.Vfx then
				game.StopAnimation({ Name = chargeFunctionArgs.Vfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
			if chargeFunctionArgs.BackVfx then
				game.StopAnimation({ Name = chargeFunctionArgs.BackVfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
		end
	end
}

game.OnWeaponChargeCanceled{ "WeaponSuitCharged",
	function( triggerArgs )
		if game.MapState.DaggerBlockShieldActive then
			game.MapState.DaggerBlockShieldActive = false
			game.SetThingProperty({ Property = "AllowDodge", Value = true, DestinationId = game.CurrentRun.Hero.ObjectId, DataValue = false })
			game.SetPlayerInterruptible("DaggerBlock")
			local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
			local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
			if chargeFunctionArgs.Vfx then
				game.StopAnimation({ Name = chargeFunctionArgs.Vfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
			if chargeFunctionArgs.BackVfx then
				game.StopAnimation({ Name = chargeFunctionArgs.BackVfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
		end
	end
}

game.OnWeaponChargeCanceled{ "WeaponLob",
	function( triggerArgs )
		if game.MapState.DaggerBlockShieldActive then
			game.MapState.DaggerBlockShieldActive = false
			game.SetThingProperty({ Property = "AllowDodge", Value = true, DestinationId = game.CurrentRun.Hero.ObjectId, DataValue = false })
			game.SetPlayerInterruptible("DaggerBlock")
			local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
			local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
			if chargeFunctionArgs.Vfx then
				game.StopAnimation({ Name = chargeFunctionArgs.Vfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
			if chargeFunctionArgs.BackVfx then
				game.StopAnimation({ Name = chargeFunctionArgs.BackVfx, DestinationId = game.CurrentRun.Hero.ObjectId })
			end
		end
	end
}

if game.TraitData.LobCloseAttackAspect.OnEnemyDamagedAction then
	local lobTraitData = game.TraitData.LobCloseAttackAspect
	lobTraitData.OnEnemyDamagedAction.ValidWeapons =
	{
		"WeaponLobSpecial", "WeaponStaffBall", "WeaponDaggerThrow", "WeaponTorchSpecial", "WeaponAxeSpecial", "WeaponSuitRanged", "WeaponSprintEx"
	}
	lobTraitData.OnEnemyDamagedAction.FirstHitOnly = nil
	lobTraitData.OnEnemyDamagedAction.Args = lobTraitData.OnEnemyDamagedAction.Args or {}
	lobTraitData.OnEnemyDamagedAction.Args.FirstHitOnly = true
	lobTraitData.OnEnemyDamagedAction.Args.MultihitWeaponWhitelist = {
		"WeaponTorchSpecial",
		"WeaponDaggerThrow"
	}
end

modutil.mod.Path.Wrap("CheckLobDetonate", function (base, victim, functionArgs, triggerArgs)
	if ( not game.ProjectileHasUnitHit( triggerArgs.ProjectileId, _PLUGIN.guid .. "CheckLobDetonate") or
		(triggerArgs.SourceWeapon == nil or (functionArgs.MultihitWeaponWhitelistLookup and functionArgs.MultihitWeaponWhitelistLookup[triggerArgs.SourceWeapon]))) then
			game.ProjectileRecordUnitHit( triggerArgs.ProjectileId, _PLUGIN.guid .. "CheckLobDetonate" )
			base(victim, functionArgs, triggerArgs)
	end
end)

game.WeaponData.WeaponBlink.OnFiredFunctionNames = game.WeaponData.WeaponBlink.OnFiredFunctionNames or {}

table.insert(game.WeaponData.WeaponBlink.OnFiredFunctionNames, _PLUGIN.guid .. "." .. "RecordBlinkCharge")

function mod.RecordBlinkCharge(unit, weaponData, args, triggerArgs)
	if game.CurrentRun.Hero.Weapons["WeaponLob"] and not game.CurrentRun.Hero.Weapons["WeaponLobSpecial"] then
		local ammoPacks  = game.GetIdsByType({ Name = "LobAmmoPack"})
		game.SetObstacleProperty({ Property = "Magnetism", Value = game.WeaponData.WeaponLobSpecial.MagnetismMultiplier, DestinationIds = ammoPacks, ValueChangeType = "Multiply" })
		game.SessionMapState.MagnetismMultiplier = game.WeaponData.WeaponLobSpecial.MagnetismMultiplier
	end
end

game.OnBlinkFinished{ "WeaponBlink", function (triggerArgs)
	if game.CurrentRun.Hero.Weapons["WeaponLob"] and not game.CurrentRun.Hero.Weapons["WeaponLobSpecial"] and game.SessionMapState.MagnetismMultiplier then
		for id, data in pairs( game.SessionMapState.AutoMagnetizeIds ) do
			data.MagnetismMultiplier = game.WeaponData.WeaponLobSpecial.MagnetismMultiplier
		end

		local playerMagnetism = game.SessionMapState.MagnetismMultiplier * game.GetBaseDataValue({ Type = "Obstacle", Name = "LobAmmoPack", Property = "Magnetism"})
		local ammoPacks  = game.GetIdsByType({ Name = "LobAmmoPack"})
		for _, ammoId in pairs( ammoPacks ) do
			if game.GetDistance ({ Id = ammoId, DestinationId = game.CurrentRun.Hero.ObjectId }) >= playerMagnetism then
				game.SetObstacleProperty({ Property = "Magnetism", Value = 1/game.SessionMapState.MagnetismMultiplier, DestinationId = ammoId, ValueChangeType = "Multiply" })
			end
		end
		game.SessionMapState.MagnetismMultiplier = nil
	end
end}

modutil.mod.Path.Wrap("HandleGunBehavior", function (base, weaponData, functionArgs, triggerArgs)
	base(weaponData, functionArgs, triggerArgs)
	if game.IsExWeapon( weaponData.Name, { Combat = true }, triggerArgs )  then
		local chargeStages = game.GetWeaponChargeStages( weaponData )
		local weaponCharge = (game.MapState.WeaponCharge or {})[weaponData.Name] or 1
		if ( #chargeStages <= weaponCharge and game.Contains( {"WeaponStaffBall", "WeaponDaggerThrow", "WeaponTorchSpecial", "WeaponAxeSpecial", "WeaponAxeSpecialSwing", "WeaponSprintEx"}, weaponData.Name ) )
			or ( weaponData.Name == "WeaponSuitRanged" and game.GetWeaponProperty({ WeaponName = weaponData.Name, Id = game.CurrentRun.Hero.ObjectId, Property = "MaxChargeStageCache", DataValue = false}) )
			or ( #chargeStages <= weaponCharge and weaponData.Name == "WeaponSuitRanged" and (game.HeroHasTrait("SuitComboAspect_Secondary") or game.HeroHasTrait("SuitComboAspect")) )
		then
			local dataProperties = game.MergeTables(game.EffectData[functionArgs.EffectName].DataProperties, functionArgs.EffectData)
			dataProperties.Duration = dataProperties.Duration + game.GetTotalHeroTraitValue("OverheatDurationIncrease")
			game.ApplyEffect({ DestinationId = game.CurrentRun.Hero.ObjectId, Id = game.CurrentRun.Hero.ObjectId, EffectName = functionArgs.EffectName, DataProperties = dataProperties })
		end
	end
end)

modutil.mod.Path.Wrap("BlockLaunchMissile", function (base, blocker, args, triggerArgs)
	if not game.CurrentRun.Hero.Weapons["WeaponSuitRanged"] then
		if not blocker or not blocker.ObjectId then
			return
		end
		if triggerArgs.WeaponName == "WeaponSuitCharged" and not game.CheckCountInWindow( "SuitRetaliate", args.Window, args.Count + 1) and game.CheckCooldown("SuitRetaliate"..blocker.ObjectId, args.PerEnemyCooldown ) then
			local projectileName = "ProjectileSuitRangedGuided"
			local weaponName = "WeaponSuitRanged"
			local projectileCount = args.ProjectileCount or 5
			local derivedValues = game.GetDerivedPropertyChangeValues({
				ProjectileName = projectileName,
				WeaponName = weaponName ,
				Type = "Projectile",
				MatchProjectileName = true,
			})

			local enemyId = nil
			local weaponData = game.GetWeaponData( game.CurrentRun.Hero, "WeaponSuitRanged" )

			for i=1, projectileCount do
				enemyId = game.GetClosest({
					Id = game.CurrentRun.Hero.ObjectId,
					DestinationName = "EnemyTeam",
					IgnoreInvulnerable = true,
					IgnoreHomingIneligible = true,
					IgnoreSelf = true,
					ExcludeId = game.SessionMapState.ExistingMissileTargetId,
					Distance = weaponData.Range,
					YScale = weaponData.SeekScaleY,
					Arc = weaponData.UnguidedSeekAngle,
					Angle = game.GetAngle({ Id = game.CurrentRun.Hero.ObjectId }),
				})
				if enemyId == 0 then
					enemyId = game.SessionMapState.ExistingMissileTargetId
				end
				game.SessionMapState.ExistingMissileTargetId = enemyId

				local projectile = game.CreateProjectileFromUnit({ WeaponName = game.WeaponData["WeaponSuit"].SecondaryWeapon, Name = projectileName,
					DestinationId = game.CurrentRun.Hero.ObjectId, TargetIdOverride = enemyId, Id = game.CurrentRun.Hero.ObjectId, FireFromTarget = true,
					Duration = 0.5, EaseOut = 1, DataProperties = derivedValues.PropertyChanges, ThingProperties = derivedValues.ThingPropertyChanges,
					Angle = game.GetAngle({ Id = game.CurrentRun.Hero.ObjectId }) + game.RandomFloat(-120, 120), PerfectCharge = triggerArgs.PerfectCharge
				})
				game.SessionMapState.InvalidSplitIds[projectile] = true
				game.wait(0.05)
			end
		end
	end
	return base(blocker, args, triggerArgs)
end)

modutil.mod.Path.Wrap("FireDaggerSpecial", function (base, weaponData, traitArgs, triggerArgs)
	if game.CurrentRun.Hero.Weapons.WeaponDagger and not game.CurrentRun.Hero.Weapons.WeaponDaggerThrow then
		local weaponProjectileMap = {
			WeaponStaffBall = "ProjectileStaffBall",
			WeaponTorchSpecial = "ProjectileTorchOrbit",
			WeaponAxeSpecial = "ProjectileAxeSpecial",
			WeaponSuitRanged = "ProjectileSuitRangedUnguided",
			WeaponLobSpecial = "ProjectileThrowCharged",
			WeaponDaggerThrow = "ProjectileDaggerThrow",
		}
		if game.HeroHasTrait("LobGunAspect_Secondary") then
			weaponProjectileMap.WeaponLobSpecial = "ProjectileLobSpecialBounce"
		end
		local secondWeapon = game.WeaponData["WeaponDagger"].SecondaryWeapon
		local chosenProjectile = weaponProjectileMap[secondWeapon]
		if secondWeapon == "WeaponSuitRanged" and game.HeroHasTrait("SuitComboAspect_Secondary") then
			chosenProjectile = "ProjectileSuitGrenade"
			if game.HeroHasTrait("SuitComboForwardRocketTrait") then
				chosenProjectile = "ProjectileSuitGrenadeStraight"
			end
		end
		local startAngle = game.GetAngle({ Id = game.CurrentRun.Hero.ObjectId })

		local propertyWeapon = secondWeapon
		if chosenProjectile == "ProjectileDaggerThrow" then
			propertyWeapon = "WeaponDaggerThrow"
		end
		local derivedValues = game.GetDerivedPropertyChangeValues({
			ProjectileName = chosenProjectile,
			WeaponName = propertyWeapon,
			Type = "Projectile",
		})

		if chosenProjectile == "ProjectileThrowCharged" then
			derivedValues = game.GetDerivedPropertyChangeValues({
				ProjectileName = chosenProjectile,
				WeaponName = propertyWeapon,
				Type = "Projectile",
				MatchProjectileName = true
			})
			chosenProjectile = "WeaponFusion_Pan_ProjectileThrow"
			if not game.HeroHasTrait("DaggerHomingThrowAspect") then
				derivedValues.PropertyChanges.RequireTargetsHaveEffect = "null"
				derivedValues.PropertyChanges.MaxAdjustRate = 0
			end
		end

		if chosenProjectile == "ProjectileAxeSpecial" and secondWeapon == "WeaponAxeSpecial" and not derivedValues.PropertyChanges.StartFx then
			derivedValues.PropertyChanges.StartFx = "AxeSwipeUpper"
		end
		local disableEffects = nil
		if chosenProjectile == "ProjectileTorchOrbit" and game.HeroHasTrait("TorchAutofireAspect_Secondary") then
			disableEffects = true
		end

		local spread = traitArgs.Spread
		if chosenProjectile == "ProjectileTorchOrbit" then
			spread = 240
		elseif chosenProjectile == "ProjectileAxeSpecial" then
			spread = 90
		end

		if chosenProjectile == "ProjectileLobSpecialBounce" then
			derivedValues.PropertyChanges.MaxAdjustRate = 1
		end

		for i=1, traitArgs.Projectiles do
			local projectileId = game.CreateProjectileFromUnit({ WeaponName = secondWeapon, Name = chosenProjectile, Id = game.CurrentRun.Hero.ObjectId, DisableEffects = disableEffects,
				Angle = startAngle - spread/2 + (i - 1) * spread/(traitArgs.Projectiles - 1 ), DataProperties = derivedValues.PropertyChanges, ThingProperties = derivedValues.ThingPropertyChanges })
		end
	else
		base(weaponData, traitArgs, triggerArgs)
	end
end)

modutil.mod.Path.Wrap("CheckDaggerCritCharges", function (base, weaponData, functionArgs, triggerArgs)
	if game.HeroHasTrait("TorchAutofireAspect") or weaponData.Name == "WeaponAxeSpin" or game.HeroHasTrait("StaffRaiseDeadAspect") then
		return
	end
	return base(weaponData, functionArgs, triggerArgs)
end)

modutil.mod.Path.Wrap("CalculateCritChance", function (base, attacker, victim, weaponData, triggerArgs)
	local critChance = { CritChance = base(attacker, victim, weaponData, triggerArgs) }
	if attacker ~= nil and attacker.OutgoingCritModifiers ~= nil and ( not weaponData or not weaponData.IgnoreOutgoingCritModifiers ) then
		for i, modifierData in ipairs( attacker.OutgoingCritModifiers ) do
			local validProjectile = modifierData.ValidProjectilesLookup == nil or ( triggerArgs.SourceProjectile and modifierData.ValidProjectilesLookup[ triggerArgs.SourceProjectile ] ~= nil and triggerArgs.EffectName == nil )
			local validWeapon = modifierData.ValidWeaponsLookup == nil or ( modifierData.ValidWeaponsLookup[ triggerArgs.SourceWeapon ] ~= nil and triggerArgs.EffectName == nil )
			if validWeapon and validProjectile then
				if attacker == game.CurrentRun.Hero then
					if modifierData.ValidVolleyChance and game.MapState[_PLUGIN.guid .. "CritVolleys"] and game.MapState[_PLUGIN.guid .. "CritVolleys"][triggerArgs.SourceWeapon] and triggerArgs.ProjectileId and game.MapState[_PLUGIN.guid .. "CritVolleys"][triggerArgs.SourceWeapon][triggerArgs.ProjectileId] then
						game.addCritMultiplier( modifierData, modifierData.ValidVolleyChance, critChance )
					end
				end
			end
		end
	end
	return critChance.CritChance
end)

function mod.CheckDaggerCritChargesProjectile(triggerArgs, functionArgs)
	local weaponName = triggerArgs.WeaponName
	local projectileName = triggerArgs.name
	if not (weaponName == "WeaponTorch") or game.HeroHasTrait("TorchAutofireAspect") then
		print("passed weapon/aspect check")
		if game.MapState.DaggerCharges and (game.MapState.DaggerCharges >= 1) then
			print("passed daggerchanrges count check")
			game.MapState[_PLUGIN.guid .. "CritVolleys"] = game.MapState[_PLUGIN.guid .. "CritVolleys"] or {}
			game.MapState[_PLUGIN.guid .. "CritVolleys"][weaponName] = game.MapState[_PLUGIN.guid .. "CritVolleys"][weaponName] or {}

			game.IncrementTableValue(game.MapState[_PLUGIN.guid .. "CritVolleys"][weaponName], triggerArgs.ProjectileId, 1)
			local numProjectiles = 1

			game.MapState.DaggerCharges = game.MapState.DaggerCharges - numProjectiles

			for k,v in ipairs( game.SessionMapState.DaggerCritTicks ) do
				if k > game.MapState.DaggerCharges then
					game.RemoveArtemisDaggerTick( k )
				end
			end

			if game.MapState.DaggerCharges <= 0 then
				local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
				local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
				game.thread( game.DaggerBlockClearedPresentation, chargeFunctionArgs )
				game.MapState.DaggerCharges = 0
			end
		end
	end
end

function mod.CheckMultihitProjectileDaggerCrit(victim, functionArgs, triggerArgs)
	local weaponName = triggerArgs.SourceWeapon
	local projectileName = triggerArgs.SourceProjectile
	game.MapState[_PLUGIN.guid .. "CritVolleys"] = game.MapState[_PLUGIN.guid .. "CritVolleys"] or {}
	if (not (weaponName == "WeaponAxeSpin") or game.HeroHasTrait("AxeFreeSpinTrait")) and game.CheckCooldown(_PLUGIN.guid .. "FreeSpinCrit" .. projectileName, 0.15) then
		if game.MapState.DaggerCharges and game.MapState.DaggerCharges >= 1 and game.MapState[_PLUGIN.guid .. "CritVolleys"][weaponName] and game.MapState[_PLUGIN.guid .. "CritVolleys"][weaponName][triggerArgs.ProjectileId] then
			game.MapState.DaggerCharges = game.MapState.DaggerCharges - 1
			for k,v in ipairs( game.SessionMapState.DaggerCritTicks ) do
				if k > game.MapState.DaggerCharges then
					game.RemoveArtemisDaggerTick( k )
				end
			end
			if game.MapState.DaggerCharges <= 0 then
				local traitData = game.GetHeroTrait("DaggerBlockAspect_Secondary")
				local chargeFunctionArgs = traitData.OnWeaponChargeFunctions.FunctionArgs
				game.thread( game.DaggerBlockClearedPresentation, chargeFunctionArgs )
				game.MapState.DaggerCharges = 0
			end
			if game.MapState.DaggerCharges <= 0 then
				game.wait(0.1)
				game.MapState[_PLUGIN.guid .. "CritVolleys"][weaponName] = {}
				local staffWeapons = {"WeaponStaffSwing5", "WeaponStaffSwing", "WeaponStaffSwingDash"}
				if game.Contains(staffWeapons, weaponName) then
					for index, value in ipairs(staffWeapons) do
						game.MapState[_PLUGIN.guid .. "CritVolleys"][value] = {}
					end
				end
			end
		end
	end
end

function mod.CheckSelfBuffBlast(victim, functionArgs, triggerArgs)
	local location = game.GetLocation({Id = game.CurrentRun.Hero.ObjectId})
	game.wait(0.15)
	if game.CheckCooldown("OnEnemyDamagedSelfBuff", functionArgs.Cooldown) then
		local effectName = functionArgs.EffectName
		local dataProperties = game.MergeTables(game.EffectData[effectName].DataProperties, functionArgs.DataProperties)
		game.ApplyEffect( { DestinationId = game.CurrentRun.Hero.ObjectId, Id = game.CurrentRun.Hero.ObjectId, EffectName = effectName, DataProperties = dataProperties } )
		local currLocation = game.GetLocation({Id = game.CurrentRun.Hero.ObjectId})
		local newLocation =
		{
			X = 2*currLocation.X - location.X,
			Y = 2*currLocation.Y - location.Y
		}
		local ropeTargetId = game.SpawnObstacle({ Name = "InvisibleTarget", LocationX = newLocation.X, LocationY = newLocation.Y})
		game.CreateAnimationsBetween({
			Animation = _PLUGIN.guid .. "SelfBuffRope", Id = victim.ObjectId, DestinationId = ropeTargetId,
			Stretch = true, UseZLocation = false})
		game.wait(0.15)
		game.Destroy({Id = ropeTargetId})
	end
end

function mod.CheckSelfBuffBlastSkull(triggerArgs, functionArgs)
	if game.CheckCooldown("OnEnemyDamagedSelfBuff", functionArgs.Cooldown) and not game.HeroHasTrait("LobGunAspect_Secondary") then
		local effectName = functionArgs.EffectName
		local dataProperties = game.MergeTables(game.EffectData[effectName].DataProperties, functionArgs.DataProperties)
		game.ApplyEffect( { DestinationId = game.CurrentRun.Hero.ObjectId, Id = game.CurrentRun.Hero.ObjectId, EffectName = effectName, DataProperties = dataProperties } )
	end
	if game.HeroHasTrait("LobGunAspect_Secondary") then
		game.SessionMapState[_PLUGIN.guid .. "SkullOriginationMap"] = game.SessionMapState[_PLUGIN.guid .. "SkullOriginationMap"] or {}
		game.SessionMapState[_PLUGIN.guid .. "SkullOriginationMap"][triggerArgs.ProjectileId] = game.GetLocation({Id = triggerArgs.ProjectileId, IsProjectile = true})
	end
end

local function pointInRect(createLocation, deathLocation, width, heroLocation)
    local x1, y1 = createLocation.X, createLocation.Y
    local x2, y2 = deathLocation.X, deathLocation.Y
    local x, y = heroLocation.X, heroLocation.Y

    local dx, dy = x2 - x1, y2 - y1
    local length = math.sqrt(dx*dx + dy*dy)

    local unit_x, unit_y = dx / length, dy / length

    x, y = x - x1, y - y1
    local length_projection = x * unit_x + y * unit_y
    local width_projection  = -x * unit_y + y * unit_x

    return length_projection >= 0 and length_projection <= length and width_projection >= -width/2 and width_projection <= width/2
end

modutil.mod.Path.Wrap("CheckSelfBuffBlast", function (base, triggerArgs, functionArgs)
	if triggerArgs.name == "ProjectileThrowCharged" and game.SessionMapState[_PLUGIN.guid .. "SkullOriginationMap"] and game.SessionMapState[_PLUGIN.guid .. "SkullOriginationMap"][triggerArgs.ProjectileId] then
		local deathLocation = game.GetLocation({Id = triggerArgs.ProjectileId, IsProjectile = true})
		local createLocation = game.SessionMapState[_PLUGIN.guid .. "SkullOriginationMap"][triggerArgs.ProjectileId]
		local heroLocation = game.GetLocation({Id = game.CurrentRun.Hero.ObjectId})
		local width = 400
		if pointInRect(createLocation, deathLocation, width, heroLocation) then
			if game.CheckCooldown("OnEnemyDamagedSelfBuff", functionArgs.Cooldown) then
				local effectName = functionArgs.EffectName
				local dataProperties = game.MergeTables(game.EffectData[effectName].DataProperties, functionArgs.DataProperties)
				game.ApplyEffect( { DestinationId = game.CurrentRun.Hero.ObjectId, Id = game.CurrentRun.Hero.ObjectId, EffectName = effectName, DataProperties = dataProperties } )
			end
		end
	else
		return base( triggerArgs, functionArgs)
	end
end)

modutil.mod.Path.Wrap("MarkDaggerTarget", function (base, triggerArgs, weaponData, args)
	if game.SessionMapState.BlockStagedCharge[weaponData.Name] then
		return
	end
	return base(triggerArgs, weaponData, args)
end)

function mod.RemoveWeaponAmmoFire(triggerArgs)
	if (game.HeroHasTrait("LobGunAspect") or not game.CurrentRun.Hero.Weapons["WeaponLob"]) and triggerArgs.WeaponName and triggerArgs.ProjectileVolley and triggerArgs.ProjectileVolley > 0 then
		game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"] = game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"] or {}
		game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][triggerArgs.WeaponName] = game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][triggerArgs.WeaponName] or {}
		game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][triggerArgs.WeaponName][triggerArgs.ProjectileVolley] = nil
		return
	end
	if game.HeroHasTrait("TorchAutofireAspect") and triggerArgs.ProjectileId and triggerArgs.ProjectileId > 0 then
		game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] = game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] or 0
		game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"] = game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"] or {}
		game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"][triggerArgs.ProjectileId] = nil
		return
	end
	return game.RemoveWeaponAmmoFire(triggerArgs)
end

function mod.CheckWeaponAmmoFire( weaponData, functionArgs, triggerArgs )
	if game.HeroHasTrait("LobGunAspect") or not game.CurrentRun.Hero.Weapons["WeaponLob"] and triggerArgs.ProjectileVolley and triggerArgs.ProjectileVolley > 0 then
		game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] = game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] or 0
		game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"] = game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"] or {}
		game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][weaponData.Name] = game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][weaponData.Name] or {}
		game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][weaponData.Name][triggerArgs.ProjectileVolley] = game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"]
		game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] = (game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] + 1) % 4
		mod.UpdateAmmoPowerAnimation()
		return
	end
	return game.CheckWeaponAmmoFire( weaponData, functionArgs, triggerArgs )
end

function mod.GetPrimaryWeaponFromSecondary(secondary)
	for weaponName, weaponData in pairs(game.WeaponData) do
		if weaponData.SecondaryWeapon == secondary then
			return weaponName
		end
	end
end

function mod.CheckLobDetonate(victim, functionArgs, triggerArgs)

	if game.CurrentRun.Hero.Weapons.WeaponLob and not game.HeroHasTrait("LobGunAspect") and (triggerArgs.SourceProjectile == "ProjectileThrowBlink" or triggerArgs.SourceProjectile == "ProjectileThrowCharged") then
		return game.RunWeaponMethod({ Id = game.CurrentRun.Hero.ObjectId, Weapon = "WeaponLob", Method = "ArmProjectiles" })
	end

	local passesHitCheck = functionArgs.FirstHitOnly == nil or (functionArgs.FirstHitOnly and not game.ProjectileHasUnitHit( triggerArgs.ProjectileId, _PLUGIN.guid .. "CheckLobDetonate" ))

	if triggerArgs.SourceProjectile ~= nil and functionArgs.MultihitProjectileWhitelistLookup and functionArgs.MultihitProjectileWhitelistLookup[triggerArgs.SourceProjectile] and functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile] then
		local conditions = functionArgs.MultihitProjectileConditions[triggerArgs.SourceProjectile]
		passesHitCheck = true
		if conditions.Cooldown and not game.CheckCooldown( _PLUGIN.guid .. "CheckLobDetonate", conditions.Cooldown ) then
			passesHitCheck = false
		end
	end
	if passesHitCheck then
		game.ProjectileRecordUnitHit( triggerArgs.ProjectileId, _PLUGIN.guid .. "CheckLobDetonate")
		game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] = game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] or 0
		game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildupBlockList"] = game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildupBlockList"] or {}
		local lobSpecialProjectiles = game.ToLookup{
			"ProjectileThrowBlink",
			"ProjectileThrowCharged",
			"ProjectileLobSpecialBounce",
			"ProjectileLobGunRift"
		}
		if lobSpecialProjectiles[triggerArgs.SourceProjectile] then
			if game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] > 0 then
				local projectileName = "ProjectileLob"
				local numProjectiles = game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"]
				game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] = 0
				local derivedValues = game.GetDerivedPropertyChangeValues({
					ProjectileName = projectileName,
					WeaponName = "WeaponLob",
					Type = "Projectile",
				})
				derivedValues.PropertyChanges.Fuse = 0
				derivedValues.PropertyChanges.Range = 0
				local weaponName = mod.GetPrimaryWeaponFromSecondary("WeaponLobSpecial")
				for i = 1, numProjectiles do
					local id = game.CreateProjectileFromUnit({WeaponName = weaponName, Name = projectileName, Id = game.CurrentRun.Hero.ObjectId, DataProperties = derivedValues.PropertyChanges, ThingProperties = derivedValues.ThingPropertyChanges})
					game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildupBlockList"][id] = true
				end
			end
			mod.UpdateMaliceUI()
		elseif not game.IsExWeapon( triggerArgs.SourceWeapon, { Combat = true }, triggerArgs ) and not game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildupBlockList"][triggerArgs.ProjectileId] then
			game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] = math.min(game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] + 1, 4)
			mod.UpdateMaliceUI()
		end
	end
end

function mod.ShowMaliceUI(args)
	if not game.HeroHasTrait("LobCloseAttackAspect_Secondary") or (game.CurrentRun.Hero.Weapons.WeaponLob and not game.HasHeroTraitValue( "UnlimitedAmmo" )) then
		return
	end
	if game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"] then
		game.SetAlpha({ Id = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"], Duration = args.FadeDuration or game.HUDScreen.FadeInDuration, Fraction = args.Fraction or game.ConfigOptionCache.HUDOpacity })
		return
	end
	game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"] = game.CreateScreenObstacle({ Name = "BlankObstacle",
		Group = game.HUDScreen.ComponentData.DefaultGroup, X = game.HUDScreen.AmmoX + 120, Y = game.ScreenHeight - game.HUDScreen.AmmoBottomOffset,
		Animation = "StaffWeapon_Uncharged",
		Scale = 1.1,
		Alpha = 0.0,
	})
	game.CreateTextBox({
		Id = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"],
		OffsetX = 24, OffsetY = -2,
		Font = "NumericP22UndergroundSCHeavy", FontSize = 24,
		ShadowRed = 0.1, ShadowBlue = 0.1, ShadowGreen = 0.1,
		OutlineColor = {0.113, 0.113, 0.113, 1}, OutlineThickness = 1,
		ShadowAlpha = 1.0, ShadowBlur = 0, ShadowOffsetY = 2, ShadowOffsetX = 0,
		Justification = "Left",
	})

	game.thread(mod.UpdateMaliceUI)
	game.SetAlpha({ Id = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"], Duration = args.FadeDuration or game.HUDScreen.FadeInDuration, Fraction = args.Fraction or game.ConfigOptionCache.HUDOpacity })
end

function mod.UpdateMaliceUI()
	if game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"] == nil or game.CurrentRun.Hero == nil then
		return
	end
	local ammoData =
	{
		Current = game.SessionMapState[_PLUGIN.guid .. "LobCloseBuildup"] or 0,
		Maximum = 4
	}

	if ammoData.Current == ammoData.Maximum then
		game.SetAnimation({Name = "WeaponFusion_MaliceFullyCharged", DestinationId = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"]})
	elseif ammoData.Current == 0 then
		game.SetAnimation({Name = "StaffWeapon_Uncharged", DestinationId = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"]})
	else
		game.SetAnimation({Name = "StaffWeapon_Charged", DestinationId = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"]})
	end

	game.PulseText({ ScreenAnchorReference = _PLUGIN.guid .. "MaliceIndicatorUI", ScaleTarget = 1.04, ScaleDuration = 0.05, HoldDuration = 0.05, PulseBias = 0.02})
	game.ModifyTextBox({ Id = game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"], Text = "UI_AmmoText", OffsetY = -2, LuaKey = "TempTextData", LuaValue = ammoData, AutoSetDataProperties = false, })
end

function mod.HideMaliceUI(args)
	if game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"] == nil then
		return
	end
	args = args or {}

	local ids = { game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"] }
	for i, reloadId in pairs( ids ) do
		game.SetAlpha({ Id = reloadId, Duration = args.FadeDuration or game.HUDScreen.FadeOutDuration, Fraction = 0.0 })
	end
	game.ScreenAnchors[_PLUGIN.guid .. "MaliceIndicatorUI"] = nil

	game.wait( game.HUDScreen.FadeOutDuration )

	game.Destroy({ Ids = ids })
end

modutil.mod.Path.Wrap("ShowAmmoUI", function (base, args)
	mod.ShowMaliceUI(args)
	return base(args)
end)

modutil.mod.Path.Wrap("HideAmmoUI", function (base, args)
	mod.HideMaliceUI(args)
	return base(args)
end)

modutil.mod.Path.Wrap("CalculateBaseDamageAdditions", function (base, attacker, victim, triggerArgs)
	return (function (damageAddition)
		local weaponName = triggerArgs.SourceWeapon
		if game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"] and game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][weaponName]
			and game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][weaponName][triggerArgs.SourceProjectileVolley] then
				local traitData = game.GetHeroTrait("LobAmmoBoostAspect_Secondary")
				local power = traitData.WeaponFusion_BonusPower
				damageAddition = damageAddition + power * game.SessionMapState[_PLUGIN.guid .. "AmmoVolleyMap"][weaponName][triggerArgs.SourceProjectileVolley]
		end
		if game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"] and game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"][triggerArgs.ProjectileId] then
			local traitData = game.GetHeroTrait("LobAmmoBoostAspect_Secondary")
			local power = traitData.WeaponFusion_BonusPower
			damageAddition = damageAddition + power * game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"][triggerArgs.ProjectileId]
		end
		return damageAddition
	end)(base(attacker, victim, triggerArgs))
end)

function mod.LogTorchAutoFire(triggerArgs)
	if game.HeroHasTrait("TorchAutofireAspect") and triggerArgs.ProjectileId and triggerArgs.ProjectileId > 0 then
		game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] = game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] or 0
		game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"] = game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"] or {}
		game.SessionMapState[_PLUGIN.guid .. "AmmoProjectileIdMap"][triggerArgs.ProjectileId] = game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"]
		game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] = (game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] + 1) % 4
		mod.UpdateAmmoPowerAnimation()
	end
end

function mod.UpdateAmmoPowerAnimation()
	local animations = {"WeaponFusion_MorriganPip1_Cyan", "WeaponFusion_MorriganPip2_Cyan", "WeaponFusion_MorriganPip3_Cyan"}
	local animations_out = {"WeaponFusion_MorriganPip1Out_Cyan", "WeaponFusion_MorriganPip2Out_Cyan", "WeaponFusion_MorriganPip3Out_Cyan"}
	if game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"] == 0 then
		game.StopAnimation({Names = animations, DestinationId = game.CurrentRun.Hero.ObjectId})
		for index, value in ipairs(animations_out) do
			game.CreateAnimation({Name = value, DestinationId = game.CurrentRun.Hero.ObjectId})
		end
	else
		game.CreateAnimation({Name = animations[game.SessionMapState[_PLUGIN.guid .. "AmmoBoostCount"]], DestinationId = game.CurrentRun.Hero.ObjectId})
	end
end

modutil.mod.Path.Wrap("TorchSprintRecall", function (base, weaponData, functionArgs, triggerArgs)
	if game.HeroHasTrait("LobGunAspect_Secondary") and triggerArgs.name == "WeaponLobSpecial" then
		return
	end
	if game.HeroHasTrait("TorchDetonateAspect") and triggerArgs.name ~= "WeaponLobSpecial" and game.CurrentRun.Hero.Weapons.WeaponLobSpecial then
		return
	end
	if not game.HeroHasTrait("TorchDetonateAspect") and triggerArgs.name == "WeaponLobSpecial" then
		return
	end
	return base(weaponData, functionArgs, triggerArgs)
end)