-- Manual smoke test. Run as a Script in a test place after installing the package.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage.PerformanceToolkit.Utilities.Janitor)

local janitor = Janitor.new()
local folder = Instance.new("Folder")
folder.Parent = workspace
janitor:Add(folder)

local signal = Instance.new("BindableEvent")
local connection = signal.Event:Connect(function() end)
janitor:Add(signal)
janitor:Add(connection)

local cleanupCalled = false
janitor:Add(function()
    cleanupCalled = true
end)

janitor:Cleanup()

assert(folder.Parent == nil, "Janitor should destroy Instances")
assert(connection.Connected == false, "Janitor should disconnect connections")
assert(cleanupCalled, "Janitor should run cleanup callbacks")

janitor:Cleanup() -- Must be safe to call more than once.
print("[PASS] Janitor smoke test")
