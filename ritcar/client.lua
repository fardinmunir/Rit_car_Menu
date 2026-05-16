local QBCore = exports['qb-core']:GetCoreObject()
local spawnedVehicle = nil

local function MaxVehicleMods(vehicle)
    SetVehicleModKit(vehicle, 0)

    SetVehicleMod(vehicle, 11, GetNumVehicleMods(vehicle, 11) - 1, false) -- Engine
    SetVehicleMod(vehicle, 12, GetNumVehicleMods(vehicle, 12) - 1, false) -- Brakes
    SetVehicleMod(vehicle, 13, GetNumVehicleMods(vehicle, 13) - 1, false) -- Transmission
    SetVehicleMod(vehicle, 15, GetNumVehicleMods(vehicle, 15) - 1, false) -- Suspension

    SetVehicleTurbo(vehicle, true)
    SetVehicleMod(vehicle, 16, 4, false) -- Armor

    SetVehicleTyresCanBurst(vehicle, false)
    SetVehicleFixed(vehicle)
    SetVehicleDirtLevel(vehicle, 0.0)
end

local function SpawnVehicle(model)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    if Config.DeletePreviousVehicle and spawnedVehicle and DoesEntityExist(spawnedVehicle) then
        DeleteVehicle(spawnedVehicle)
        spawnedVehicle = nil
    end

    local hash = GetHashKey(model)

    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(100)
    end

    local vehicle = CreateVehicle(hash, coords.x, coords.y, coords.z, heading, true, false)

    SetVehicleOnGroundProperly(vehicle)
    SetPedIntoVehicle(ped, vehicle, -1)
    SetVehicleEngineOn(vehicle, true, true, false)

    MaxVehicleMods(vehicle)

    SetModelAsNoLongerNeeded(hash)
    spawnedVehicle = vehicle
end

local function OpenVehicleList(vehicleType)
    local menu = {
        {
            header = vehicleType,
            isMenuHeader = true
        }
    }

    for _, vehicle in pairs(Config.Vehicles[vehicleType]) do
        menu[#menu + 1] = {
            header = vehicle.label,
            txt = "Spawn " .. vehicle.model,
            params = {
                event = "ritcar:client:SpawnSelectedVehicle",
                args = {
                    model = vehicle.model
                }
            }
        }
    end

    menu[#menu + 1] = {
        header = "Back",
        params = {
            event = "ritcar:client:OpenMainMenu"
        }
    }

    exports['qb-menu']:openMenu(menu)
end

function OpenMainMenu()
    local menu = {
        {
            header = "RIT Vehicle Menu",
            isMenuHeader = true
        },
        {
            header = "Cars",
            txt = "Open car list",
            params = {
                event = "ritcar:client:OpenCategory",
                args = {
                    type = "Cars"
                }
            }
        },
        {
            header = "Bikes",
            txt = "Open bike list",
            params = {
                event = "ritcar:client:OpenCategory",
                args = {
                    type = "Bikes"
                }
            }
        },
        {
            header = "Close",
            params = {
                event = ""
            }
        }
    }

    exports['qb-menu']:openMenu(menu)
end

RegisterNetEvent('ritcar:client:OpenMainMenu', function()
    OpenMainMenu()
end)

RegisterNetEvent('ritcar:client:OpenCategory', function(data)
    OpenVehicleList(data.type)
end)

RegisterNetEvent('ritcar:client:SpawnSelectedVehicle', function(data)
    SpawnVehicle(data.model)
end)

RegisterCommand('ritcar', function()
    QBCore.Functions.TriggerCallback('ritcar:server:HasPermission', function(hasPermission)
        if not hasPermission then
            QBCore.Functions.Notify("You do not have permission", "error")
            return
        end

        OpenMainMenu()
    end)
end, false)