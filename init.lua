package.path = package.path
  .. ';' .. os.getenv('HOME') .. '/.hammerspoon/?.lua'
  .. ';' .. os.getenv('HOME') .. '/.hammerspoon/?/init.lua'
  .. ';' .. os.getenv('HOME') .. '/.hammerspoon/?/?.lua'

local config = require('modal.config')
local registry = require('modal.core.registry')
local runtime = require('modal.core.runtime')
local overlay = require('modal.ui.overlay')
local globalCommands = require('modal.commands.global')
local zedCommands = require('modal.commands.apps.zed')
local safariCommands = require('modal.commands.apps.safari')
local itermCommands = require('modal.commands.apps.iterm')

hs.window.animationDuration = 0

registry.registerGlobal(globalCommands.tree)
registry.registerApp('dev.zed.Zed', zedCommands.tree)
registry.registerApp('com.apple.Safari', safariCommands.tree)
registry.registerApp('com.googlecode.iterm2', itermCommands.tree)

runtime.setup({
  config = config,
  registry = registry,
  overlay = overlay,
})

hs.alert.show('Modal system loaded')
