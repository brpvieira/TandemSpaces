# TandemSpaces.spoon

A [Hammerspoon](https://hammerspoon.org) Spoon that switches macOS Spaces across all connected monitors simultaneously with a single shortcut, while keeping **Displays have separate Spaces** enabled.

## Features

- **Tandem Switching:** Jump to a specific Space index or step forward/backward across every monitor at the same time.
- **Auto-Provision Spaces:** Automatically checks all connected displays on startup (and whenever monitors are plugged in or unplugged) to ensure a minimum number of user Spaces exist.
- **Wrap-Around Cycling:** Optionally loop from the last Space back to the first (and vice versa) when stepping with previous/next shortcuts.

---

## Prerequisites

1. **Hammerspoon** installed with **Accessibility** permissions granted (**System Settings > Privacy & Security > Accessibility**).
2. In **System Settings > Desktop & Dock** (under *Mission Control*):
   - Keep **Displays have separate Spaces** turned **ON**.
   - Turn **Automatically rearrange Spaces based on most recent use** **OFF** so Space numbers stay predictable.

---

## Installation

1. Create the Spoon directory:
   ```bash
   mkdir -p ~/.hammerspoon/Spoons/TandemSpaces.spoon
   ```
2. Place `init.lua` (and this `README.md`) inside `~/.hammerspoon/Spoons/TandemSpaces.spoon/`.
3. Add the following to your `~/.hammerspoon/init.lua`:
   ```lua
   hs.loadSpoon("TandemSpaces")
   spoon.TandemSpaces:start()
   spoon.TandemSpaces:bindHotkeys({})
   ```
4. Click the Hammerspoon menu bar icon and select **Reload Config**.

---

## Configuration Options

Set any of these properties before calling `:start()`:

| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `minSpaces` | `number` | `2` | Minimum number of standard user Spaces maintained per monitor. |
| `wrapAround` | `boolean` | `true` | Wrap around to the first/last Space when stepping with `prev` or `next`. |
| `startupDelay` | `number` | `1.0` | Seconds to wait after Hammerspoon starts before checking/creating Spaces. |
| `screenChangeDelay` | `number` | `1.5` | Seconds to wait after a monitor is connected/disconnected before checking Spaces. |

---

## Hotkeys

### Default Bindings

| Action | Default Shortcut | Description |
| :--- | :--- | :--- |
| `prev` | `Ctrl + Option + Left` | Switch all monitors to the previous Space. |
| `next` | `Ctrl + Option + Right` | Switch all monitors to the next Space. |
| `space1` | `Ctrl + Option + 1` | Switch all monitors to Space 1. |
| `space2` | `Ctrl + Option + 2` | Switch all monitors to Space 2. |
| `space3` | *(Unbound)* | Switch all monitors to Space 3 (optional). |

### Customizing Hotkeys

Pass a table into `bindHotkeys()` to override defaults, enable `space3`, or disable a shortcut by setting it to `false`:

```lua
hs.loadSpoon("TandemSpaces")
spoon.TandemSpaces.minSpaces = 2
spoon.TandemSpaces.wrapAround = true
spoon.TandemSpaces:start()
spoon.TandemSpaces:bindHotkeys({
    prev   = { {"ctrl", "cmd"}, "left" },
    next   = { {"ctrl", "cmd"}, "right" },
    space1 = { {"ctrl", "cmd"}, "1" },
    space2 = { {"ctrl", "cmd"}, "2" },
    space3 = { {"ctrl", "cmd"}, "3" },
})
```
