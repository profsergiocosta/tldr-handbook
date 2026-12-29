# Shortcut doors and mechanisms

!!! info "Before you begin"
    The corridor connects to Crystal Cliff. Preserve the crystal and earlier warps; the shortcut is an extra route, not a replacement for the ordinary passage.

Beyond the Corridor of Lights, an old gate blocks the party. A nearby switch opens it, revealing a slope and a shortcut to the save crystal in Glowing Caves. We will use ordinary collision, one persistent flag, and an engine-provided travel menu.

![The route through the caves, with the unlockable shortcut from Forgotten Gate to the save crystal in Glowing Caves.](../images/expansion/preview/expansion-route.svg)

## Why build a shortcut?

The first time through these caves, the player follows the long route: climbing the cliff, crossing the corridor and opening the gate. Once the gate is open, the shortcut doors connect the Forgotten Gate directly to the familiar save room. From then on, the party can return in either direction without repeating those challenges.

This is a **level-design** technique as well as a programming exercise. Unlocking a useful new connection rewards exploration and changes how the existing world can be traversed. In this chapter, the switch changes the gate's artwork and collision, a persistent flag remembers that it is open, and the shortcut provides fast travel between rooms.

![A shortcut selects a room and spawns the party at its player marker; an ordinary warp selects a numbered landing marker in the destination.](../images/overworld/preview/shortcut-versus-warp.svg)

## Step 1 — Build the Forgotten Gate

[Download the Forgotten Gate sprites (ZIP)](../downloads/expansion-mechanisms.zip){ .md-button .md-button--primary }

