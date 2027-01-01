# Modules

All modules are exposed through the root package:

```lua
local toolkit = require(game:GetService("ReplicatedStorage").PerformanceToolkit)
```

## Client.FPSMonitor

Client-only sampler using `RunService.Heartbeat`.

```lua
local monitor = toolkit.Client.FPSMonitor.new({
    sampleInterval = 1,
    historySize = 10,
})

monitor:Start(function(snapshot)
    print(snapshot.fps, snapshot.frameTimeMs)
end)

local current = monitor:GetSnapshot()
monitor:Stop()
monitor:Destroy()
```

Snapshot fields:

- `fps`: average frames per second in the last sample interval.
- `frameTimeMs`: reciprocal of sampled FPS in milliseconds.
- `minFps` / `maxFps`: minimum and maximum across the rolling sample history.
- `sampleCount`: number of stored samples.
- `isRunning`: whether the Heartbeat connection is active.

The callback runs on the client. Keep it lightweight and do not update expensive UI every frame.

## Diagnostics.InstanceAudit

`InstanceAudit.Scan(root)` walks `root:GetDescendants()` and returns counts for descendants, Models, BaseParts, anchored/unanchored parts, collision flags, scripts and ParticleEmitters.

This is a read-only diagnostic. It does not decide which parts should be anchored or have collisions disabled.

## Diagnostics.EffectAudit

`EffectAudit.Scan(root)` counts enabled visual effects and totals the `Rate` of enabled ParticleEmitters. Particle rate is not a GPU cost measurement by itself; texture, size, lifetime, overdraw and device capabilities also matter.

## Diagnostics.MemorySnapshot

`MemorySnapshot.Capture()` reads `Stats.InstanceCount` and attempts to capture total memory and Lua heap. It checks `Stats.MemoryTrackingEnabled` first because category memory APIs may return zero when tracking is disabled.

Fields can be nil when an API is unavailable. A missing measurement must not be interpreted as zero memory usage.

## Profiling.ProfileScope

`ProfileScope.Measure(label, callback, ...)` wraps a function in `debug.profilebegin()` and `debug.profileend()`, returns all callback results and rethrows callback errors after closing the profile scope.

Use distinct, stable labels for expensive operations.

## Utilities.ChunkProcessor

`ChunkProcessor.Process(items, processItem, options)` processes an array sequentially and yields after each configured batch.

Options:

- `batchSize`: positive integer; default 50.
- `yieldDuration`: seconds passed to `task.wait`; default 0.
- `shouldCancel`: optional function checked before each item.
- `onProgress`: optional callback called after each batch and at completion.

Returns `processedCount, totalCount, wasCancelled`. The item callback is synchronous; keep each item operation small.

## Utilities.Janitor

`Janitor.new()` creates a cleanup manager. Add resources with `:Add(resource)`; release them with `:Cleanup()` or `:Destroy()`.

Supported resources:

- Functions, called during cleanup.
- `RBXScriptConnection`, disconnected.
- `Instance`, destroyed.
- Threads, cancelled with `task.cancel`.
- Tables that provide `Disconnect()`, `Destroy()`, or `Cleanup()`.

Cleanup runs in reverse-add order and is idempotent. Cleanup errors are warned and do not prevent later resources from being released.
