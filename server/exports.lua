exports('useDrug', function(event, item, inventory, slot, data)
    local source = inventory.id
    if not source then return end
    
    local drugName = item.name
    local drugConfig = Config.Drugs[drugName]
    
    if not drugConfig then
        log('Pokus o užití neznámé drogy: ' .. tostring(drugName))
        return false
    end
    
    local canUse = exports.ox_inventory:RemoveItem(source, drugName, 1, nil, slot)
    if not canUse then
        TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Nemůžete použít tento item')
        return false
    end
    
    TriggerEvent('sk8_addiction:consumeDrug', source, drugName)
    return true
end)

exports('useRehabMedication', function(event, item, inventory, slot, data)
    local source = inventory.id
    if not source then return end
    
    lib.callback('sk8_addiction:getPlayerAddictions', source, function(addictions)
        local hasAddictions = false
        for drugName, addiction in pairs(addictions) do
            if addiction.level > 0 then
                hasAddictions = true
                break
            end
        end
        
        if not hasAddictions then
            TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Nejste závislý/á na žádné substanci')
            return
        end
        
        TriggerClientEvent('sk8_addiction:openAddictionMenu', source)
    end)
    
    return false
end)

exports('useDetoxKit', function(event, item, inventory, slot, data)
    local source = inventory.id
    if not source then return end
    
    lib.callback('sk8_addiction:getPlayerAddictions', source, function(addictions)
        local hasAddictions = false
        for drugName, addiction in pairs(addictions) do
            if addiction.level > 0 then
                hasAddictions = true
                break
            end
        end
        
        if not hasAddictions then
            TriggerClientEvent('sk8_addiction:notify', source, 'error', 'Nejste závislý/á na žádné substanci')
            return
        end
        
        TriggerClientEvent('sk8_addiction:openAddictionMenu', source)
    end)
    
    return false
end)

RegisterNetEvent('sk8_addiction:consumeDrug')
AddEventHandler('sk8_addiction:consumeDrug', function(source, drugName)
    if source and drugName then
        TriggerEvent('sk8_addiction:consumeDrug', drugName)
    end
end)

exports('getPlayerAddictionLevel', function(playerId, drugName)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return 0 end
    
    local identifier = xPlayer.getIdentifier()
    local addictions = getPlayerAddictions(identifier)
    
    if drugName then
        return addictions[drugName] and addictions[drugName].level or 0
    else
        return addictions
    end
end)

exports('setPlayerAddictionLevel', function(playerId, drugName, level)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return false end
    
    local identifier = xPlayer.getIdentifier()
    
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
    logAddictionAction(identifier, drugName, 'admin_set', oldLevel, level, 'Set via export')
    
    return true
end)

exports('resetPlayerAddictions', function(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then return false end
    
    local identifier = xPlayer.getIdentifier()
    PlayerAddictions[identifier] = {}
    
    MySQL.Async.execute('DELETE FROM sk8_addiction WHERE identifier = ?', {identifier})
    MySQL.Async.execute('UPDATE sk8_addiction_effects SET active = 0 WHERE identifier = ?', {identifier})
    
    TriggerClientEvent('sk8_addiction:resetAllEffects', playerId)
    
    return true
end)

exports('isPlayerUnderInfluence', function(playerId, drugName)
    if drugName then
        return exports.sk8_addictsystem:isUnderInfluence(drugName)
    else
        return exports.sk8_addictsystem:isUnderInfluence()
    end
end)

exports('hasPlayerWithdrawalSymptoms', function(playerId, drugName)
    if drugName then
        return exports.sk8_addictsystem:hasWithdrawalSymptoms(drugName)
    else
        return exports.sk8_addictsystem:hasWithdrawalSymptoms()
    end
end)