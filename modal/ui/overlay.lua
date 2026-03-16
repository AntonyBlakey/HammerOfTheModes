local renderer = require('modal.ui.renderer')

local M = {}
M.__index = M

function M.new(config)
  return setmetatable({ config = config, canvas = nil }, M)
end

function M:_screenFrame()
  local win = hs.window.focusedWindow()
  local screen = win and win:screen() or hs.screen.mainScreen()
  return screen:frame()
end

function M:show(ctx, currentNode)
  local p = self.config.overlay
  local frame = self:_screenFrame()
  local sections = renderer.render(ctx, currentNode, self.config)
  local lh = p.lineHeight
  local pad = p.padding
  local gap = 8
  local smallGap = 4
  local sepH = 1
  local indent = 10

  local headerH = sections.headerLines * lh
  local entriesH = sections.entryLines * lh
  local footerH = sections.footerLines * lh
  local totalH = pad + headerH + smallGap + sepH + gap + entriesH + smallGap + sepH + smallGap + footerH + smallGap

  local rect = {
    x = frame.x + (frame.w - p.width) / 2,
    y = frame.y + frame.h * 0.2,
    w = p.width,
    h = totalH,
  }

  local bgColor = (function()
    local bg = {}
    for k, v in pairs(p.colors.bg) do bg[k] = v end
    bg.alpha = p.alpha
    return bg
  end)()

  if self.canvas then
    self.canvas:delete()
    self.canvas = nil
  end

  self.canvas = hs.canvas.new(rect)
  self.canvas:level(hs.canvas.windowLevels.floating)
  self.canvas:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)

  local tw = p.width - pad * 2
  local y = pad

  -- background fill
  self.canvas:appendElements({
    type = 'rectangle', action = 'fill',
    roundedRectRadii = { xRadius = p.radius, yRadius = p.radius },
    fillColor = bgColor,
  })

  -- border
  self.canvas:appendElements({
    type = 'rectangle', action = 'stroke',
    roundedRectRadii = { xRadius = p.radius, yRadius = p.radius },
    strokeColor = { white = 0.60 },
    strokeWidth = 2,
  })

  -- header (icon + text)
  local headerX = pad
  if sections.headerIcon then
    local iconSize = p.lineHeight
    local iconY = y - 4
    self.canvas:appendElements({
      type = 'image', image = sections.headerIcon,
      frame = { x = headerX, y = iconY, w = iconSize, h = iconSize },
    })
    headerX = headerX + iconSize + 6
  end
  self.canvas:appendElements({
    type = 'text', text = sections.header,
    frame = { x = headerX, y = y, w = tw - (headerX - pad), h = headerH },
  })
  y = y + headerH + smallGap

  -- separator 1
  self.canvas:appendElements({
    type = 'rectangle', action = 'fill',
    frame = { x = pad, y = y, w = tw, h = sepH },
    fillColor = p.colors.separator,
  })
  y = y + sepH + gap

  -- entries
  self.canvas:appendElements({
    type = 'text', text = sections.entries,
    frame = { x = pad + indent, y = y, w = tw - indent, h = entriesH },
  })
  y = y + entriesH + smallGap

  -- separator 2
  self.canvas:appendElements({
    type = 'rectangle', action = 'fill',
    frame = { x = pad, y = y, w = tw, h = sepH },
    fillColor = p.colors.separator,
  })
  y = y + sepH + smallGap

  -- footer
  self.canvas:appendElements({
    type = 'text', text = sections.footer,
    frame = { x = pad, y = y, w = tw, h = footerH },
  })

  self.canvas:show()
end

function M:hide()
  if self.canvas then self.canvas:hide() end
end

return M
