local ESX = exports['es_extended']:getSharedObject()
local PlayerData = {}
local ActiveDrugEffects = {}
local WithdrawalEffects = {}
local ScreenEffectActive = false

function log(message)
    if Config.Debug then
        print('^3[SK8 ADDICTION CLIENT]^7 ' .. message)
    end
end

function _L(key, ...)
    local str = Config.Locales[Config.Locale][key] or key
    return string.format(str, ...)
end

CreateThread(function()
    while ESX.GetPlayerData().job == nil do
        Wait(10)
    end
    PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    PlayerData = xPlayer
    
    lib.callback('sk8_addiction:getPlayerAddictions', false, function(addictions)
        log('Načteny závislosti hráče')
    end)
    
    lib.callback('sk8_addiction:getWithdrawalStatus', false, function(withdrawalStatus)
        for drugName, withdrawal in pairs(withdrawalStatus) do
            TriggerEvent('sk8_addiction:startWithdrawalEffects', drugName, withdrawal.effects)
        end
    end)
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    PlayerData.job = job
end)

RegisterNetEvent('sk8_addiction:notify')
AddEventHandler('sk8_addiction:notify', function(type, message)
    if Config.Notifications.style == 'sk8' then
        SendNUIMessage({
            action = 'showNotification',
            type = type,
            message = message,
            duration = Config.Notifications.duration
        })
    else
        lib.notify({
            title = 'SK8 Addiction',
            description = message,
            type = type,
            duration = Config.Notifications.duration,
            position = Config.Notifications.position
        })
    end
end)

RegisterNetEvent('sk8_addiction:startDrugEffect')
AddEventHandler('sk8_addiction:startDrugEffect', function(drugName, effects)
    log('Začíná efekt drogy: ' .. drugName)
    
    ActiveDrugEffects[drugName] = {
        effects = effects,
        startTime = GetGameTimer(),
        duration = effects.duration
    }
    
    TriggerEvent('sk8_addiction:applyDrugEffect', drugName, effects)
    
    if effects.screen_effect then
        SetTimecycleModifier(effects.screen_effect)
        ScreenEffectActive = true
        
        CreateThread(function()
            Wait(effects.duration)
            if ScreenEffectActive then
                ClearTimecycleModifier()
                ScreenEffectActive = false
            end
        end)
    end
    
    CreateThread(function()
        Wait(effects.duration)
        TriggerEvent('sk8_addiction:stopDrugEffect', drugName)
    end)
end)

RegisterNetEvent('sk8_addiction:stopDrugEffect')
AddEventHandler('sk8_addiction:stopDrugEffect', function(drugName)
    if ActiveDrugEffects[drugName] then
        log('Končí efekt drogy: ' .. drugName)
        ActiveDrugEffects[drugName] = nil
        
        if ScreenEffectActive then
            ClearTimecycleModifier()
            ScreenEffectActive = false
        end
        
        TriggerEvent('sk8_addiction:removeDrugEffect', drugName)
    end
end)

RegisterNetEvent('sk8_addiction:startWithdrawalEffects')
AddEventHandler('sk8_addiction:startWithdrawalEffects', function(drugName, effects)
    log('Začínají abstinenční příznaky: ' .. drugName)
    
    WithdrawalEffects[drugName] = {
        effects = effects,
        startTime = GetGameTimer()
    }
    
    TriggerEvent('sk8_addiction:applyWithdrawalEffects', drugName, effects)
end)

RegisterNetEvent('sk8_addiction:stopWithdrawalEffects')
AddEventHandler('sk8_addiction:stopWithdrawalEffects', function(drugName)
    if WithdrawalEffects[drugName] then
        log('Končí abstinenční příznaky: ' .. drugName)
        WithdrawalEffects[drugName] = nil
        TriggerEvent('sk8_addiction:removeWithdrawalEffects', drugName)
    end
end)

RegisterNetEvent('sk8_addiction:resetAllEffects')
AddEventHandler('sk8_addiction:resetAllEffects', function()
    ActiveDrugEffects = {}
    WithdrawalEffects = {}
    
    if ScreenEffectActive then
        ClearTimecycleModifier()
        ScreenEffectActive = false
    end
    
    SetPedMotionBlur(PlayerPedId(), false)
    ResetEntityAlpha(PlayerPedId())
    log('Všechny efekty resetovány')
end)

RegisterNetEvent('sk8_addiction:openAddictionMenu')
AddEventHandler('sk8_addiction:openAddictionMenu', function()
    lib.callback('sk8_addiction:getPlayerAddictions', false, function(addictions)
        lib.callback('sk8_addiction:getTreatmentOptions', false, function(treatments)
            SendNUIMessage({
                action = 'openAddictionMenu',
                addictions = addictions,
                treatments = treatments,
                drugs = Config.Drugs
            })
            SetNuiFocus(true, true)
        end)
    end)
end)

RegisterNUICallback('closeMenu', function(data, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('requestTreatment', function(data, cb)
    TriggerServerEvent('sk8_addiction:requestTreatment', data.treatmentType, data.drugName)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('getAddictionStatus', function(data, cb)
    lib.callback('sk8_addiction:getPlayerAddictions', false, function(addictions)
        cb(addictions)
    end)
end)

CreateThread(function()
    for _, center in pairs(Config.Treatment.rehab_centers) do
        if center.blip then
            local blip = AddBlipForCoord(center.coords.x, center.coords.y, center.coords.z)
            SetBlipSprite(blip, 61)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, 0.8)
            SetBlipColour(blip, 2)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(center.name)
            EndTextCommandSetBlipName(blip)
        end
        
        exports.ox_target:addBoxZone({
            coords = center.coords,
            size = vec3(2.0, 2.0, 2.0),
            rotation = 0,
            options = {
                {
                    name = 'sk8_addiction_treatment',
                    icon = 'fa-solid fa-heart-pulse',
                    label = 'Léčba závislosti',
                    onSelect = function()
                        TriggerEvent('sk8_addiction:openAddictionMenu')
                    end
                }
            }
        })
    end
end)

exports('getActiveEffects', function()
    return ActiveDrugEffects
end)

exports('getWithdrawalEffects', function()
    return WithdrawalEffects
end)

exports('isUnderInfluence', function(drugName)
    if drugName then
        return ActiveDrugEffects[drugName] ~= nil
    else
        return next(ActiveDrugEffects) ~= nil
    end
end)

exports('hasWithdrawalSymptoms', function(drugName)
    if drugName then
        return WithdrawalEffects[drugName] ~= nil
    else
        return next(WithdrawalEffects) ~= nil
    end
end)