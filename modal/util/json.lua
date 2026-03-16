local M = {}

function M.readList(path)
  if not hs.fs.attributes(path) then return {} end
  local f = io.open(path, 'r')
  if not f then return {} end
  local content = f:read('*a')
  f:close()
  local ok, decoded = pcall(function() return hs.json.decode(content) end)
  if ok and type(decoded) == 'table' then return decoded end
  return {}
end

function M.writeList(path, items)
  local f = io.open(path, 'w')
  if not f then return false end
  f:write(hs.json.encode(items, true))
  f:close()
  return true
end

function M.pushUnique(path, value, limit)
  if not value or value == '' then return end
  local items = M.readList(path)
  local out = { value }
  for _, item in ipairs(items) do
    if item ~= value then
      table.insert(out, item)
    end
    if #out >= limit then break end
  end
  M.writeList(path, out)
end

return M
