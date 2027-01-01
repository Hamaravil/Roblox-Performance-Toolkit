# Mobile optimization checklist

Mobile devices vary widely in CPU, GPU, memory, resolution, thermal limits and battery constraints. Choose a representative low-end or mid-range device and test throughout development.

## Rendering and assets

- Reuse identical mesh and texture assets where possible.
- Reduce unnecessary unique meshes and materials.
- Keep texture dimensions appropriate to their on-screen size.
- Avoid excessive transparent layers and particle overdraw.
- Review dynamic lights and shadow casting.
- Prefer simpler collision geometry for objects that do not need precise collision.

## Physics

- Anchor parts that do not need simulation.
- Reduce unnecessary constraints and complex mechanisms.
- Review unanchored decorative props.
- Avoid expensive collision fidelity unless gameplay requires it.
- Use collision groups and query flags intentionally.

## Scripts

- Avoid expensive work on every `Heartbeat`, `RenderStepped` or other frame event unless necessary.
- Break non-urgent bulk work into batches with `ChunkProcessor`.
- Disconnect event connections when an object or player-specific system is no longer needed.
- Avoid repeated full-workspace scans.
- Profile server and client scripts separately.

## Streaming and memory

Instance streaming can reduce initial load time and client memory for large worlds. Streaming changes what may be present on the client at a given moment, so scripts must tolerate instances not having streamed in yet. Review persistent models and test teleporting, respawning and entering/leaving streamed areas.

Keep `ReplicatedStorage` lean. Store server-only assets in `ServerStorage` and replicate large assets only when a client needs them. Preload only important assets required for the initial experience.

## Test matrix

At minimum, test:
- A lower-end phone or tablet.
- A mid-range phone or tablet.
- A desktop or laptop.
- A crowded scene with several players.
- The busiest visual effects and physics situation.
- A long session to look for memory growth.

Do not set one universal FPS or memory threshold for every device. Define targets for your own baseline hardware and genre, then verify them with Roblox profiling tools.
