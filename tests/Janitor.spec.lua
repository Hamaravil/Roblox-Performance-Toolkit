-- Manual smoke test. Run as a Script in a test place after installing the package.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage.PerformanceToolkit.Utilities.Janitor)

local janitor = Janitor.new()
local folder = janitor:Add(Instance.new("Folder"))
local cleanupCalled = false

janitor:Add(function()
    cleanupCalled = true
end)

assert(folder.Parent == nil, "Test folder should start unparented")
janitor:Cleanup()

assert(folder.Parent == nil, "Folder should remain unparented")
assert(folder.Parent == nil and folder.Name == "Folder", "Folder reference should still be valid in this smoke test")
assert(cleanupCalled, "Cleanup callback was not called")

janitor:Cleanup() -- Must be safe to call more than once.
print("[PASS] Janitor smoke test")
