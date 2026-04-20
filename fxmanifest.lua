fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'fish (Jenn)'
version '1.0.0'

shared_script '@ox_lib/init.lua'

client_scripts {
    'bridge/client/*.lua',
    'cl_main.lua',
}

server_scripts {
    'bridge/server/*.lua',
    'sv_main.lua',
}

files {
    'config.lua',
}

dependencies {
    'ox_lib',
}
