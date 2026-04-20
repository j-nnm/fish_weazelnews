local config = require 'config'

local ITEMS = {
    newscamera = 'cam',
    newsmicrophone = 'mic',
    boommic = 'bmic',
}

local function hasJobAccess(src)
    if not config.jobLock.enabled then return true end

    local job = GetPlayerJob(src)
    if not job then return false end

    local required = config.jobLock.jobs[job.name]
    if not required then return false end

    return job.grade >= required
end

local function denyAccess(src)
    TriggerClientEvent('ox_lib:notify', src, {
        description = config.jobLock.deniedMessage,
        type = 'error',
        position = 'top',
    })
end

for itemName, kind in pairs(ITEMS) do
    CreateUseableItem(itemName, function(source)
        if not hasJobAccess(source) then
            denyAccess(source)
            return
        end
        TriggerClientEvent('fish_weazelnews:client:toggle', source, kind)
    end)
end

lib.callback.register('fish_weazelnews:hasJobAccess', function(source)
    return hasJobAccess(source)
end)
