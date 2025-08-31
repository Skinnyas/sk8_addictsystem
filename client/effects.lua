local ShakeIntensity = 0.0
local HealthDrainActive = false
local SpeedMultiplier = 1.0
local DamageMultiplier = 1.0

AddEventHandler('sk8_addiction:applyDrugEffect', function(drugName, effects)
    local ped = PlayerPedId()
    local drugConfig = Config.Drugs[drugName]
    
    if effects.health_boost and effects.health_boost > 0 then
        local currentHealth = GetEntityHealth(ped)
        local newHealth = math.min(currentHealth + effects.health_boost, GetEntityMaxHealth(ped))
        SetEntityHealth(ped, newHealth)
    end
    
    if effects.armor_boost and effects.armor_boost > 0 then
        local currentArmor = GetPedArmour(ped)
        local newArmor = math.min(currentArmor + effects.armor_boost, GetPlayerMaxArmour(PlayerId()))
        SetPedArmour(ped, newArmor)
    end
    
    if effects.speed_multiplier then
        SpeedMultiplier = effects.speed_multiplier
        
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                SetRunSprintMultiplierForPlayer(PlayerId(), SpeedMultiplier)
                SetSwimMultiplierForPlayer(PlayerId(), SpeedMultiplier)
                Wait(100)
            end
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
            SetSwimMultiplierForPlayer(PlayerId(), 1.0)
        end)
    end
    
    if effects.damage_multiplier then
        DamageMultiplier = effects.damage_multiplier
    end
    
    if effects.health_regen then
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                local currentHealth = GetEntityHealth(ped)
                if currentHealth < GetEntityMaxHealth(ped) and currentHealth > 0 then
                    SetEntityHealth(ped, math.min(currentHealth + 2, GetEntityMaxHealth(ped)))
                end
                Wait(5000)
            end
        end)
    end
    
    if effects.hunger_increase then
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                TriggerEvent('esx_status:add', 'hunger', 5000)
                Wait(30000)
            end
        end)
    end
    
    if effects.stress_reduction then
        TriggerEvent('esx_status:remove', 'stress', effects.stress_reduction * 1000)
    end
    
    if effects.pain_immunity then
        SetPlayerHealthRechargeMultiplier(PlayerId(), 0.0)
        
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                SetEntityProofs(ped, false, false, false, false, false, false, false, false)
                Wait(100)
            end
            SetPlayerHealthRechargeMultiplier(PlayerId(), 1.0)
        end)
    end
    
    if effects.coordination_loss then
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                SetPedMovementClipset(ped, 'MOVE_M@DRUNK@SLIGHTLYDRUNK', 1.0)
                SetPedIsDrunk(ped, true)
                Wait(1000)
            end
            ResetPedMovementClipset(ped, 1.0)
            SetPedIsDrunk(ped, false)
        end)
    end
    
    if effects.accuracy_reduction then
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                SetPlayerWeaponDamageModifier(PlayerId(), effects.accuracy_reduction)
                Wait(100)
            end
            SetPlayerWeaponDamageModifier(PlayerId(), 1.0)
        end)
    end
    
    if effects.dehydration then
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                TriggerEvent('esx_status:remove', 'thirst', 3000)
                Wait(60000)
            end
        end)
    end
    
    if drugConfig.type == 'psychedelic' then
        CreateThread(function()
            while exports.sk8_addictsystem:isUnderInfluence(drugName) do
                local r = math.random(1, 255)
                local g = math.random(1, 255) 
                local b = math.random(1, 255)
                SetEntityAlpha(ped, math.random(150, 255), false)
                Wait(math.random(2000, 5000))
            end
            ResetEntityAlpha(ped)
        end)
    end
end)

AddEventHandler('sk8_addiction:removeDrugEffect', function(drugName)
    SpeedMultiplier = 1.0
    DamageMultiplier = 1.0
    
    local ped = PlayerPedId()
    ResetPedMovementClipset(ped, 1.0)
    SetPedIsDrunk(ped, false)
    SetPlayerWeaponDamageModifier(PlayerId(), 1.0)
    SetPlayerHealthRechargeMultiplier(PlayerId(), 1.0)
    ResetEntityAlpha(ped)
end)

