local N = require('modal.core.node')

local function key(mods, k)
  return function() hs.eventtap.keyStroke(mods or {}, k, 0) end
end

local tree = N.Group('Safari', {
  t = N.Group('Tabs', {
    n = N.Command('New Tab', key({ 'cmd' }, 't')),
    w = N.Command('Close Tab', key({ 'cmd' }, 'w')),
    r = N.Command('Reopen Closed Tab', key({ 'cmd', 'shift' }, 't')),
  }),
  b = N.Group('Browser', {
    l = N.Command('Focus Address Bar', key({ 'cmd' }, 'l')),
    f = N.Command('Find on Page', key({ 'cmd' }, 'f')),
  }),
})

return { tree = tree }
