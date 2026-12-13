function HousingAdminAllowed(source)
    if type(source) ~= 'number' or source <= 0 then return false end
    local allowed = IsPlayerAceAllowed(source, 'forge-core.admin')
    return allowed == true or allowed == 1
end

local function canOpen(source)
    return HousingAdminAllowed(source) and GetResourceState('forge-realtor') == 'started'
end

exports('CanOpenForgeBossPanel', function(source)
    return GetInvokingResource() == 'forge-boss' and canOpen(source)
end)

pr_lib.addCommand('housingadmin', {
    help = 'Abrir a administração de propriedades do Forge Housing',
    access = 'admin',
    restricted = true,
    ace = 'forge-core.admin',
    canAccess = canOpen,
    suggestionAccess = HousingAdminAllowed,
}, function(source)
    if canOpen(source) then TriggerClientEvent('forge-realtor:client:openStaffTablet', source) end
end)
