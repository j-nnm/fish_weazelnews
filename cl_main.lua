local config = require 'config'

local UNARMED = `WEAPON_UNARMED`
local HUD_COMPONENTS = { 1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 15, 18, 19 }
local SET_PED_FACE_FEATURE = 0xD5BB4025AE449A4E -- overrides head pitch/heading so the ped looks where the cam points

-- controls blocked while holding any news prop or while in camera mode
local DISABLED_CONTROLS = {
    24,  -- INPUT_ATTACK
    25,  -- INPUT_AIM
    37,  -- INPUT_SELECT_WEAPON
    44,  -- INPUT_COVER
    140, -- INPUT_MELEE_ATTACK_LIGHT
    141, -- INPUT_MELEE_ATTACK_HEAVY
    142, -- INPUT_MELEE_ATTACK_ALTERNATE
    257, -- INPUT_ATTACK2
    263, -- INPUT_MELEE_ATTACK1
    264, -- INPUT_MELEE_ATTACK2
}

local held = {}
local inCameraMode = false
local textUIVisible = false
local fov = (config.camera.fovMin + config.camera.fovMax) * 0.5
local playerJob = { name = nil, grade = 0 }

local function hasJobAccess()
    if not config.jobLock.enabled then return true end
    local required = config.jobLock.jobs[playerJob.name]
    if not required then return false end
    return playerJob.grade >= required
end

local function denyAccess()
    lib.notify({
        description = config.jobLock.deniedMessage,
        type = 'error',
        position = 'top',
    })
end

local function disablePlayerActions()
    DisablePlayerFiring(cache.playerId, true)
    for i = 1, #DISABLED_CONTROLS do
        DisableControlAction(0, DISABLED_CONTROLS[i], true)
    end
end

local function fireHudEvent(fn)
    if fn then fn() end
end

local function setTextUI(show)
    if show and not textUIVisible then
        lib.showTextUI(config.textUI)
        textUIVisible = true
    elseif not show and textUIVisible then
        lib.hideTextUI()
        textUIVisible = false
    end
end

local function equipProp(kind)
    local def = config.props[kind]
    if not lib.requestModel(def.model, 5000) then return end
    if not lib.requestAnimDict(def.animDict, 5000) then
        SetModelAsNoLongerNeeded(def.model)
        return
    end

    local ped = cache.ped
    local spawn = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, -5.0)
    local entity = CreateObject(def.model, spawn.x, spawn.y, spawn.z, true, true, true)
    SetModelAsNoLongerNeeded(def.model)

    -- Lock ownership to avoid migration while attached.
    local netId = NetworkGetNetworkIdFromEntity(entity)
    SetNetworkIdCanMigrate(netId, false)

    AttachEntityToEntity(entity, ped, GetPedBoneIndex(ped, def.bone),
        def.offset.x, def.offset.y, def.offset.z,
        def.rotation.x, def.rotation.y, def.rotation.z,
        true, true, false, true, 0, true)

    TaskPlayAnim(ped, def.animDict, def.animName, 1.0, -1, -1, 50, 0, false, false, false)
    held[kind] = entity
end

local function removeProp(kind)
    local entity = held[kind]
    held[kind] = nil
    if not entity then return end

    if DoesEntityExist(entity) then
        DetachEntity(entity, true, true)
        DeleteEntity(entity)
    end
    ClearPedSecondaryTask(cache.ped)
end

local function removeAll()
    for kind in pairs(held) do
        removeProp(kind)
    end
end

local function toggleProp(kind)
    if held[kind] then removeProp(kind) else equipProp(kind) end
end

local function loadScaleform(name)
    local handle = RequestScaleformMovie(name)
    local deadline = GetGameTimer() + 5000
    while not HasScaleformMovieLoaded(handle) do
        if GetGameTimer() > deadline then return nil end
        Wait(0)
    end
    return handle
end

local function hideHud()
    HideHelpTextThisFrame()
    HideHudAndRadarThisFrame()
    for i = 1, #HUD_COMPONENTS do
        HideHudComponentThisFrame(HUD_COMPONENTS[i])
    end
