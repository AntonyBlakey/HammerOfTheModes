local M = {}

function M.openFile(path)
  if not path or path == '' then return end
  hs.execute('/usr/bin/open -a Zed ' .. string.format('%q', path), false)
end

function M.keystroke(mods, key)
  return function()
    hs.eventtap.keyStroke(mods or {}, key, 0)
  end
end

return M
