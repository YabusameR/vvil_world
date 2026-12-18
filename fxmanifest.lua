fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'vvil_world'
description 'Change the amount of pedestrians, traffic, parked cars, NPC police and the wanted level from an in-game menu (/world)'
author 'Virtual Village'
version '1.0.0'
repository 'https://github.com/YabusameR/vvil_world'

shared_scripts { '@ox_lib/init.lua', 'config.lua', 'locales.lua' }
client_script 'client.lua'
server_script 'server.lua'

dependency 'ox_lib'
