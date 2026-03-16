local M = {}

function M.choices()
  local apps = hs.application.runningApplications()
  local out = {}
  for _, a in ipairs(apps) do
    local name = a:name() or 'Unknown'
    local bundleId = a:bundleID() or ''
    if name ~= '' then
      table.insert(out, {
        text = name,
        image = bundleId ~= '' and hs.image.imageFromAppBundle(bundleId) or nil,
        bundleId = bundleId,
        app = a,
      })
    end
  end
  table.sort(out, function(x, y) return x.text:lower() < y.text:lower() end)
  return out
end

function M.activate(choice)
  if choice and choice.app then choice.app:activate(true) end
end

return M
