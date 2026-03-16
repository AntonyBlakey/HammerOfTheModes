local M = {}

function M.Group(label, children, opts)
  opts = opts or {}
  return {
    kind = 'group',
    label = label,
    children = children or {},
    id = opts.id,
  }
end

function M.Command(label, run, opts)
  opts = opts or {}
  return {
    kind = 'command',
    label = label,
    run = run,
    id = opts.id,
  }
end

function M.Selector(label, spec, opts)
  opts = opts or {}
  return {
    kind = 'selector',
    label = label,
    source = spec.source,
    ui = spec.ui or 'chooser',
    on_select = spec.on_select,
    prompt = spec.prompt,
    remember = spec.remember,
    idField = spec.idField,
    id = opts.id,
  }
end

function M.isGroup(node)
  return type(node) == 'table' and node.kind == 'group' and type(node.children) == 'table'
end

function M.isCommand(node)
  return type(node) == 'table' and node.kind == 'command' and type(node.run) == 'function'
end

function M.isSelector(node)
  return type(node) == 'table' and node.kind == 'selector' and type(node.source) == 'function'
end

function M.clone(node)
  if type(node) ~= 'table' then return node end
  local out = {}
  for k, v in pairs(node) do
    if k == 'children' and type(v) == 'table' then
      local cc = {}
      for ck, cv in pairs(v) do
        cc[ck] = M.clone(cv)
      end
      out[k] = cc
    else
      out[k] = v
    end
  end
  return out
end

return M
