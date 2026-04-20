return {
    props = {
        cam = {
            model = 'prop_v_cam_01',
            animDict = 'missfinale_c2mcs_1',
            animName = 'fin_c2_mcs_1_camman',
            bone = 28422,
            offset = vec3(0.0, 0.0, 0.0),
            rotation = vec3(0.0, 0.0, 0.0),
            loopAnim = true,
        },
        mic = {
            model = 'p_ing_microphonel_01',
            animDict = 'anim@heists@humane_labs@finale@keycards',
            animName = 'ped_a_enter_loop',
            bone = 4154,
            offset = vec3(-0.00, -0.02, 0.11),
            rotation = vec3(0.0, 0.0, 60.0),
            loopAnim = true,
        },
        bmic = {
            model = 'prop_v_bmike_01',
            animDict = 'missfra1',
            animName = 'mcs2_crew_idle_m_boom',
            bone = 28422,
            offset = vec3(-0.08, 0.0, 0.0),
            rotation = vec3(0.0, 0.0, 0.0),
            loopAnim = true,
        },
    },

    camera = {
        fovMin = 5.0,
        fovMax = 70.0,
        zoomSpeed = 10.0,
        rotationSpeed = 8.0,
        pitchMin = -89.5,
        pitchMax = 20.0,
    },

    controls = {
        newsCam = 38,   -- E  (enters the news scaleform while holding the camera)
        exitCam = 177,  -- Backspace
        drop = 73,      -- X  (drops any held props when not in camera mode)
    },

    ticker = {
        headline = 'Breaking News',
        subtitle = 'We bring you the LATEST NEWS live as it happens',
        stationSuffix = 'Weazel News Exclusive',
    },

    textUI = '[E] News Cam',

    -- bridges to external HUD resources so the on-screen HUD doesn't show through the scaleform
    --   qb-hud:  onEnterCamera = function() TriggerEvent('hud:client:ShowUI', false) end
    --   ps-hud:  onEnterCamera = function() exports['ps-hud']:ShowUI(false) end
    hud = {
        onEnterCamera = function() exports['jg-hud']:toggleHud(false) end,
        onExitCamera  = function() exports['jg-hud']:toggleHud(true)  end,
    },

    -- register /cam, /mic, /bmic chat commands. disable to force item-only usage
    enableCommands = true,

    -- leave enabled = false to allow anyone
    jobLock = {
        enabled = false,
        jobs = {
            reporter = 0,
        },
        deniedMessage = 'You must be a Weazel News reporter to use this.',
    },
}
