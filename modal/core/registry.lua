local node = require('modal.core.node')

local M = {
  globalTree = nil,
  apps = {},
}

function M.registerGlobal(tree)
  M.globalTree = tree
end

function M.registerApp(bundleId, tree)
  M.apps[bundleId] = { tree = tree }
end

function M.effectiveLocalTree(bundleId)
  local appDef = M.apps[bundleId]
  if appDef and appDef.tree then
    return appDef.tree
  end
  return node.Group('Local', {})
end

function M.effectiveGlobalTree()
  return M.globalTree
end

return M
