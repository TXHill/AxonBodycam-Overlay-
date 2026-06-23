Config = {}

-- Commands
Config.ToggleCommand = 'bodycam'         -- /bodycam powers the overlay on/off. On = READY / buffering mode.
Config.RecordCommand = 'bodycamrecord'   -- /bodycamrecord toggles READY <-> STEALTH RECORDING.
Config.HideCommand = 'bodycamhide'       -- /bodycamhide hides the overlay without changing the state.
Config.ShowCommand = 'bodycamshow'       -- /bodycamshow shows the overlay again.
Config.StateCommand = 'bodycamstate'     -- /bodycamstate ready/off/recording
Config.EditCommand = 'bodycamedit'       -- /bodycamedit enables mouse resize/move mode.
Config.ResetCommand = 'bodycamreset'     -- /bodycamreset resets PNG size/position.

-- Optional keybinds. Players can change these in FiveM keybind settings.
Config.DefaultKey = 'F7'                 -- Power / show READY.
Config.RecordKey = 'F9'                  -- Toggle recording / stealth mode.

-- Overlay behavior
Config.DefaultVisible = false
Config.DefaultState = 'off'              -- off, ready, or recording
Config.HideOffAfterMs = 0                -- 0 = keep red OFF state visible. Example: 2500 hides after 2.5 seconds.

-- Axon-style top display
Config.ShowTopDisplay = true
Config.BatteryPercent = 95               -- What the top display shows.

-- If true, while bodycam is toggled ON:
-- inside a vehicle = green READY / buffering
-- on foot = red STEALTH RECORDING
-- If false, use /bodycamrecord to switch READY <-> STEALTH RECORDING.
Config.VehicleReadyMode = false


-- Audio
Config.EnableBodycamAudio = true
Config.AudioVolume = 0.85

-- F7 now switches green READY <-> shutoff phase.
-- This is kept for compatibility, but the power-off phase is silent by default.
Config.PlayAudioOnF7RedState = false

-- Set this true if you also want audio when F7 switches into green READY.
Config.PlayAudioOnF7ReadyState = true

-- This plays the same sound when /bodycamrecord or F9 switches into STEALTH RECORDING.
Config.PlayAudioOnRecordCommand = true

Config.AudioTestCommand = 'bodycamaudio' -- /bodycamaudio tests the uploaded sound.


-- Mouse controls for the PNG camera side buttons.
Config.ControlsCommand = 'bodycamcontrols'  -- /bodycamcontrols enables clickable button mode.
Config.ControlsKey = 'F10'                  -- Optional keybind for clickable button mode.
Config.VolumeStep = 0.05                    -- Volume change per click. 0.05 = 5%.
