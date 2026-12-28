# Lighting and atmosphere

!!! note "Optional chapter"
    This chapter is part of *More of the world*: mechanics you can add once the game has rooms, dialogue and a fight. Nothing in Parts 1 to 5 depends on it. I checked its object, variable and function names against the engine source (tlDR Engine, November 2026), but I have not built this section in GameMaker; if a step does not behave as written, treat it as a bug in this chapter.

Lighting and atmosphere are more than tiles and sprites: light masks reveal parts of a dark cavern, a room-wide tint can highlight characters, reflections suggest water, and sound gives a place its own mood. These techniques do not depend on familiarity with DELTARUNE.

tlDR Engine implements two distinct lighting systems:
1. **Dark Lighting System (`dark_lighting_ch4`)** — surface-based dynamic shadows where `o_lb_dl_light_source` cuts glowing holes in the dark overlay using `bm_subtract`.
2. **Atmospheric Spotlights (`scripts/lighting/lighting.gml`)** — colored room fades and altar highlights (`lighting_on()`) used during prophecy scenes.

This chapter explains both systems in detail, followed by a step-by-step tutorial to build dark rooms, wall torches, and player-carried lanterns.

---

## The two lighting systems in tlDR

![Dark Lighting reveals the scene at light masks; Atmospheric Lighting changes the room-wide fade and character highlights. Both are independent systems.](../images/overworld/preview/lighting-systems-compared.svg)

---

## 1. How Dark Lighting works under the hood

![The normal scene, the scene revealed by subtracting a light mask from darkness, and the optional additive warm halo.](../images/overworld/preview/light-mask-and-halo.svg)

The dark lighting system (`folders/@Libraries/dark_lighting_ch4.yy`) consists of two objects:

### `o_lb_dl_controller` (The shadow canvas)
- Sits at depth `-4000` (above all tiles, characters, and decor).
- Creates the offscreen surface (`surf_overlay`) when needed, clears it to black each frame, and composites it with opacity (the controller defaults to `image_alpha = .5`).
- Draws all `o_lb_dl_light_source` instances using **`gpu_set_blendmode(bm_subtract)`** — literally erasing the darkness wherever a light is placed to reveal the game world underneath.

### `o_lb_dl_light_source` (The light cutout / cookie)
- Is marked **`visible = false`** in its object definition so it does not draw during normal room rendering.
- Its sprite acts as a **light mask (cookie)**.
- If placed in a room without a controller, its Create event automatically spawns `o_lb_dl_controller` for you (`objects/o_lb_dl_light_source/Create_0.gml:2`).

---

## Tutorial: Your first dark cavern with torches & lanterns in 6 steps

Let's build a complete dark cavern featuring:
1. Ambient darkness.
2. Wall torches that reveal the scenery, with optional warm halos.
3. A mobile lantern attached to Kris that illuminates their path.
4. Reflective water puddles on the floor.
5. An ancient glowing altar.

---

### Step 0 — Prepare the room

1. Create a new room in GameMaker (e.g. `room_dark_cavern`).
2. Add your standard two objects on the `Instances` layer (depth `300`):
   - **`o_dev_world`** (`world = WORLD_TYPE.DARK`)
   - **`o_dev_playermarker`**
3. Draw floor tiles and wall collision blocks (`o_block`).

---

### Step 1 — Create a dedicated Lighting layer

In the GameMaker Room Editor layer list:
1. Create a new **Instance Layer** and name it **`lighting`**.
2. Set its depth to `-100` (or leave it at standard instance depth).

!!! note "About `o_lb_dl_controller`"
    You do not need to place this instance by hand. If the room has at least one
    `o_lb_dl_light_source` (or anything that inherits from it, like the
    `o_player_torch` of Step 3) and no controller exists yet, the light source's
    own Create event spawns the controller. Only place an `o_lb_dl_controller`
    manually if you need to control the colour or opacity of the global dark
    overlay — otherwise, ignore this object entirely.

---

### Step 2 — Place and configure static wall torches (`o_lb_dl_light_source`)

1. Drag an instance of **`o_lb_dl_light_source`** from the Asset Browser onto your `lighting` layer, directly over a torch or lamp on the wall.
2. Click on the instance in the Room Editor to open the **Inspector**:

#### A. Selecting the Light Sprite (Shape)
In the instance Inspector, open **Variables** and set the `sprite_index` field:
- By default, it uses `spr_default_alt_2`, a 20 × 20 placeholder square with a Top Left origin. It is suitable for testing a rectangular cutout, not for a centred, soft torch glow.
- You can select any light cookie sprite in your project (such as `spr_lb_dl_ex_window` or your own radial gradient sprite `spr_light_circle_soft`).

#### B. Adjusting Light Radius (Scale)
- Set **`scaleX`** to `2.5` and **`scaleY`** to `2.5` to enlarge the light mask. For a centred round light, choose or create a circular gradient sprite with a Middle Centre origin first.

