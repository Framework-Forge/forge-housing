exports('OpenForgeBossAdminPanel', function(_, isActive, finish)
    if GetInvokingResource() ~= 'forge-boss' or GetResourceState('forge-realtor') ~= 'started' then return false end
    return exports['forge-realtor']:OpenHousingAdminTablet(isActive, finish)
end)
