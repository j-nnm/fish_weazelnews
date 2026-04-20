if GetResourceState('es_extended') ~= 'started' then return end

local ESX = exports.es_extended:getSharedObject()

function GetJob()
    local data = ESX.GetPlayerData()
    if not data or not data.job then return nil end
    return { name = data.job.name, grade = data.job.grade or 0 }
end

function HasPlayerLoaded()
    return ESX.PlayerLoaded == true
end

RegisterNetEvent('esx:playerLoaded', function()
    ESX.PlayerLoaded = true
    OnPlayerLoaded()
end)

RegisterNetEvent('esx:setJob', function(job)
    OnJobUpdate({ name = job.name, grade = job.grade or 0 })
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    ESX.PlayerLoaded = false
    OnPlayerUnload()
end)
