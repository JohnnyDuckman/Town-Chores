fx_version 'adamant'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
game 'rdr3'
lua54 'yes'

author 'TheOneSauce'
description 'Strawberry Chores - Multi Chore Framework (ox_lib + ox_target + rsg-core)'
version '1.0.0'

shared_scripts {
  '@ox_lib/init.lua',
  'config.lua'
}

client_scripts { 'client.lua' }
server_scripts { 'server.lua' }

dependencies {
  'ox_lib',
  'ox_target',
  'rsg-core'
}