AddEventHandler('sk8_addiction:applyWithdrawalEffects', function(drugName, effects)
    local ped = PlayerPedId()
    
    if effects.health_drain then
        if not HealthDrainActive then
            HealthDrainActive = true
            CreateThread(function()
                while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                    local currentHealth = GetEntityHealth(ped)
                    if currentHealth > 101 then
                        SetEntityHealth(ped, currentHealth - effects.health_drain)
                    end
                    Wait(10000)
                end
                HealthDrainActive = false
            end)
        end
    end
    
    if effects.speed_reduction then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                SetRunSprintMultiplierForPlayer(PlayerId(), effects.speed_reduction)
                SetSwimMultiplierForPlayer(PlayerId(), effects.speed_reduction)
                Wait(100)
            end
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
            SetSwimMultiplierForPlayer(PlayerId(), 1.0)
        end)
    end
    
    if effects.screen_shake or effects.shaking_hands or effects.severe_shaking then
        local intensity = 0.3
        if effects.severe_shaking then
            intensity = 0.8
        elseif effects.shaking_hands then
            intensity = 0.5
        end
        
        ShakeIntensity = intensity
        
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', ShakeIntensity)
                Wait(math.random(3000, 8000))
            end
            ShakeIntensity = 0.0
        end)
    end
    
    if effects.blurred_vision then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                SetTimecycleModifierStrength('DrugsDrivingIn', math.random(30, 80) / 100.0)
                SetTimecycleModifier('DrugsDrivingIn')
                Wait(math.random(5000, 15000))
                ClearTimecycleModifier()
                Wait(math.random(3000, 8000))
            end
        end)
    end
    
    if effects.vomiting then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 10 then
                    SetPedCurrentWeaponVisible(ped, false, true, true, true)
                    local dict = 'missfam5_blackout'
                    local anim = 'pass_out'
                    
                    RequestAnimDict(dict)
                    while not HasAnimDictLoaded(dict) do
                        Wait(100)
                    end
                    
                    TaskPlayAnim(ped, dict, anim, 8.0, -8.0, 3000, 1, 0, false, false, false)
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Cítíte nevolnost...')
                    
                    Wait(3000)
                    ClearPedTasksImmediately(ped)
                end
                Wait(math.random(60000, 180000))
            end
        end)
    end
    
    if effects.hallucinations then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 15 then
                    SetTimecycleModifier('DrugsMichaelAliensFight')
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Vidíte věci, které tam nejsou...')
                    Wait(math.random(5000, 15000))
                    ClearTimecycleModifier()
                end
                Wait(math.random(45000, 120000))
            end
        end)
    end
    
    if effects.stress_increase then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                TriggerEvent('esx_status:add', 'stress', effects.stress_increase * 1000)
                Wait(30000)
            end
        end)
    end
    
    if effects.appetite_loss then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                TriggerEvent('esx_status:remove', 'hunger', 2000)
                Wait(60000)
            end
        end)
    end
    
    if effects.anxiety then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 20 then
                    SetPedMotionBlur(ped, true)
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Cítíte úzkost...')
                    Wait(5000)
                    SetPedMotionBlur(ped, false)
                end
                Wait(math.random(30000, 90000))
            end
        end)
    end
    
    if effects.sweating then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                TriggerEvent('esx_status:remove', 'thirst', 1000)
                Wait(45000)
            end
        end)
    end
    
    if effects.nausea then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 15 then
                    SetTimecycleModifier('Drunk')
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Cítíte nevolnost...')
                    Wait(8000)
                    ClearTimecycleModifier()
                end
                Wait(math.random(60000, 180000))
            end
        end)
    end
    
    if effects.extreme_fatigue then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                SetRunSprintMultiplierForPlayer(PlayerId(), 0.3)
                if math.random(1, 100) <= 25 then
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Cítíte extrémní únavu...')
                end
                Wait(math.random(30000, 60000))
            end
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
        end)
    end
    
    if effects.depression then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 10 then
                    TriggerEvent('sk8_addiction:notify', 'error', 'Cítíte depresi...')
                    SetTimecycleModifier('NG_filmic02')
                    Wait(15000)
                    ClearTimecycleModifier()
                end
                Wait(math.random(120000, 300000))
            end
        end)
    end
    
    if effects.paranoia then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 20 then
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Cítíte paranoiu...')
                    ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', 1.0)
                    Wait(3000)
                end
                Wait(math.random(60000, 180000))
            end
        end)
    end
    
    if effects.flashbacks then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 8 then
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Prožíváte flashback...')
                    SetTimecycleModifier('DrugsMichaelAliensFightIn')
                    Wait(math.random(8000, 20000))
                    ClearTimecycleModifier()
                end
                Wait(math.random(180000, 600000))
            end
        end)
    end
    
    if effects.reality_confusion then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 5 then
                    TriggerEvent('sk8_addiction:notify', 'error', 'Máte problémy rozpoznat realitu...')
                    local effects_list = {'DrugsTrevorClownsFight', 'DrugsMichaelAliensFight', 'HeistCelebPass'}
                    SetTimecycleModifier(effects_list[math.random(#effects_list)])
                    Wait(math.random(10000, 30000))
                    ClearTimecycleModifier()
                end
                Wait(math.random(300000, 900000))
            end
        end)
    end
    
    if effects.memory_issues then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 12 then
                    TriggerEvent('sk8_addiction:notify', 'warning', 'Máte problémy s pamětí...')
                    SetTimecycleModifier('NG_filmic15')
                    Wait(10000)
                    ClearTimecycleModifier()
                end
                Wait(math.random(120000, 240000))
            end
        end)
    end
    
    if effects.mood_swings then
        CreateThread(function()
            while exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName) do
                if math.random(1, 100) <= 15 then
                    local moods = {
                        'Cítíte zlost...',
                        'Najednou jste smutní...',
                        'Cítíte úzkost...',
                        'Jste podráždění...'
                    }
                    TriggerEvent('sk8_addiction:notify', 'warning', moods[math.random(#moods)])
                end
                Wait(math.random(90000, 300000))
            end
        end)
    end
end)

AddEventHandler('sk8_addiction:removeWithdrawalEffects', function(drugName)
    ShakeIntensity = 0.0
    HealthDrainActive = false
    
    local ped = PlayerPedId()
    SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
    SetSwimMultiplierForPlayer(PlayerId(), 1.0)
    SetPedMotionBlur(ped, false)
    ClearTimecycleModifier()
end)