# Reference: cutscene functions and `actor_movement`

A cutscene is a queue: `cutscene_create()` starts it, each `cutscene_*` call adds an event, and `cutscene_play()` runs them in order (`scripts/cutscenes/cutscenes.gml`, `scripts/cutscene_events/cutscene_events.gml`). [Cutscenes and camera](../overworld/cutscenes.md) builds one step by step.

## The functions this book uses

| Function | What it does |
|---|---|
| `cutscene_create()` | begins a new cutscene |
| `cutscene_play()` | runs the queue; nothing happens without it |
| `cutscene_dialogue(text, [postfix], [wait])` | queues a dialogue box (`postfix` is added to the end of the text); waits for it unless `wait` is `false` |
| `cutscene_wait_dialogue_finish()` | waits until the dialogue box closes |
| `cutscene_wait_dialogue_boxes(n)` | waits until the player has gone past box `n` |
| `cutscene_func(fn, [args])` | queues a function call |
| `cutscene_sleep(frames)` | queues a pause |
| `cutscene_set_variable(inst, "name", value)` | queues a change to a variable |
| `cutscene_animate(from, to, frames, curve, inst, "name")` | queues an animation of a variable; the queue **does not wait** for the tween to finish |
| `cutscene_audio_play(sound)` | queues a sound |
| `cutscene_player_canmove(bool)` | freezes or frees the player |
| `cutscene_party_follow(bool)` | detaches or reattaches the followers |
| `cutscene_party_interpolate()` | puts the followers back in line after a scene |
| `cutscene_actor_move(who, movement, [wait])` | queues a walk; see below |
| `cutscene_actor_override(inst, bool)` | lets you set an actor's sprite by hand |
| `cutscene_camera_pan(x, y, frames, [wait], [ease])` | queues a camera move |
| `cutscene_instance_create(obj, x, y, depth, [struct])` | queues an `instance_create` (`scripts/cutscene_events/cutscene_events.gml:82`) |
| `cutscene_enc_wait(bool)` | in a battle, holds (`true`) or releases (`false`) the battle's own flow while a scene such as a spell plays; it sets `o_enc.waiting` (`scripts/cutscene_shortcuts/cutscene_shortcuts.gml:77-79`) |

## `actor_movement`

Before creating your first cutscene, it is essential to understand how characters move in tlDR Engine. Character movement is governed by two systems: the **`actor_movement` struct** (the blueprint describing the movement) and the runner functions (**`actor_move`** and **`cutscene_actor_move`**).

## `actor_move` vs `cutscene_actor_move`

| Function | Context | Execution | Waiting behavior |
|---|---|---|---|
| **`actor_move(actor, movement)`** | Low-level / Any script | Executes immediately in real time | Does not pause; returns an `o_actor_mover` instance |
| **`cutscene_actor_move(target, movement, wait=true)`** | Cutscene queue | Queued as a cutscene event | If `wait = true` (default), pauses the queue until arrival |

- **`actor_move(_actor, movement)`** (`scripts/actors_scr/actors_scr.gml:128`): The core engine function. It spawns an `o_actor_mover` helper instance that handles step-by-step path interpolation, walking animations, and sound effects. You can use it anywhere in the game, even during regular gameplay or puzzle triggers.
- **`cutscene_actor_move(target, movement, wait = true)`** (`scripts/cutscene_events/cutscene_events.gml:353`): The cutscene wrapper. When called during `cutscene_create()`, it schedules `actor_move` to execute when its turn arrives in the queue. If `wait` is `true`, the cutscene pauses until the character reaches its destination. If `wait` is `false`, subsequent cutscene events (like dialogue or camera pans) execute concurrently while the character walks.


