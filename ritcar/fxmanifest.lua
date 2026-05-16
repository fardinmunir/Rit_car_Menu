fx_version 'cerulean'
game 'gta5'

lua54 'yes'

name 'ritcar'
author 'Fardin'
description 'Admin vehicle spawn menu for QBCore'
version '1.0.0'

shared_script 'config.lua'

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {  
    'qb-core',
    'qb-menu'
}