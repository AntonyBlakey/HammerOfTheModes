# Hammerspoon Modal System

A modal, discoverable, keyboard-driven control system for macOS. Press a leader key to enter a command mode, then type key sequences to execute actions — like Vim's leader key, but for your whole machine.

## Quick start

1. Copy this directory to `~/.hammerspoon/`
2. Reload Hammerspoon (`Cmd+Alt+Ctrl+R`)
3. Press `F18` to open the global which-key overlay
4. Press `F17` to open the local (app-specific) overlay

## Leader keys

| Key   | Mode   | Description |
|-------|--------|-------------|
| `F17` | Local  | App-specific commands for the focused application |
| `F18` | Global | Machine-wide commands (windows, find, launch, etc.) |

Local and global modes are entirely separate — local shows only commands registered for the current app, global shows only global commands.

## Global key map

| Key     | Action |
|---------|--------|
| `␣`     | Spotlight |
| `f`     | Find … (apps, files, emoji, menu items, quicklinks, snippets) |
| `i`     | iTerm |
| `n`     | Raycast Notes |
| `o`     | Open Application … (nested app launcher) |
| `r r`   | Reload Hammerspoon |
| `s`     | Safari |
| `w`     | Windows … (thirds, center, maximise, restore, switch) |
| `z`     | Zed |

## App-local key maps

### Zed (`F17`)

| Key   | Action |
|-------|--------|
| `o f` | Find and open file |
| `p`   | Pane focus (h/l/k/j) |
| `g p` | Git command palette |
| `t r` | Task run via palette |

### Safari (`F17`)

| Key   | Action |
|-------|--------|
| `t`   | Tabs (new, close, reopen) |
| `b`   | Browser (address bar, find) |

### iTerm (`F17`)

| Key   | Action |
|-------|--------|
| `t`   | Tabs (new, close) |
| `p`   | Pane focus (h/l/k/j) |

## Navigation

While the which-key overlay is showing:

- **Type a key** to execute a command or enter a subgroup
- **Escape** cancels and exits the modal
- **Delete/Backspace** goes back one level
- **Leader key** (either) cancels the modal
- All other keypresses are consumed — nothing leaks to the focused app

The overlay appears after a short delay (350ms by default). Once visible, it stays on screen and updates in place as you navigate into subgroups. There is no timeout — the modal stays active until you execute a command or cancel.

## Which-key overlay

The overlay displays available bindings in a centered popup with:

- A header showing the mode (`Global` or the app name with icon for local)
- Breadcrumb trail when navigating into subgroups (e.g. `Global → w`)
- Arrow-separated entries: `key → action`
- Groups shown in orange with `…` suffix
- Footer with escape/delete hints

### Configuring the overlay

All overlay settings are in `modal/config.lua`:

```lua
overlay = {
  width = 320,           -- popup width in pixels
  padding = 18,          -- inner padding
  radius = 10,           -- corner radius
  alpha = 1.0,           -- opacity (0.0–1.0)
  textSize = 15,         -- font size
  lineHeight = 24,       -- line height for entries
  font = 'Menlo',        -- monospace font name
  colors = {
    bg        = { red = 0.99, green = 0.97, blue = 0.93 },  -- background (creme)
    key       = { red = 0.13, green = 0.38, blue = 0.73 },  -- key characters (blue)
    label     = { white = 0.22 },                             -- command labels (dark)
    group     = { red = 0.80, green = 0.45, blue = 0.10 },  -- group labels (orange)
    header    = { white = 0.50 },                             -- header/arrows (grey)
    separator = { white = 0.80 },                             -- divider lines
  },
},
```

**Colors** use Hammerspoon's color format: `{ white = N }` for greyscale, `{ red = N, green = N, blue = N }` for RGB, where N is 0.0–1.0.

**Timing**: `showDelaySeconds` controls how long after pressing the leader key before the overlay appears. Set to `0` for instant display.

## Chooser

Selectors (find app, switch window, quicklinks, etc.) open a compact search popup powered by `hs.chooser`. The chooser:

- Shows app icons where applicable
- Defaults the window switcher to the previous window for quick alt-tab behaviour
- Includes all windows across all spaces
- Remembers search selections — type the same query again and the previously chosen result appears first

Chooser dimensions are configured in `modal/ui/chooser.lua` (default: 15% screen width, 6 rows).

## Defining commands

Commands are defined as a tree of nodes in `modal/commands/`. Three node types:

```lua
local N = require('modal.core.node')

-- Leaf command: runs a function
N.Command('Label', function(ctx) ... end)

-- Group: contains child nodes keyed by single characters
N.Group('Label', {
  a = N.Command('Do thing', fn),
  b = N.Group('Submenu', { ... }),
})

-- Selector: opens a chooser for user selection
N.Selector('Label', {
  prompt = 'Search…',
  source = function(ctx, done) done(choices) end,
  on_select = function(choice, ctx) ... end,
  remember = 'memory_name',   -- optional: persist query→selection mapping
  idField = 'fieldName',      -- optional: which choice field to use as ID
})
```

### Adding a global command

Edit `modal/commands/global.lua` and add entries to the tree.

### Adding an app-local command

1. Create `modal/commands/apps/myapp.lua` returning `{ tree = N.Group(...) }`
2. Register in `init.lua`: `registry.registerApp('com.example.myapp', myappCommands.tree)`

Find an app's bundle ID with: `mdls -name kMDItemCFBundleIdentifier /Applications/MyApp.app`

## Dependencies

For file search, install at least one of:

- `fd` (recommended)
- `ripgrep` (`rg --files`)

For interactive file narrowing:

- `fzf`

Some global commands delegate to Raycast via `raycast://` URLs. These require [Raycast](https://raycast.com) to be installed.

## Project structure

```
init.lua                    -- entrypoint
modal/
  config.lua                -- all user configuration
  core/
    node.lua                -- Group, Command, Selector constructors
    context.lua             -- execution context (mode, app, path)
    registry.lua            -- registers global and app trees
    runtime.lua             -- modal lifecycle, key capture, eventtap
  ui/
    overlay.lua             -- which-key canvas popup
    renderer.lua            -- renders nodes to styled text
    chooser.lua             -- hs.chooser wrapper with search memory
  actions/
    windows.lua             -- window positioning (thirds, center, etc.)
    zed.lua                 -- Zed-specific actions
    browser.lua             -- URL/search actions
  backends/
    windows.lua             -- window list with focus ordering
    apps.lua                -- running applications with icons
    files.lua               -- file search via fd/rg + fzf
    history.lua             -- clipboard and search history
    snippets.lua            -- text snippets
    quicklinks.lua          -- bookmarked URLs
  commands/
    global.lua              -- global key map
    apps/
      zed.lua               -- Zed local commands
      safari.lua            -- Safari local commands
      iterm.lua             -- iTerm local commands
```
