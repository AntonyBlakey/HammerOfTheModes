local M = {}

function M.choices()
  local focused = hs.window.focusedWindow()
  local focusedId = focused and focused:id() or nil
  local wins = hs.window.filter.default:getWindows(hs.window.filter.sortByFocusedLast)
  local out = {}
  for _, win in ipairs(wins) do
    local title = win:title() or ''
    local app = win:application()
    if title ~= '' and win:id() ~= focusedId then
      local bundleId = app and app:bundleID()
      table.insert(out, {
        text = title,
        image = bundleId and hs.image.imageFromAppBundle(bundleId) or nil,
        win = win,
      })
    end
  end
  return out
end

function M.focus(choice)
  if not choice or not choice.win then return end
  local win = choice.win
  local app = win:application()
  if app then app:activate(true) end
  win:focus()
end

return M
