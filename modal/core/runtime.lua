local node = require('modal.core.node')
local context = require('modal.core.context')
local chooser = require('modal.ui.chooser')
local history = require('modal.backends.history')
local fs = require('modal.util.fs')

local M = {}

local State = {
  active = false,
  mode = nil,
  root = nil,
  current = nil,
  ctx = nil,
  showTimer = nil,
  overlayVisible = false,
}

local config, registry, overlay
local bindings = {}
local modalTap
local chooserOpen = false

local function stopTimer(t)
  if t then t:stop() end
  return nil
end

local function exitLeader()
  State.showTimer = stopTimer(State.showTimer)
  if modalTap then modalTap:stop() end
  overlay:hide()
  State.active = false
  State.mode = nil
  State.root = nil
  State.current = nil
  State.ctx = nil
  State.overlayVisible = false
end

local function scheduleOverlay()
  State.showTimer = stopTimer(State.showTimer)
  State.showTimer = hs.timer.doAfter(config.showDelaySeconds, function()
    if State.active and State.ctx and State.current then
      overlay:show(State.ctx, State.current)
      State.overlayVisible = true
    end
  end)
end

local function rebuildCurrent()
  local n = State.root
  for _, k in ipairs(State.ctx.path) do
    n = n.children[k]
  end
  State.current = n
end

local function runSelector(sel)
  State.showTimer = stopTimer(State.showTimer)
  overlay:hide()
  State.overlayVisible = false

  local function present(choices)
    chooserOpen = true
    chooser.run({
      choices = choices,
      prompt = sel.prompt,
      remember = sel.remember,
      idField = sel.idField,
      on_select = function(choice)
        chooserOpen = false
        if sel.on_select then sel.on_select(choice, State.ctx) end
      end,
    })
  end

  local function done(result)
    if result == nil then return exitLeader() end
    if type(result) == 'table' and result.kind then
      if sel.on_select then sel.on_select(result, State.ctx) end
      exitLeader()
    else
      present(result or {})
      exitLeader()
    end
  end

  sel.source(State.ctx, done)
end

local function executeCurrentKey(keyName)
  if not State.active or not State.current then return end
  local nextNode = State.current.children and State.current.children[keyName] or nil
  if not nextNode then
    hs.alert.show('No binding: ' .. keyName)
    return exitLeader()
  end

  table.insert(State.ctx.path, keyName)

  if node.isGroup(nextNode) then
    rebuildCurrent()
    State.showTimer = stopTimer(State.showTimer)
    overlay:show(State.ctx, State.current)
    State.overlayVisible = true
  elseif node.isCommand(nextNode) then
    local ok, err = pcall(nextNode.run, State.ctx)
    if not ok then hs.alert.show('Action failed'); print(err) end
    exitLeader()
  elseif node.isSelector(nextNode) then
    runSelector(nextNode)
  else
    hs.alert.show('Invalid node')
    exitLeader()
  end
end

local function stepUp()
  if not State.active or not State.ctx then return end
  if #State.ctx.path == 0 then return exitLeader() end
  table.remove(State.ctx.path)
  rebuildCurrent()
  if State.overlayVisible then
    overlay:show(State.ctx, State.current)
  else
    scheduleOverlay()
  end
end

local function enterLeader(mode)
  State.mode = mode
  State.ctx = context.new(mode)
  State.root = (mode == 'global') and registry.effectiveGlobalTree() or registry.effectiveLocalTree(State.ctx.bundleId)
  State.current = State.root
  State.active = true
  State.overlayVisible = false
  if modalTap then modalTap:start() end
  overlay:hide()
  scheduleOverlay()
end

local modalKeyMap = {}
for c in ('abcdefghijklmnopqrstuvwxyz'):gmatch('.') do modalKeyMap[c] = true end
for c in ('0123456789'):gmatch('.') do modalKeyMap[c] = true end
for _, c in ipairs({ 'space', ',', '.', '/', ';', "'", '-', '=', '[', ']', '\\', '`' }) do modalKeyMap[c] = true end

function M.setup(args)
  config = args.config
  registry = args.registry
  overlay = args.overlay.new(config)

  fs.ensureDir(config.dataDir)

  local lastClipboard = nil
  hs.pasteboard.watcher.new(function(value)
    if value and value ~= '' and value ~= lastClipboard then
      lastClipboard = value
      history.pushClipboard(value)
    end
  end):start()

  table.insert(bindings, hs.hotkey.bind({}, config.localLeaderKey, function()
    if chooserOpen then return end
    if State.active then exitLeader() else enterLeader('local') end
  end))
  table.insert(bindings, hs.hotkey.bind({}, config.globalLeaderKey, function()
    if chooserOpen then return end
    if State.active then exitLeader() else enterLeader('global') end
  end))

  local localLeaderCode = hs.keycodes.map[config.localLeaderKey:lower()]
  local globalLeaderCode = hs.keycodes.map[config.globalLeaderKey:lower()]

  modalTap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(event)
    local keyCode = event:getKeyCode()
    if keyCode == localLeaderCode or keyCode == globalLeaderCode then return false end
    local flags = event:getFlags()
    if flags.cmd or flags.alt or flags.ctrl then return false end
    local keyName = hs.keycodes.map[keyCode]
    if not keyName then return true end
    if modalKeyMap[keyName] then
      executeCurrentKey(keyName)
    elseif keyName == 'escape' then
      exitLeader()
    elseif keyName == 'delete' or keyName == 'forwarddelete' then
      stepUp()
    end
    return true
  end)

  hs.hotkey.bind({ 'cmd', 'alt', 'ctrl' }, 'r', function() hs.reload() end)

  hs.application.watcher.new(function(_, eventType)
    if eventType == hs.application.watcher.activated and State.active and State.mode == 'local' then
      enterLeader('local')
    end
  end):start()

  hs.screen.watcher.new(function() if State.overlayVisible then overlay:show(State.ctx, State.current) end end):start()
end

return M
