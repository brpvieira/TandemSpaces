--- === TandemSpaces =
---
--- Switch macOS Spaces across all connected monitors in tandem.

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "TandemSpaces"
obj.version = "1.0"
obj.author = "Bernardo Vieira"
obj.license = "MIT - https://opensource.org"

-- Configuration
obj.minSpaces = 2
obj.startupDelay = 1.0
obj.screenChangeDelay = 1.5
obj.wrapAround = true
obj.hopDelay = 0.4 -- Seconds between switching each screen (allows macOS animation to start)
obj.reverseScreenOrder = false -- Set to true if Display 1 & 2 are swapped in macOS Desktop numbering

-- Internal state
obj._screenWatcher = nil

local spaces = require("hs.spaces")

--- Helper: Return screens in macOS Mission Control order
local function getOrderedScreens(reverse)
    local screens = hs.screen.allScreens()
    local primary = hs.screen.primaryScreen()

    table.sort(screens, function(a, b)
        if a:id() == primary:id() then return true end
        if b:id() == primary:id() then return false end
        local fa, fb = a:frame(), b:frame()
        if fa.x ~= fb.x then return fa.x < fb.x end
        return fa.y < fb.y
    end)

    if reverse and #screens > 1 then
        local reversed = {}
        for i = #screens, 1, -1 do
            table.insert(reversed, screens[i])
        end
        return reversed
    end

    return screens
end

--- Helper: Get sorted list of user space IDs for a given screen UUID
local function getUserSpacesForScreen(allSpaces, uuid)
    local raw = allSpaces[uuid] or {}
    local userSpaces = {}
    for _, id in ipairs(raw) do
        if spaces.spaceType(id) == "user" then
            table.insert(userSpaces, id)
        end
    end
    return userSpaces
end

