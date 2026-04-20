if GetResourceState('qbx_core') ~= 'started' then return end

function GetPlayerJob(src)
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return nil end
    local job = player.PlayerData.job
    return { name = job.name, grade = job.grade and job.grade.level or 0 }
end

function CreateUseableItem(name, cb)
    exports.qbx_core:CreateUseableItem(name, cb)
end
