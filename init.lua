--- === TandemSpaces ===
---
--- Switch macOS Spaces across all connected monitors in tandem.

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "TandemSpaces"
obj.version = "1.1"
obj.author = "User"
obj.license = "MIT - https://opensource.org"

-- Configuration
obj.minSpaces = 2
obj.startupDelay = 1.0
obj.screenChangeDelay = 1.5
obj.wrapAround = true

-- Internal state
obj._screenWatcher = nil

local spaces = require("hs.spaces")

--- TandemSpaces:ensureMinimumSpaces([minSpaces])
--- Method
--- Ensures every connected display has at least `minSpaces` standard user spaces.
function obj:ensureMinimumSpaces(minSpaces)
    local targetMin = minSpaces or self.minSpaces
    local screens = hs.screen.allScreens()
    local allSpaces = spaces.allSpaces()
    local addedAny = false

    for _, screen in ipairs(screens) do
        local uuid = screen:getUUID()
        local screenSpaces = allSpaces[uuid] or {}

        local userSpaceCount = 0
        for _, spaceID in ipairs(screenSpaces) do
            if spaces.spaceType(spaceID) == "user" then
                userSpaceCount = userSpaceCount + 1
            end
        end

        local missing = targetMin - userSpaceCount
        for _ = 1, missing do
            spaces.addSpaceToScreen(screen, false)
            addedAny = true
        end
    end

    if addedAny then
        spaces.closeMissionControl()
    end
end

--- TandemSpaces:switchToSpace(targetIndex)
--- Method
--- Switches all monitors to the 1-based Space index `targetIndex`.
function obj:switchToSpace(targetIndex)
    local allSpaces = spaces.allSpaces()
    local screens = hs.screen.allScreens()

    for _, screen in ipairs(screens) do
        local uuid = screen:getUUID()
        local screenSpaces = allSpaces[uuid]

        if screenSpaces and screenSpaces[targetIndex] then
            spaces.gotoSpace(screenSpaces[targetIndex])
        end
    end
end

--- TandemSpaces:stepSpace(direction)
--- Method
--- Moves all monitors forward (+1) or backward (-1) by one Space, with optional wrap-around.
function obj:stepSpace(direction)
    local allSpaces = spaces.allSpaces()
    local activeSpaces = spaces.activeSpaces()
    local screens = hs.screen.allScreens()

    for _, screen in ipairs(screens) do
        local uuid = screen:getUUID()
        local screenSpaces = allSpaces[uuid]
        local currentSpaceID = activeSpaces[uuid]

        if screenSpaces and #screenSpaces > 0 and currentSpaceID then
            local currentIndex = nil
            for i, id in ipairs(screenSpaces) do
                if id == currentSpaceID then
                    currentIndex = i
                    break
                end
            end

            if currentIndex then
                local total = #screenSpaces
                local targetIndex = currentIndex + direction

                if self.wrapAround then
                    -- Lua 1-based modulo wrap: maps 0 -> total, and (total + 1) -> 1
                    targetIndex = ((targetIndex - 1) % total) + 1
                end

                if targetIndex >= 1 and targetIndex <= total and targetIndex ~= currentIndex then
                    spaces.gotoSpace(screenSpaces[targetIndex])
                end
            end
        end
    end
end

--- TandemSpaces:start()
--- Method
--- Runs the initial space check and starts watching for monitor connect/disconnect events.
function obj:start()
    -- Initial startup check
    hs.timer.doAfter(self.startupDelay, function()
        self:ensureMinimumSpaces(self.minSpaces)
    end)

    -- Watch for display changes (plugging/unplugging monitors)
    if self._screenWatcher then
        self._screenWatcher:stop()
    end

    self._screenWatcher = hs.screen.watcher.new(function()
        -- Delay slightly so macOS finishes assigning spaces to the newly connected screen
        hs.timer.doAfter(self.screenChangeDelay, function()
            self:ensureMinimumSpaces(self.minSpaces)
        end)
    end)
    self._screenWatcher:start()

    return self
end

--- TandemSpaces:stop()
--- Method
--- Stops the screen watcher.
function obj:stop()
    if self._screenWatcher then
        self._screenWatcher:stop()
        self._screenWatcher = nil
    end
    return self
end

--- TandemSpaces:bindHotkeys(mapping)
--- Method
--- Binds hotkeys for TandemSpaces using standard Spoon mapping conventions.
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
