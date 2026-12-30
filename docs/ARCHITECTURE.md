# Architecture

One Blood package, `flight`, with no C code. Each folder under `src/` is one layer, and layers only
look upward in this list:

| Folder | Namespace | Job | Touches the OS? |
|---|---|---|---|
| `core` | `flight` | Shared types: controls, aircraft, state, input, meshes | no |
| `world` | `flight.world` | Terrain, airports, scenery meshes, height queries | no |
| `sim` | `flight.sim` | Aircraft table, six-degree-of-freedom physics | no |
| `ai` | `flight.ai` | Observations, actions, training environment, autopilot | no |
| `render` | `flight.render` | Aircraft models, HUD draw list, shaders, scene | through `flight.gpu` |
| `platform` | `flight.platform`, `flight.gpu` | Window, input, sound, OpenGL 3.3 | yes, Win32 FFI |
| `app` | `flight` | Game loop, menus, cameras, input mapping | wires services |

## Interfaces

```text
flight.world  World.generate() -> World            World.flat() -> World
              World.ground(w, x, z) -> f32         World.is_water(w, x, z) -> bool
              terrain_mesh(w) / scenery_mesh(w) / runway_mesh(w) -> flight.Mesh
              map_pixels(w, size: u64) -> Vec<u8>  // RGBA, north up, whole map
              airport_name(i: u32) -> str
              course(w) -> Vec<math.Vec3>          // gates to fly through, in order
flight.sim    KINDS: [AircraftKind; 5]   spec(kind) -> AircraftSpec
              name(kind) -> str          blurb(kind) -> str
              spawn_runway(spec, airport) -> AircraftState
              spawn_air(spec, pos, heading, speed) -> AircraftState
              step(spec, w: World, wind, controls, mut state, dt) -> FlightData
flight.render model(spec) -> Model       // meshes for body, propeller, gear, control surfaces
              Canvas + hud(...)          // builds Vec<Vertex2>
flight.gpu    Device, Program, GpuMesh, Texture
flight.platform  Window, Audio
flight.ai     Observation, Action, Env (reset/step), service Pilot
```

`sim`, `world` and `ai` are pure and deterministic: the same inputs give the same flight.
