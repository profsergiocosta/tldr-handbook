# Hazards, chases, and dodging

!!! info "Before you begin"
    Crystal Cliff must be traversable in both directions; keep the existing Lumo definitions. Use a disposable test file for damage and patrol tests.

The top of Crystal Cliff leads into the **Corridor of Lights**. This time the party meets another mushroom like Lumo, then crosses a glowing lane where crystal fragments fall. These are two different ways of creating danger: a chase starts a separate battle; a dodge zone keeps the action on the map.

![A chase leads to a battle, while a dodge zone reduces party HP directly on the map.](../images/overworld/preview/patrol-versus-dodge.svg)

## Step 1 — Create the corridor

[Download the Corridor of Lights sprites (ZIP)](../downloads/expansion-hazards.zip){ .md-button .md-button--primary }

| Sprite | Size | Origin |
|---|---:|---|
| [`spr_p6_crossing.png`](../images/expansion/spr_p6_crossing.png) | 80 × 160 | Top Left |
| [`spr_p6_mote.png`](../images/expansion/spr_p6_mote.png) | 16 × 16 | Middle Centre (8, 8) |
| [`spr_dark_wall_2.png`](../images/dark-world/spr_dark_wall_2.png) | 320 × 60 | Top Left (reuse) |
| [`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) | 20 × 20 | Top Left (reuse) |

Import the two new PNGs. On the mote sprite, set **Collision Mask → Manual → Rectangle**: left 3, right 12, top 3, bottom 12. The luminous fringe outside the mask is decoration, not a hit.

Create `room_dark_crossing`, 320 × 240, grid 20 × 20, using the same four layers as Crystal Cliff.

![Corridor layout: the left return, patrol in the western half, full-height dodge zone in the middle, and spawner at the north edge of the lane.](../images/expansion/preview/crossing.svg)

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Tile both axes |
| walls | `spr_dark_wall_2` | (0, 0) | 1 × 1 |
| walls | `spr_p6_crossing` | (120, 60) | 1 × 1 |
| Instances | `o_dev_world` | (0, 0) | DARK |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_playermarker` | (60, 100) | Default |
| Instances | `o_dev_marker_land` | (60, 100) | ID 0 |

On `collisions`, place the four usual `o_block` instances:

| Block | Position | Scale X × Y |
|---|---|---|
| Back | (0, 0) | 16 × 3 |
| Left | (0, 0) | 1 × 12 |
| Right | (300, 0) | 1 × 12 |
| Bottom | (0, 220) | 16 × 1 |

## Step 2 — Connect Crystal Cliff and the corridor

Open `room_dark_climb` from the previous chapter. On **Instances**, add **one new `o_dev_marker_land`** at **(160, 100)** and set **`m_id = 1`**. The `o_dev_marker_climb` already at that position from [Chapter 18, Step 4B](climbing.md#4b-place-the-two-climb-landing-markers) must stay in place: the two objects share coordinates but serve different purposes. The existing bottom warp marker 0 also stays unchanged. Create both warps on Instances:

| Source room | Warp position | Scale | Target room | Target marker | Exit direction |
|---|---|---|---|---:|---|
| `room_dark_climb` (upper arch) | (140, 60) | 2 × 1 | `room_dark_crossing` | 0 | `DIR.DOWN` |
| `room_dark_crossing` (left arch) | (40, 60) | 2 × 1 | `room_dark_climb` | 1 | `DIR.DOWN` |

![Both warp and destination-marker placements in the upper part of the two connected rooms.](../images/expansion/preview/cliff-crossing.svg)

Leave warp sounds empty. Test both directions now, before adding any hazards. The right arch of the corridor will open in the next chapter.

## Step 3 — Reuse the mushroom enemy

You already made the sprite, actor, enemy data, turn object and fight in [The first fight](../your-game/the-first-fight.md). We reuse them, not the original Lumo's victory flag. Add this constructor at the end of your existing **`rpg_enc_sets`** script:

```gml
function rpg_enc_set_lumo_patrol() : rpg_enc_set_lumo() constructor {
    ev_win = function() {
        memory_set("dark_world", "patrol_met", true);
    }
}
```

This is a second individual of the same species. Winning the fight against the first Lumo does not remove this one.

Create → Path, name **`path_cave_patrol`**. In its editor add the points in this order:

| Point | X | Y | Speed (%) |
|---|---:|---:|---:|
| 0 | 70 | 150 | 100 |
| 1 | 90 | 190 | 100 |

Set connection to **Straight Lines**, check **Closed**. A closed two-point path returns along the same line; an open path does not automatically reverse.

Place **`o_actor_lumo`** at (80, 170) on Instances. Open the instance's Variables:

| Variable | Value |
|---|---|
| `idle_path` | `path_cave_patrol` |
| `idle_path_spd` | 2 |
| `chase_dist` | 38 |
| `chase_spd` | 4 |
| `encounter` | `new rpg_enc_set_lumo_patrol()` |

In this instance's **Instance Creation Code**:

```gml
if memory_get("dark_world", "patrol_met") {
    instance_destroy();
    exit;
}
```

The actor's parent, `o_actor_e`, follows the path in absolute room coordinates. Within the chase distance, it alerts for 30 frames, then runs towards the player. Contact starts the encounter. It does not automatically test line of sight.

**Test:** observe the patrol from the spawn, move close, then win (by fighting or sparing). Leave and return: the patrol should be gone. The first Lumo is unaffected.

## Step 4 — Turn the glowing lane into a dodge zone

On Instances, add `o_trigger_dodge` at **(120, 60)**, scale **4 × 8**. It covers the exact 80 × 160 artwork. No code is needed. Walk into it and the red SOUL should appear. Walk back out: the SOUL fades away. The player still uses normal overworld movement.

Create an object **`o_p6_mote`**, sprite `spr_p6_mote`, parent **`o_dodge_bullet`**. Add these events separately:

**Create:**

```gml
event_inherited();
dmg = 10;
spd = 3;
```

**Step:**

```gml
y += spd;
if y > room_height + 20
    instance_destroy();
```

Create another object **`o_p6_mote_spawner`**, no sprite, no parent. It controls how often a falling mote appears.

**Create:**

```gml
alarm[0] = 40;
```

**Alarm 0:**

```gml
if instance_exists(o_dodge_controller) && o_dodge_controller.dodge_mode
    instance_create(o_p6_mote, x, y, depth);

alarm[0] = 40;
```

Place one `o_p6_mote_spawner` at **(160, 55)** on Instances. Its position is the start of the falling fragments; the Step event moves each mote down 3 pixels per game step until it leaves the room. When dodge mode is off, the alarm keeps counting but does not make a new mote. Alarms belong to their instance and stop when the room ends.

**Test:** approach the lane, wait for fragments, walk across while avoiding the centre. Allow one hit to confirm that party HP falls. Leave the lane to the right, then cross back and heal at the existing save crystal. The usual battle TP graze mechanic is not part of this overworld system.

## Overworld Game Over (`dodge_gameover`)

An overworld hazard attacks the party, not just its leader. The defeat condition is every active party member at 1 HP or less; as long as another member has more than 1 HP, a downed member is held at 1 HP. The engine's `dodge_gameover()` transitions to the game-over room. Your save and CONTINUE work as described in [Game over, and exporting the game](../your-game/game-over-and-export.md).

## Step 5 — Final test

- [ ] Return from the corridor to Crystal Cliff and descend to the crystal.
- [ ] The patrol starts a battle; its independent memory flag survives leaving the room.
- [ ] The red SOUL only appears when you enter the lane.
- [ ] Colliding with a mote hurts the party; leaving the lane restores exploration.
- [ ] The right arch is closed for now.

For a custom prop that should darken during dodge mode, use `draw_self()` followed by `dodge_darken_self()` in its Draw event. The floor artwork does not need a Draw event.


!!! success "Checkpoint — Chapter 19"
    Cross the corridor in both directions. Trigger the patrol's encounter, win/spare it, verify that original Lumo still has independent memory, and confirm the red SOUL/damage only functions in the dodge zone.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Shortcut doors and mechanisms →](shortcuts-and-triggers.md): open the right arch, find a switch and unlock the way to a shortcut door.