#### C. Setting Light Intensity
- Adjust **Alpha** (`0.8` to `1.0`) to make the light softer or brighter.
- The **Color** swatch does **not** tint the light: the cutout is drawn with `bm_subtract`, so colour only changes how much darkness is removed. For a visibly warm or cold glow, use the extra additive pass described in Step 3.5.

---

### Step 3 — Create a dynamic lantern that follows Kris

![Facing offsets from the actor midpoint: up (0, -40), right (40, 0), down (0, 40), left (-40, 0). Middle Centre (64, 64) aligns the cookie centre with the instance position.](../images/overworld/preview/lantern-direction-origin.svg)

If Kris should hold a lantern or flashlight that lights up wherever they walk:

1. In the Asset Browser, create a **Sprite** named **`spr_player_torch_light`**.
   - Draw a soft white circle with a radial gradient (opaque white at the center, fading to transparent at the edges) on a transparent background.
   - Size: **128×128px**, keeping the circle centered in the canvas. `o_lb_dl_light_source` scales this sprite to define the light's shape and falloff, so the base image must already be **pure white** — `image_blend` only tints it, it doesn't generate the gradient for you.
   - **Set the sprite's Origin to Middle Center — this is not optional.** If the origin is left at the GameMaker default (top-left), the light gets a fixed positional bias baked in. Combined with the directional offset in the End Step code below, this bias *adds* to the offset in one diagonal (making the light drift too far in that direction) and *cancels it out* in the opposite diagonal (making the light look glued underneath Kris instead of in front). It's an easy bug to misdiagnose as a math error in the offset code, when it's really just the sprite's origin.

2. In the Asset Browser, create an Object named **`o_player_torch`**.
3. Set its **Sprite** to **`spr_player_torch_light`** and its **Parent** to **`o_lb_dl_light_source`**.
4. In its **Create Event**:
```gml
   event_inherited();
   image_xscale = 1.2; // Light radius width
   image_yscale = 1.2; // Light radius height
   image_blend = c_white;
```

!!! warning "`image_blend` here does not paint the light orange"
    `o_lb_dl_controller` draws light sources with `gpu_set_blendmode(bm_subtract)`
    — it **subtracts** the sprite's RGB from the dark layer, revealing the scene
    underneath without adding any colour to it. `image_blend` only changes *how much*
    each channel is subtracted (a subtle change in the edge of the "hole"); it does
    not produce a visibly orange halo. In practice almost any colour here looks the
    same — a real warm glow needs the extra additive pass in Step 3.5 below.
5. In its **Step Event (End Step)**:
```gml
   // Follow the party leader, offset a bit in front of them
   // based on which way they're currently facing.
   var _leader = get_leader();

   if instance_exists(_leader) {
       var _offset = 40; // how far ahead of Kris the light sits, in pixels
       var _rad = degtorad(_leader.dir);

       // The engine's DIR enum is UP=0, RIGHT=90, DOWN=180, LEFT=270 — a
       // clockwise angle starting from "up", not the standard math convention
       // (0° = right, counter-clockwise) that lengthdir_x/y expect. Plugging
       // _leader.dir straight into lengthdir_x/y silently gets two of the four
       // directions backwards. Converting manually with sin/cos sidesteps that.
       var _offset_x = _offset * sin(_rad);
       var _offset_y = -_offset * cos(_rad);

       x = _leader.x + _offset_x;
       y = _leader.s_get_middle_y() + _offset_y;
   }
```
6. Drag one instance of `o_player_torch` into your room on the `lighting` layer.

Now, as Kris explores the room, a circle of lantern light moves with them seamlessly — and shifts ahead of them as they turn to face a new direction!

!!! warning "Do not feed `dir` straight into `lengthdir_x` / `lengthdir_y`"
    It is tempting to write `lengthdir_x(_offset, _leader.dir)` — but the engine's
    `DIR` (`UP=0, RIGHT=90, DOWN=180, LEFT=270`, clockwise from up,
    `scripts/macro_dir/macro_dir.gml`) is not the angle system `lengthdir_x/y`
    expect (0° = right, counter-clockwise). The result is a subtle, asymmetric bug:
    the offset points in the wrong direction relative to the player.
    The manual `sin`/`cos` conversion above avoids it.

!!! tip "Tuning the offset"
    `_offset = 40` is a starting point; increase it if the light still looks glued to Kris's back, or decrease it if it drifts too far ahead when they turn a corner.

#### Step 3.5 (optional) — Give the lantern an actual orange tint

Since `image_blend` alone doesn't tint the revealed area (see the warning above), add a second, additively-blended draw pass to get a real warm glow.

First, make the torch visible. `o_lb_dl_light_source` is **invisible** (`"visible": false` in `objects/o_lb_dl_light_source/o_lb_dl_light_source.yy:42`) and has no Draw event of its own: the cutout is drawn by `o_lb_dl_controller`, which goes through every light source in its own Draw event (`objects/o_lb_dl_controller/Draw_0.gml`). GameMaker never runs the Draw event of an invisible instance, so a Draw event on the torch does nothing until you add this line at the end of its **Create** event:

