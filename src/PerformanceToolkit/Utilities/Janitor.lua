--!strict
-- Small resource cleanup helper for connections, Instances, threads and callbacks.

local Janitor = {}
Janitor.__index = Janitor

local function cleanupTask(item: any)
    local itemType = typeof(item)

    if type(item) == "function" then
        item()
    elseif itemType == "RBXScriptConnection" then
        item:Disconnect()
    elseif itemType == "Instance" then
        item:Destroy()
    elseif type(item) == "thread" then
        task.cancel(item)
    elseif type(item) == "table" then
        if type(item.Disconnect) == "function" then
            item:Disconnect()
        elseif type(item.Destroy) == "function" then
            item:Destroy()
        elseif type(item.Cleanup) == "function" then
            item:Cleanup()
        else
            error("Table task must provide Disconnect(), Destroy(), or Cleanup()")
        end
    else
        error("Unsupported cleanup task type: " .. itemType)
    end
end

function Janitor.new()
    return setmetatable({
        _tasks = {},
        _destroyed = false,
    }, Janitor)
end

function Janitor:Add(item: any)
    assert(not self._destroyed, "Cannot add tasks to a destroyed Janitor")
    assert(item ~= nil, "Cannot add nil to Janitor")
    table.insert(self._tasks, item)
    return item
end

function Janitor:Cleanup()
    if self._destroyed then
        return
    end

    self._destroyed = true

    for index = #self._tasks, 1, -1 do
        local item = self._tasks[index]
        local ok, err = pcall(cleanupTask, item)
        if not ok then
            warn("[PerformanceToolkit.Janitor] Cleanup error: " .. tostring(err))
        end
        self._tasks[index] = nil
    end
end

function Janitor:Destroy()
    self:Cleanup()
end

return Janitor
