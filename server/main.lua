local ESX = exports['es_extended']:getSharedObject()

local PlayerAddictions = {}
local ActiveEffects = {}

function log(message)
    if Config.Debug then
        print('^3[SK8 ADDICTION]^7 ' .. message)
    end
end

function _L(key, ...)
    local str = Config.Locales[Config.Locale][key] or key
    return string.format(str, ...)
end

MySQL.ready(function()
    log('Databáze připojena, načítám data závislostí...')
    CreateThread(function()
        Wait(5000)
        loadAllPlayerAddictions()
    end)
end)

function loadAllPlayerAddictions()
    MySQL.Async.fetchAll('SELECT * FROM sk8_addiction', {}, function(result)
        for _, addiction in pairs(result) do
            if not PlayerAddictions[addiction.identifier] then
                PlayerAddictions[addiction.identifier] = {}
            end
            PlayerAddictions[addiction.identifier][addiction.drug_name] = {
                level = addiction.addiction_level,
                lastUse = addiction.last_use,
                withdrawalStart = addiction.withdrawal_start,
                totalUses = addiction.total_uses
            }
        end
        log('Načteno ' .. #result .. ' záznamů závislostí')
    end)
end

function getPlayerAddictions(identifier)
    return PlayerAddictions[identifier] or {}
end

function saveAddiction(identifier, drugName, data)
    MySQL.Async.execute([[
        INSERT INTO sk8_addiction (identifier, drug_name, addiction_level, last_use, withdrawal_start, total_uses)
        VALUES (?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
        addiction_level = VALUES(addiction_level),
        last_use = VALUES(last_use),
        withdrawal_start = VALUES(withdrawal_start),
        total_uses = VALUES(total_uses),
        updated_at = CURRENT_TIMESTAMP
    ]], {
        identifier,
        drugName,
        data.level or 0,
        data.lastUse,
        data.withdrawalStart,
        data.totalUses or 0
    })
end

function logAddictionAction(identifier, drugName, action, oldLevel, newLevel, details)
    MySQL.Async.execute(
        'INSERT INTO sk8_addiction_log (identifier, drug_name, action, old_level, new_level, details) VALUES (?, ?, ?, ?, ?, ?)',
        {identifier, drugName, action, oldLevel, newLevel, details or ''}
    )
end

function saveActiveEffect(identifier, drugName, effectType, duration, intensity)
    local expiresAt = os.date('%Y-%m-%d %H:%M:%S', os.time() + math.floor(duration / 1000))
    
    MySQL.Async.execute([[
        INSERT INTO sk8_addiction_effects (identifier, drug_name, effect_type, expires_at, intensity)
        VALUES (?, ?, ?, ?, ?)
    ]], {
        identifier, drugName, effectType, expiresAt, intensity or 100
    })
end

RegisterNetEvent('sk8_addiction:consumeDrug')
AddEventHandler('sk8_addiction:consumeDrug', function(drugName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    local drugConfig = Config.Drugs[drugName]
    
    if not drugConfig then
        log('Neznámá droga: ' .. tostring(drugName))
        return
    end
    
    if not PlayerAddictions[identifier] then
        PlayerAddictions[identifier] = {}
    end
    
    if not PlayerAddictions[identifier][drugName] then
        PlayerAddictions[identifier][drugName] = {
            level = 0,
            lastUse = nil,
            withdrawalStart = nil,
            totalUses = 0
        }
    end
    
    local addiction = PlayerAddictions[identifier][drugName]
    local oldLevel = addiction.level
    
    addiction.lastUse = os.date('%Y-%m-%d %H:%M:%S')
    addiction.totalUses = addiction.totalUses + 1
    
    if math.random(1, 100) <= drugConfig.addiction.chance then
        addiction.level = math.min(addiction.level + drugConfig.addiction.increase, drugConfig.addiction.max_level)
        
        if addiction.level > oldLevel then
            TriggerClientEvent('sk8_addiction:notify', _source, 'info', _L('addiction_increased', drugConfig.name, addiction.level))
        end
    end
    
    saveAddiction(identifier, drugName, addiction)
    logAddictionAction(identifier, drugName, 'consume', oldLevel, addiction.level, 'Consumed drug')
    
    saveActiveEffect(identifier, drugName, 'high', drugConfig.effects.duration, 100)
    
    TriggerClientEvent('sk8_addiction:startDrugEffect', _source, drugName, drugConfig.effects)
    TriggerClientEvent('sk8_addiction:notify', _source, 'success', _L('drug_consumed', drugConfig.name))
    
    log(string.format('Hráč %s užil %s, závislost: %d -> %d', identifier, drugName, oldLevel, addiction.level))
end)

RegisterNetEvent('sk8_addiction:requestTreatment')
AddEventHandler('sk8_addiction:requestTreatment', function(treatmentType, drugName)
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then return end
    
    local identifier = xPlayer.getIdentifier()
    local addictions = getPlayerAddictions(identifier)
    
    if not addictions[drugName] or addictions[drugName].level <= 0 then
        TriggerClientEvent('sk8_addiction:notify', _source, 'error', _L('not_addicted'))
        return
    end
    
    local treatmentConfig
    local reduction = 0
    local successRate = 0
    local cost = 0
    
    if treatmentType == 'ems' then
        treatmentConfig = Config.Treatment.ems_treatment
        if treatmentConfig.enabled then
            reduction = treatmentConfig.reduction
            successRate = treatmentConfig.success_rate
            cost = treatmentConfig.cost
        else
            return
        end
    elseif treatmentType == 'rehab_item' then
        local item = exports.ox_inventory:GetItem(_source, 'rehab_medication', nil, true)
        if item and item.count > 0 then
            treatmentConfig = Config.Treatment.rehab_items['rehab_medication']
            reduction = treatmentConfig.reduction
            successRate = treatmentConfig.success_rate
            exports.ox_inventory:RemoveItem(_source, 'rehab_medication', 1)
        else
            TriggerClientEvent('sk8_addiction:notify', _source, 'error', 'Nemáte rehabilitační lék')
            return
        end
    elseif treatmentType == 'detox_item' then
        local item = exports.ox_inventory:GetItem(_source, 'detox_kit', nil, true)
        if item and item.count > 0 then
            treatmentConfig = Config.Treatment.rehab_items['detox_kit']
            reduction = treatmentConfig.reduction
            successRate = treatmentConfig.success_rate
            exports.ox_inventory:RemoveItem(_source, 'detox_kit', 1)
        else
            TriggerClientEvent('sk8_addiction:notify', _source, 'error', 'Nemáte detox kit')
            return
        end
    end
    
    if cost > 0 and xPlayer.getMoney() < cost then
        TriggerClientEvent('sk8_addiction:notify', _source, 'error', 'Nemáte dostatek peněz')
        return
    end
    
    if cost > 0 then
        xPlayer.removeMoney(cost)
    end
    
    local oldLevel = addictions[drugName].level
    
    if math.random(1, 100) <= successRate then
        addictions[drugName].level = math.max(0, addictions[drugName].level - reduction)
        addictions[drugName].withdrawalStart = nil
        
        saveAddiction(identifier, drugName, addictions[drugName])
        logAddictionAction(identifier, drugName, 'treatment', oldLevel, addictions[drugName].level, treatmentType)
        
        TriggerClientEvent('sk8_addiction:notify', _source, 'success', _L('treatment_success', reduction))
        TriggerClientEvent('sk8_addiction:stopWithdrawalEffects', _source, drugName)
        
        log(string.format('Úspěšná léčba pro %s, droga %s: %d -> %d', identifier, drugName, oldLevel, addictions[drugName].level))
    else
        logAddictionAction(identifier, drugName, 'treatment', oldLevel, oldLevel, treatmentType .. ' failed')
        TriggerClientEvent('sk8_addiction:notify', _source, 'error', _L('treatment_failed'))
        log(string.format('Neúspěšná léčba pro %s, droga %s', identifier, drugName))
    end
end)

lib.callback.register('sk8_addiction:getPlayerAddictions', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    return getPlayerAddictions(xPlayer.getIdentifier())
end)

lib.callback.register('sk8_addiction:getActiveEffects', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    return ActiveEffects[identifier] or {}
end)

CreateThread(function()
    while true do
        Wait(Config.WithdrawalSettings.check_interval)
        
        for identifier, addictions in pairs(PlayerAddictions) do
            for drugName, addiction in pairs(addictions) do
                local drugConfig = Config.Drugs[drugName]
                
                if addiction.level >= drugConfig.withdrawal.start_level and addiction.lastUse then
                    local lastUseTime = MySQL.Sync.scalar('SELECT UNIX_TIMESTAMP(?)', {addiction.lastUse})
                    local timeSinceLastUse = os.time() - lastUseTime
                    
                    local withdrawalThreshold = drugConfig.effects.duration / 1000 * 2
                    
                    if timeSinceLastUse >= withdrawalThreshold then
                        if not addiction.withdrawalStart then
                            addiction.withdrawalStart = os.date('%Y-%m-%d %H:%M:%S')
                            saveAddiction(identifier, drugName, addiction)
                            
                            local playerId = ESX.GetPlayerFromIdentifier(identifier)
                            if playerId then
                                TriggerClientEvent('sk8_addiction:startWithdrawalEffects', playerId.source, drugName, drugConfig.withdrawal.effects)
                                TriggerClientEvent('sk8_addiction:notify', playerId.source, 'warning', _L('withdrawal_symptoms'))
                            end
                            
                            saveActiveEffect(identifier, drugName, 'withdrawal', 999999999, addiction.level)
                        end
                    end
                end
                
                if addiction.level > 0 then
                    addiction.level = math.max(0, addiction.level - Config.WithdrawalSettings.decay_rate)
                    saveAddiction(identifier, drugName, addiction)
                end
            end
        end
    end
end)

RegisterCommand(Config.Commands.check_addiction, function(source, args, rawCommand)
    local addictions = getPlayerAddictions(ESX.GetPlayerFromId(source).getIdentifier())
    local hasAddictions = false
    
    for drugName, addiction in pairs(addictions) do
        if addiction.level > 0 then
            local drugConfig = Config.Drugs[drugName]
            TriggerClientEvent('sk8_addiction:notify', source, 'info', _L('addiction_level', drugConfig.name, addiction.level))
            hasAddictions = true
        end
    end
    
    if not hasAddictions then
        TriggerClientEvent('sk8_addiction:notify', source, 'success', _L('not_addicted'))
    end
end)

RegisterCommand(Config.Commands.admin_reset, function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer or xPlayer.getGroup() ~= 'admin' then return end
    
    local targetId = tonumber(args[1])
    if not targetId then
        TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Použití: /resetaddiction [ID]')
        return
    end
    
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    if not targetPlayer then
        TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Hráč není online')
        return
    end
    
    local identifier = targetPlayer.getIdentifier()
    PlayerAddictions[identifier] = {}
    
    MySQL.Async.execute('DELETE FROM sk8_addiction WHERE identifier = ?', {identifier})
    MySQL.Async.execute('UPDATE sk8_addiction_effects SET active = 0 WHERE identifier = ?', {identifier})
    
    TriggerClientEvent('sk8_addiction:resetAllEffects', targetId)
    TriggerClientEvent('sk8_addiction:notify', source, 'success', 'Závislosti resetovány pro hráče ID: ' .. targetId)
    TriggerClientEvent('sk8_addiction:notify', targetId, 'info', 'Vaše závislosti byly resetovány administrátorem')
    
    log(string.format('Admin %s resetoval závislosti pro hráče %s', xPlayer.getIdentifier(), identifier))
end)

RegisterCommand(Config.Commands.admin_set, function(source, args, rawCommand)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer or xPlayer.getGroup() ~= 'admin' then return end
    
    local targetId = tonumber(args[1])
    local drugName = args[2]
    local level = tonumber(args[3])
    
    if not targetId or not drugName or not level then
        TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Použití: /setaddiction [ID] [droga] [level]')
        return
    end
    
    if not Config.Drugs[drugName] then
        TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Neexistující droga: ' .. drugName)
        return
    end
    
    local targetPlayer = ESX.GetPlayerFromId(targetId)
    if not targetPlayer then
        TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Hráč není online')
        return
    end
    
    local identifier = targetPlayer.getIdentifier()
    
    if not PlayerAddictions[identifier] then
        PlayerAddictions[identifier] = {}
    end
    
    if not PlayerAddictions[identifier][drugName] then
        PlayerAddictions[identifier][drugName] = {
            level = 0,
            lastUse = nil,
            withdrawalStart = nil,
            totalUses = 0
        }
    end
    
    local oldLevel = PlayerAddictions[identifier][drugName].level
    PlayerAddictions[identifier][drugName].level = math.max(0, math.min(level, 100))
    
    saveAddiction(identifier, drugName, PlayerAddictions[identifier][drugName])
    logAddictionAction(identifier, drugName, 'admin_set', oldLevel, level, 'Set by admin')
    
    TriggerClientEvent('sk8_addiction:notify', source, 'success', string.format('Závislost nastavena: %s -> %d%%', Config.Drugs[drugName].name, level))
    TriggerClientEvent('sk8_addiction:notify', targetId, 'info', string.format('Vaše závislost na %s byla nastavena na %d%%', Config.Drugs[drugName].name, level))
    
    log(string.format('Admin %s nastavil závislost %s na %d%% pro hráče %s', xPlayer.getIdentifier(), drugName, level, identifier))
end)

AddEventHandler('playerDropped', function(reason)
    local identifier = ESX.GetPlayerFromId(source).getIdentifier()
    if PlayerAddictions[identifier] then
        log('Hráč ' .. identifier .. ' se odpojil, ukládám data závislostí')
        for drugName, addiction in pairs(PlayerAddictions[identifier]) do
            saveAddiction(identifier, drugName, addiction)
        end
    end
end)

log('SK8 Addiction System načten a připraven')