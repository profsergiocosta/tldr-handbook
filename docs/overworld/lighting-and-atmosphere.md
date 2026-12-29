# Lighting and atmosphere

!!! info "Before you begin"
    Keep your working game from Chapter 20. In Forgotten Gate, cross the opened partition, face the shortcut door beneath the right arch at (270, 80), press ++z++ and choose **Glowing Caves**. Save at the crystal in a test slot. If you skipped the optional expansion, you can also do this chapter directly after Chapter 17: you need only the save room from Chapter 16.

This time we will **improve an existing room**, rather than build another cave. Glowing Caves already has a save crystal, golden crystals on its back wall, and a comfortable space to rest. Let us make those crystals emit soft light, give the party a light that follows them, and add a little reflective pool that changes the atmosphere when approached.

No new Room asset, wall, collision block, warp, landing marker or save point is needed. The new feature is lighting, not room construction.

## First — Create the lighting layer { #2a-create-one-extra-layer }

Before importing or placing anything, open **`room_dark_rest`** (Glowing Caves), not `room_dark_glowcave` (the mushroom cave). This is the same 320 × 240 room you built in [Chapter 16](../your-game/save-and-music.md), extended in Chapters 18 and 20.

1. In the **Room Editor**, find the **Layers** panel and select the existing **Instances** layer.
2. Use the add-layer control and choose **Instance Layer** (the same layer type as Instances and collisions). **Do not create an Asset Layer, Background Layer or Tile Layer.**
3. Rename the new layer **`lighting`**.
4. Reorder it if necessary so it sits immediately above **Instances** and below **collisions**. Keep all four original layers, their contents and their order.

Your layer list should now look like this, from top to bottom:

| Layer name | Layer type | Purpose |
|---|---|---|
| collisions | Instance Layer | Existing four boundary blocks; unchanged |
| **lighting** | **Instance Layer (new)** | The fixed lights and moving light |
| Instances | Instance Layer | Existing gameplay objects; reflection and trigger later |
| walls | Asset Layer | Existing walls and the new pool |
| Background | Background Layer | Existing tiled floor |

Leave the new layer empty for now. The name **lighting** is only for organization; it does not turn on a lighting effect. The engine's controller draws the darkness when light-source object instances are added in Step 2.

## Room plan — upgrade Glowing Caves

The familiar right arch and shortcut door are shown below; if you skipped Chapters 18 and 20, leave them absent.

![Finished Glowing Caves upgrade: existing warps, player marker, save crystal and shortcut; two static lights on the crystals, one moving light, water in the lower-left corner with a reflection manager and atmosphere trigger. The central bottom path stays clear.](../images/expansion/preview/lantern.svg)

**Keep everything already in the room.** In particular, do not move the crystal at (160, 120), the left warp and marker 0, the optional right warp and marker 1, or the shortcut door from Chapter 20. If you built the separate lantern room from an earlier version of this chapter, you do not need it for the revised exercise.

Here is everything we will add, in order:

| Step | Layer | New asset or instance | Position |
|---|---|---|---|
| 1 | walls | `spr_p6_puddle` | (40, 160) |
| 2 | lighting | Two `o_lb_dl_light_source` | (160, 40), (160, 110) |
| 3 | lighting | One `o_player_torch` | (50, 100), before it follows the leader |
| 4 | Instances | One `o_reflection_manager` | (40, 160) |
| 5 | Instances | One `o_dev_ambiance` (if absent) | (40, 0) |
| 6 | Instances | One `o_trigger` | (40, 160) |

## Step 1 — Prepare the room and import two sprites

[Download the lighting sprites (ZIP)](../downloads/expansion-lighting.zip){ .md-button .md-button--primary }

Only these two new Sprite assets are needed. In the Asset Browser, Create → Sprite, name each asset as shown and **Import** its PNG.

| File | Sprite asset | Size | Origin |
|---|---|---|---|
| [Soft light PNG](../images/expansion/spr_p6_light_soft.png) | `spr_p6_light_soft` | 128 × 128 | Middle Centre (64, 64) |
| [Pool PNG](../images/expansion/spr_p6_puddle.png) | `spr_p6_puddle` | 80 × 40 | Top Left (0, 0) |

The soft light is a white image with gradually fading transparency, also called a **light cookie**. It is not an ordinary decoration: the lighting controller uses its alpha to shape the light. Keep the transparent background, native size and exact centered origin. The pool is ordinary floor artwork, so its origin is Top Left. Neither sprite needs a custom collision mask.

