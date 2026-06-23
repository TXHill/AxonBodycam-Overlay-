fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Grizzz'
description 'Adjustable PNG bodycam overlay with dynamic Axon display states for FiveM'
version '1.21.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js',
    'html/img/bodycam.png',
    'html/img/display_shell.png',
    'html/img/icon_recording.png',
    'html/sounds/axon_body_3_bodycam_so.mp3'
}

client_scripts {
    'config.lua',
    'client.lua'
}
