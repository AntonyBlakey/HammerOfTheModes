# Architecture

## Overview

This project implements a modal keyboard system for macOS using Hammerspoon. Two leader keys (`F17` local, `F18` global) activate separate command trees navigated by single-key sequences, with a which-key overlay for discoverability.

## Design principles

### Command graph, not a grammar

Commands are a typed tree of nodes — groups, commands, and selectors. There is no forced verb-object grammar. Some commands are atomic (`s` → Safari), some are short phrases (`w c` → center window), and some involve selection (`f a` → search apps → pick one).

### Local and global are separate

Local leader loads only the focused app's command tree. Global leader loads only the global tree. There is no inheritance or merging between them. This keeps the two modes predictable and distinct.

### Modal capture

When a leader key is pressed, an `hs.eventtap` starts capturing all unmodified keystrokes. Keys are consumed — nothing reaches the focused application. Modified keys (`Cmd+C`, etc.) pass through normally. The modal exits on escape, leader key press, or command execution.

### Overlay is persistent once shown

The which-key overlay appears after a configurable delay. Once visible, it stays on screen and updates in place as the user navigates into subgroups or steps back. There is no timeout — the modal remains active until explicitly cancelled or a command is executed.

## Key capture mechanism

The system uses two layers:

1. **`hs.hotkey.bind`** for the two leader keys (F17/F18). These are always active and toggle the modal on/off.

2. **`hs.eventtap`** for all other keys. This is started when entering the modal and stopped when exiting. It intercepts all `keyDown` events without `cmd`/`alt`/`ctrl` modifiers, consuming them (`return true`). Leader key events are passed through (`return false`) so the hotkey bindings can handle them.

This two-layer approach means the eventtap has zero overhead when the modal is inactive — it is completely stopped, not just guarded by a flag.

## Node types

Defined in `modal/core/node.lua`:

- **Group** — structural node with named children. Renders as a submenu in the overlay.
- **Command** — leaf node with a `run(ctx)` function. Executes and exits the modal.
- **Selector** — opens a chooser for user selection. Has `source(ctx, done)` to produce choices and `on_select(choice, ctx)` to handle the result.

## Runtime lifecycle

```
Leader key pressed
  → enterLeader(mode)
    → build context (app, bundleId, mode)
    → resolve command tree from registry
    → start eventtap
    → schedule overlay (after delay)

Key pressed (via eventtap)
  → look up child node in current group
  → if Group: descend, update overlay
  → if Command: execute, exit modal
  → if Selector: open chooser, exit modal
  → if no match: alert, exit modal

Escape / Leader key pressed
  → exitLeader()
    → stop eventtap
    → hide overlay
    → reset state
```

## Overlay rendering

The overlay is a `hs.canvas` with multiple elements:

1. Rounded rectangle background
2. Border stroke
3. Header text (mode name, app icon for local, breadcrumb trail)
4. Separator line
5. Entry list (key → label, with groups in orange + `…`)
6. Separator line
7. Footer (esc/del hints)

Text is rendered as `hs.styledtext` with per-segment colors. The canvas is recreated on each `show()` call to handle dynamic height based on the number of entries.

## Chooser with search memory

`modal/ui/chooser.lua` wraps `hs.chooser` and adds optional search memory. When a selector specifies `remember = 'name'` and `idField = 'field'`:

- The current query is tracked via `queryChangedCallback`
- On selection, the mapping `lowercase_query → chosen_id` is persisted to `~/.hammerspoon/data/chooser_<name>.json`
- On subsequent uses, when the user types the same query, choices are reordered to place the previously selected item first

This creates muscle-memory-friendly behaviour: the same search string always gives the same default result.

## Window switching

The window backend uses `hs.window.filter.default` (a Hammerspoon singleton that tracks focus events from startup) with `sortByFocusedLast` ordering. The currently focused window is excluded from the list, making the first entry the *previous* window. This gives alt-tab-like back-and-forth switching via the default chooser selection.

Windows from all spaces are included.

## File structure

```
init.lua                     Entrypoint — wires config, registry, runtime
modal/config.lua             User configuration (keys, overlay, colors)
modal/core/
  node.lua                   Node constructors (Group, Command, Selector)
  context.lua                Execution context factory
  registry.lua               Registers global and app-local trees
  runtime.lua                Modal lifecycle, eventtap, overlay scheduling
modal/ui/
  overlay.lua                Canvas-based which-key popup
  renderer.lua               Renders nodes to styled text sections
  chooser.lua                hs.chooser wrapper with search memory
modal/actions/
  windows.lua                Window positioning functions
  zed.lua                    Zed-specific keystroke actions
  browser.lua                URL and search actions
modal/backends/
  windows.lua                Window list from hs.window.filter
  apps.lua                   Running applications with icons
  files.lua                  File search via fd/rg + fzf
  history.lua                Clipboard and Google search history
  snippets.lua               Static text snippets
  quicklinks.lua             Static bookmarked URLs
modal/commands/
  global.lua                 Global command tree
  apps/zed.lua               Zed local commands
  apps/safari.lua            Safari local commands
  apps/iterm.lua             iTerm local commands
```