end

local function updateCamRotation(cam)
    local rightX = GetDisabledControlNormal(0, 220)
    local rightY = GetDisabledControlNormal(0, 221)
    local rot = GetCamRot(cam, 2)
    if rightX == 0.0 and rightY == 0.0 then return rot.z end

    local zoomNorm = (fov - config.camera.fovMin) / (config.camera.fovMax - config.camera.fovMin)
    local scale = config.camera.rotationSpeed * (zoomNorm + 0.1)
    local newZ = rot.z - rightX * scale
    local newX = math.max(config.camera.pitchMin, math.min(config.camera.pitchMax, rot.x - rightY * scale))
    SetCamRot(cam, newX, 0.0, newZ, 2)
    return newZ
end

local function handleZoom(cam)
    local inVehicle = IsPedSittingInAnyVehicle(cache.ped)
    local upCtrl = inVehicle and 17 or 241
    local downCtrl = inVehicle and 16 or 242

    if IsControlJustPressed(0, upCtrl) then
        fov = math.max(fov - config.camera.zoomSpeed, config.camera.fovMin)
    elseif IsControlJustPressed(0, downCtrl) then
        fov = math.min(fov + config.camera.zoomSpeed, config.camera.fovMax)
    end

    local current = GetCamFov(cam)
    if math.abs(fov - current) < 0.1 then fov = current end
    SetCamFov(cam, current + (fov - current) * 0.05)
end

local function applyHeadTracking(ped)
    local pitch = math.max(-70.0, math.min(42.0, GetGameplayCamRelativePitch()))
    local heading = math.max(-180.0, math.min(180.0, GetGameplayCamRelativeHeading()))
    pitch = (pitch + 70.0) / 112.0
    heading = (heading + 180.0) / 360.0
    Citizen.InvokeNative(SET_PED_FACE_FEATURE, ped, 'Pitch', pitch)
    Citizen.InvokeNative(SET_PED_FACE_FEATURE, ped, 'Heading', heading * -1.0 + 1.0)
end

local function setupBreakingNewsTicker(scaleform)
    local title = ('%02d:%02d / %s'):format(GetClockHours(), GetClockMinutes(), config.ticker.stationSuffix)

    BeginScaleformMovieMethod(scaleform, 'SET_TEXT')
    PushScaleformMovieMethodParameterString(config.ticker.headline)
    PushScaleformMovieMethodParameterString(config.ticker.subtitle)
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(scaleform, 'SET_SCROLL_TEXT')
    PushScaleformMovieMethodParameterInt(0)
    PushScaleformMovieMethodParameterInt(0)
    PushScaleformMovieMethodParameterString(title)
    EndScaleformMovieMethod()

    BeginScaleformMovieMethod(scaleform, 'DISPLAY_SCROLL_TEXT')
    PushScaleformMovieMethodParameterInt(0)
    PushScaleformMovieMethodParameterInt(0)
    EndScaleformMovieMethod()
end

