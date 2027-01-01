# Profiling workflow

Roblox recommends an iterative cycle: identify performance issues, improve the root cause, then monitor the result. Do not optimize from guesswork alone.

## 1. Reproduce the problem

Use the same map area, player count, actions and device where the slowdown happens. Record the device model, graphics level, approximate FPS and when the issue occurs.

## 2. Capture frame-time spikes

Open the MicroProfiler in Studio or the client with **Ctrl + F6**. Examine the frame-time graph and select spikes to inspect the task timeline.

| Frame time | Approximate FPS |
|---:|---:|
| 33.33 ms | 30 |
| 16.67 ms | 60 |
| 8.33 ms | 120 |
| 4.17 ms | 240 |

A high average FPS can still feel stuttery when individual frames take much longer than their neighbors.

## 3. Find expensive scripts

Open the Developer Console and choose Script Profiler. Record a client or server session depending on where the bottleneck occurs. Inspect the callgraph/functions view to identify expensive functions.

Use `ProfileScope.Measure("System.Operation", callback)` to add labels around your own critical sections.

## 4. Audit the scene

Run `InstanceAudit.Scan(workspace)` and `EffectAudit.Scan(workspace)` once during a controlled test. Large counts are investigation clues, not automatic proof of a performance problem.

Review:
- Unanchored parts that do not need physics.
- Unnecessary collisions, touch queries and raycast queries.
- Repeated unique meshes, textures and materials.
- Particle emitters with excessive rate, lifetime, size or overdraw.
- Too many dynamic lights, transparent layers or shadow-casting objects.

## 5. Inspect memory

Use the Developer Console Memory view and Scene Analysis to investigate growth in LuaHeap, InstanceCount, and script memory. Use `MemorySnapshot.Capture()` only as a lightweight supplemental snapshot.

A memory increase over time can indicate unbounded tables, retained Instances, animations or event connections that were never cleaned up.

## 6. Change one thing at a time

Make a small change, repeat the same test and compare the measurements. If the result is worse or changes gameplay unexpectedly, revert it.

## 7. Monitor the published experience

Use Roblox's Performance Dashboard to compare client and server metrics across releases. Studio-only testing does not represent every device or real player session.

## Useful official tools

- [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
- [Script Profiler](https://create.roblox.com/docs/studio/optimization/scriptprofiler)
- [Scene Analysis](https://create.roblox.com/docs/performance-optimization/scene-analysis)
- [Performance Dashboard](https://create.roblox.com/docs/performance-optimization/monitor)
