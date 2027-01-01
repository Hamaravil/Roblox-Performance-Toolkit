--!strict
-- Client-side frame-rate sampler. This module does not create UI.

local RunService = game:GetService("RunService")

local FPSMonitor = {}
FPSMonitor.__index = FPSMonitor

export type Snapshot = {
    fps: number,
    frameTimeMs: number,
    minFps: number,
    maxFps: number,
    sampleCount: number,
    isRunning: boolean,
}

export type Options = {
    sampleInterval: number?,
    historySize: number?,
}

function FPSMonitor.new(options: Options?)
    options = options or {}

    local sampleInterval = options.sampleInterval or 1
    local historySize = options.historySize or 10

    assert(type(sampleInterval) == "number" and sampleInterval > 0, "sampleInterval must be > 0")
    assert(type(historySize) == "number" and historySize >= 1 and historySize % 1 == 0, "historySize must be a positive integer")

    return setmetatable({
        _sampleInterval = sampleInterval,
        _historySize = historySize,
        _history = {},
        _historyIndex = 0,
        _historyCount = 0,
        _elapsed = 0,
        _frames = 0,
        _connection = nil,
        _callback = nil,
        _snapshot = {
            fps = 0,
            frameTimeMs = 0,
            minFps = 0,
            maxFps = 0,
            sampleCount = 0,
            isRunning = false,
        },
    }, FPSMonitor)
end

function FPSMonitor:_recordSample(fps: number)
    self._historyIndex = (self._historyIndex % self._historySize) + 1
    self._history[self._historyIndex] = fps
    self._historyCount = math.min(self._historyCount + 1, self._historySize)

    local minimum = math.huge
    local maximum = 0

    for _, value in ipairs(self._history) do
        minimum = math.min(minimum, value)
        maximum = math.max(maximum, value)
    end

    self._snapshot = {
        fps = fps,
        frameTimeMs = if fps > 0 then 1000 / fps else 0,
        minFps = if minimum == math.huge then 0 else minimum,
        maxFps = maximum,
        sampleCount = self._historyCount,
        isRunning = self._connection ~= nil,
    }

    if self._callback then
        local ok, err = pcall(self._callback, table.clone(self._snapshot))
        if not ok then
            warn("[PerformanceToolkit.FPSMonitor] Callback error: " .. tostring(err))
        end
    end
end

function FPSMonitor:Start(onSample: ((Snapshot) -> ())?)
    assert(RunService:IsClient(), "FPSMonitor must be started on the client")
    assert(onSample == nil or type(onSample) == "function", "onSample must be a function or nil")

    if self._connection then
        return self
    end

    self._callback = onSample
    self._elapsed = 0
    self._frames = 0

    self._connection = RunService.Heartbeat:Connect(function(deltaTime: number)
        if deltaTime <= 0 then
            return
        end

        self._elapsed += deltaTime
        self._frames += 1

        if self._elapsed >= self._sampleInterval then
            local fps = self._frames / self._elapsed
            self:_recordSample(fps)
            self._elapsed = 0
            self._frames = 0
        end
    end)

    self._snapshot.isRunning = true
    return self
end

function FPSMonitor:GetSnapshot(): Snapshot
    local result = table.clone(self._snapshot)
    result.isRunning = self._connection ~= nil
    return result
end

function FPSMonitor:Stop()
    if self._connection then
        self._connection:Disconnect()
        self._connection = nil
    end

    self._callback = nil
    self._snapshot.isRunning = false
    return self
end

function FPSMonitor:Destroy()
    self:Stop()
    table.clear(self._history)
end

return FPSMonitor
