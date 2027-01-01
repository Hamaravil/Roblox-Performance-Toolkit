# Roblox Performance Toolkit

A modular collection of **Luau performance diagnostics and utilities** for Roblox experiences. Built to help developers measure frame pacing, inspect scene complexity, audit effects and process large workloads without blocking a frame for too long.

> This toolkit does not promise a magic FPS boost. It measures and reports; optimize only after identifying a bottleneck and testing the change on representative devices.

![Roblox](https://img.shields.io/badge/Platform-Roblox-00A2FF)
![Language](https://img.shields.io/badge/Language-Luau-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

| Module | What it does |
|---|---|
| `FPSMonitor` | Samples client frame rate and frame time over a rolling window. |
| `MemorySnapshot` | Reads supported memory and instance metrics safely. |
| `InstanceAudit` | Counts parts, scripts, models and physics-related properties. |
| `EffectAudit` | Counts active particle emitters, trails, beams, lights and legacy effects. |
| `ChunkProcessor` | Splits large table workloads into batches and yields between batches. |
| `Janitor` | Tracks connections, instances, threads and cleanup callbacks. |
| `ProfileScope` | Wraps code in MicroProfiler labels and preserves return values/errors. |

## Requirements

- Roblox Studio.
- Luau.
- Optional: [Rojo](https://rojo.space/) for syncing the source tree.

## Installation

### Rojo

1. Download or clone this repository.
2. Open the project folder in a terminal.
3. Run `rojo build -o PerformanceToolkit.rbxm`.
4. Import `PerformanceToolkit.rbxm` into Studio and place it in `ReplicatedStorage`.
5. Require the modules from the examples below.

The included `default.project.json` maps the package to `ReplicatedStorage.PerformanceToolkit`.

### Manual installation

Create a Folder named `PerformanceToolkit` in `ReplicatedStorage`, then recreate the `src/PerformanceToolkit` folder tree in Studio. Every `.lua` file should be a ModuleScript. Keep the nested folders named `Client`, `Diagnostics`, `Profiling`, and `Utilities`.

## Quick start

### Client FPS monitor

Place this LocalScript in `StarterPlayerScripts`:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local toolkit = require(ReplicatedStorage:WaitForChild("PerformanceToolkit"))

local monitor = toolkit.Client.FPSMonitor.new({
    sampleInterval = 1,
    historySize = 10,
})

monitor:Start(function(snapshot)
    print(string.format(
        "FPS: %.1f | Frame time: %.2f ms | Recent range: %.1f–%.1f",
        snapshot.fps,
        snapshot.frameTimeMs,
        snapshot.minFps,
        snapshot.maxFps
    ))
end)

-- When this LocalScript or feature is no longer needed:
-- monitor:Destroy()
```

### Read-only scene audit

Place this Script in `ServerScriptService` and run the audit when needed, not every frame:

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local toolkit = require(ReplicatedStorage:WaitForChild("PerformanceToolkit"))

local report = toolkit.Diagnostics.InstanceAudit.Scan(workspace)

print("Descendants:", report.total)
print("BaseParts:", report.baseParts)
print("Unanchored parts:", report.unanchoredParts)
print("Scripts:", report.scripts)

local effects = toolkit.Diagnostics.EffectAudit.Scan(workspace)
print("Active particle rate:", effects.activeParticleRate)
print("Enabled beams:", effects.enabledBeams)
```

### Profile an expensive function

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local toolkit = require(ReplicatedStorage:WaitForChild("PerformanceToolkit"))

local result = toolkit.Profiling.ProfileScope.Measure(
    "Inventory.BuildDisplay",
    function()
        -- Your code to profile goes here.
        return "finished"
    end
)

print(result)
```

## Important usage notes

- `FPSMonitor` is client-only. Run it from a LocalScript or a client ModuleScript.
- Scene audits call `GetDescendants()`; use them on demand, in Studio, or during controlled diagnostics. Do not run full-world scans every frame.
- Memory APIs may be unavailable when `Stats.MemoryTrackingEnabled` is false. The snapshot reports that state rather than treating zero as a real reading.
- `ChunkProcessor` yields between batches. Use it for non-urgent bulk work, not for latency-critical gameplay logic.
- `Janitor` only cleans up resources that you explicitly give it.
- Audit reports are recommendations, not automatic fixes. Review each object before changing collision, rendering, physics or replication behavior.

## Project structure

```text
Roblox-Performance-Toolkit/
├── src/PerformanceToolkit/
│   ├── init.lua
│   ├── Client/
│   ├── Diagnostics/
│   ├── Profiling/
│   └── Utilities/
├── examples/
│   ├── Client/
│   └── Server/
├── tests/
├── docs/
├── default.project.json
├── CHANGELOG.md
└── LICENSE
```

## Recommended optimization workflow

1. Reproduce the issue on a representative low-end device.
2. Record frame time and inspect the MicroProfiler.
3. Use the Script Profiler to find expensive Luau functions.
4. Run audits to understand scene and effect complexity.
5. Change one thing at a time.
6. Re-test on the same device and compare results.
7. Monitor the published experience with Roblox's Performance Dashboard.

See [docs/PROFILING-WORKFLOW.md](docs/PROFILING-WORKFLOW.md), [docs/MOBILE-OPTIMIZATION.md](docs/MOBILE-OPTIMIZATION.md), and [docs/MODULES.md](docs/MODULES.md).

## Official references

- [Roblox performance optimization](https://create.roblox.com/docs/performance-optimization)
- [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
- [Script Profiler](https://create.roblox.com/docs/studio/optimization/scriptprofiler)
- [Monitor performance](https://create.roblox.com/docs/performance-optimization/monitor)
- [Stats API](https://create.roblox.com/docs/reference/engine/classes/Stats)

## Contributing

Issues and pull requests are welcome. Include reproduction steps, device details, measurements before/after, and relevant Roblox documentation when changing API usage. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

MIT. See [LICENSE](LICENSE).
