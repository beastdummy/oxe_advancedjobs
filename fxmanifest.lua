fx_version 'cerulean'
lua54 'yes'
game 'gta5'

author 'OXE'
description 'Modular jobs backend foundation'
version '0.1.0'

dependencies {
    'ox_lib',
    'qbx_core',
    'ox_inventory',
}

files {
    'web/dist/index.html',
    'web/dist/**/*',
}

ui_page 'web/dist/index.html'

client_scripts {
    'client/main.lua',
}

server_scripts {
    'init.lua',
    'server/main.lua',
}
