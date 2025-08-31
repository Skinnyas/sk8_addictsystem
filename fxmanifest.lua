fx_version 'cerulean'
game 'gta5'

author 'sk8'
description 'SK8 DEVELOPMENT - Návykový systém (alkohol, drogy) s ox_inventory podporou'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua',
    'client/effects.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/callbacks.lua',
    'server/exports.lua'
}

files {
    'nui/index.html',
    'nui/style.css',
    'nui/script.js'
}

ui_page 'nui/index.html'

dependencies {
    'ox_lib',
    'oxmysql',
    'ox_inventory'
}