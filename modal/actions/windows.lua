local M = {}

local state = { framesByWindowId = {} }

local function focused()
  return hs.window.focusedWindow()
end

local function saveFrame(win)
  if not win then return end
  local id = win:id()
  if not id then return end
  local f = win:frame()
  state.framesByWindowId[id] = { x = f.x, y = f.y, w = f.w, h = f.h }
end

local function move(rect)
  return function()
    local win = focused()
    if not win then return hs.alert.show('No focused window') end
    saveFrame(win)
    win:moveToUnit(rect)
  end
end

function M.firstThird() return move(hs.geometry.unitrect(0, 0, 1/3, 1)) end
function M.middleThird() return move(hs.geometry.unitrect(1/3, 0, 1/3, 1)) end
function M.lastThird() return move(hs.geometry.unitrect(2/3, 0, 1/3, 1)) end
function M.firstTwoThirds() return move(hs.geometry.unitrect(0, 0, 2/3, 1)) end
function M.lastTwoThirds() return move(hs.geometry.unitrect(1/3, 0, 2/3, 1)) end

function M.centre()
  local win = focused()
  if not win then return hs.alert.show('No focused window') end
  saveFrame(win)
  local sf = win:screen():frame()
  local f = win:frame()
  win:setFrame({ x = sf.x + math.floor((sf.w - f.w) / 2), y = sf.y + math.floor((sf.h - f.h) / 2), w = f.w, h = f.h }, 0)
end

function M.restore()
  local win = focused()
  if not win then return hs.alert.show('No focused window') end
  local saved = state.framesByWindowId[win:id()]
  if not saved then return hs.alert.show('No saved frame') end
  if win:isFullScreen() then win:setFullScreen(false) end
  win:setFrame(saved, 0)
end

function M.toggleFullscreen()
  local win = focused()
  if not win then return hs.alert.show('No focused window') end
  if not win:isFullScreen() then saveFrame(win) end
  win:setFullScreen(not win:isFullScreen())
end

return M