!!! note "Actors and NPCs are different"
    `actor_move` and `cutscene_actor_move` require an actor with the movement fields supplied by `o_actor`. For a stationary `o_ow_npc`, animate its `x` or `y` using `cutscene_animate` and manage its sprite frames separately. Neither method finds a collision-free path. [The Berto meeting exercise](../overworld/cutscenes.md#tutorial-your-first-cutscene-in-6-steps) shows both approaches working side by side.

## The `actor_movement` constructor

Every movement command requires an `actor_movement` struct (`scripts/actors_scr/actors_scr.gml:98`):

```gml
new actor_movement(_x, _y, _time, [_seed = ""], [_spd = undefined], [_char_dir = undefined], [_absolute = true], [_play_sfx = true])
```

### Parameter breakdown

| Parameter | Type | Default | Description |
|---|---|---|---|
| **`_x`** | `real` | *(required)* | Target X position (or horizontal pixel offset if `_absolute = false`). |
| **`_y`** | `real` | *(required)* | Target Y position (or vertical pixel offset if `_absolute = false`). |
| **`_time`** | `real` | *(required)* | Duration of the movement in **frames** — the game runs at 30 FPS, so `30` is one second. Speed is calculated automatically if `_spd` is omitted. |
| **`_seed`** | `string` | `""` | Behavior seed: `""` (empty string) for normal walking, `"jump"` for jump with landing, `"jump_into"` for ledge leap without landing. |
| **`_spd`** | `real \| undefined` | `undefined` | Optional fixed speed constraint. **Leave `undefined`** (using empty commas `,,,`) so the engine calculates speed automatically based on distance and `_time`. *(Never pass strings like `"linear"` here!)* |
| **`_char_dir`** | `enum.DIR \| undefined` | `undefined` | Direction to lock the actor's facing sprite (`DIR.UP`, `DIR.DOWN`, `DIR.LEFT`, `DIR.RIGHT`). If `undefined`, the actor turns automatically towards the angle of movement. |
| **`_absolute`** | `bool` | `true` | If `true`, `_x` and `_y` are absolute room coordinates. If `false`, they are relative offsets from the actor's current position. |
| **`_play_sfx`** | `bool` | `true` | Whether movement sound effects (footsteps or jump sounds) should play. |

!!! tip "Skipping middle arguments with `,,,`"
    In GML, you can keep default values for middle arguments by omitting them between commas. For example, `new actor_movement(300, 200, 30,,, DIR.RIGHT)` skips `_seed` and `_spd`, passing `DIR.RIGHT` as the 6th argument (`_char_dir`).


## Common movement patterns

### 1. Absolute movement (Walk to room coordinate)
```gml
// Walk to room coordinate (240, 180) in 30 frames, facing down:
cutscene_actor_move(susie, new actor_movement(240, 180, 30,,, DIR.DOWN));
```

### 2. Relative movement (Walk an offset from current position)
Set `_absolute = false` (7th parameter):
```gml
// Walk 60 pixels to the right of current position in 20 frames:
cutscene_actor_move(susie, new actor_movement(60, 0, 20,,, DIR.RIGHT, false));
```

### 3. Waypoint paths (Array of movements)
Both `actor_move` and `cutscene_actor_move` accept an array of structs to execute multi-step paths sequentially:
```gml
// Susie walks down 40px, then turns and walks right 60px:
cutscene_actor_move(susie, [
    new actor_movement(0, 40, 20,,, DIR.DOWN, false),
    new actor_movement(60, 0, 30,,, DIR.RIGHT, false)
]);
```

### 4. Jump constructors (`actor_movement_jump` & `actor_movement_jump_into`)
For jumps, use the dedicated constructors:
```gml
new actor_movement_jump(_x, _y, _absolute = true, _time = 15, _play_sfx = true)
new actor_movement_jump_into(_x, _y, _absolute = true, _time = 15, _play_sfx = true)
```
- `actor_movement_jump`: Jumps and plays the landing animation (`s_landed`).
- `actor_movement_jump_into`: Jumps without landing animation (ideal for transitions or climbing onto ledges). Both play `snd_jump` automatically if `_play_sfx` is `true`.

```gml
// Jump to absolute (300, 240) in 20 frames:
cutscene_actor_move(get_leader(), new actor_movement_jump_into(300, 240, true, 20));
```

