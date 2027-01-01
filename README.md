# Blood Flight

A semi-realistic combat flight simulator written entirely in [Blood](https://github.com/anomalyco/blood):
no C code and no game engine. Blood calls Win32, OpenGL 3.3, XInput and waveOut directly.

- Five aircraft with their own flight models: a trainer, an aerobat, a twin turboprop, an airliner and a fighter
- A 41 km island with mountains, sea, forests, a city, villages and four airports, and an aircraft carrier off the coast
- Six-degree-of-freedom physics: stalls, ground effect, flaps, wind and gusts, and landing gear that can break
- Carrier flying: catapult launches, an angled deck, a tail hook and four arresting wires
- Taxiing between the parking stands, the runways and the catapults, with the way marked on the ground
- Guns, heat-seeking and radar-guided missiles, flares, damage, and opponents that fight back
- Bombs, rockets, and convoys, depots and ships that defend themselves
- Missions: free flight, target practice, a three-wave dogfight, a strike on three target areas, a last
  stand against waves that never stop, and an escort
- A flight school that teaches flying step by step, from take-off to landing
- An instant replay of the last 25 seconds, from any camera and in slow motion
- Up to two wingmen who fly in formation and fight beside you
- A landing challenge with approach guidance and marks for every touchdown
- Air races on three circuits, against up to five rivals, the clock and your own ghost, for bronze, silver and gold
- A logbook that keeps your flights, bests, medals and rank
- Keyboard and mouse, or an Xbox-style controller, with every key and button yours to change
- A full-screen map to plan on, with a waypoint to fly to
- An AI pilot you can hand over to at any time, behind an interface made to be replaced
- Four cameras, five times of day, five kinds of weather with thunderstorms, eight paint schemes, and a ten-gate course to fly

## Play

Windows 10 or 11, with a graphics card that supports OpenGL 3.3.

```powershell
./blood.ps1 build flight.main -o build/flight.exe
./build/flight.exe
```

`blood.ps1` runs the Blood compiler with the paths it needs. See [Setup](#setup) for what must be installed.
If PowerShell refuses to run it, use `powershell -ExecutionPolicy Bypass -File blood.ps1 ...`.

**New to flying?** Pick `Flight school` as the mission. See [Learn to fly](#learn-to-fly).

**Your first take-off:** hold `Shift` until the throttle is full. The assist keeps you straight. When the
speed tape leaves the red (about 60 knots in the Kestrel 160), move the mouse up until the circle sits a
little above the horizon. The aircraft lifts off and follows it.

| Action | Keyboard and mouse | Controller |
|---|---|---|
| Steer | Mouse: point the circle where you want to go | Left stick |
| Pitch and roll by hand | `W` `S` `A` `D` or arrows | Left stick |
| Rudder and nose wheel | `Q` `E` | LB RB |
| Throttle | `Shift` up, `Ctrl` down | RT up, LT down |
| Afterburner (Viper J) | keep holding `Shift` at full throttle | keep holding RT |
| Fly-by-wire override (Viper J) | hold `Alt` | hold LB + RB |
| Flaps down / up | `F` / `V` | D-pad down / up |
| Gear | `G` | B |
| Tail hook | `J`, or with the gear near the carrier | with the gear near the carrier |
| Steer on the ground | `A` `D` or `Q` `E`, or the mouse | Left stick, or LB RB |
| Wheel brakes | `Space` or `B` | A |
| Trim down / up | `PgUp` / `PgDn` | D-pad left / right |
| Camera, look, zoom | `C`, right button, wheel | Y, right stick |
| AI pilot on or off | `T` | X |
| Map | `M` | pause menu |
| Instant replay | `I` | pause menu, or Y after the flight |
| Change steering, flight assist | middle button, `L` | |
| Pause menu, restart | `Esc` or `P`, `R` | Start, Back |
| Controls page, sound, full screen | `H`, `N`, `F11` | |

In a combat mission some controller buttons change, and these are added:

| Action | Keyboard and mouse | Controller |
|---|---|---|
| Fire the gun | Left button or `X` | A |
| Launch a missile, drop a bomb, fire rockets | `Space` or `Enter` | B |
| Choose gun, heat, radar, bombs, rockets | `1` to `5` | D-pad right steps through them |
| Next target, in the air or on the ground to suit the weapon | `Tab` | D-pad left |
| Flares | `Z` | X |
| Look at the target | hold `Y` | hold Y |
| Camera, gear | `C`, `G` | click left stick, click right stick |
| Wheel brakes | `B` only | A, on the ground |

Outside mouse aim, the flight assist holds the pitch and heading you leave the aircraft in. Turn it off with
`L` for the raw aeroplane.

### Change the controls

These are the keys the game comes with. `Controls` in the main and pause menus, or `H` at any time, lists every
one of them. Click a slot, or pick it with the arrows and press `Enter`, then press the new key, mouse button or
controller button. `Del` clears a slot. Each action has room for two keys and two controller buttons.

- A key you give to something new is taken from what had it, and the page tells you.
- A flying action and a weapon may share a key. In combat missions the weapon gets it, as with `Space` for
  brakes and missiles.
- `Esc` and Start always pause, and the menus always work with the arrows and `Enter`.

Your choice is kept in `%APPDATA%\BloodFlight\controls.txt`.

### Map

`M` opens a map of the island and pauses the flight. It shows the airports, your route or circuit, and in a
mission the target area, enemies and wingmen. The line ahead of your aircraft is where the next minute takes you.

- Click to set a **waypoint**; near an airport it lands on the airport. A purple marker then leads you there,
  with the distance, until you arrive. The map also shows the bearing and the flying time.
- Right click removes the waypoint, dragging moves the map, the wheel zooms and `C` finds your aircraft.
- With a controller, open it from the pause menu or give it a button. The left stick moves, the triggers zoom,
  A sets the waypoint and X removes it.

### Steering

The middle mouse button or the settings choose what the mouse does:

- **Mouse aim** (the default) works as in War Thunder. The mouse moves a circle and the camera looks along
  it. An instructor flies the nose, shown by a cross, onto the circle: it rolls into the turn, pulls as hard
  as the wing and the airframe allow, and levels out. `W` `S` `A` `D` `Q` `E` take over for as long as you hold
  them, for a roll, a loop or a tighter pull; then the nose returns to the circle. Hold the right button to
  look around without turning.
- **Mouse stick** moves the stick itself, which springs back to the middle. The flight assist holds the
  attitude you leave.
- **Keys only** ignores the mouse.

Moving a controller's stick takes over from the mouse aim until you move the mouse again.

### Menus and settings

The game opens on a main menu; `Fly` leads to the aircraft and mission, `Logbook` to your career. `Esc` during a flight opens the
pause menu. Both lead to the settings: sound volume, full screen, field of view, steering, race ghost, mouse
sensitivity, inverted mouse or stick, and flight assist. Work the menus with the arrows, the mouse or a
controller. Settings apply at once and are kept in `%APPDATA%\BloodFlight\settings.txt`; delete that file to
start afresh.

### Instant replay

`I` shows the last 25 seconds again, in flight or after a crash or a result. It is also in the pause menu.

- `Space` stops and plays, left and right skip three seconds, up and down change the speed down to a quarter.
  You can also drag the bar.
- `C` changes the camera, `Tab` follows the next aircraft, and holding the right button looks around.
- `Esc` goes back. A flight you interrupted waits in the pause menu, exactly as you left it.

### Paint and weather

`Paint` in the aircraft menu offers eight schemes, and every aircraft keeps its own. Your wingmen wear it too.
`Thunderstorm` is the roughest `Weather`: rain, lightning, strong gusts and poor sight.

## Learn to fly

Pick `Flight school` as the mission. Up to nine short lessons, from the take-off to the landing, tell you what to
do next with the keys you have chosen. Each one starts when the last is done. After a crash, start again and you
go on with the same lesson. The Kestrel 160 is the gentlest teacher, but every aircraft can be learnt.

## Fight

The aircraft menu starts you in the Viper J against one rookie. Clear three waves to win. You are repaired and
rearmed between waves.

| Aircraft | Gun | Missiles | Flares | Strike only |
|---|---|---|---|---|
| Kestrel 160 | 7.62 mm, 600 rounds | | 12 | 2 bombs, 14 rockets |
| Swift Aero | 12.7 mm, 500 rounds | 2 heat | 24 | 2 bombs, 14 rockets |
| Viper J | 20 mm, 510 rounds | 4 heat, 4 radar | 60 | 8 bombs, 28 rockets |

The other two are unarmed and always fly freely.

- **Gun:** rounds take time to arrive and drop on the way. Put the gun cross on the ringed dot, which shows
  where to aim, and fire inside about 900 m.
- **Heat missiles** need the target in the seeker circle for a moment and work best from behind. Once
  launched they need no help. Flares can decoy them.
- **Radar missiles** reach much further, but the target must stay locked until the missile is close.
- **The afterburner** adds 45% thrust to win back speed after a hard turn, but makes you a much better
  target for heat missiles.
- **When `MISSILE` flashes,** drop flares and turn hard across its path.
- **Damage** weakens the engine and the controls before it brings an aircraft down.

### Wingmen

`Wingmen` in the aircraft menu gives you one or two in a dogfight, a strike, an escort or a last stand. They fly your
aircraft, attack whatever is in the air, and close up on you when the sky is clear. The radar shows them in
blue. Lost wingmen come back with the next wave.

### Last stand

The waves keep coming, larger and more skilled each time, until you are shot down. Between waves you are
rearmed, but only part of the damage is repaired. Every wave cleared adds 100 points.

### Escort

A transport crosses the island and three waves of bandits come for it. Bring it through all three to win; what
is left of it adds to your score. A yellow marker shows where it is and how much it can still take. Stay near it,
and draw off the bandits before they get behind it. Its crew repairs a little between waves.

### Strike missions

Destroy a convoy, a supply depot and a group of ships, in that order. A marker leads you to each area. The
`Enemies` setting adds fighters on patrol, and `Skill` sets how many guns and missile launchers there are
and how well they shoot.

- **Bombs** suit bunkers, tanks, fuel and ships. Fly level or in a shallow dive and release when the marker
  on the ground covers the target. Do not drop low: the blast reaches you too.
- **Rockets** suit vehicles, guns and launchers. Dive at the target and fire inside about 2 km.
- **Missile launchers** cannot see you below about 100 m or behind hills. A radar post makes nearby launchers
  better, so destroy it early.
- **Out of weapons?** Land at any airfield and stop. You are repaired and rearmed in three seconds. That
  also works during a dogfight.

Rookies and veterans carry fewer missiles and weaker ammunition than you. Aces hit at full strength.

### The cobra

Slow the Viper J to 250-400 knots, hold `Alt` and pull hard back with `S`, or throw the mouse aim straight up. The nose swings up past vertical while the
jet keeps flying forwards. Let go and it drops back. You lose 60 to 100 knots in under two seconds, so a
pursuer may fly past in front of you, but you are slow afterwards. Above about 450 knots the computer refuses,
because the wings would come off. Pull for about a second; a longer pull costs far more speed.

## Race

Pick `Air race` as the mission. Any aircraft can race, against others of its own kind, and each circuit is
sized to suit it: the Kestrel turns tight laps low over the fields where the airliner needs half the coast.

- **Coast Ring** is fast, with a chicane. **Highland Slalom** weaves over the southern hills. **Twin Loops**
  crosses over itself.
- The start is rolling: everyone holds formation for the countdown, and you get the stick on GO.
- Fly through the yellow ring; the next two show paler behind it. Flying past one adds 4 seconds. Miss it by
  a long way and you have to go back.
- Sit close behind another aircraft for its slipstream. Racers pass through each other, so there is no
  ramming.
- After a crash you are back at your last ring in a few seconds.
- Slow down for the bends. Skill sets how hard the rivals push: aces fly nearly perfect laps.
- Your best race on each circuit and aircraft comes back as a see-through **ghost** that flies along with you.
  The panel shows how far ahead (green) or behind (red) you are, penalties included. Beat it and the new
  race becomes the ghost. `Ghost in races` in the settings turns it off.
- Set the rivals to `Time trial` to race the clock. Best laps and race times are kept for each circuit and
  aircraft in `%APPDATA%\BloodFlight\records.txt`. Laps the AI pilot helped with do not count.

- Your best race time earns a medal: gold is within 3% of what the built-in pilot can do, silver within 15%
  and bronze within 35%. The aircraft menu shows the time the next medal needs.

## Land

Pick `Landing` as the mission, and an airport as the start. You begin on final approach, a little to one
side, with the wheels down.

- Fly down through the rings. In the panel at the top right, the crossed bars show where the right path is:
  steer towards them.
- Lower the flaps with `F` and slow to the speed the panel asks for.
- Just above the runway, raise the nose to touch down gently, close the throttle and brake with `B`.

Up to 100 marks reward a low sink rate, the centreline, the right spot, a straight nose and no bounces. 92 or
more is a perfect landing.

## Taxi

`Start` in the aircraft menu has a parked place at every airport, after the runways. Green dots on the ground
lead to the runway, and the panel at the top right says where to turn and how fast to go.

- Give a little power with `Shift`, then steer with `A` and `D`, or point the circle along the dots. The flight
  assist brakes for the bends while the power is low.
- After a landing, the dots lead to parking once you have slowed down and closed the throttle. Stop there, and
  the way back to the runway appears as soon as you add power.
- Press `T` to let the AI pilot taxi. Off the tarmac the wheels roll much harder.

## Fly from the carrier

The Resolute steams into the wind off the south-east coast. The map shows it, and a waypoint set on it follows it.

**Take off:** pick `Carrier Resolute` as the start, in a free flight or a combat mission. Hold `Shift` until the
power is full. The catapult fires by itself about a second later, and the nose comes up as you leave the deck.

**Land:** pick `Landing` as the mission and `Carrier Resolute` as the airport, or fly there yourself. Near the
ship, lowering the gear lowers the hook too, and `J` works the hook alone. Fixed-gear aircraft need `J`.

- Follow the needles, or the ball beside the landing deck: amber above the green row means too high, below it too
  low, and red is much too low. The ship moves, so keep correcting for the centreline.
- Do not flare. Fly the same path all the way to the deck; the gear can take it.
- Go to full power as you touch. If the hook misses all four wires you fly off the end and go round. If it
  catches one, close the throttle to be let go.
- The third wire, a small offset and a straight nose bring the most marks.

Then follow the dots to a catapult and go again. In a fight, stopping on the deck repairs and rearms you like a runway.
Every aircraft can do it, but the airliner leaves no room for mistakes.

## Logbook

The logbook, in the main menu, holds your flights, kills, landings, race medals and best scores. Kills,
targets, wins, races and landings earn points, and points raise your rank from Cadet to Air Marshal. Flights
the AI pilot helped with do not count. It is kept in `%APPDATA%\BloodFlight\logbook.txt`.

`flight.exe --demo` lets the AI fly from the start. Any unknown option lists them all.

## Let your own AI fly

The game and a headless training environment ask the same service for actions:

```blood
pub service Pilot { fn act(obs: Observation) -> Action }
```

Write a layer for it and name yours in `main` in place of `Pilot.Autopilot`. Opponents work the same way,
through `flight.combat.Tactics`. [docs/AI.md](docs/AI.md) covers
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
