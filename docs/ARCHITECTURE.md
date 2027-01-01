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
| `app` | `flight` | Game loop, menus, settings, cameras, input mapping | wires services |

## Interfaces

```text
flight.world  World.generate() -> World            World.flat() -> World
              World.ground(w, x, z) -> f32         World.is_water(w, x, z) -> bool
              terrain_mesh(w) / scenery_mesh(w) / runway_mesh(w) -> flight.Mesh
              map_pixels(w, size: u64) -> Vec<u8>  // RGBA, north up, whole map
              airport_name(i: u32) -> str
              course(w) -> Vec<math.Vec3>          // gates to fly through, in order
              track(w, i, kind) -> Track           // a race circuit sized to the aircraft
flight.sim    KINDS: [AircraftKind; 5]   spec(kind) -> AircraftSpec
              name(kind) -> str          blurb(kind) -> str
              spawn_runway(spec, airport) -> AircraftState
              spawn_air(spec, pos, heading, speed) -> AircraftState
              instruct(spec, state, data, aim: Vec3, controls, hold_roll) -> Controls  // mouse aim
              step(spec, w: World, wind, controls, mut state, dt) -> FlightData
flight.render model(spec) -> Model       // meshes for body, propeller, gear, control surfaces
              Canvas + hud(...)          // builds Vec<Vertex2>
              Canvas.zone(r, z)          // marks what the mouse can click; next frame's Input.over
flight.gpu    Device, Program, GpuMesh, Texture
flight.platform  Window, Audio
flight.ai     Observation, Action, Env (reset/step), service Pilot
              race_pilot(spec, state, data, w, gate, after, radius, pace) -> Controls
```

`sim`, `world` and `ai` are pure and deterministic: the same inputs give the same flight.

## Controls and the map

```text
flight         Command: everything a key can do.  Keys: which keys do it, saved as text
               keys.held(input, command, combat) / keys.hit(...)   // weapons win shared keys in combat
               keys.shortcut(input, command)                       // in menus, whose own keys come first
               keys.label(command) -> str                          // for messages: never name a key yourself
               Chart: the full-screen map; Game.waypoint: the place marked on it
               Game.halted() -> bool                               // paused, or behind the controls or the map
flight.render  controls(mut c, BoardView)    chart(mut c, ChartView)
```

To add a command, add it to `Command`, and at the same place to `COMMANDS`, `COMMAND_NAMES` and
`DEFAULT_SLOTS` in `src/app/keys.blood`, then adjust `COMMAND_COUNT`, `FIRST_WEAPON` and the page's columns in
`src/app/controls.blood`. Menus read their fixed keys straight from `Input`.

## Landing, medals and the logbook

```text
flight         Landing: watches an approach and judges it once the aircraft has slowed down
               medal(track, aircraft, time) -> Medal     // PAR in app/medals.blood holds the times
               Logbook: the career, saved as text; Game.book() enters a flight once, when it ends
```

After changing an aircraft's speed or a circuit, measure the `PAR` times again.

## Flight school, replay, storms and paint

```text
flight         School: the lessons in order; Game.teach() moves on when lesson_met() has held long enough
               Replay: Game.film() keeps a copy of the picture per step; while it plays, it stands in for the
               game's own state, and close_replay() puts that back
               Storm: when and where lightning strikes; Game.rain() -> f32
flight.render  rain_sprites / bolt_sprites -> Vec<Sprite>   Atmosphere.storm(a, rain, flash)
flight.sim     PAINTS, painted(spec, paint) -> AircraftSpec
```

A new lesson needs a line in `LESSONS`, `LESSON_NAMES`, `lesson_met` and `advice`. Anything new that is drawn
and moves has to go into `Take` in `src/app/replay.blood`, or replays will show it as it is now.

## Taxiing and the carrier

```text
flight.world   World.carrier: Carrier           // moves; `Game.sail` takes it on, `World.ground` includes its deck
               World.drift(w, x, z) -> Vec3     // how fast the surface there moves: wheels roll relative to it
               World.paved(w, x, z) -> bool     stand(a) -> (pos, heading)
               taxi_out(a, p) / taxi_in(a, p, heading) -> Vec<Vec3>    // corners of a way
               Carrier.strip() -> Airport       // its landing deck, with index CARRIER
flight.sim     spawn_deck(s, ship), spawn_parked(s, at, heading), catapult_under(s, ship, state)
               AircraftState.rig: Free, Chocked, Held, Shot, Wired     // what the ship has hold of it with
flight         Taxi: the way being followed; Game.guide() offers and ends it, Game.taxi_pilot() drives it
               Game.start_place(): what the start picked in the menu means for the mission
               Game.runways(): the airports and the carrier; use it for anything that shows or finds runways
flight.render  Frame.carrier    ship_sprites(ship, lights, camera)    taxi_hud, taxi_dots
```

The carrier's shape is in `src/world/carrier.blood`; `src/render/carrier.blood` draws the same numbers. While
`rig` is not `Free`, `rigging` in `src/sim/deck.blood` sets the speed over the deck and overrules tyres and thrust.

## Combat

`src/combat/` (`flight.combat`) sits between `sim` and `ai`: pure, deterministic, no OS access. A
`Battle` owns every aircraft in the fight and advances them from one `Order` each.

```text
flight.combat  loadout(kind) -> Loadout
               fighter(id, team, kind, state) -> Fighter       // full magazines, full health
               Battle.step(mut b, w: World, wind, orders: [Order], dt)   // orders[i] is for fighters[i]
               lead_point(shooter: Fighter, target: Fighter) -> Option<math.Vec3>
                                                    // world point to aim the nose at; None out of range
               gun_range(l: Loadout) -> f32
               service Tactics { fn act(b: Battle, me: u32, w: World, skill: Skill) -> Order }
               layer Tactics.Scripted                   // the built-in opponents
flight.render  Effects: update(mut e, b: Battle, dt), then drawn by Scene with every fighter
               combat_hud(mut c, CombatView)
flight         Mission: waves, scoring and the message feed; owns the Battle during a mission
               fighters are the player, then `wingmen` friends, then an escort's transport (`charge`), then the enemies
flight.platform.Sound   gains gun fire, seeker tone, missile warning; Synth gains launch and explosion
```

### Surface targets

`Battle.sites` holds trucks, bunkers, ships and air defences; `Battle.stores` holds bombs and rockets in
the air. `combat/types.blood` defines both. Shooter ids from `SITE_IDS` up are sites, so check `is_site(id)`
before using an `owner` or `by` as a fighter index.

```text
flight.combat  site(kind, team, pos, heading) -> Site          // loaded and healthy
               impact_point(f: Fighter, w: World, weapon) -> Option<(math.Vec3, f32)>   // point, seconds
               Battle.step also drives, defends, bombs and destroys sites
flight.render  Frame.sites, Frame.stores                       // drawn by Scene
               CombatView.sites, .impact, .waypoint            // drawn by combat_hud
```
