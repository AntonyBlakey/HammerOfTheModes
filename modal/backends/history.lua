local json = require('modal.util.json')
local fs = require('modal.util.fs')
local config = require('modal.config')

local M = {}

fs.ensureDir(config.dataDir)

local function path(name)
  return config.dataDir .. '/' .. name .. '.json'
end

function M.pushGoogle(query)
  json.pushUnique(path('google_history'), query, 80)
end

function M.googleChoices()
  local items = json.readList(path('google_history'))
  local out = {}
  for _, q in ipairs(items) do table.insert(out, { text = q, subText = 'Google history', value = q }) end
  return out
end

function M.pushClipboard(text)
  json.pushUnique(path('clipboard_history'), text, config.clipboardHistoryLimit)
end

function M.clipboardChoices()
  local items = json.readList(path('clipboard_history'))
  local out = {}
  for _, item in ipairs(items) do
    local title = item:gsub('%s+', ' ')
    if #title > 100 then title = title:sub(1, 100) .. '…' end
    table.insert(out, { text = title, subText = 'Clipboard history', value = item })
  end
  return out
end

return M
