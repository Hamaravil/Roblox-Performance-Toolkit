-- Put this LocalScript in StarterPlayerScripts.
-- Requires PerformanceToolkit to be in ReplicatedStorage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local toolkit = require(ReplicatedStorage:WaitForChild("PerformanceToolkit"))

local monitor = toolkit.Client.FPSMonitor.new({
    sampleInterval = 1,
    historySize = 8,
})

monitor:Start(function(snapshot)
    print(string.format(
        "[Performance] %.1f FPS | %.2f ms | rolling %.1f–%.1f FPS",
        snapshot.fps,
        snapshot.frameTimeMs,
        snapshot.minFps,
        snapshot.maxFps
    ))
end)

script.Destroying:Connect(function()
    monitor:Destroy()
end)
