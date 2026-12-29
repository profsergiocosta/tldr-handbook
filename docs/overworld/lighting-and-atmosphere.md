# Lighting and atmosphere

!!! info "Before you begin"
    The gate and both shortcut directions work. Import the lighting artwork and construct the room before enabling darkness; verify the exit first.

The last arch in the Forgotten Gate leads to the **Luminous Sanctuary**. It has no enemy: the party reaches a quiet place with two flames, a reflective pool and a golden altar. We will use the same room-building process, then layer the engine's lighting effects over the artwork.

## Step 1 — Build the sanctuary

[Download the Luminous Sanctuary sprites (ZIP)](../downloads/expansion-lighting.zip){ .md-button .md-button--primary }

| File / sprite name | Size | Origin |
|---|---:|---|
| [`spr_p6_torch.png`](../images/expansion/spr_p6_torch.png) | 20 × 40 | Top Left |
| [`spr_p6_light_soft.png`](../images/expansion/spr_p6_light_soft.png) | 128 × 128 | Middle Centre (64, 64) |
| [`spr_p6_puddle.png`](../images/expansion/spr_p6_puddle.png) | 80 × 40 | Top Left |
| [`spr_p6_altar.png`](../images/expansion/spr_p6_altar.png) | 40 × 40 | Bottom Centre |
| [`spr_dark_wall_4.png`](../images/dark-world/spr_dark_wall_4.png) | 320 × 60 | Top Left (reuse) |
| [`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) | 20 × 20 | Top Left (reuse) |

Import the four new sprites at their native sizes. The soft white light sprite is a special image: its alpha gradually fades towards its edge. It must have a centered origin. For the altar, set a Manual Rectangle mask: left 2, right 37, top 28, bottom 39.

Create **`room_dark_lantern`**, size 320 × 240, grid 20 × 20. Keep the usual four layers.

![The sanctuary before the lighting overlay is enabled: wall torches, reflection pool, altar, trigger and exit position in a 320-by-240 room.](../images/expansion/preview/lantern.svg)

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Tile both axes |
| walls | `spr_dark_wall_4` | (0, 0) | 1 × 1 |
| walls | `spr_p6_torch` (two) | (80, 20), (200, 20) | 1 × 1 |
| walls | `spr_p6_puddle` | (120, 150) | 1 × 1 |
| Instances | `o_dev_world` | (0, 0) | DARK |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_ambiance` | (40, 0) | `footsteps = true` |
| Instances | `o_dev_playermarker` | (50, 100) | Default |
| Instances | `o_dev_marker_land` | (50, 100) | ID 0 |

Add the four `o_block` instances on collisions:

| Block | Position | Scale X × Y |
|---|---|---|
| Back | (0, 0) | 16 × 3 |
| Left | (0, 0) | 1 × 12 |
| Right | (300, 0) | 1 × 12 |
| Bottom | (0, 220) | 16 × 1 |

Add `o_dev_marker_land` at **(270, 100), ID 1** in `room_dark_gate`. Then add both `o_trigger_warp` instances on Instances (sounds empty):

| Source | Position | Scale | Target room | Target marker | Exit direction |
|---|---|---|---|---:|---|
| `room_dark_gate` | (250, 60) | 2 × 1 | `room_dark_lantern` | 0 | `DIR.DOWN` |
| `room_dark_lantern` | (30, 60) | 2 × 1 | `room_dark_gate` | 1 | `DIR.DOWN` |

![Both warp and destination-marker placements in the upper part of the two connected rooms.](../images/expansion/preview/gate-lantern.svg)

**Test:** before making the room dark, travel between it and the gate room to verify every exit.

## Step 2 — Reveal the scenery with static torches

GameMaker draws the scene; the engine draws darkness over it and cuts holes through that layer. The two flames placed in Step 1 are just art. A light source controls where the scenery becomes visible.

Add a new Instance Layer **`lighting`** above Instances; keep the original layers. Place two **`o_lb_dl_light_source`** instances at **(90, 36)** and **(210, 36)**, the centres of the drawn flames. In each instance's Variables, set `sprite_index` to `spr_p6_light_soft`; set Scale X and Y to **0.7**, Alpha to **1.0**.

A source automatically creates `o_lb_dl_controller` if none exists. Do not add a second controller. Test the room: the wall is visible near the flames, and the rest of the room is darker.

## Step 3 — Make a light follow the player

Create **`o_player_torch`**, Sprite `spr_p6_light_soft`, Parent `o_lb_dl_light_source`. In its Create event:

```gml
event_inherited();
image_xscale = 1.2;
image_yscale = 1.2;
image_blend = c_white;
```

In its **End Step** event (Add Event → Step → End Step):

```gml
var _leader = get_leader();
if instance_exists(_leader) {
    var _rad = degtorad(_leader.dir);
    x = _leader.x + 40 * sin(_rad);
    y = _leader.s_get_middle_y() - 40 * cos(_rad);
}
```

Place one instance on lighting at (50, 100). End Step updates the light after ordinary movement. The engine's direction convention is clockwise from up, unlike the angle used by `lengthdir_x/y`; the sine and cosine above put the light 40 pixels **ahead** of the leader. A top-left origin would introduce an unwanted position offset, so check the light cookie's Middle Centre origin.

![Offsets of the light relative to the leader, and why its origin is the middle of the 128-by-128 sprite.](../images/overworld/preview/lantern-direction-origin.svg)

**Test:** walk in all four directions. The circular lit area should move smoothly in front of you.

!!! tip "Light versus colour"
    The circular cookie subtracts darkness; changing `image_blend` alone does not paint an orange halo. For a coloured effect, you can add an optional additive Draw pass on your torch object: set `visible = true` in Create, draw the sprite with `bm_add` and a tint, then restore `bm_normal`. The existing controller still handles the darkness.

## Step 4 — Reflect the party in the pool

The pool artwork is already placed at (120, 150). On Instances, place **`o_reflection_manager`** at **(120, 150)**, scale **4 × 2**. The manager checks nearby actors with `can_reflect` enabled within 20 pixels of its bounds and calls their reflection drawing code. It does not automatically mask the reflection to every pixel of the puddle; this simple technique is an approximation.

Test by walking near the water. If an actor is not reflected, check its `can_reflect` field. Avoid covering the whole room with a reflection manager.

## Step 5 — Configure footsteps and music (`o_dev_ambiance`, `o_dev_music`)

The objects placed in Step 1 already enable them. `o_dev_ambiance` sets the footstep behaviour; `o_dev_music` selects the existing song `mus_caves`. The game can keep its own cave music across this route, without borrowing a different game's soundtrack. See [A save point and music of your own](../your-game/save-and-music.md).

## Step 6 — Put a light-sensitive altar at the end

Create object **`o_p6_altar`**, Sprite `spr_p6_altar`, Parent `o_ow_sign`. Place it on Instances at **(240, 130)**. In its Instance Creation Code:

```gml
text = "* The crystals remember the light.";
```

Place an **`o_trigger`** at **(220, 140)** on Instances, scale **2 × 2**, just south of the altar. In its Instance Creation Code:

```gml
trigger_code = function() {
    lighting_on(c_yellow, c_navy);
};

trigger_exit_code = function() {
    lighting_off();
    triggered = false;
};
```

The trigger changes the room's colour treatment on entry and restores it on exit; the mobile and static darkness cutouts continue to work independently. The altar sign is something that can be examined with confirm, while the trigger is a region activated by walking.

## Testing checklist

- [ ] Travel through the rest room, cliff, corridor and gate to the sanctuary.
- [ ] The flames reveal parts of the wall; the leader's light follows in every direction.
- [ ] Walking near the pool reflects the party.
- [ ] The altar can be examined; enter and exit its trigger to test the lighting effect.
- [ ] Return to the gate room and take the shortcut to the save crystal.
- [ ] Save, quit and load. The previously opened gate and defeated patrol remain in their recorded states.

## What you built

The Part 2 game now has four additional connected rooms with climbing, an enemy patrol, overworld hazards, a persistent gate, a shortcut, and atmospheric lighting. The room artwork and object configurations belong to the same project.

The light controller draws its shadow layer separately from the room-wide tint controlled by `lighting_on` and `lighting_off`. Room objects place lighting in the world; the light cookie's alpha and scale control the size and falloff of the hole. You can reuse this technique in any room in your own game.

Return to [the game over and export chapter](../your-game/game-over-and-export.md) to build an updated release after testing the expansion.


!!! success "Checkpoint — Chapter 21"
    Walk from gate to new sanctuary and back in both directions. Check torch lights, moving light, reflection and altar interaction. Revisit the older rooms and crystal to verify their lighting/music and collision remain intact.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

Continue to [The sanctuary](your-first-room.md) in Part 4 to study larger rooms and more advanced overworld mechanics. Keep the expanded game intact.