```gml
visible = true;   // so that the Draw event below runs
```

Then add the **Draw** event. The halo is drawn under the darkness layer, and shows through the hole that the controller cuts:

```gml
// Draw Event of o_player_torch
gpu_set_blendmode(bm_add);
draw_sprite_ext(
    spr_player_torch_light,
    image_index,
    x, y,
    image_xscale * 0.6, image_yscale * 0.6, // a bit smaller than the hole
    0,
    c_orange,
    0.25 // low opacity, or it blows out to white
);
gpu_set_blendmode(bm_normal);
```

This draws a translucent orange halo where the light is; the controller's darkness layer, drawn later at depth `-4000`, has a hole in the same place, so the halo shows through it and nowhere else. The cutout itself is not affected: the controller draws it from the torch's sprite, position and scale whether the torch is visible or not.

---

### Step 4 — Add water puddles with reflections (`o_reflection_manager`)

1. Place water floor tiles in the cavern.
2. Drag an instance of **`o_reflection_manager`** onto the `Instances` layer over the water tiles.
3. The manager checks reflectable actors (`can_reflect`) within 20 pixels of its bounds and invokes their `reflection_code()` (`objects/o_reflection_manager/Draw_0.gml`). Fit the manager to the water area rather than treating it as an unlimited room-wide effect.
---

### Step 5 — Configure footsteps and music (`o_dev_ambiance`, `o_dev_music`)

These three objects are not about light, but every finished room uses them. `o_dev_music` is how a room gets its music; [A save point and music of your own](../your-game/save-and-music.md) explains how it works and puts songs of your own in.

1. Drag **`o_dev_ambiance`** onto the `Instances` layer:
   - In Variable Definitions, set **`footsteps = true`**.
2. Drag **`o_dev_music`** onto the layer:
   - Set **`mus = mus_ex_church`** (or your cavern sound asset).
3. Drag **`o_dev_border`** onto the layer:
   - Set **`_border_name = "border_simple"`**.

---

### Step 6 — Add an altar spotlight trigger (`lighting_on`)

To add a room-wide golden highlight and navy fade when entering the altar area (the dark-lighting overlay is still active):

1. Place a prop or altar sign (`o_ow_sign`) at the end of the hall.
2. Place an **`o_trigger`** in front of the altar.
3. In its **Instance Creation Code**:
   ```gml
   trigger_code = function() {
       // Wash the room in golden light with deep navy shadows
       lighting_on(c_yellow, c_navy);
       
       cutscene_create();
       cutscene_dialogue("* A soothing starlight radiates from the ancient shrine.");
       cutscene_play();
   };
   
   trigger_exit_code = function() {
       // Turn off the altar spotlight; the dark-lighting overlay is separate
       lighting_off();
       triggered = false; // Allow this trigger to run again on re-entry
   };
   ```

---

## Testing checklist

Run your game (`F5`) and test the atmosphere:

- [ ] The room starts in gloomy darkness.
- [ ] Wall torches reveal wall tiles underneath; optional additive halos provide a warm tint.
- [ ] Walking with Kris moves the lantern circle smoothly across the floor.
- [ ] Stepping across water puddles renders inverted character reflections.
- [ ] Footsteps produce rhythmic tapping sound effects.
- [ ] Stepping onto the altar trigger fades in the atmospheric highlight and tint, independently of the existing dark-lighting mask.
- [ ] Stepping away removes the altar spotlight; re-entering activates it again.

---

## Summary: Quick reference for lighting objects

| Object | How to use |
|---|---|
| **`o_lb_dl_controller`** | Controls the black overlay surface. Auto-spawned by any `o_lb_dl_light_source`. |
| **`o_lb_dl_light_source`** | Place over torches/lamps. Change `sprite_index` in instance Variables for custom light shapes, scale for size, alpha for intensity. |
| **`o_player_torch`** | Parent to `o_lb_dl_light_source`; follow `get_leader()` in its **End Step** event (Step 3). |
| **`lighting_on(col, fade)`** | Call via GML to create colored room spotlights (altars, cutscenes). |
| **`lighting_darken_self()`** | Put in custom prop Draw events so they dim when `lighting_on()` is active. |

---

## Common problems

| Symptom | Cause |
|---|---|
| Darkness surface is completely black and covers lights | Missing `o_lb_dl_light_source` instances, or light sprites have 0 alpha |
| Light circle has hard square edges | Light source sprite has no alpha feathering (use a soft gradient circle sprite) |
| Moving torch lags behind player | Position was updated in `Step` instead of `End Step` or after camera update |
| Reflections do not appear on water | `o_reflection_manager` is missing from the room, or distance between actor and manager exceeds 20 px |
| Footsteps do not play when walking | `o_dev_ambiance` missing or `footsteps` variable definition is set to `false` |

## Next

This is the last chapter. The two appendices, [More about fonts](../appendix/fonts.md) and [A quick course in pixel art](../appendix/pixel-art.md), and the Reference pages are for when you need them.
