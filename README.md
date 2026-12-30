# Blood Flight

A semi-realistic flight simulator written entirely in [Blood](https://github.com/anomalyco/blood):
no C code and no game engine. Blood calls Win32, OpenGL 3.3, XInput and waveOut directly.

- Five aircraft with their own flight models: a trainer, an aerobat, a twin turboprop, an airliner and a fighter
- A 41 km island with mountains, sea, forests, a city, villages and four airports
- Six-degree-of-freedom physics: stalls, ground effect, flaps, wind and gusts, and landing gear that can break
- Keyboard and mouse, or an Xbox-style controller
- An AI pilot you can hand over to at any time, behind an interface made to be replaced
- Four cameras, five times of day, four kinds of weather, and a ten-gate course to fly

## Play

Windows 10 or 11, with a graphics card that supports OpenGL 3.3.

```powershell
./blood.ps1 build flight.main -o build/flight.exe
./build/flight.exe
```

`blood.ps1` runs the Blood compiler with the paths it needs. See [Setup](#setup) for what must be installed.
If PowerShell refuses to run it, use `powershell -ExecutionPolicy Bypass -File blood.ps1 ...`.

**Your first take-off:** hold `Shift` until the throttle is full. The assist keeps you straight. When the
speed tape leaves the red (about 60 knots in the Kestrel 160), ease the mouse back or tap `S`, then let go
at about 10 degrees nose up.

| Action | Keyboard and mouse | Controller |
|---|---|---|
| Pitch and roll | Mouse, `W` `S` `A` `D` or arrows | Left stick |
| Rudder and nose wheel | `Q` `E` | LB RB |
| Throttle | `Shift` up, `Ctrl` down | RT up, LT down |
| Flaps down / up | `F` / `V` | D-pad down / up |
| Gear | `G` | B |
| Wheel brakes | `Space` or `B` | A |
| Trim down / up | `PgUp` / `PgDn` | D-pad left / right |
| Camera, look, zoom | `C`, right button, wheel | Y, right stick |
| AI pilot on or off | `T` | X |
| Mouse flying, flight assist | `M`, `L` | |
| Pause, restart, menu | `P`, `R`, `Esc` | Restart is Back, menu is Start |
| Help, sound, full screen | `H`, `N`, `F11` | |

The flight assist holds the pitch and heading you leave the aircraft in. Turn it off with `L` for the raw
aeroplane.

`flight.exe --demo` lets the AI fly from the start. Any unknown option lists them all.

## Let your own AI fly

The game and a headless training environment ask the same service for actions:

```blood
pub service Pilot { fn act(obs: Observation) -> Action }
```

Write a layer for it and name yours in `main` in place of `Pilot.Autopilot`. [docs/AI.md](docs/AI.md) covers
observations, actions and rewards. To run an episode without a window:

```powershell
./blood.ps1 run flight.train.main
```

## Work on it

```powershell
./blood.ps1 check
./blood.ps1 test
```

[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) maps the code. To add an aircraft, add a kind to `AircraftKind`
in `src/core/types.blood`, its numbers in `src/sim/aircraft.blood` and its shape in `src/render/models.blood`.

## Setup

- **Blood 0.0.27.** It is early pre-alpha and changes often, so other versions may not compile this.
- **LLVM 16 or newer** (`clang.exe` and `lld-link.exe`), on `PATH` or in `%LOCALAPPDATA%\Programs\LLVM*`.
- **Visual Studio Build Tools** with the C++ workload and a Windows SDK, for the system libraries.
