# A larger room: the sanctuary { #your-first-room }

!!! info "Before you begin"
    This is the optional final workshop (Part 7). Start with the game through Part 6, including the main route to the bakery, Sonso, items and the Dark World vendor. Build this room as an extension, not a new project. Use Glowing Caves' free central bottom passage; leave its existing exits, shortcut, save crystal, lights, pool and vendor in place.

From an empty canvas to a living overworld area, in nine steps. Every step ends with something you can **run and walk through**, bringing together collision, signs, an NPC with memory, a glowing prophecy compass with atmospheric lighting, a two-way passage back to Glowing Caves, and a final camera scene with Berto.

This is the final integration exercise in the game you already built. It introduces tile layers and foregrounds, reusing the room and collision concepts from the bedroom. When you want every detail of one of them, the Reference has [Rooms and collision](rooms-and-collision.md) and [Tiles and tilesets](tiles-and-tilesets.md). The words *layer*, *Inspector*, *Variable Definitions* and *Instance Creation Code* are explained in [GameMaker in twenty minutes](../getting-started/gamemaker-basics.md#rooms-layers-and-instances).

---

## What we are building

A quiet sanctuary called **`room_sanctuary`**, a separate workshop room accessible
from the save cave (`room_dark_rest`). Complete the previous chapters before starting here.
The sanctuary is an optional extension; the main cave route from Part 3 leads to the bakery in Chapter 24, and none of Chapters 22–31 depends on this room.
Chapter 21 added lighting to Glowing Caves; this workshop teaches a different set of skills in a larger room.

The party arrives through the eastern passage from Glowing Caves (the bottom player marker is used only when testing the room directly). The sanctuary is an ancient stone hall with gold inlay, turquoise crystals, a ceremonial carpet and a small covered arch. A crystal guardian named **Aster** greets the player and remembers if they speak again. At the northern altar, a celestial compass appears in a blue glow. The same eastern passage returns to Glowing Caves.

![Sanctuary plan with the world controller, spawn, sign, guide, mural, altar trigger, Berto scene trigger, collision walls and open right-hand exit](../images/overworld/preview/sanctuary-plan.svg)

This is the finished layout, with the same coordinates used throughout the chapter. Build it step by step. The art is original to *Beyond the Door* and uses the same 20-pixel grid, violet stone and luminous turquoise of the earlier caves.

| Area element | Object | What it demonstrates |
|---|---|---|
| The Controller | `o_dev_world` | World initialization and dark/light mode switch |
| The Party Spawn | `o_dev_playermarker` | Party follower formation and camera attachment |
| The Walls | `o_block` | Sub-pixel collision and diagonal sliding |
| The Sign | `o_sanctuary_sign` (parent `o_ow_sign`) | Simple dialogue with color formatting |
| The Guide NPC | `o_sanctuary_guide` (parent `o_ow_npc`) | Cutscenes, portraits, and memory flags |
| The Prophecy Mural | `o_sanctuary_prophecy` (parent `o_ow_prophecy`) | Surface shaders, animated auras, floating text |
| The Altar Trigger | `o_trigger` | Ambient lighting (`lighting_on`) and camera panning |
| The Exit Door | `o_trigger_warp` | Room transition with landing marker |
| Berto’s scene | `o_trigger` | Parallel character and camera choreography |

## Download the sanctuary artwork

![The sanctuary at normal lighting, with Aster, the sign, ceremonial aisle and empty shrine frame.](../images/sanctuary/preview/sanctuary-normal.png)

![Design preview of the activated shrine: a luminous celestial compass appears in its frame. The actual engine adds its animated aura and prophecy text.](../images/sanctuary/preview/sanctuary-revealed.png)

[Download the sanctuary artwork (.zip)](../downloads/sanctuary.zip){ .md-button .md-button--primary }

Import all six new PNGs at their original size. The bottom passage uses the same existing cave artwork as Chapter 21 (included in the download for convenience).

| File | GameMaker sprite | Frame size | Frames | Origin |
|---|---|---:|---:|---|
| [Tile atlas](../images/sanctuary/spr_sanctuary_tiles.png) | `spr_sanctuary_tiles` | 160 × 60 | 1 | Top Left (0, 0) |
| [Shrine frame and altar](../images/sanctuary/spr_sanctuary_shrine.png) | `spr_sanctuary_shrine` | 180 × 100 | 1 | Top Left (0, 0) |
| [Prophecy compass mask](../images/sanctuary/spr_sanctuary_prophecy.png) | `spr_sanctuary_prophecy` | 150 × 90 | 1 | Bottom Centre (75, 90) |
| [Sign](../images/sanctuary/spr_sanctuary_sign.png) | `spr_sanctuary_sign` | 20 × 20 | 1 | Bottom Centre (10, 20) |
| [Aster](../images/sanctuary/spr_sanctuary_guide.png) | `spr_sanctuary_guide` | 24 × 40 | 1 | Bottom Centre (12, 40) |
| [Aster's expressions](../images/sanctuary/spr_face_sanctuary_guide_strip2.png) | `spr_face_sanctuary_guide` | 54 × 62 | 2 | Middle Centre (27, 31) |

![Aster sprite, sign, two dialogue portraits and the separate shrine/compass art, enlarged](../images/sanctuary/preview/sanctuary-props.png)

Set all sprites to **0 FPS**. Import the face as a horizontal strip of 108 × 62 pixels (two frames). Set the sign's collision mask to Manual → Rectangle, left 8, right 11, top 10, bottom 19; set Aster's mask to left 5, right 18, top 32, bottom 39. The remaining artwork is not used as a solid object. The shrine is ordinary static art; the separate monochrome compass is the mask for the engine's animated prophecy effect.

---

## Step 0 — Create the room and layer stack

1. In the **Asset Browser**, right-click your rooms folder → **Create → Room**. Name it **`room_sanctuary`**.
2. In the Room Settings inspector, set the room dimensions: **Width: `640`**, **Height: `480`** (exactly 2×2 default game screens).
3. Set the grid to **20 × 20 pixels** (Snap: `20` X, `20` Y).

### Set up the layer hierarchy

A new room comes with an `Instances` layer and a `Background` layer. Add the others with the buttons at the bottom of the layer panel (there is one per layer type: Instances, Tiles, Assets, Background), and double-click a layer to rename it. Put them in this order, top to bottom, which is the order the engine's own rooms use:

```text
Layer Name          Type        Depth      Contents
─────────────────────────────────────────────────────────────────────────────
t_foreground        Tiles       -4000      Awnings, pillars, canopy over player
collisions          Instances       0      o_block (invisible solid walls)
decor               Instances     200      Props that do not block
Instances           Instances     300      Controllers, player, NPCs, signs, triggers
shrine_art          Assets        400      Shrine frame and altar artwork
t_buildingstop      Tiles         500      Top of walls and roofs
t_buildings         Tiles         600      Walls and vertical structures
t_grounddecor       Tiles         700      Carpets, weeds, decorative tiles
t_ground            Tiles        1000      Walkable floor tiles
Background          Background   1200      Solid background color (#161224)
```

![Foreground is drawn in front of y-sorted actors; walls and ground are behind them](../images/overworld/preview/room-depth-order.svg)

!!! tip "What the depth numbers do"
    **Larger numbers are further back.** GameMaker numbers the layers by their place in the list, so for every layer but one, putting them in this order is all you do; the numbers in the table are roughly what you will see, not values to type.

    The party, NPCs and signs do not use their layer's depth. Every step the engine sets each one's depth to **`-2000 - y`** (`objects/o_actor/Step_2.gml:1` for the party, `objects/o_ow_depthobj/Step_2.gml:1` for NPCs and signs). So they are drawn in front of every layer whose depth is above `-2000`, the tops of walls included, and the one lower on the screen is in front of the other.

    That is why `t_foreground` is the one layer with a typed depth: at `-4000` it covers the party. The engine's Light World room does the same with its foreground layer (`rooms/room_ex_light_world/room_ex_light_world.yy:24`). In the layer's properties, tick the override next to its depth and type `-4000`. I have not checked the exact label in every GameMaker version.

---

## Step 1 — The two essential objects

Switch to the **`Instances`** layer and place these two objects:

1. **`o_dev_world`**: Drop it anywhere in the room (at `(0, 0)`).
   - In its **Variables** panel, ensure `world` is set to `WORLD_TYPE.DARK`.
2. **`o_dev_playermarker`**: Place it at `(320, 380)` where the party should spawn.

!!! danger "Do not place `o_camera` in any room"
    The engine creates the camera by itself when the game starts (`objects/o_world/Other_2.gml:6`), and `o_dev_playermarker` points it at the party leader. A second `o_camera` placed in a room steals the view and **turns the screen completely black**. This is the same camera that followed the party through the previous chapters.

### Test now

Press **Run** (++f5++). Hold ++tab++ + ++r++ (Room Select), and pick `room_sanctuary`.

You should see Kris (and your party members) standing in the middle of a blank room, able to walk in four directions with smooth camera follow.

!!! tip "Start the game in this room"
    Keep the startup code from Part 2. Use Room Select for tests, or enter through
    the permanent connection in Step 7 when it is ready. Test with Berto in your party.

---

## Step 2 — Laying the floor and solid walls

### 2.1 Draw the floor

Tiles are small 20 × 20 squares cut from a picture called a **tile set**. We will use the new original sanctuary atlas, not an example church from the engine.

1. In the Asset Browser, **Create → Tile Set**, name it **`tile_sanctuary`**.
2. In the Tile Set Editor, select `spr_sanctuary_tiles` as the sprite. Set **Tile Width = 20**, **Tile Height = 20**, **Horizontal/Vertical Offset = 0**, **Horizontal/Vertical Separation = 0**. The atlas is 8 columns × 3 rows; tile 0 is blank (the eraser); cells 20–23 are unused. Do not resize the sprite.
3. Select `tile_sanctuary` as the **Tile Set** for all five Tiles layers. Each layer has its own tilemap; they share the same atlas.

![Numbered tile palette; indices run left to right, top to bottom, from the blank tile 0](../images/sanctuary/preview/sanctuary-tile-key.png)

#### Paint many tiles at once

**You do not need to click every tile individually.** Select a Tiles layer (start with `t_ground`) in the Room Editor, then choose a tile in the Tile Editing window. The tile-specific tools appear in the Layer Toolbox at the top of the IDE. If you closed the tile palette, reopen it from **Room → Tile Editing**.

![Illustrated tile painting tools and a diagonal rectangle drag that fills the sanctuary floor in one operation](../images/sanctuary/preview/sanctuary-paint-tools.svg)

| Tool | When to use it |
|---|---|
| **Rectangle** | Fill a rectangular area: the hall, walls and carpet. |
| **Line** | Draw a row or column of tiles with one drag. |
| **Pencil** | Paint individual details, or hold the left button and draw freely. |
| **Eraser** | Remove unwanted tiles. |
| **Fill** | Flood a connected area of matching tiles, or fill a selected region. |
| **Selection** | Limit painting to an area or copy and paste a group of tiles. Press Escape to clear the area selection. |

!!! tip "Use Rectangle for the sanctuary"
    Choose a single tile from the palette, click **Rectangle**, then press and hold the left mouse button inside the first room cell, drag to the last cell and release. For the main hall, this paints all **312 tiles in one operation**. Repeat for each rectangle in the tables below. A one-tile-wide rectangle also works for a wall or carpet column.

    Avoid **Fill** on the empty ground layer: without an area selection or an existing boundary it may fill the entire empty room, not just the hall. The Rectangle tool is more predictable here.

You can also drag across several adjacent cells **in the tile palette** to use them together as a brush. For example, select two adjacent decorative tiles and stamp them together with Pencil. The [Brush Builder](https://manual.gamemaker.io/lts/en/The_Asset_Editors/Tile_Set_Editors/Brush_Builder.htm) lets you save a reusable arrangement for more complex patterns. These are native GameMaker tools, not engine objects.

See the [official Tile Layer tools](https://manual.gamemaker.io/lts/en/The_Asset_Editors/Room_Properties/Layer_Properties.htm) for the actual toolbar icons and the [keyboard shortcuts](https://manual.gamemaker.io/lts/en/IDE_Navigation/Keyboard_Shortcuts.htm) for your IDE version.

!!! important "How to read the tile coordinates"
    Every coordinate below refers to the **top-left corner of a tile in the room**, not its position in the atlas. The room grid is 20 × 20 pixels, starting at (0, 0).

    For a rectangle, the tables give the **first tile and the last tile to paint, both included**. Select one tile in the palette, then use the rectangle tool to paint from the first grid cell to the last. For a single tile, use the brush. Do not scale tile artwork or paint an extra row or column at the far edge.

The diagrams below are cumulative editor-style plans made from the downloadable artwork, not screenshots or new sprites to import. Compare your room with each diagram before moving to the next layer. Gold dashed outlines highlight the new work.

#### A — Paint the ground

Select **`t_ground`** in the Layers panel and **tile 1** in the tile palette. Click **Rectangle** in the Layer Toolbox. For each row below, hold the left mouse button inside the first grid cell, drag to the last grid cell, then release. This is only **two drags**, not 318 individual clicks.

| Area | First tile (x, y) | Last tile (x, y) | Size in tiles |
|---|---|---|---:|
| Main hall | (120, 160) | (580, 400) | 24 × 13 |
| East corridor | (600, 240) | (620, 280) | 2 × 3 |

The last tile of the hall starts at (580, 400); its right and bottom edges are at (600, 420). **Do not paint another tile at (600, 420).** The corridor adds a small two-column, three-row extension to the right, all the way to the room edge.

![Step 2.1A: tile 1 fills the hall and a small corridor to its right; the rest of the room remains empty](../images/sanctuary/preview/sanctuary-build-01.svg)

This is the floor before you add any walls. Optionally replace a few floor tiles with tile 2 for variety, after checking the shape.

#### B — Paint the carpet and floor decorations

Select **`t_grounddecor`**. Leave the floor you just painted on `t_ground` intact. Paint each carpet column separately using its indicated tile. Then add the caps, medallions and threshold.

| Tile | First tile (x, y) | Last tile (x, y) | Size in tiles |
|---:|---|---|---:|
| 4 (carpet left edge) | (280, 180) | (280, 380) | 1 × 11 |
| 3 (carpet middle) | (300, 180) | (320, 380) | 2 × 11 |
| 5 (carpet right edge) | (340, 180) | (340, 380) | 1 × 11 |
| 6 (top cap) | (280, 160) | (340, 160) | 4 × 1 |
| 6 (bottom cap) | (280, 400) | (340, 400) | 4 × 1 |
| 18 (corridor threshold) | (600, 260) | (620, 260) | 2 × 1 |

With the brush, paint **tile 19** once at each of these four positions: (240, 240), (400, 240), (240, 340), (400, 340).

![Step 2.1B: carpet centered on the hall, four medallions and the corridor threshold](../images/sanctuary/preview/sanctuary-build-02.svg)

#### C — Paint the walls

Select **`t_buildings`**. Paint these rectangles, keeping the right-hand corridor open:

| Tile | Area | First tile (x, y) | Last tile (x, y) | Size in tiles |
|---:|---|---|---|---:|
| 7 | North masonry | (100, 80) | (600, 120) | 26 × 3 |
| 9 | North base | (100, 140) | (600, 140) | 26 × 1 |
| 10 | Left wall | (100, 160) | (100, 400) | 1 × 13 |
| 10 | Right wall, above exit | (600, 160) | (600, 220) | 1 × 4 |
| 10 | Right wall, below exit | (600, 300) | (600, 400) | 1 × 6 |
| 11 | South wall | (100, 420) | (600, 420) | 26 × 1 |

On the same layer, use the brush to replace five masonry tiles with **tile 12**, the crystal wall plaques: (140, 100), (180, 100), (460, 100), (500, 100), (540, 100).

![Step 2.1C: the masonry is painted around the floor, except for the open right-hand corridor](../images/sanctuary/preview/sanctuary-build-03.svg)

#### D — Paint the north wall cap

Select **`t_buildingstop`**. With **tile 8**, paint a single row of 26 tiles, from (100, 60) to (600, 60), including both ends. This finishes the upper edge of the wall.

![Step 2.1D: a single new row caps the north wall](../images/sanctuary/preview/sanctuary-build-04.svg)

#### E — Place the shrine artwork

Select **`shrine_art`** (Asset Layer, below Instances). Drag the sprite **`spr_sanctuary_shrine`** into the room at **(230, 60)**, scale 1 × 1. This is a whole sprite, not a tile; temporarily disable grid snapping or enter its exact X and Y in the editor inspector, since x = 230 is between two grid lines. Remember to restore 20 × 20 snapping afterwards.

The sprite is 180 × 100 pixels. It covers part of the north wall and ends exactly where the floor begins at y = 160. The separate glowing compass will be added in Step 5.

![Step 2.1E: the shrine frame and altar are centered above the carpet](../images/sanctuary/preview/sanctuary-build-05.svg)

### 2.2 Paint a real foreground

The small arch in the western aisle demonstrates why we keep `t_foreground` in front of the characters.

#### A — Draw the two pillars

Go back to **`t_buildings`**. Paint each pillar with the brush: tile 16 above tile 17.

| Tile | Positions |
|---:|---|
| 16 (upper pillar) | (140, 280), (200, 280) |
| 17 (foot) | (140, 300), (200, 300) |

![Step 2.2A: two pillars on the left side of the room, with an empty space between them](../images/sanctuary/preview/sanctuary-build-06.svg)

#### B — Draw the roof on the foreground layer

Switch to **`t_foreground`**, the layer with depth **-4000**. Paint these four cells in a single horizontal row:

| Tile | Positions |
|---:|---|
| 13 (left end) | (140, 260) |
| 14 (centre) | (160, 260), (180, 260) |
| 15 (right end) | (200, 260) |

![Step 2.2B: a four-tile overhead arch connects the pillars](../images/sanctuary/preview/sanctuary-build-07.svg)

The arch is overhead; the centre (x = 160–199) remains walkable. Give only the two stone feet collision blocks in Step 2.3. Walking below the arch should briefly draw the roof in front of the character sprite.

!!! warning "Painting a wall does not make a wall"
    Tiles are only pictures. What stops the player is the `o_block` you place in the next part, never a tile ([Tiles and tilesets](tiles-and-tilesets.md#building-a-room) explains why the two are kept apart).

### 2.3 Place collision blocks

Switch to the **`collisions`** layer (Instance Layer, above the ordinary artwork):

1. Drag **`o_block`** from the Asset Browser into the room seven times, one instance per row of the table below.
2. Set each instance's X, Y, Scale X and Scale Y to the indicated values in its Inspector. Each `o_block` starts with a 20 × 20 mask and a top-left origin. Unlike the tiles, these instances may be stretched.

| Block | Position (x, y) | Scale X × Y |
|---|---|---:|
| 1. Top | (120, 140) | 24 × 1 |
| 2. Left | (100, 160) | 1 × 13 |
| 3. Bottom | (120, 420) | 24 × 1 |
| 4. Right, above exit | (600, 160) | 1 × 4 |
| 5. Right, below exit | (600, 300) | 1 × 6 |
| 6. Left arch foot | (140, 300) | 1 × 1 |
| 7. Right arch foot | (200, 300) | 1 × 1 |

![Step 2.3: seven numbered collision rectangles, including the arch feet; the eastern corridor remains open](../images/sanctuary/preview/sanctuary-build-08.svg)

The passage is three tiles (60 pixels) tall. Do not place a collision block across it: the warp in Step 7 will occupy the last 20 pixels of the hall immediately before the corridor. No diagonal blocks are needed for this rectangular layout. Nor should the roof of the arch have a collision block.

**Test:** Run the game. Walk directly into the walls and push diagonally against them. The party should slide along the edges without getting stuck or clipping outside. Walk between the two arch feet and verify the arch draws in front of the party. The open eastern corridor is not connected until Step 7; avoid walking off the right edge while testing the unfinished room.

---

## Step 3 — A readable sign

Place a sign near the entrance so the player has something to inspect.

1. Create **`o_sanctuary_sign`**, set Parent **`o_ow_sign`**, Sprite **`spr_sanctuary_sign`**. Give it no new events.
2. On **`Instances`**, place the new sign at **(220, 360)**.
3. Open its **Instance Creation Code** and enter:

```gml
text = "{col(y)}* Sanctuary of the Star Compass.{br}{resetx}* Follow the golden path to the shrine.{col(w)}{p}{e}"
```

### How the markup works:
- `{col(y)}` sets the text to yellow.
- `{br}{resetx}` moves to the next line at the left margin.
- `{col(w)}` restores white text.
- `{p}` pauses until the player presses the confirm key.
- `{e}` cleanly ends the dialogue box.

**Test:** Approach the sign from below, face it, and press confirm (++z++ / ++enter++). The text typer opens, renders the text, and closes on confirm.

---

## Step 4 — A guide NPC with memory and portrait

Let us add Aster, an original crystal guardian who gives directions and remembers when you speak to them again.

!!! note "Talking to Aster is optional for the player"
    Aster gives a hint about the golden path. This is a dialogue-only interaction: the memory flag changes what Aster says on later visits, but does not unlock the shrine, grant an item, or start Berto's cutscene. The altar and the return passage work even if the player never talks to Aster. Build the NPC to practise dialogue and persistent memory; speaking to the NPC is not required to progress.

!!! important "Portrait origin is different from the walking sprite"
    Open **`spr_face_sanctuary_guide`** in the Sprite Editor. Verify two frames, each **54 × 62**, and set the origin to **Middle Centre (27, 31)**. Do not use the Bottom Centre origin of `spr_sanctuary_guide` here. A portrait anchored at its feet will stick out above the dialogue frame. The engine draws portraits at an offset from the text anchor in `objects/o_text_face/Draw_64.gml`, expecting a centred portrait.

First, register the new dialogue portrait. Append this to the existing `rpg_party` script without removing Berto’s constructor:

```gml
function typer_char_aster() : typer_char() constructor {
    name = "aster";
    face_sprite = spr_face_sanctuary_guide;
    voice = snd_text;
}
```

In **`o_world` → Game Start**, below `new typer_char_berto().__initialize()`, add `new typer_char_aster().__initialize();` once. The two portrait frames are 0 (neutral) and 1 (smiling).

1. Create an object named **`o_sanctuary_guide`** with Parent **`o_ow_npc`**. Set
   its Sprite in the **Object Editor** to **`spr_sanctuary_guide`**. Give it no custom events; its parent supplies the behaviour.
2. On the **`Instances`** layer, place the new object at `(400, 320)`.
3. Open its **Instance Creation Code** and paste:

```gml
interaction_code = function() {
    cutscene_create()

    if memory_get("sanctuary", "guide_met") {
        cutscene_dialogue("{char(aster, 1)}* The compass still shines. Take your time.")
    } else {
        cutscene_dialogue([
            "{char(aster, 0)}* Welcome, travellers.",
            "{char(aster, 0)}* Follow the golden path to wake the compass."
        ])
        cutscene_func(memory_set, ["sanctuary", "guide_met", true])
    }

    cutscene_play()
}
```

### Why this works:
- `memory_get(category, key)` checks a persistent flag.
- `cutscene_func(memory_set, ["sanctuary", "guide_met", true])` queues the flag update inside the cutscene sequence so it only sets once the line finishes.
- `{char(name, expression)}` loads the character's portrait and facial expression in the text box.
- Passing an array to `cutscene_dialogue` makes each string a separate page. The engine inserts `{p}{c}` between pages and appends `{p}{e}` at the end by default. There is no need to type those commands manually here.

!!! warning "A line break is not a new dialogue page"
    `{br}` moves the text down, but it does not clear the box. With a portrait, the text has less horizontal space, so automatic wrapping can create more lines than the box can hold. Keep each page short (aim for at most three visible lines in the standard overworld box). Use the array form above to split a longer speech, and test with the portrait visible. See [NPCs and dialogue](npcs-and-dialogue.md).

**Test:** Talk to the NPC. The first welcome should fit inside the dialogue frame, then pressing confirm should show the second page, with the portrait still entirely inside the frame. Talk to Aster a second time: they should give the shorter follow-up line with expression 1.

If you already spoke to Aster and saved, the memory flag may skip the welcome. To retest, load a save from before meeting Aster, or temporarily add `memory_set("sanctuary", "guide_met", false)` just before the `interaction_code` definition in the guide's Instance Creation Code. Remove that temporary line after testing so future visits preserve the memory.

---

## Step 5 — The prophecy mural

The frame and altar are already visible on `shrine_art`. Now place the **separate** glowing artwork, not another copy of the frame.

1. Create an object **`o_sanctuary_prophecy`**, Parent **`o_ow_prophecy`**, Sprite **`spr_sanctuary_prophecy`**. No new events are needed.
2. On **Instances**, place it at **(320, 160)**, scale 1 × 1. The sprite's Bottom Centre origin places the 150 × 90 mask inside the shrine frame. Enter the exact coordinates in the Inspector.
3. In that instance's **Creation Code**, set the original inscription (two short lines) and the initial alpha:

```gml
sprite_index = spr_sanctuary_prophecy;
prophecy_text = "WHEN THE ROAD IS LOST,\nFOLLOW THE STAR WITHIN.";
image_alpha = 0;
```

The engine's parent object generates the blue shimmering image and text from the mask. The static gold frame stays visible normally; only the magical content appears when lighting turns on.

!!! info "Why the mural is invisible right now"
    If you run the game immediately, the prophecy will appear invisible or black. That is expected! In `o_ow_prophecy/Step_0.gml`, the object sets its `image_alpha` equal to `o_eff_lighting_controller.lighting_alpha`. In normal room lighting, `lighting_alpha` is `0`. It only fades into view when the room's lighting is turned on.

---

## Step 6 — The atmospheric altar trigger

To reveal the mural, place an `o_trigger` on the floor in front of the altar that activates the lighting and pans the camera when the party approaches.

1. On the **`Instances`** layer, drag an **`o_trigger`** at `(250, 180)` (just below the mural).
2. **Stretch the trigger** across the entire walkway (e.g. set `scaleX = 7.0` and `scaleY = 2.0` in the inspector, making it 140 × 40 px).
3. Open the trigger's **Instance Creation Code** and paste:

```gml
trigger_code = function() {
    // Lock both axes and centre the view on the shrine.
    o_camera.follow_x = false;
    o_camera.follow_y = false;
    camera_pan(320, 146, 40, "sine_out", true);

    // Blue highlights and a muted violet room tint.
    lighting_on(make_color_rgb(66, 208, 255), make_color_rgb(104, 94, 143));
}

trigger_exit_code = function() {
    // Turn off lighting (smooth automatic fade out)
    lighting_off()

    // Restore camera tracking to the party leader
    o_camera.follow_x = true;
    o_camera.follow_y = true;
    camera_unpan(get_leader(), 40, "cubic_out")

    // Allow re-activation when the player steps back in
    triggered = false
}
```

### The result:
- When the player steps into the trigger area:
  1. `lighting_on()` ramps up `lighting_alpha` from 0 to 1.
  2. The room darkens into a blue-violet glow, and the mural smoothly fades in with a shimmering animated aura and glowing text.
  3. The camera pans upward to frame the full artwork.
- When the player steps backward out of the trigger:
  1. `lighting_off()` fades `lighting_alpha` back to 0 (mural vanishes).
  2. `camera_unpan()` returns focus to the leader.
  3. `triggered = false` re-arms the trigger for future visits.

**Test:** Walk up to the mural. Watch the room dim, the camera pan, and the text shimmer into view. Step backward and watch the sanctuary return to normal.

### Three things about triggers

Almost every "my trigger does nothing" comes from one of these, not from the code:

1. **Stretch it.** `o_trigger` is an invisible 20 × 20 square until you stretch it over the whole passage.
2. **It fires once.** Nothing in the engine sets `triggered` back to `false`; that is why `trigger_exit_code` above does it.
3. **No trigger fires while you hold ++tab++**, because the console takes control away from the player.

Put `show_debug_message(">>> TRIGGER FIRED")` as the first line of `trigger_code`: if it never appears in the **Output** tab as you walk over it, the cause is 1 or 3. The engine code behind each rule is in [Rooms and collision](rooms-and-collision.md#triggers).

!!! note "Two ways to move the camera"
    Here the camera is moved with `camera_pan`, which acts at once and is the right choice inside a trigger. Inside a cutscene you use `cutscene_camera_pan`, which waits its turn in the cutscene's queue. [Cutscenes and camera](cutscenes.md#4-camera-choreography) shows that one.

---

## Step 7 — Room exits: Corridors vs. Doors

Finally, let us connect your sanctuary to the rest of the world. In tlDR Engine, room transitions (whether an open archway or a solid door) are powered by **`o_trigger_warp`**.

### The two styles of transitions

| Transition Type | Visual | Audio Settings | Typical Usage |
|---|---|---|---|
| **Open corridor / Archway** | Empty passageway on the map | No sounds (`enter_sound = ""` and `exit_sound = ""`) | Moving between roads, forest paths, or adjacent hallways |
| **Door / Building entrance** | Door graphic on the wall | `enter_sound = snd_dooropen`<br>`exit_sound = snd_doorclose` | Entering shops, houses, temples, or closed chambers |

---

### Option A: Open corridor transition

Connect this room to the existing **Glowing Caves** save room, `room_dark_rest`.
Do not change its left return, the save crystal, the right-hand passage from Part 3, the shortcut door, or the shop added in Chapter 31. Keep the pool at (40, 160); the central bottom passage remains clear. Compare the [shop room plan from Chapter 31](../systems/shops-and-vendors.md#step-4-build-the-overworld-storefront-shop_start) before placing the new exit.

On the `walls` layer of `room_dark_rest` place
[`spr_p6_bottom_exit.png`](../images/expansion/spr_p6_bottom_exit.png) at (140, 220),
Top Left origin, scale 1 × 1. Import it as `spr_p6_bottom_exit` if it is not already present.
Keep the bottom collision wall: the warp is on the walkable row just above the wall.

On Instances, add the markers first. ID 2 is used in the rest room to avoid
conflicting with the existing left marker 0, right marker 1 or shop return marker 3.

| Room | Landing marker | Position | `m_id` |
|---|---|---|---:|
| `room_dark_rest` | `o_dev_marker_land` | (160, 180) | 2 |
| `room_sanctuary` | `o_dev_marker_land` | (560, 270) | 0 |

Both player markers stay at their original positions. The shop return marker 3 stays at (200, 150). Add the two warps on Instances:

| Room | Warp position | Scale X × Y | `target_room` | `target_marker` | `exit_direction` |
|---|---|---|---|---:|---|
| `room_dark_rest` | (140, 200) | 2 × 1 | `room_sanctuary` | 0 | `DIR.LEFT` |
| `room_sanctuary` | (580, 240) | 1 × 3 | `room_dark_rest` | 2 | `DIR.UP` |

![The two rooms show the bottom warp in Glowing Caves, the right-edge warp in the sanctuary, and their distinct numbered landing markers](../images/overworld/preview/sanctuary-warp-layout.svg)

*The diagram shows the relevant area of each room, not its full decoration. The two warps target markers in the other room; the markers are placed clear of the warp rectangles.*

Leave the sounds empty. In the sanctuary, add `o_dev_music` on Instances at
(20, 20), with `mus = mus_caves`, to keep the cave music. Test both directions
before continuing. Each warp uses the destination room's marker number, not its
own room's marker. The party should arrive clear of the return warp.

### Option B: Doorway with opening & closing sound effects

If you want a physical door *instead of* the open passage, keep the coordinates, rooms and markers in Option A and change the presentation:

1. **Draw the door:** Place your own door tile on `t_buildings` or place a door prop sprite on the `shrine_art` Asset Layer. The supplied layout uses an open corridor instead.
2. **Place the warp trigger:** Place an **`o_trigger_warp`** right at the threshold of the door.
3. **Keep each trigger's scale:** Use the scale in Option A for each room so it covers the passage.
4. **Configure Variables in the Inspector:**
   - `target_room` and `target_marker`: Keep the matching values from Option A.
   - `enter_sound`: **`snd_dooropen`** *(plays the door handle/creak when Kris touches the threshold)*.
   - `exit_sound`: **`snd_doorclose`** *(plays the door shutting when the screen fades into the new room)*.
   - `exit_direction`: Keep the direction from Option A.

!!! note "How the engine executes the door transition"
    When the player touches `o_trigger_warp` (`objects/o_trigger_warp/Other_10.gml`), it immediately plays `enter_sound` (`snd_dooropen`), locks player input, and triggers a 7-frame screen fade (`fader_fade(0, 1, 7)`). In `Alarm[0]`, the room switches, `exit_sound` (`snd_doorclose`) plays, the party appears on the destination marker, and the screen fades back in!

---

### Setting up the destination landing marker (`o_dev_marker_land`)

Whichever transition style you use, the destination room **must** know where the party should land:

![A source warp targets another room and chooses a landing marker whose m_id matches target_marker; the player marker creates the party separately](../images/overworld/preview/warp-and-landing.svg)

1. Open your destination room in the Room Editor.
2. On the **`Instances`** layer, place an **`o_dev_marker_land`** right outside the doorway/corridor where the party should appear.
3. In its **Variables** panel, set:
   - `m_id`: The matching identifier configured in `target_marker` (e.g. `0` or `"entrance"`).

---

!!! tip "What about DELTARUNE's Fast-Travel Shortcut Door?"
    If you are looking for the iconic black door wrapped in red fire that opens a menu with multiple destination choices (`{choice(...)}`), tlDR Engine provides a specialized object: **`o_ow_shortcut_door`**. It is in [Shortcut doors and mechanisms](shortcuts-and-triggers.md), in Part 3.

---

## Step 8 — A final cutscene with Berto

With the sanctuary connected and Berto already in the party, open **`room_sanctuary`** in the Room Editor. Stay in this room, not `room_dark_rest`. Add a new trigger, separate from the altar trigger in Step 6.

| Layer | Object | Position (x, y) | Scale X × Y |
|---|---|---|---:|
| Instances | `o_trigger` | (280, 220) | 4 × 10 |

Resize the Berto trigger to cover the **entire carpet approach below the altar trigger**: x = 280–359 and y = 220–419 (80 × 200 pixels, or 4 × 10 grid cells). The bottom edge aligns with the start of the southern collision wall at y = 420. Keep the Step 6 altar trigger at **(250, 180)**, scale **7 × 2**; the two trigger areas are adjacent, not overlapping. If you already placed the cutscene trigger as a narrow strip in an earlier version, move or resize that same instance rather than creating a duplicate.

!!! tip "Why cover the carpet?"
    The scene starts as soon as Kris steps onto the aisle from the east, west or south, rather than only when the party is already close to the altar. The camera therefore has more distance to travel towards the shrine, making the pan much easier to see. The altar remains a separate interaction.

![Sanctuary route: enter at the right-hand landing marker, activate Berto's scene on first entering the carpet, then walk north into the separate prophecy trigger](../images/overworld/preview/sanctuary-cutscene-route.svg)

**Suggested play sequence:**

1. Travel from `room_dark_rest` to the sanctuary. The party arrives at the eastern landing marker, **(560, 270)**, facing left. The player marker at (320, 380) is only for starting the room directly during tests; it is inside the enlarged scene area, so a fresh test started there may trigger the scene as soon as control is enabled.
2. Walk west towards the carpet. Talking to Aster near (400, 320) is optional.
3. As soon as Kris enters the carpet around y = 270, the enlarged Berto trigger activates. Stop and watch Berto notice the crystals and the camera pan north to the shrine and back.
4. Once control returns to Kris, turn north and follow the carpet into the separate altar trigger at (250, 180) to reveal the prophecy. Step away to restore normal lighting.
5. Return through the eastern passage to Glowing Caves.

The cutscene is a one-time optional scene, not a lock on the altar: a player who completely avoids the carpet approach can still reach the altar trigger from the side. The scene is independent of the recruitment scene: Berto is already a party member, so do not create another NPC or change the party roster.

Use a memory key to make the scene play once. The room is large enough to pan the camera towards the northern shrine and then return to Kris. Select the new trigger and paste the following into its **Instance Creation Code**. If Berto has been chosen as the leader in a custom project, test with Kris as leader instead; the scene moves Berto independently.

```gml
if memory_get("cutscenes", "sanctuary_berto_scene") {
    instance_destroy();
    exit;
}

trigger_code = function() {
    var berto = party_get_inst("berto");
    if !instance_exists(berto) {
        triggered = false;
        return;
    }

    var leader = get_leader();
    cutscene_create();
    cutscene_player_canmove(false);
    cutscene_party_follow(false);

    cutscene_audio_play(snd_exclamation);
    cutscene_actor_move(berto,
        new actor_movement(leader.x + 60, leader.y, 20,,, DIR.RIGHT));
    cutscene_sleep(10);
    cutscene_set_variable(berto, "dir", DIR.LEFT);
    cutscene_dialogue([
        "{char(berto, 0)}* Did you hear that, Kris?",
        "{char(berto, 1)}* The crystals sound like music up here!"
    ]);

    // Frame the northern shrine, then return to the leader.
    cutscene_set_variable(o_camera, "target", noone);
    cutscene_camera_pan(320, 160, 30, true, "sine_out");
    cutscene_sleep(15);
    cutscene_camera_pan(leader.x, leader.y, 30, true, "sine_in_out");
    cutscene_set_variable(o_camera, "target", leader);

    cutscene_party_follow(true);
    cutscene_party_interpolate();
    cutscene_func(memory_set, ["cutscenes", "sanctuary_berto_scene", true]);
    cutscene_player_canmove(true);
    cutscene_func(instance_destroy, [id]);
    cutscene_play();
};
```

The memory is written **at the end** so a scene that never completes is not permanently marked as finished. Test by entering from Glowing Caves, following the illustrated route, stepping onto the carpet from the eastern entrance, listening to the dialogue, watching the camera look north and return, and continuing into the separate altar trigger. Leave and return to verify the scene does not repeat. Panning alone does not reveal the prophecy mural; its existing altar trigger still controls its lighting. If Berto is absent, the trigger must not consume the flag. This optional scene demonstrates the contrast between a persistent event flag and the recruitment scene's party membership check.

---

## Testing checklist

Play through your new room and verify each interaction:

- [ ] **Spawning:** The party spawns at `o_dev_playermarker` and follows in a line.
- [ ] **Collision:** You cannot walk through `o_block` walls; diagonal movement slides cleanly.
- [ ] **Sign:** Facing `o_ow_sign` and pressing confirm displays the formatted text box.
- [ ] **NPC Memory:** The NPC gives the initial speech first, and switches to the short dialogue on repeated visits.
- [ ] **Prophecy & Lighting:** Walking into the altar area smoothly dims the room into blue-violet light, frames the camera, and renders the shimmering mural text.
- [ ] **Berto’s camera scene:** Arrive via the eastern passage, step onto the carpet (Berto trigger at (280, 220), scale 4 × 10), and check that the camera pans and returns, both characters resume normal movement, then the separate altar trigger activates when approached. The event does not repeat after leaving and returning.
- [ ] **Exit Transition:** Returning from the sanctuary to the save cave and back works without moving the previous markers. Walking into `o_trigger_warp` fades the screen (playing `snd_dooropen` and `snd_doorclose` if configured as a door) and warps cleanly to the destination room marker.

---

## Common problems

| Symptom | Cause |
|---|---|
| The room is pitch black and input does not respond | Missing `o_dev_world` on the `Instances` layer |
| The screen is pitch black even with `o_dev_world` | You placed `o_camera` in the room; delete it (see Step 1) |
| The party never appears | Missing `o_dev_playermarker` |
| The player walks through the wall | Missing or mis-scaled `o_block`, or its `collide` variable was set to `false` (the layer name does not determine collision) |
| The trigger never activates | The trigger is still 20×20 px — select it and stretch its `scaleX` and `scaleY` |
| The trigger fires once and never again | Missing `triggered = false` inside `trigger_exit_code` |
| The prophecy mural is always black/invisible | The trigger did not call `lighting_on()` or `o_eff_lighting_controller` was disabled |
| Aster’s portrait extends above the dialogue frame | Check that `spr_face_sanctuary_guide` has two 54 × 62 frames and Middle Centre origin (27, 31), not Bottom Centre |
| Dialogue text extends below the frame | Split the speech into pages using a `cutscene_dialogue` array; `{br}` only adds a line |
| The NPC does not turn or speak | The instance is not parented to `o_ow_npc` or `o_ow_interactable` |
| Warping lands the party on the target room's `o_dev_playermarker`, not at the door | The target room is missing an `o_dev_marker_land` with matching `m_id`; without one, the warp leaves the party where the player marker made it (`scripts/party_scripts/party_scripts.gml:67-88`) |

---


!!! success "Checkpoint — Chapter 32"
    Reach the 640 × 480 sanctuary from the save cave and return, then test foreground layers, collision, signs, guide and altar. Test the camera scene with Berto in the party, save and reload, and verify that the main cave network, shop, Sonso and bakery still work.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Final play-through — test the entire project

Repeat the [complete play-through checklist in Chapter 31](../systems/shops-and-vendors.md#final-play-through-test-the-entire-project), including its optional sanctuary row. It tests the full story, battles, purchases and persistence even if you skip this workshop. In the sanctuary specifically, enter and leave via the central passage, trigger the mural and camera scene, return to the save crystal and confirm all the earlier routes still work.

## What next?

You have completed *Beyond the Door*, from its first bedroom to a connected world with battles, shops, quests and an optional large sanctuary. Replay from a fresh test file, then [export the completed project](../your-game/game-over-and-export.md#step-8-making-the-executable). Use the appendices and Reference as you design your own original game.
