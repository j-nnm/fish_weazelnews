if GetResourceState('qb-core') ~= 'started' or GetResourceState('qbx_core') == 'started' then return end

local QBCore = exports['qb-core']:GetCoreObject()

function GetPlayerJob(src)
    local player = QBCore.Functions.GetPlayer(src)
    if not player then return nil end
    local job = player.PlayerData.job
    return { name = job.name, grade = job.grade and job.grade.level or 0 }
end

function CreateUseableItem(name, cb)
    QBCore.Functions.CreateUseableItem(name, cb)
end
