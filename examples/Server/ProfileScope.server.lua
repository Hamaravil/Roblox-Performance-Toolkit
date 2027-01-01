-- Put this Script in ServerScriptService.
-- The label appears in MicroProfiler captures.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProfileScope = require(ReplicatedStorage.PerformanceToolkit.Profiling.ProfileScope)

local function rebuildExample()
    local total = 0
    for index = 1, 100000 do
        total += index
    end
    return total
end

local result = ProfileScope.Measure("Example.Rebuild", rebuildExample)
print("Result:", result)
