fx_version 'cerulean'
game 'gta5'

author 'Noxilis'
version "1.0.0"


ui_page 'html/index.html'

files {
'html/index.html',
  'html/logo.png',
  'html/logob.png',
}

client_scripts {
  'client.lua'
}

server_scripts {
  '@oxmysql/lib/MySQL.lua',
  'server.lua'
}

dependency 'es_extended'
