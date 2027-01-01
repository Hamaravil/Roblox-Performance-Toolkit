-- Put this Script in ServerScriptService.
-- This is an on-demand diagnostic example, not a per-frame monitor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local toolkit = require(ReplicatedStorage:WaitForChild("PerformanceToolkit"))

task.wait(5)

local scene = toolkit.Diagnostics.InstanceAudit.Scan(workspace)
local effects = toolkit.Diagnostics.EffectAudit.Scan(workspace)
local memory = toolkit.Diagnostics.MemorySnapshot.Capture()

print("=== Scene audit ===")
for key, value in pairs(scene) do
    print(key, value)
end

print("=== Effect audit ===")
for key, value in pairs(effects) do
    print(key, value)
end

print("=== Memory snapshot ===")
for key, value in pairs(memory) do
    print(key, value)
end
