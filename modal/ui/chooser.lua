local json = require('modal.util.json')
local config = require('modal.config')

local M = {}

local function loadMemory(name)
  if not name then return {} end
  local items = json.readList(config.dataDir .. '/chooser_' .. name .. '.json')
  return items
end

local function saveMemory(name, memory)
  if not name then return end
  json.writeList(config.dataDir .. '/chooser_' .. name .. '.json', memory)
end

function M.run(spec)
  local allChoices = spec.choices or {}
  local idField = spec.idField or 'text'
  local memory = loadMemory(spec.remember)
  local currentQuery = ''

  local function reorder(query)
    if query == '' then return allChoices end
    local rememberedId = memory[query:lower()]
    if not rememberedId then return allChoices end
    local top, rest = {}, {}
    for _, c in ipairs(allChoices) do
      if c[idField] == rememberedId then
        table.insert(top, c)
      else
        table.insert(rest, c)
      end
    end
    for _, c in ipairs(rest) do table.insert(top, c) end
    return top
  end

  local chooser = hs.chooser.new(function(choice)
    if choice and spec.remember and currentQuery ~= '' then
      local id = choice[idField]
      if id then
        memory[currentQuery:lower()] = id
        saveMemory(spec.remember, memory)
      end
    end
    if spec.on_select then spec.on_select(choice) end
  end)

  chooser:choices(allChoices)
  chooser:searchSubText(spec.searchSubText ~= false)
  chooser:placeholderText(spec.prompt or 'Choose…')
  chooser:width(spec.width or 15)
  chooser:rows(spec.rows or 6)

  if spec.remember then
    chooser:queryChangedCallback(function(query)
      currentQuery = query
      chooser:choices(reorder(query))
    end)
  elseif spec.queryChangedCallback then
    chooser:queryChangedCallback(spec.queryChangedCallback)
  end

  chooser:show()
end

return M