![The light cookie shows progressively transparent edges and a centre origin; the water rectangle uses the top-left coordinate (0, 0).](../images/expansion/preview/rest-light-sprites.svg)

??? note "Other files in the ZIP"
    The bundle also contains the [torch](../images/expansion/spr_p6_torch.png) and [altar](../images/expansion/spr_p6_altar.png) artwork if you want to experiment with decorative lights later, as well as the [save cave wall](../images/dark-world/spr_dark_wall_4.png) and [floor](../images/dark-world/spr_dark_floor.png) you imported earlier. You do not need to import these again for this chapter.

In `room_dark_rest`, select **walls** and drag in `spr_p6_puddle` at **(40, 160)**, scale **1 × 1**. It covers 80 × 40 pixels in the lower-left corner. Leave it as an **asset-layer sprite**, not an object. We do not add collisions over the water; the party can walk on it. This keeps the save point, shortcut door and the middle of the bottom wall clear for later chapters.

**Test:** run from your own chapter's menu and load your test save. Visit the save cave and walk over the pool. Confirm that the existing save crystal and passage(s) still work. The water is only artwork for now; it has no reflection or special lighting yet.

## Step 2 — Make the existing crystals emit light

The golden crystals on the wall and the save point are already drawn. They do not emit light simply because they look bright. The engine provides **Dark Lighting**, which draws a dark overlay and uses separate light sources to reveal the scene beneath it.

![The engine has separate darkness cutouts and room-wide atmospheric lighting.](../images/overworld/preview/lighting-systems-compared.svg)

### Add the two static lights { #2b-add-the-two-static-lights }

