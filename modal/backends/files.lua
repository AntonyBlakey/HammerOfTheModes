local chooser = require('modal.ui.chooser')

local M = {}

local function run(cmd)
  local output, ok = hs.execute(cmd, true)
  if not ok or not output then return {} end
  local items = {}
  for line in output:gmatch('[^\n]+') do
    if line ~= '' then table.insert(items, line) end
  end
  return items
end

function M.findWithFzf(opts)
  opts = opts or {}
  local roots = table.concat(opts.roots or { os.getenv('HOME') }, ' ')
  local command = string.format([[/bin/zsh -lc 'if command -v fd >/dev/null 2>&1; then fd --type f . %s; else rg --files %s; fi | fzf --height=40%% --reverse --prompt=%q']], roots, roots, (opts.prompt or 'file> '))
  local output, ok = hs.execute(command, true)
  if not ok or not output or output == '' then return nil end
  return { kind = 'file', path = output:gsub('%s+$', '') }
end

function M.findForZed(ctx, done)
  local result = M.findWithFzf({ roots = { os.getenv('HOME') .. '/code', os.getenv('HOME') .. '/Documents', os.getenv('HOME') .. '/Desktop' }, prompt = 'zed file> ' })
  done(result)
end

function M.findGlobal(ctx, done)
  local result = M.findWithFzf({ roots = { os.getenv('HOME') .. '/code', os.getenv('HOME') .. '/Documents', os.getenv('HOME') .. '/Desktop' }, prompt = 'file> ' })
  done(result)
end

return M
