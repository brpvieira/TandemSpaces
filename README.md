
# TandemSpaces.spoon

A [Hammerspoon](https://hammerspoon.org) Spoon that switches macOS Spaces across all connected monitors simultaneously with a single shortcut, while keeping **Displays have separate Spaces** enabled.

## Features

- **Tandem Switching:** Jump to a specific Space index or step forward/backward across every monitor at the same time.
- **Self-Correcting Sync:** Inspects currently active Spaces before switching so monitors stay aligned even if one display was changed manually.
- **Auto-Provision & Monitor Watcher:** Checks all connected displays on startup (and whenever monitors are plugged in or unplugged) to ensure a minimum number of user Spaces exist.
- **Wrap-Around Cycling:** Optionally loop from the last Space back to the first (and vice versa) when stepping with previous/next shortcuts.

---

## Prerequisites

1. **Grant Hammerspoon Accessibility Permissions:**
   - Open **System Settings > Privacy & Security > Accessibility** and toggle **Hammerspoon** **ON**.
2. **Configure Mission Control Display Behavior:**
   - Open **System Settings > Desktop & Dock** and scroll down to the **Mission Control** section.
   - Ensure **Displays have separate Spaces** is turned **ON**.
   - Turn **Automatically rearrange Spaces based on most recent use** **OFF** so Desktop numbers remain fixed.
3. **Create Desktops on Each Monitor:**
   - Open **Mission Control** (`F3` or `Ctrl + Up Arrow`) and add at least 2 Desktops on each monitor.
   - macOS assigns global numbers sequentially across all connected screens (for example, Desktops `1`–`2` on Display 1 and Desktops `3`–`4` on Display 2).
4. **Enable Native Mission Control Shortcuts:**
   - Open **System Settings > Keyboard > Keyboard Shortcuts > Mission Control**.
   - Expand the **Mission Control** dropdown list.
   - Check/enable **Switch to Desktop 1** (`^1`), **Switch to Desktop 2** (`^2`), **Switch to Desktop 3** (`^3`), and **Switch to Desktop 4** (`^4`). *(If you use more than 2 Spaces per monitor, enable the corresponding higher Desktop shortcuts as well.)*

---

## Installation

1. Create the Spoon directory:
   ```bash
   mkdir -p ~/.hammerspoon/Spoons/TandemSpaces.spoon
   ```
2. Place `init.lua` and `README.md` inside `~/.hammerspoon/Spoons/TandemSpaces.spoon/`.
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
| `minSpaces` | `number` | `2` | Minimum number of standard user Spaces expected per monitor. |
| `wrapAround` | `boolean` | `true` | Wrap around to the first/last Space when stepping with `prev` or `next`. |
| `hopDelay` | `number` | `0.4` | Seconds between switching each screen (gives macOS time to initiate the first Space transition). |
| `reverseScreenOrder` | `boolean` | `false` | Set to `true` if macOS assigns Desktop numbers to your secondary monitor before your primary monitor. |
| `startupDelay` | `number` | `1.0` | Seconds to wait after Hammerspoon starts before checking Spaces. |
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
spoon.TandemSpaces.hopDelay = 0.4
spoon.TandemSpaces.reverseScreenOrder = false
spoon.TandemSpaces:start()
spoon.TandemSpaces:bindHotkeys({
    prev   = { {"ctrl", "cmd"}, "left" },
    next   = { {"ctrl", "cmd"}, "right" },
    space1 = { {"ctrl", "cmd"}, "1" },
    space2 = { {"ctrl", "cmd"}, "2" },
    space3 = { {"ctrl", "cmd"}, "3" },
})
```
