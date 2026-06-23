local visible = Config.DefaultVisible
local currentState = Config.DefaultState or 'off'
local bodycamEnabled = currentState ~= 'off'
local offToken = 0
local editMode = false
local controlMode = false
local currentAudioVolume = Config.AudioVolume or 0.85

local function sendBodycamState(show)
    SendNUIMessage({
        action = 'setBodycam',
        visible = show,
        state = currentState,
        battery = Config.BatteryPercent or 95,
        showTopDisplay = Config.ShowTopDisplay ~= false
    })
end

local function hideOverlay()
    visible = false
    SendNUIMessage({ action = 'hideBodycam' })
end

local function playBodycamAudio()
    if Config.EnableBodycamAudio == false then return end

    SendNUIMessage({
        action = 'playBodycamAudio',
        volume = currentAudioVolume
    })
end

local function clampAudioVolume(value)
    if value < 0.0 then return 0.0 end
    if value > 1.0 then return 1.0 end
    return value
end

local function showVolume()
    SendNUIMessage({
        action = 'showVolume',
        percent = math.floor((currentAudioVolume * 100.0) + 0.5)
    })
end

local function setBodycamState(state, show)
    currentState = state
    visible = show ~= false
    bodycamEnabled = state ~= 'off'
    sendBodycamState(visible)
end

local function getOnState()
    if Config.VehicleReadyMode then
        return IsPedInAnyVehicle(PlayerPedId(), false) and 'ready' or 'recording'
    end

    return 'ready'
end

local function setEditMode(enabled)
    editMode = enabled == true

    if editMode and not visible then
        visible = true
        sendBodycamState(true)
    end

    SetNuiFocus(editMode, editMode)
    SendNUIMessage({
        action = 'setEditMode',
        enabled = editMode
    })
end

local function setControlMode(enabled)
    controlMode = enabled == true

    if controlMode and not visible then
        visible = true
        sendBodycamState(true)
    end

    if controlMode and editMode then
        editMode = false
        SendNUIMessage({ action = 'setEditMode', enabled = false })
    end

    SetNuiFocus(controlMode, controlMode)
    SendNUIMessage({
        action = 'setControlMode',
        enabled = controlMode
    })
end

local function scheduleOffHide()
    if not Config.HideOffAfterMs or Config.HideOffAfterMs <= 0 then return end

    offToken = offToken + 1
    local token = offToken

    CreateThread(function()
        Wait(Config.HideOffAfterMs)
        if token == offToken and not bodycamEnabled and currentState == 'off' then
            hideOverlay()
        end
    end)
end

CreateThread(function()
    Wait(1000)

    SendNUIMessage({ action = 'preloadBodycamAudio' })

    if visible then
        sendBodycamState(true)
    end
end)

-- Power button behavior:
-- OFF -> READY / buffering mode
-- READY or RECORDING -> OFF/shutoff phase. Camera PNG stays visible, but display/LEDs are hidden.
local function toggleBodycamPower()
    if currentState == 'off' or not visible then
        setBodycamState(getOnState(), true)

        if Config.PlayAudioOnF7ReadyState ~= false then
            playBodycamAudio()
        end
    else
        -- Shutoff phase: no Axon display or triad LEDs.
        setBodycamState('off', true)
        scheduleOffHide()
    end
end

RegisterCommand(Config.ToggleCommand, function()
    toggleBodycamPower()
end, false)

-- Activation/record button behavior:
-- READY -> STEALTH RECORDING
-- STEALTH RECORDING -> READY
-- OFF/hidden -> STEALTH RECORDING
RegisterCommand(Config.RecordCommand, function()
    if currentState == 'recording' then
        setBodycamState('ready', true)
    else
        setBodycamState('recording', true)

        if Config.PlayAudioOnRecordCommand ~= false then
            playBodycamAudio()
        end
    end
end, false)

RegisterCommand(Config.HideCommand, function()
    hideOverlay()
end, false)

RegisterCommand(Config.ShowCommand, function()
    visible = true
    sendBodycamState(true)
end, false)

RegisterCommand(Config.StateCommand, function(_, args)
    local state = args[1]

    if state ~= 'ready' and state ~= 'off' and state ~= 'recording' then
        print('Usage: /' .. Config.StateCommand .. ' ready|off|recording')
        return
    end

    setBodycamState(state, true)

    if state == 'off' then
        scheduleOffHide()
    end
end, false)

RegisterCommand(Config.EditCommand, function()
    setEditMode(not editMode)
end, false)

RegisterCommand(Config.ControlsCommand, function()
    setControlMode(not controlMode)
end, false)

RegisterCommand(Config.ResetCommand, function()
    SendNUIMessage({ action = 'resetLayout' })
end, false)

RegisterNUICallback('exitEdit', function(_, cb)
    setEditMode(false)
    cb('ok')
end)

RegisterNUICallback('exitControls', function(_, cb)
    setControlMode(false)
    cb('ok')
end)

RegisterNUICallback('volumeUp', function(_, cb)
    currentAudioVolume = clampAudioVolume(currentAudioVolume + (Config.VolumeStep or 0.05))
    showVolume()
    cb('ok')
end)

RegisterNUICallback('volumeDown', function(_, cb)
    currentAudioVolume = clampAudioVolume(currentAudioVolume - (Config.VolumeStep or 0.05))
    showVolume()
    cb('ok')
end)

RegisterNUICallback('powerButton', function(_, cb)
    toggleBodycamPower()
    cb('ok')
end)

if Config.AudioTestCommand and Config.AudioTestCommand ~= '' then
    RegisterCommand(Config.AudioTestCommand, function()
        playBodycamAudio()
    end, false)
end

if Config.ControlsKey and Config.ControlsKey ~= '' then
    RegisterKeyMapping(Config.ControlsCommand, 'Enable bodycam mouse controls', 'keyboard', Config.ControlsKey)
end

if Config.DefaultKey and Config.DefaultKey ~= '' then
    RegisterKeyMapping(Config.ToggleCommand, 'Power bodycam overlay / buffering mode', 'keyboard', Config.DefaultKey)
end

if Config.RecordKey and Config.RecordKey ~= '' then
    RegisterKeyMapping(Config.RecordCommand, 'Toggle bodycam stealth recording mode', 'keyboard', Config.RecordKey)
end

CreateThread(function()
    while true do
        Wait(500)

        if Config.VehicleReadyMode and bodycamEnabled and visible then
            local nextState = getOnState()
            if nextState ~= currentState then
                setBodycamState(nextState, true)
            end
        end
    end
end)
