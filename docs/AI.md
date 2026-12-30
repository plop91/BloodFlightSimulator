# Flying with an AI

The simulator asks a *pilot* what to do 30 times a second. A pilot is anything that turns an
`Observation` into an `Action`:

```blood
pub service Pilot {
    fn act(obs: Observation) -> Action
}
```

Two pilots come with the project: `Pilot.Autopilot`, a hand-written controller that takes off and
follows the gates, and `Pilot.NoOp`, which never touches the controls. All of this lives in
[`src/ai`](../src/ai) and needs no window, so it also runs headless.

## Plug in your own agent

Write a layer and provide it instead of the autopilot. This one is a linear policy; a neural network
has the same shape:

```blood
namespace my_agent

const WEIGHTS: [[f32; 32]; 8] = [[0.0; 32]; 8]   // your trained numbers

pub layer Linear: flight.ai.Pilot {
    fn act(obs: flight.ai.Observation) -> flight.ai.Action {
        let x = obs.to_vec()
        let y: [f32; 8] = [0.0; 8]
        for row in 0..8u64 {
            for col in 0..32u64 { y[row] += WEIGHTS[row][col] * x[col] }
        }
        flight.ai.Action.from_vec(y)
    }
}
```

Then provide it in `main`: `provide { std.sys.Host, my_agent.Linear } { .. }`. To mix scripted and
learned control, call `flight.ai.autopilot(obs)` for a full `Action` and replace the fields you want.

## Train or evaluate

`Env` works like a Gym environment:

```blood
let env = flight.ai.Env.new(flight.world.World.generate())
let obs = env.reset(flight.ai.Start { kind: .Trainer, airport: 0, seed: 7 })
while true {
    let r = env.step(flight.ai.Pilot.act(obs))
    // r.observation, r.reward, r.done, r.reason
    obs = r.observation
    if r.done { break }
}
```

- The task is to take off and fly through the map's gates in order. A gate counts within 150 m.
- One `step` is 1/30 s: eight physics steps of 1/240 s with the action held.
- `Start.airborne` skips the take-off. `Start.seed` picks the wind; seed 0 is calm.
- The same start and the same actions give exactly the same episode.
- An episode is cut off after `Start.time_limit`, 1800 simulated seconds unless you change it.
- `reset` keeps the generated world, so later episodes start immediately.

[`src/ai/train.blood`](../src/ai/train.blood) is a complete program to copy. Its arguments are the
aircraft (0-4), the airport and the seed:

```powershell
./blood.ps1 build flight.train.main -o build/train.exe
build/train.exe 0 1 7
```

### Reward

| Event | Reward |
|---|---|
| Progress towards the gate | +1 per 100 m, negative when moving away |
| Passing a gate | +10 |
| Passing the last gate | +50 |
| Crashing or leaving the map | -100 |
| Every step | -0.01, and -0.002 x (pitch^2 + roll^2 + yaw^2) |

`reason` says why an episode ended: `Finished`, `Crashed`, `OutOfBounds` or `TimeLimit`.

## Action

Eight numbers in [-1, 1]. Values outside are clamped and NaN counts as 0.

| # | Field | -1 | +1 |
|---|---|---|---|
| 0 | `pitch` | nose down | nose up |
| 1 | `roll` | left | right |
| 2 | `yaw` | left | right; also steers on the ground |
| 3 | `throttle` | idle | full |
| 4 | `flaps` | up | full |
| 5 | `brake` | off | full |
| 6 | `trim` | nose down | nose up |
| 7 | `gear` | up | down (anything above 0) |

## Observation

The struct has SI units and radians. `to_vec()` gives 32 numbers in [-1, 1]: each value divided by its
scale, then clamped. *Vc* is the aircraft's cruise speed, so one policy can serve several types.

| # | Field | Scale |
|---|---|---|
| 0 | `airspeed` | 2 Vc |
| 1 | `vertical_speed` | 0.5 Vc |
| 2 | `altitude` above sea level | 3000 m |
| 3 | `agl`, above the ground | 1000 m |
| 4 | `pitch` | pi/2 |
| 5 | `bank`, + right | pi |
| 6 | `alpha`, angle of attack | 0.5 rad |
| 7 | `beta`, sideslip | 0.5 rad |
| 8 | `stall_margin`, angle of attack left before the stall | 0.5 rad |
| 9 | `g_load` | 2 x g limit |
| 10-12 | `pitch_rate`, `roll_rate`, `yaw_rate` | 2, 4, 2 rad/s |
| 13-15 | `elevator`, `aileron`, `rudder` positions | 1 |
| 16-18 | `flaps`, `gear`, `engine` positions | 1 |
| 19 | `on_ground` | 0 or 1 |
| 20, 21 | sine and cosine of `goal_bearing` | |
| 22 | `goal_distance` | 10 km |
| 23 | `goal_climb`, altitude still to gain | 1000 m |
| 24 | `goal_speed_error` | Vc |
| 25 | `drift`, ground track minus heading | 1 rad |
| 26-29 | `clearance` over terrain 4, 8, 16 and 28 s ahead | 1000 m |
| 30, 31 | `clearance_left`, `clearance_right`, 12 s ahead, 40 degrees off track | 1000 m |

The struct also has `runway_error` for the take-off roll, and the aircraft's `v_rotate`, `v_approach`,
`v_cruise` and `g_limit`. They are not in the vector; add them there if your policy needs them.

## Fighting

In a combat mission opponents ask another service, 30 times a second each. It also flies the player's
aircraft once airborne when the AI has control:

```blood
pub service Tactics {
    fn act(b: Battle, me: u32, w: flight.world.World, skill: Skill) -> Order
}
```

`b.fighters[me]` is the aircraft to fly. An `Order` holds the flight controls and the triggers. `gun` fires
while true; `controls.burner` lights the afterburner at full throttle, which `Pilot` actions cannot do yet; `launch`, `flare` and `next_target` act once each time they turn true. Unlike `Pilot`, it sees
the whole battle, so leave out what a fair pilot could not know. Provide your layer in `main` in place of
`Tactics.Scripted`. `Mission.step` and `Battle.step` need no window, so fights can run headless.

## Connecting an outside process

This is not built yet. Because a pilot is just a service, an agent in Python or elsewhere needs only a
layer that sends `obs.to_vec()` and reads eight numbers back. Reasonable ways to do it:

- **Standard input and output** of the headless program: simplest, and enough for training.
- **A local socket**, through `std.sys.Net`, to attach to the running game.
- **A shared library** built with `blood build --emit cdylib`, exporting `reset` and `step`, for the
  fastest training loops.

`act` declares no failures or services of its own, so a layer that talks to the outside has to handle
its own errors, for example by falling back to `flight.ai.autopilot(obs)`.
