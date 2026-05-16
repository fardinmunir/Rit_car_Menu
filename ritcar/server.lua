local QBCore = exports['qb-core']:GetCoreObject()

QBCore.Functions.CreateCallback('ritcar:server:HasPermission', function(source, cb)
    if not Config.AdminOnly then
        cb(true)
        return
    end

    local hasPermission = false

    for _, group in pairs(Config.AllowedGroups) do
        if QBCore.Functions.HasPermission(source, group) then
            hasPermission = true
            break
        end
    end

    cb(hasPermission)
end)