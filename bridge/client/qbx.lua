if GetResourceState('qbx_core') ~= 'started' then return end

function GetJob()
    local data = exports.qbx_core:GetPlayerData()
    if not data or not data.job then return nil end
    return { name = data.job.name, grade = data.job.grade and data.job.grade.level or 0 }
end

function HasPlayerLoaded()
    return LocalPlayer.state.isLoggedIn
end

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    OnPlayerLoaded()
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(info)
    OnJobUpdate({ name = info.name, grade = info.grade and info.grade.level or 0 })
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    OnPlayerUnload()
end)
