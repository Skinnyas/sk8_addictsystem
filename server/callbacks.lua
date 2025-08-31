lib.callback.register('sk8_addiction:canUseDrug', function(source, drugName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return false end
    
    local item = exports.ox_inventory:GetItem(source, drugName, nil, true)
    return item and item.count > 0
end)

lib.callback.register('sk8_addiction:getDrugInfo', function(source, drugName)
    return Config.Drugs[drugName] or nil
end)

lib.callback.register('sk8_addiction:getWithdrawalStatus', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local identifier = xPlayer.getIdentifier()
    local addictions = getPlayerAddictions(identifier)
    local withdrawalStatus = {}
    
    for drugName, addiction in pairs(addictions) do
        if addiction.withdrawalStart then
            local drugConfig = Config.Drugs[drugName]
            withdrawalStatus[drugName] = {
                level = addiction.level,
                effects = drugConfig.withdrawal.effects,
                startTime = addiction.withdrawalStart
            }
        end
    end
    
    return withdrawalStatus
end)

lib.callback.register('sk8_addiction:getTreatmentOptions', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return {} end
    
    local options = {}
    
    if Config.Treatment.ems_treatment.enabled then
        options.ems = {
            available = true,
            cost = Config.Treatment.ems_treatment.cost,
            reduction = Config.Treatment.ems_treatment.reduction,
            success_rate = Config.Treatment.ems_treatment.success_rate
        }
    end
    
    for itemName, itemConfig in pairs(Config.Treatment.rehab_items) do
        local item = exports.ox_inventory:GetItem(source, itemName, nil, true)
        if item and item.count > 0 then
            options[itemName] = {
                available = true,
                count = item.count,
                reduction = itemConfig.reduction,
                success_rate = itemConfig.success_rate,
                name = itemConfig.name
            }
        end
    end
    
    return options
end)