| File | Frame size | Origin |
|---|---:|---|
| [`spr_p6_partition.png`](../images/expansion/spr_p6_partition.png) | 20 × 160 | Top Left |
| [`spr_p6_gate.png`](../images/expansion/spr_p6_gate.png) | 20 × 40 | Top Left |
| [`spr_p6_switch_strip2.png`](../images/expansion/spr_p6_switch_strip2.png) | 20 × 20 (2 frames) | Bottom Centre |
| [`spr_p6_slide.png`](../images/expansion/spr_p6_slide.png) | 40 × 40 | Top Left |
| [`spr_p6_shortcut_strip2.png`](../images/expansion/spr_p6_shortcut_strip2.png) | 40 × 40 (2 frames) | Bottom Centre |
| [`spr_dark_wall_2.png`](../images/dark-world/spr_dark_wall_2.png) | 320 × 60 | Top Left (reuse) |
| [`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) | 20 × 20 | Top Left (reuse) |

Import the five new sprites. The two files ending with `_strip2` contain two frames side by side; import as strips, not as one wide frame. Call the assets `spr_p6_switch` and `spr_p6_shortcut` respectively. Set their animation speed to **0**. Set the gate collision mask to Manual, Rectangle (left 0, right 19, top 0, bottom 39). For the shortcut use Manual, Rectangle (left 2, right 37, top 28, bottom 39), for the switch (left 3, right 16, top 12, bottom 19). The lower rectangle represents the base of an upright object.

Create **`room_dark_gate`** (320 × 240, grid 20 × 20), the same four layers in the usual order.

![The entire Forgotten Gate layout, with a vertical partition interrupted by the gate, switch to the left, slope and shortcut on the right.](../images/expansion/preview/gate.svg)

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Tile both axes |
| walls | `spr_dark_wall_2` | (0, 0) | 1 × 1 |
| walls | `spr_p6_partition` | (160, 60) | 1 × 1 |
| Instances | `o_dev_world` | (0, 0) | DARK |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_playermarker` | (60, 100) | Default |
| Instances | `o_dev_marker_land` | (60, 100) | ID 0 |

Place six `o_block` instances on collisions:

| Block | Position | Scale X × Y |
|---|---|---|
| Back | (0, 0) | 16 × 3 |
| Left | (0, 0) | 1 × 12 |
| Right | (300, 0) | 1 × 12 |
| Bottom | (0, 220) | 16 × 1 |
| Upper partition | (160, 60) | 1 × 4 |
| Lower partition | (160, 180) | 1 × 2 |

This leaves a 20 × 40 opening at (160, 140); we deliberately do **not** put an ordinary collision block there.

## Step 2 — Connect the corridor and the gate room

On Instances, place the two warps; leave sounds empty.

| Source room | Warp position | Scale | Target room | Target marker | Exit direction |
|---|---|---|---|---:|---|
| `room_dark_crossing` | (250, 60) | 2 × 1 | `room_dark_gate` | 0 | `DIR.DOWN` |
| `room_dark_gate` | (40, 60) | 2 × 1 | `room_dark_crossing` | 1 | `DIR.DOWN` |

![Both warp and destination-marker placements in the upper part of the two connected rooms.](../images/expansion/preview/crossing-gate.svg)

In `room_dark_crossing`, add `o_dev_marker_land` at **(270, 100), ID 1**. Test going both ways. Return to the Forgotten Gate and temporarily walk through the empty space in the partition.

## Step 3 — Make a gate that can open

Create object **`o_cave_gate`**, Sprite `spr_p6_gate`, Parent **`o_block`**. Tick **Visible**: ordinary collision blocks are invisible, but this gate is both a collision object and the visible artwork. In its Create event:

```gml
event_inherited();
collide = !memory_get("dark_world", "gate_open");
visible = collide;
```

Place it on collisions at **(160, 140)**, scale 1 × 1. Unlike the 20 × 20 helper block, its sprite is already 20 × 40. Run the room: now the gap is blocked.

Create object **`o_gate_switch`**, Sprite `spr_p6_switch`, Parent **`o_ow_interactable`** (not an NPC, which would reset the frame). In the Create event:

```gml
event_inherited();
image_speed = 0;
image_index = memory_get("dark_world", "gate_open") ? 1 : 0;

interaction_code = function() {
    if memory_get("dark_world", "gate_open") {
        dialogue_start("* The gate is already open.");
        return;
    }
    memory_set("dark_world", "gate_open", true);
    image_index = 1;
    audio_play(snd_ui_select);

    with (o_cave_gate) {
        collide = false;
        visible = false;
    }

    dialogue_start("* The gate clicked open!");
};
```

Place one switch on Instances at **(110, 140)**. Approach its base and press confirm. The switch changes to its second frame and the collision and artwork disappear together.

![The closed and opened states, showing why the gate's appearance, blocking and saved memory are distinct concepts.](../images/overworld/preview/switch-gate-collision.svg)

Leave and re-enter: the Create events restore both objects from the flag. Save the game at a crystal to retain the flag across application restarts.

## Step 4 — Add an optional slide

Berto needs a sliding pose if you include this step. In the Asset Browser duplicate your existing `spr_berto_down` sprite, name the duplicate `spr_berto_slide`, keep only frame 0 and set speed to 0. This is a simple standing pose used while sliding, not a different character. The party sprite loader finds it automatically, and the fixed down-sprite collision mask remains unchanged.

Place `spr_p6_slide` on walls at **(200, 120)**. On Instances, place `o_trigger_slide` at the same coordinate, scale 2 × 2. It covers the 40 × 40 slope artwork. Leave the bottom landing area clear. No code is required: the engine applies downward movement, uses the party members' configured slide sprites and restores ordinary movement at the bottom. Test that you can walk north around the slope at either side. Skip this optional decoration and trigger if your custom party's slide animations are not ready.

## Step 5 — Add a two-way shortcut

We are making a new door with our own cave artwork rather than placing the engine's example door. Create **`o_p6_shortcut_door`**, Parent `o_ow_shortcut_door`, Sprite `spr_p6_shortcut`. In its Create event:

```gml
event_inherited();
image_speed = 0;
// Keep the engine's menu, but draw only our own door frames.
drawer = function(sprite_index, image_index, x, y,
                  image_xscale, image_yscale, image_angle,
                  image_blend, image_alpha) {
    draw_sprite_ext(sprite_index, image_index, x, y,
                    image_xscale, image_yscale, image_angle,
                    image_blend, image_alpha);
};
```

Place two instances on Instances, each at **(240, 190)** in its own room. Set their Variables (enter the display names as strings in the Inspector):

| Variable | `room_dark_gate` | `room_dark_rest` |
|---|---|---|
| `current_room_name` | Forgotten Gate | Glowing Caves |
| `room_1` | `room_dark_rest` | `room_dark_gate` |
| `room_1_name` | Glowing Caves | Forgotten Gate |

Leave `room_2` and `room_3` unset. In the **rest room door's Instance Creation Code only**, add:

```gml
if !memory_get("dark_world", "gate_open") {
    instance_destroy();
    exit;
}
```

Before the gate is unlocked, there is no shortcut in the rest room. The gate room door is physically on the far side of the locked partition. After unlocking it and visiting the rest room, approach the matching door and press confirm.

!!! important "Shortcut versus warp"
    The built-in shortcut uses `room_goto`, not a numbered warp. It arrives at the destination's **player marker**: (50, 100) in Glowing Caves or (60, 100) in Forgotten Gate. The unlocked gate is on your path again; the saved flag makes it passable.

## Step 6 — Test

- [ ] The partition is solid on both sides, and the locked gate blocks its central gap.
- [ ] Press confirm at the switch; the gate disappears, leaving the gap walkable.
- [ ] Walk on and off the optional slope; movement returns to normal.
- [ ] Use the shortcut menu to travel to the existing crystal, heal and save.
- [ ] Return via the shortcut. The gate stays open even after loading the save.
- [ ] The far right arch remains closed for now.

## Further exploration — looping rooms

Looping a room is a separate mechanic, not needed for this route. See the engine's example `room_ex_infinity_room` and its room creation code. In a looping room, move the camera and every party member by the same horizontal offset, then interpolate the followers.

![Transposing the camera and party together to wrap an endless room.](../images/overworld/preview/looping-room-transpose.svg)


!!! success "Checkpoint — Chapter 20"
    Approach the closed partition, use the switch and verify collision changes with the artwork. Reach the rest cave via the new shortcut and return using its room menu. Save, reload and verify that the flag keeps the gate open.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Lighting and atmosphere →](lighting-and-atmosphere.md): open that final arch and create a luminous sanctuary.
