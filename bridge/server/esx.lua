if GetResourceState('es_extended') ~= 'started' then return end

local ESX = exports.es_extended:getSharedObject()

function GetPlayerJob(src)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return nil end
    return { name = xPlayer.job.name, grade = xPlayer.job.grade or 0 }
end

function CreateUseableItem(name, cb)
    ESX.RegisterUsableItem(name, cb)
end
