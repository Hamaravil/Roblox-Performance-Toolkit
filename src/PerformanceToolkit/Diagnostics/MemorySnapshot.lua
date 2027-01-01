--!strict
-- Safe, best-effort snapshot of supported Stats metrics.

local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local MemorySnapshot = {}

export type Snapshot = {
    capturedAt: number,
    instanceCount: number?,
    memoryTrackingEnabled: boolean,
    totalMemoryMb: number?,
    luaHeapMb: number?,
    serverHeartbeatMs: number?,
    note: string?,
}

local function tryRead(callback: () -> any): (boolean, any)
    local ok, value = pcall(callback)
    return ok, value
end

function MemorySnapshot.Capture(): Snapshot
    local enabledOk, memoryTrackingEnabled = tryRead(function()
        return Stats.MemoryTrackingEnabled
    end)

    if not enabledOk then
        memoryTrackingEnabled = false
    end

    local snapshot: Snapshot = {
        capturedAt = os.clock(),
        instanceCount = nil,
        memoryTrackingEnabled = memoryTrackingEnabled == true,
        totalMemoryMb = nil,
        luaHeapMb = nil,
        serverHeartbeatMs = nil,
        note = nil,
    }

    local instanceOk, instanceCount = tryRead(function()
        return Stats.InstanceCount
    end)
    if instanceOk then
        snapshot.instanceCount = instanceCount
    end

    if snapshot.memoryTrackingEnabled then
        local totalOk, totalMemory = tryRead(function()
            return Stats:GetTotalMemoryUsageMb()
        end)
        if totalOk then
            snapshot.totalMemoryMb = totalMemory
        end

        local heapOk, luaHeap = tryRead(function()
            return Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.LuaHeap)
        end)
        if heapOk then
            snapshot.luaHeapMb = luaHeap
        end
    else
        snapshot.note = "Memory tracking is disabled. Enable the MicroProfiler for a later session to inspect memory counters."
    end

    if RunService:IsServer() then
        local heartbeatOk, heartbeatTime = tryRead(function()
            return Stats.HeartbeatTime
        end)
        if heartbeatOk then
            snapshot.serverHeartbeatMs = heartbeatTime * 1000
        end
    end

    return snapshot
end

return MemorySnapshot
