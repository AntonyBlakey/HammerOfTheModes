local N = require('modal.core.node')
local win = require('modal.actions.windows')
local windows = require('modal.backends.windows')
local apps = require('modal.backends.apps')
local files = require('modal.backends.files')
local quicklinks = require('modal.backends.quicklinks')
local snippets = require('modal.backends.snippets')

local function open(appName)
  return function() hs.application.launchOrFocus(appName) end
end

local function openURL(url)
  return function() hs.urlevent.openURL(url) end
end

local tree = N.Group('Global', {
  space = N.Command('Spotlight', function() hs.eventtap.keyStroke({ 'cmd' }, 'space') end),

  f = N.Group('Find', {
    a = N.Selector('Find Apps and Commands', {
      prompt = 'Find app…',
      source = function(ctx, done) done(apps.choices()) end,
      on_select = apps.activate,
      remember = 'apps',
      idField = 'bundleId',
    }),
    e = N.Command('Find Emoji & Symbols', openURL('raycast://extensions/raycast/emoji-symbols/search-emoji-symbols')),
    f = N.Selector('Find File', {
      source = files.findGlobal,
      on_select = function(item)
        if item and item.path then hs.execute('/usr/bin/open ' .. string.format('%q', item.path), false) end
      end,
    }),
    m = N.Command('Find in Menu Items', openURL('raycast://extensions/raycast/navigation/search-menu-items')),
    q = N.Selector('Find in Quicklinks', {
      prompt = 'Quicklinks…',
      source = function(ctx, done) done(quicklinks.choices()) end,
      on_select = function(choice) if choice and choice.url then hs.urlevent.openURL(choice.url) end end,
    }),
    s = N.Selector('Find in Snippets', {
      prompt = 'Snippets…',
      source = function(ctx, done) done(snippets.choices()) end,
      on_select = function(choice)
        if choice and choice.value then
          hs.pasteboard.setContents(choice.value)
          hs.eventtap.keyStrokes(choice.value)
        end
      end,
    }),
  }),

  i = N.Command('iTerm', function() hs.application.launchOrFocusByBundleID('com.googlecode.iterm2') end),

  n = N.Command('Raycast Notes', openURL('raycast://extensions/raycast/raycast-notes/raycast-notes')),

  o = N.Group('Open Application', {
    c = N.Group('C', {
      h = N.Command('ChatGPT', open('ChatGPT')),
      o = N.Command('Codex', open('Codex')),
      r = N.Command('Google Chrome', open('Google Chrome')),
    }),
    g = N.Command('GitButler', open('GitButler')),
    j = N.Command('Jump Desktop', open('Jump Desktop')),
    m = N.Group('M', {
      a = N.Command('Mail', open('Mail')),
      e = N.Command('Messages', open('Messages')),
    }),
    n = N.Group('N', {
      a = N.Command('Apple Notes', open('Notes')),
      r = N.Command('Raycast Notes', openURL('raycast://extensions/raycast/raycast-notes/raycast-notes')),
    }),
    o = N.Command('Obsidian', open('Obsidian')),
    s = N.Group('S', {
      a = N.Command('Safari', open('Safari')),
      i = N.Command('Signal', open('Signal')),
    }),
    t = N.Command('Telegram', open('Telegram')),
    z = N.Group('Z', {
      e = N.Command('Zed', open('Zed')),
      o = N.Command('Zotero', open('Zotero')),
    }),
  }),

  r = N.Group('Reload', {
    r = N.Command('Reload Hammerspoon', function() hs.reload() end),
  }),

  s = N.Command('Safari', open('Safari')),

  w = N.Group('Windows', {
    c = N.Command('Center', win.centre),
    d = N.Command('First Third', win.firstThird()),
    e = N.Command('First Two Thirds', win.firstTwoThirds()),
    f = N.Command('Center Third', win.middleThird()),
    g = N.Command('Last Third', win.lastThird()),
    m = N.Command('Maximise', win.toggleFullscreen),
    r = N.Command('Restore', win.restore),
    s = N.Selector('Switch Window', {
      prompt = 'Select window…',
      source = function(ctx, done) done(windows.choices()) end,
      on_select = windows.focus,
    }),
    t = N.Command('Last Two Thirds', win.lastTwoThirds()),
  }),

  z = N.Command('Zed', open('Zed')),
})

return { tree = tree }
