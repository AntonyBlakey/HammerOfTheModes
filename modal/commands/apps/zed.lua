local N = require('modal.core.node')
local zed = require('modal.actions.zed')
local files = require('modal.backends.files')

local tree = N.Group('Zed', {
  o = N.Group('Open', {
    f = N.Selector('Find File', {
      source = files.findForZed,
      on_select = function(item)
        if item and item.path then zed.openFile(item.path) end
      end,
    }),
  }),

  p = N.Group('Pane', {
    h = N.Command('Focus Left', zed.keystroke({ 'cmd', 'alt' }, 'left')),
    l = N.Command('Focus Right', zed.keystroke({ 'cmd', 'alt' }, 'right')),
    k = N.Command('Focus Up', zed.keystroke({ 'cmd', 'alt' }, 'up')),
    j = N.Command('Focus Down', zed.keystroke({ 'cmd', 'alt' }, 'down')),
  }),

  g = N.Group('Git', {
    p = N.Command('Command Palette', zed.keystroke({ 'cmd', 'shift' }, 'p')),
  }),

  t = N.Group('Task', {
    r = N.Command('Run via Palette', zed.keystroke({ 'cmd', 'shift' }, 'p')),
  }),
})

return { tree = tree }
