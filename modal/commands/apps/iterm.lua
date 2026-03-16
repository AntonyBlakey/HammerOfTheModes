local N = require('modal.core.node')

local function key(mods, k)
  return function() hs.eventtap.keyStroke(mods or {}, k, 0) end
end

local tree = N.Group('iTerm', {
  t = N.Group('Tabs', {
    n = N.Command('New Tab', key({ 'cmd' }, 't')),
    w = N.Command('Close Tab', key({ 'cmd' }, 'w')),
  }),
  p = N.Group('Pane', {
    h = N.Command('Focus Left', key({ 'cmd', 'alt' }, 'left')),
    l = N.Command('Focus Right', key({ 'cmd', 'alt' }, 'right')),
    k = N.Command('Focus Up', key({ 'cmd', 'alt' }, 'up')),
    j = N.Command('Focus Down', key({ 'cmd', 'alt' }, 'down')),
  }),
})

return { tree = tree }