--- Helper: Send keystrokes to each monitor in sequence and restore cursor
local function sendKeysToScreens(actions, hopDelay)
    local originalPos = hs.mouse.absolutePosition()

    for i, item in ipairs(actions) do
        local frame = item.screen:frame()
        local center = { x = frame.x + (frame.w / 2), y = frame.y + (frame.h / 2) }

        hs.timer.doAfter(hopDelay * (i - 1), function()
            hs.mouse.absolutePosition(center)
            hs.timer.doAfter(0.05, function()
                hs.eventtap.keyStroke(item.mods, item.key, 0)
            end)
        end)
    end

    hs.timer.doAfter((hopDelay * #actions) + 0.08, function()
        hs.mouse.absolutePosition(originalPos)
    end)
end

--- TandemSpaces:ensureMinimumSpaces([minSpaces])
function obj:ensureMinimumSpaces(minSpaces)
    local targetMin = minSpaces or self.minSpaces
    local screens = getOrderedScreens(self.reverseScreenOrder)
    local allSpaces = spaces.allSpaces()

    for _, screen in ipairs(screens) do
        local userSpaces = getUserSpacesForScreen(allSpaces, screen:getUUID())
        if #userSpaces < targetMin then
            for _ = 1, (targetMin - #userSpaces) do
                spaces.addSpaceToScreen(screen, false)
            end
        end
    end

    hs.timer.doAfter(0.5, function()
        local updatedSpaces = spaces.allSpaces()
        local needsManualAdd = false
        for _, screen in ipairs(getOrderedScreens(self.reverseScreenOrder)) do
            local userSpaces = getUserSpacesForScreen(updatedSpaces, screen:getUUID())
            if #userSpaces < targetMin then
                needsManualAdd = true
            end
        end

        if needsManualAdd then
            spaces.closeMissionControl()
            hs.alert.show("TandemSpaces: Add Desktop 2 on each monitor via Mission Control (F3)", 4)
        end
    end)
end

--- TandemSpaces:switchToSpace(targetIndex)
--- Inspects activeSpaces() and switches only the monitors not currently on `targetIndex`.
function obj:switchToSpace(targetIndex)
    local allSpaces = spaces.allSpaces()
    local activeSpaces = spaces.activeSpaces()
    local screens = getOrderedScreens(self.reverseScreenOrder)
    local actions = {}
    local globalOffset = 0

    for _, screen in ipairs(screens) do
        local uuid = screen:getUUID()
        local userSpaces = getUserSpacesForScreen(allSpaces, uuid)
        local currentSpaceID = activeSpaces[uuid]

        if userSpaces[targetIndex] then
            if currentSpaceID ~= userSpaces[targetIndex] then
                local globalDesktopNum = globalOffset + targetIndex
                if globalDesktopNum <= 9 then
                    table.insert(actions, {
                        screen = screen,
                        mods = {"ctrl"},
                        key = tostring(globalDesktopNum)
                    })
                end
            end
        end
        globalOffset = globalOffset + #userSpaces
    end

    if #actions > 0 then
        sendKeysToScreens(actions, self.hopDelay)
    end
end

--- TandemSpaces:stepSpace(direction)
--- Steps forward (+1) or backward (-1) across all monitors, syncing to the primary screen's target index.
function obj:stepSpace(direction)
    local allSpaces = spaces.allSpaces()
    local activeSpaces = spaces.activeSpaces()
    local screens = getOrderedScreens(self.reverseScreenOrder)

    if #screens == 0 then return end

    -- Determine target index based on the primary screen so both monitors stay aligned
    local primary = hs.screen.primaryScreen()
    local primaryUUID = primary:getUUID()
    local primarySpaces = getUserSpacesForScreen(allSpaces, primaryUUID)
    local primaryCurrentID = activeSpaces[primaryUUID]
    local total = #primarySpaces

    if total == 0 or not primaryCurrentID then return end

    local currentIndex = 1
    for i, id in ipairs(primarySpaces) do
        if id == primaryCurrentID then
            currentIndex = i
            break
        end
    end

    local targetIndex = currentIndex + direction
    if self.wrapAround then
        targetIndex = ((targetIndex - 1) % total) + 1
    else
        targetIndex = math.max(1, math.min(total, targetIndex))
    end

    self:switchToSpace(targetIndex)
end

--- TandemSpaces:start()
function obj:start()
    hs.timer.doAfter(self.startupDelay, function()
        self:ensureMinimumSpaces(self.minSpaces)
    end)

    if self._screenWatcher then
        self._screenWatcher:stop()
    end

    self._screenWatcher = hs.screen.watcher.new(function()
        hs.timer.doAfter(self.screenChangeDelay, function()
            self:ensureMinimumSpaces(self.minSpaces)
        end)
    end)
    self._screenWatcher:start()

    return self
end

--- TandemSpaces:stop()
function obj:stop()
    if self._screenWatcher then
        self._screenWatcher:stop()
        self._screenWatcher = nil
    end
    return self
end

--- TandemSpaces:bindHotkeys(mapping)
function obj:bindHotkeys(mapping)
    local defaults = {
        prev   = { {"ctrl", "alt"}, "left" },
        next   = { {"ctrl", "alt"}, "right" },
        space1 = { {"ctrl", "alt"}, "1" },
        space2 = { {"ctrl", "alt"}, "2" },
    }

    local keys = {}
    for action, binding in pairs(defaults) do
        keys[action] = binding
    end
    if mapping then
        for action, binding in pairs(mapping) do
            keys[action] = binding
        end
    end

    local spec = {
        prev   = function() self:stepSpace(-1) end,
        next   = function() self:stepSpace(1) end,
        space1 = function() self:switchToSpace(1) end,
        space2 = function() self:switchToSpace(2) end,
        space3 = function() self:switchToSpace(3) end,
    }

    local activeSpec = {}
    local activeKeys = {}
    for action, binding in pairs(keys) do
        if binding and spec[action] then
            activeSpec[action] = spec[action]
            activeKeys[action] = binding
        end
    end

    hs.spoons.bindHotkeysToSpec(activeSpec, activeKeys)
    return self
end

return obj
