local M = {}

function M.ensureDir(path)
  hs.fs.mkdir(path)
end

function M.basename(path)
  return path:match('([^/]+)$') or path
end

function M.dirname(path)
  return path:match('^(.*)/[^/]+$') or path
end

function M.exists(path)
  return hs.fs.attributes(path) ~= nil
end

return M
