local M = {}

function M.new(mode)
  local app = hs.application.frontmostApplication()
  return {
    mode = mode,
    app = app,
    appName = app and app:name() or 'Unknown',
    bundleId = app and app:bundleID() or nil,
    path = {},
    payload = nil,
  }
end

return M
