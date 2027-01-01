-- Manual smoke test. Run as a Script in a test place after installing the package.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChunkProcessor = require(ReplicatedStorage.PerformanceToolkit.Utilities.ChunkProcessor)

local items = {}
for index = 1, 25 do
    items[index] = index
end

local seen = {}
local processed, total, cancelled = ChunkProcessor.Process(items, function(value, index)
    assert(value == index, "Item order changed")
    seen[index] = true
end, {
    batchSize = 5,
    yieldDuration = 0,
})

assert(processed == 25, "Expected all items to be processed")
assert(total == 25, "Expected total count of 25")
assert(cancelled == false, "Unexpected cancellation")
assert(#items == 25, "Input array should remain unchanged")

print("[PASS] ChunkProcessor smoke test")
