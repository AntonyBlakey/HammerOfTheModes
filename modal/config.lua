local M = {
  localLeaderKey = 'F17',
  globalLeaderKey = 'F18',
  showDelaySeconds = 0.35,
  showBundleId = false,
  overlay = {
    width = 320,
    padding = 18,
    radius = 10,
    alpha = 1.0,
    textSize = 15,
    lineHeight = 24,
    font = 'Menlo',
    colors = {
      bg        = { red = 0.99, green = 0.97, blue = 0.93 },
      key       = { red = 0.13, green = 0.38, blue = 0.73 },
      label     = { white = 0.22 },
      group     = { red = 0.80, green = 0.45, blue = 0.10 },
      header    = { white = 0.50 },
      separator = { white = 0.80 },
    },
  },
  clipboardHistoryLimit = 100,
  dataDir = os.getenv('HOME') .. '/.hammerspoon/data',
}

return M