local function runCamera()
    if not held.cam or inCameraMode then return end

    local baseSf = loadScaleform('security_camera')
    if not baseSf then return end
    local newsSf = loadScaleform('breaking_news')
    if not newsSf then
        SetScaleformMovieAsNoLongerNeeded(baseSf)
        return
    end

    inCameraMode = true
    setTextUI(false)
    fireHudEvent(config.hud.onEnterCamera)
    SetTimecycleModifier('default')
    SetTimecycleModifierStrength(0.3)

    local ped = cache.ped
    local vehicle = GetVehiclePedIsIn(ped, false)
    local cam = CreateCam('DEFAULT_SCRIPTED_FLY_CAMERA', true)
    AttachCamToEntity(cam, ped, 0.0, 0.0, 1.0, true)
    SetCamRot(cam, 2.0, 1.0, GetEntityHeading(ped), 2)
    SetCamFov(cam, fov)
    RenderScriptCams(true, false, 0, true, false)

    PushScaleformMovieFunction(baseSf, 'SET_CAM_LOGO')
    PopScaleformMovieFunctionVoid()
    setupBreakingNewsTicker(newsSf)

    while inCameraMode and not IsEntityDead(ped) and GetVehiclePedIsIn(ped, false) == vehicle do
        if IsControlJustPressed(1, config.controls.exitCam) then
            PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', false)
            break
        end

        disablePlayerActions()
        local newZ = updateCamRotation(cam)
        SetEntityRotation(ped, 0.0, 0.0, newZ, 2, true)
        handleZoom(cam)
        hideHud()

        DrawScaleformMovieFullscreen(baseSf, 255, 255, 255, 255)
        DrawScaleformMovie(newsSf, 0.5, 0.63, 1.0, 1.0, 255, 255, 255, 255)

        applyHeadTracking(ped)
        Wait(0)
    end

    inCameraMode = false
    fov = (config.camera.fovMin + config.camera.fovMax) * 0.5
    ClearTimecycleModifier()
    RenderScriptCams(false, false, 0, true, false)
    SetScaleformMovieAsNoLongerNeeded(baseSf)
    SetScaleformMovieAsNoLongerNeeded(newsSf)
    if DoesCamExist(cam) then DestroyCam(cam, false) end
    fireHudEvent(config.hud.onExitCamera)
    setTextUI(held.cam ~= nil)
end

CreateThread(function()
    while true do
        if next(held) then
            local ped = cache.ped

            for kind in pairs(held) do
                local def = config.props[kind]
                if def.loopAnim and not IsEntityPlayingAnim(ped, def.animDict, def.animName, 3) then
                    TaskPlayAnim(ped, def.animDict, def.animName, 1.0, -1, -1, 50, 0, false, false, false)
                end
            end

            disablePlayerActions()

            if held.bmic and (IsPedCuffed(ped) or held.mic) then
                removeProp('bmic')
            end

            if not inCameraMode then
                if IsControlJustReleased(1, config.controls.drop) then
                    removeAll()
                    setTextUI(false)
                elseif held.cam and IsControlJustReleased(1, config.controls.newsCam) then
                    runCamera()
                end
            end

            Wait(0)
        else
            Wait(500)
        end
    end
end)

local function gatedToggle(kind)
    if not hasJobAccess() then
        denyAccess()
        return
    end
    toggleProp(kind)
    if kind == 'cam' then setTextUI(held.cam ~= nil) end
end

if config.enableCommands then
    RegisterCommand('cam', function() gatedToggle('cam') end, false)
    RegisterCommand('mic', function() gatedToggle('mic') end, false)
    RegisterCommand('bmic', function() gatedToggle('bmic') end, false)
end

RegisterNetEvent('fish_weazelnews:client:toggle', function(kind)
    if not config.props[kind] then return end
    toggleProp(kind)
    if kind == 'cam' then setTextUI(held.cam ~= nil) end
end)

local function refreshJob()
    local job = GetJob()
    if job then
        playerJob.name = job.name
        playerJob.grade = job.grade
    end
end

-- Bridge hooks (called from bridge/client/<framework>.lua).
function OnPlayerLoaded()
    refreshJob()
end

function OnJobUpdate(job)
    playerJob.name = job.name
    playerJob.grade = job.grade
end

function OnPlayerUnload()
    playerJob.name = nil
    playerJob.grade = 0
    removeAll()
    setTextUI(false)
end

lib.onCache('ped', function()
    inCameraMode = false
    removeAll()
    setTextUI(false)
end)

lib.onCache('seat', function(seat)
    if seat == -1 and held.bmic then removeProp('bmic') end
end)

lib.onCache('weapon', function(weapon)
    if weapon and weapon ~= UNARMED and (held.cam or held.bmic) then
        SetCurrentPedWeapon(cache.ped, UNARMED, true)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= cache.resource then return end
    inCameraMode = false
    removeAll()
    setTextUI(false)
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= cache.resource then return end
    if HasPlayerLoaded() then refreshJob() end
end)