Select the **lighting** Instance Layer you created at the [start of this chapter](#2a-create-one-extra-layer).

Find the existing object **`o_lb_dl_light_source`** in the Asset Browser. Drag it into the **lighting** layer **twice**. Enter the exact positions in each instance's Inspector. For Y = 110, turn off snapping or type the value directly. The Instance Creation Code below sets the sprite and scale when the room runs.

| Source | Position | Scale X × Y | Approximate light diameter |
|---|---|---|---|
| Wall crystal cluster | (160, 40) | 0.7 × 0.7 | 90 pixels (128 × 0.7) |
| Save crystal | (160, 110) | 1 × 1 | 128 pixels |

**Configure both lights through Instance Creation Code.** Select or double-click the first placed instance in the Room Editor, then open its **Creation Code** editor (the selected room instance's code, not a new Create event on the object itself).

**Wall crystal cluster — instance at (160, 40):**

```gml
sprite_index = spr_p6_light_soft;
image_xscale = 0.7;
image_yscale = 0.7;
```

Select the second instance and open **its own** Creation Code.

**Save crystal — instance at (160, 110):**

```gml
sprite_index = spr_p6_light_soft;
image_xscale = 1;
image_yscale = 1;
```

Leave `parallax_x = 1` and `parallax_y = 1` in Variables, and keep the default white colour and full alpha. No new object or additional Create event is required. The light sprite's centred origin puts the circle around the instance's position.

!!! warning "Use Creation Code, not just Variables"
    During testing, setting `sprite_index` only in the Variables panel left the light using the default square helper sprite at runtime, revealing a small square around the crystal instead of a soft circle. Assigning the sprite explicitly in Instance Creation Code fixed it. The exact initialization cause may depend on the GameMaker version; the important distinction is that the assignment above runs when the placed instance is created. A square helper icon in the Room Editor is normal; a square cutout in the running game is not.

![Static light placement: the first source is centered on the wall crystals, and the second just above the existing save point's feet-origin. The dashed circles show their approximate extent, not a hard boundary.](../images/expansion/preview/rest-static-lights.svg)

The first light source automatically creates `o_lb_dl_controller`. Other sources use that same controller. The light source object is deliberately invisible; the controller draws using its sprite, position, scale and alpha. **Do not add a second controller or enable the source's Visible checkbox.**

**Test:** enter Glowing Caves. The areas around the crystals should be lighter, while the surrounding cave is darker. Face the save crystal and press ++z++; it must still behave exactly as before. Test leaving the room and coming back. The other caves should retain their own original lighting.

## Step 3 — Make a light follow the player

A fixed light stays at the coordinates you entered. A moving light works in exactly the same way, except we update its position every frame to follow the party leader. It works for Kris, Berto or your own playable character; it does not require new walking or battle sprites.

### 3A — Create a child light object

Create → Object, name it **`o_player_torch`**.

| Object editor property | Value |
|---|---|
| Sprite | `spr_p6_light_soft` |
| Parent | `o_lb_dl_light_source` |
| Visible | Unchecked |
| Solid / Persistent | Unchecked |

Add **Event → Create**:

```gml
event_inherited();
sprite_index = spr_p6_light_soft;
image_xscale = 1.2;
image_yscale = 1.2;
image_blend = c_white;
```

The parent is responsible for initializing the darkness controller. Our code selects the light image and makes it about 154 pixels wide (128 × 1.2).

### 3B — Update the position after movement

Add **Event → Step → End Step**, a separate event in the same object:

```gml
var _leader = get_leader();
if instance_exists(_leader) {
    var _rad = degtorad(_leader.dir);
    x = _leader.x + 40 * sin(_rad);
    y = _leader.s_get_middle_y() - 40 * cos(_rad);
}
```

End Step runs after ordinary Step movement. `get_leader()` retrieves the current party leader and `s_get_middle_y()` finds the vertical middle of their sprite rather than their feet. The engine's direction convention is clockwise from up, with positive room Y pointing down.

![Offsets of the light relative to the leader, and why its origin is the middle of the 128-by-128 sprite.](../images/overworld/preview/lantern-direction-origin.svg)

| Direction | Offset from the middle of the leader |
|---|---|
| Up | (0, −40) |
| Right | (+40, 0) |
| Down | (0, +40) |
| Left | (−40, 0) |

### 3C — Place the moving light

In **`room_dark_rest`**, on **lighting**, place **one** `o_player_torch` at **(50, 100)**, initially scale 1 × 1. The Create event sets its final scale and End Step continuously moves it. Do not replace the existing player marker, place a second torch for Berto, or make the torch persistent.

**Test:** walk up, down, left and right. The lit area follows in front of the leader, leaving the fixed sources on the crystals. Try walking towards both existing exits or the shortcut. On returning to Glowing Caves, all three light sources are recreated as ordinary room instances.

If the light leads too far ahead, try changing **both** occurrences of `40` to `20` in End Step. If it seems off-center, first check that the light sprite's origin is (64, 64).

## Step 4 — Reflect the party in the pool

The pool placed in Step 1 is still only an image. Add **one existing `o_reflection_manager`** on **Instances** at **(40, 160)**, scale **4 × 2**. Its 20 × 20 helper sprite now covers exactly the same 80 × 40 rectangle as the water.

![The pool and reflection manager share their top-left position and full 80 by 40 bounds. The engine reflects actors near the manager rather than clipping their reflection to the exact water pixels.](../images/expansion/preview/rest-pool.svg)

The manager's Draw event checks nearby actors with `can_reflect` enabled and calls their reflection-drawing function if their distance to the manager is less than 20 pixels. The actor's drawing is vertically flipped around its origin. It is a simple approximation: the reflection can extend beyond the actual water pixels. Do not turn off the manager's visibility (that would prevent its Draw event from running), add a collision block, or create a second copy of the actor.

**Test:** walk toward the pool, across it, and away from it. You should see the reflection near the water and lose it farther away. If nothing appears, check the manager's exact position, scale, and Visible property. The standard actor enables `can_reflect`; a custom actor should keep that inherited setting.

## Step 5 — Configure footsteps and music (`o_dev_ambiance`, `o_dev_music`)

Chapter 16 already placed `o_dev_music` in Glowing Caves and selected `mus_caves`. Keep that same instance and music. Do not add another music controller merely because we are changing the room's lighting.

On **Instances**, add **one existing `o_dev_ambiance`** at **(40, 0)** if the room has none. In its Variables, set **`footsteps = true`**. If you already have one, configure it instead of duplicating it.

The helper applies the setting to the newly created leader after room initialization. The engine uses its configured step sounds as the walking animation advances; it does not automatically choose a different sound for the water.

**Test:** walk in the room with sound enabled. Listen for the footsteps along with your original cave music; then leave and return to check that the music remains correct. See [A save point and music of your own](../your-game/save-and-music.md) for custom audio.

## Step 6 — Change the atmosphere near the pool

Now that the crystals and the moving light work, let the pool change the room's colour when the party touches the region around it. This uses the engine's **atmospheric lighting** system, independent of the dark overlay. We reuse the pool we just placed instead of building a separate altar.

On **Instances**, add **one existing `o_trigger`** at **(40, 160)**, scale **4 × 2**, matching the pool. It is a separate instance from the reflection manager, although both occupy the same rectangle in the editor. Leave the trigger's Variables at their defaults.

![Two invisible gameplay helpers cover the same pool: a reflection manager and an entry/exit trigger. The remaining room is unaffected by those trigger bounds.](../images/expansion/preview/rest-pool-trigger.svg)

Select **the trigger instance**, open its **Instance Creation Code**, and add:

```gml
trigger_code = function() {
    lighting_on(c_yellow, c_navy);
};

trigger_exit_code = function() {
    lighting_off();
    triggered = false;
};
```

Here is the sequence:

1. The leader's collision mask overlaps the trigger: `trigger_code` runs once. `lighting_on` enables golden actor highlights and a cool room-wide fade.
2. While the leader remains on the pool, the effect stays enabled. The two fixed lights and moving light still work.
3. The leader leaves the trigger: `lighting_off()` restores the normal colour gradually, and `triggered = false` allows the next visit to activate the trigger again.

The standard party actor creates the separate `o_eff_lighting_controller` automatically; no extra controller is required. Its transition takes about 30 engine steps. This is a global colour treatment **within this room**, not an additional circular light. If the result is too dark for your palette, use a lighter blue-grey fade colour, such as `make_color_rgb(110, 120, 175)`, in place of `c_navy`.

**Test:** enter the pool, wait for the fade, step off, then enter again. The colour should change each time. The reflection is independent and may appear a little before the trigger fires. The save crystal and shortcut must still be accessible.

## Testing checklist

- [ ] The existing room, collisions, markers, exits and save crystal still work.
- [ ] Both fixed sources reveal the wall and save crystals.
- [ ] The moving light follows whoever leads the party in all four directions.
- [ ] Walking near the pool reflects the party; stepping away removes the reflection.
- [ ] The pool's trigger changes the atmosphere on entry and restores it on exit, more than once.
- [ ] The cave music and footsteps work.
- [ ] If you built the expansion, travel through the cliff, corridor and Forgotten Gate and return via the shortcut. The older rooms retain their lighting.
- [ ] Save, quit and reload. The earlier unlocked gate and defeated patrol remain in their recorded states if you completed those chapters.

### If something does not work

| Symptom | Check |
|---|---|
| A light reveals a small square instead of a soft circle | Check the **Instance Creation Code** on each placed light: explicitly assign `sprite_index = spr_p6_light_soft;` and set its scale. Do not rely only on the Variables panel. Keep the light cookie transparent and the source object invisible. |
| The fixed light is offset | Use Middle Centre (64, 64) on the cookie, and enter the precise instance coordinates. |
| The moving light stays still | Check the child's Parent, inherited Create event and separate **End Step** event. |
| No reflection appears | Use `o_reflection_manager` on Instances at (40, 160), scale 4 × 2; keep its Draw event enabled and the actor's `can_reflect` true. |
| The effect works only once | Remember `triggered = false` in the trigger's exit function. |
| The pool changes no colour | Make sure the code is on the `o_trigger` instance, not the reflection manager; the standard actor must initialize `o_eff_lighting_controller`. |
| The room is too dark | Check the source sprites, scopes and scales; use a lighter fade colour for the optional atmosphere trigger. |
| The shader colour stays in another room | Check that your controllers and custom light object are not persistent and that you leave the trigger normally. |

## What you built

With Chapters 18–20, the Part 2 game has three additional connected rooms with climbing, an enemy patrol, real-time dodging, a gate and a shortcut. Chapter 21 brings you back to a room you already know and makes it richer without adding another room. The same lighting and reflection techniques can be applied to the bedroom, a forest or any other room in your own game.

The dark-lighting controller draws the shadow layer separately from the room-wide tint controlled by `lighting_on` and `lighting_off`. The light cookie's alpha and scale control the shape and falloff of each hole, and the trigger changes the atmospheric effect when the player walks into its region.

Return to [the game over and export chapter](../your-game/game-over-and-export.md) to build an updated release after testing the expansion.

!!! success "Checkpoint — Chapter 21"
    In the same Glowing Caves room, verify the fixed lights, moving light, reflection, footsteps and repeatable atmosphere trigger. Revisit the older rooms and test the save point and existing exits. No new room was needed.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

Continue to [A larger room: the sanctuary](your-first-room.md) in Part 4 when you are ready to learn tile layers, NPCs, camera movement and larger rooms. Keep the existing game intact; the central bottom path in Glowing Caves remains free for that workshop.
