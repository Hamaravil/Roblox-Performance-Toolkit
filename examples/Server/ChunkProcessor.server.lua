-- Put this Script in ServerScriptService.
-- Demonstrates spreading non-urgent bulk work over multiple frames.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChunkProcessor = require(ReplicatedStorage.PerformanceToolkit.Utilities.ChunkProcessor)

local targets = workspace:GetDescendants()
local processed, total, cancelled = ChunkProcessor.Process(
    targets,
    function(instance)
        -- Replace this with a small, safe operation.
        -- Do not use this example to modify every object blindly.
        if instance:IsA("BasePart") then
            local _name = instance.Name
        end
    end,
    {
        batchSize = 100,
        yieldDuration = 0,
        onProgress = function(done, count)
            print(string.format("Processed %d/%d objects", done, count))
        end,
    }
)

print("Finished:", processed, "of", total, "cancelled:", cancelled)
