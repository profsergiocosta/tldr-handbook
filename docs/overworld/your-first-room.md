# A larger room: the sanctuary { #your-first-room }

!!! info "Before you begin"
    This is the optional final workshop (Part 7). Start with the game through Part 6, including the main route to the bakery, Sonso, items and the Dark World vendor. Build this room as an extension, not a new project. Use Glowing Caves' free central bottom passage; leave its existing exits, shortcut, save crystal, lights, pool and vendor in place.

From an empty canvas to a living overworld area, in nine steps. Every step ends with something you can **run and walk through**, bringing together collision, signs, an NPC with memory, a glowing prophecy mural with atmospheric lighting, a two-way passage back to Glowing Caves, and a final camera scene with Berto.

This is the final integration exercise in the game you already built. It introduces tile layers and foregrounds, reusing the room and collision concepts from the bedroom. When you want every detail of one of them, the Reference has [Rooms and collision](rooms-and-collision.md) and [Tiles and tilesets](tiles-and-tilesets.md). The words *layer*, *Inspector*, *Variable Definitions* and *Instance Creation Code* are explained in [GameMaker in twenty minutes](../getting-started/gamemaker-basics.md#rooms-layers-and-instances).

---

## What we are building

A quiet sanctuary called **`room_sanctuary`**, a separate workshop room accessible
from the save cave (`room_dark_rest`). Complete the previous chapters before starting here.
The sanctuary is an optional extension; the main cave route from Part 3 leads to the bakery in Chapter 24, and none of Chapters 22–31 depends on this room.
Chapter 21 added lighting to Glowing Caves; this workshop teaches a different set of skills in a larger room.

The party arrives at the bottom of the room. On the left sits an introductory sign; in the middle, a friendly NPC greets the player and remembers if they speak again. Walking toward the altar at the top of the room triggers an atmospheric shift: the room dims with warm golden light, the camera frames the shrine, and a glowing prophecy mural materializes above the wall. Finally, the passage on the right returns to Glowing Caves.

![Sanctuary plan with the world controller, spawn, sign, guide, mural, altar trigger, Berto scene trigger, collision walls and open right-hand exit](../images/overworld/preview/sanctuary-plan.svg)

This is one suggested layout. The coordinates in the steps below match the plan; you may move things later.

| Area element | Object | What it demonstrates |
|---|---|---|
| The Controller | `o_dev_world` | World initialization and dark/light mode switch |
| The Party Spawn | `o_dev_playermarker` | Party follower formation and camera attachment |
| The Walls | `o_block` | Sub-pixel collision and diagonal sliding |
| The Sign | `o_ow_sign` | Simple dialogue with color formatting |
| The Guide NPC | `o_ow_npc` | Cutscenes, portraits, and memory flags |
| The Prophecy Mural | `o_ow_prophecy` | Surface shaders, animated auras, floating text |
| The Altar Trigger | `o_trigger` | Ambient lighting (`lighting_on`) and camera panning |
| The Exit Door | `o_trigger_warp` | Room transition with landing marker |
| Berto’s scene | `o_trigger` | Parallel character and camera choreography |

---

## Step 0 — Create the room and layer stack

1. In the **Asset Browser**, right-click your rooms folder → **Create → Room**. Name it **`room_sanctuary`**.
2. In the Room Settings inspector, set the room dimensions: **Width: `640`**, **Height: `480`** (exactly 2×2 default game screens).
3. Set the grid to **20 × 20 pixels** (Snap: `20` X, `20` Y).

### Set up the layer hierarchy

A new room comes with an `Instances` layer and a `Background` layer. Add the others with the buttons at the bottom of the layer panel (there is one per layer type: Instances, Tiles, Background), and double-click a layer to rename it. Put them in this order, top to bottom, which is the order the engine's own rooms use:

```text
Layer Name          Type        Depth      Contents
─────────────────────────────────────────────────────────────────────────────
t_foreground        Tiles       -4000      Awnings, pillars, canopy over player
collisions          Instances       0      o_block (invisible solid walls)
decor               Instances     200      Props that do not block
Instances           Instances     300      Controllers, player, NPCs, signs, triggers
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

1. **`o_dev_world`**: Drop it anywhere in the room (e.g. at `(20, 20)`).
   - In its **Variables** panel, ensure `world` is set to `WORLD_TYPE.DARK` (or `WORLD_TYPE.LIGHT` if your room is in the Light World).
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

Tiles are small 20 × 20 squares cut from a picture called a **tile set**. You paint them onto a Tiles layer like a stamp:

1. Select the **`t_ground`** layer (depth `1000`).
2. In the layer's properties, choose its **Tile Set**: `tile_ex_church` or `tile_ex_ow_city`. A tile palette with the tile set's squares appears.
3. Click a floor tile in the palette, then click and drag in the room to paint with it. Right-click erases.
4. For the suggested plan, paint a hall from `(120, 160)` to `(600, 420)` (24 × 13 tiles), plus a right-hand corridor from `(600, 240)` to `(640, 300)`. The coordinate pairs are the top-left and exclusive bottom-right corners.

GameMaker also has fill and rectangle tools for tiles; the brush is enough here. If the panels are not where I describe them in your GameMaker version, look for the tile palette in the room editor's window list.

!!! warning "Painting a wall does not make a wall"
    Tiles are only pictures. What stops the player is the `o_block` you place in the next part, never a tile ([Tiles and tilesets](tiles-and-tilesets.md#building-a-room) explains why the two are kept apart).

### 2.2 Place collision blocks
Switch to the **`collisions`** layer (depth `0`):

1. Drag **`o_block`** from the Asset Browser to the room.
2. Stretch the instances along the boundaries of the hall, leaving a gap for the right-hand exit (y = 240 to 299). Use the five rectangles below for the suggested plan. Each `o_block` starts with a 20 × 20 mask and a top-left origin.
3. If your room has diagonal corners, place **`o_block_diag`** and rotate or flip them to match the slope.

| Block | Position (x, y) | Scale X × Y |
|---|---|---|
| Top | (120, 140) | 24 × 1 |
| Left | (100, 160) | 1 × 13 |
| Bottom | (120, 420) | 24 × 1 |
| Right, above exit | (600, 160) | 1 × 4 |
| Right, below exit | (600, 300) | 1 × 6 |

The gap is 60 pixels tall. Do not place a collision block across it: the warp in
Step 7 will occupy the last 20 pixels of walkable floor immediately before the gap.


**Test:** Run the game. Walk directly into the walls and push diagonally against them. The party should slide along the edges without getting stuck or clipping outside.

---

## Step 3 — A readable sign

Place a sign near the entrance so the player has something to inspect.

1. Select the **`Instances`** layer (depth `300`).
2. Drag **`o_ow_sign`** into the room at `(220, 360)`.
3. Open its **Instance Creation Code** and enter:

```gml
text = "{col(y)}* Sanctuary of the Ancients.{br}{resetx}* Seekers of the prophecy may proceed north.{col(w)}{p}{e}"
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

Let us add a friendly guide NPC who gives directions and remembers when you speak to them again.

1. Create an object named **`o_sanctuary_guide`** with Parent **`o_ow_npc`**. Set
   its Sprite in the **Object Editor** to `spr_ralsei_down` (or any appropriate NPC
   sprite you have available). Give it no custom events; its parent supplies the behaviour.
2. On the **`Instances`** layer, place the new object at `(400, 320)`.
3. Open its **Instance Creation Code** and paste:

```gml
interaction_code = function() {
    cutscene_create()

    if memory_get("sanctuary", "guide_met") {
        cutscene_dialogue("{char(ralsei, 2)}* The prophecy is just ahead of you, Kris.{p}{e}")
    } else {
        cutscene_dialogue(
            "{char(ralsei, 0)}* Welcome to the inner sanctuary!{br}{resetx}"
          + "* Walk up to the altar to view the sacred mural.{p}{e}"
        )
        cutscene_func(memory_set, ["sanctuary", "guide_met", true])
    }

    cutscene_play()
}
```

### Why this works:
- `memory_get(category, key)` checks a persistent flag.
- `cutscene_func(memory_set, ["sanctuary", "guide_met", true])` queues the flag update inside the cutscene sequence so it only sets once the line finishes.
- `{char(name, expression)}` loads the character's portrait and facial expression in the text box.

**Test:** Talk to the NPC. On the first interaction, they give the welcome speech. Talk to them a second time, and they give the shorter follow-up line.

---

## Step 5 — The prophecy mural

Now we create the visual centerpiece: an ancient mural embedded into the north wall.

1. On the **`Instances`** layer, drag an **`o_ow_prophecy`** to the top center wall at `(320, 160)`.
2. In the instance's **Variables** panel (or Creation Code), set:
   - `prophecy_text`:
     ```text
     THREE HEROES APPEAR AT WORLDS' END.\nTO SEAL THE FOUNTAINS AND ASCEND.
     ```
   - `sprite_index`: `spr_ow_prophecy_heroes` (or `spr_ex_ow_prophecy_main2`).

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
    // Lock vertical camera follow and pan up to frame the mural
    o_camera.follow_y = false
    camera_pan(undefined, y - 34, 40, "sine_out", true)

    // Turn on the mystic golden lighting
    lighting_on(0xFFD042, 0xFF392A)
}

trigger_exit_code = function() {
    // Turn off lighting (smooth automatic fade out)
    lighting_off()

    // Restore camera tracking to the party leader
    o_camera.follow_y = true
    camera_unpan(get_leader(), 40, "cubic_out")

    // Allow re-activation when the player steps back in
    triggered = false
}
```

### The result:
- When the player steps into the trigger area:
  1. `lighting_on(0xFFD042, 0xFF392A)` ramps up `lighting_alpha` from 0 to 1.
  2. The room darkens into a golden glow, and the mural smoothly fades in with a shimmering animated aura and glowing text.
  3. The camera pans upward to frame the full artwork.
- When the player steps backward out of the trigger:
  1. `lighting_off()` fades `lighting_alpha` back to 0 (mural vanishes).
  2. `camera_unpan()` returns focus to the leader.
  3. `triggered = false` re-arms the trigger for future visits.

**Test:** Walk up to the mural. Watch the room dim, the camera tilt, and the text shimmer into view. Step backward and watch the sanctuary return to normal.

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

1. **Draw the door:** Place your door tile on `t_buildings` or place a door prop sprite on `decor`.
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

With the sanctuary connected and Berto already in the party, put one `o_trigger` on Instances at (280, 360), scale 2 × 1. This is independent of the recruitment scene; the existing Berto is already an actor, and the story party does not change. Use a memory key for an event that does not change party membership. The room is large enough to pan the camera towards the northern shrine and then return to Kris. Select this trigger and place the following in its **Instance Creation Code**. If Berto has been chosen as the leader in a custom project, test with Kris as leader instead; the scene moves Berto independently.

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

The memory is written **at the end** so a scene that never completes is not permanently marked as finished. Test by crossing the trigger, listening to the dialogue, watching the camera look north and return, then leaving and returning. Panning alone does not reveal the prophecy mural; its existing altar trigger still controls its lighting. If Berto is absent, the trigger must not consume the flag. This optional scene demonstrates the contrast between a persistent event flag and the recruitment scene's party membership check.

---

## Testing checklist

Play through your new room and verify each interaction:

- [ ] **Spawning:** The party spawns at `o_dev_playermarker` and follows in a line.
- [ ] **Collision:** You cannot walk through `o_block` walls; diagonal movement slides cleanly.
- [ ] **Sign:** Facing `o_ow_sign` and pressing confirm displays the formatted text box.
- [ ] **NPC Memory:** The NPC gives the initial speech first, and switches to the short dialogue on repeated visits.
- [ ] **Prophecy & Lighting:** Walking into the altar area smoothly dims the room into golden light, frames the camera, and renders the shimmering mural text.
- [ ] **Berto’s camera scene:** The camera pans and returns, both characters resume normal movement, and the event does not repeat after leaving and returning.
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
| The NPC does not turn or speak | The instance is not parented to `o_ow_npc` or `o_ow_interactable` |
| Warping lands the party on the target room's `o_dev_playermarker`, not at the door | The target room is missing an `o_dev_marker_land` with matching `m_id`; without one, the warp leaves the party where the player marker made it (`scripts/party_scripts/party_scripts.gml:67-88`) |

---


!!! success "Checkpoint — Chapter 32"
    Reach the 640 × 480 sanctuary from the save cave and return, then test foreground layers, collision, signs, guide and altar. Test the camera scene with Berto in the party, save and reload, and verify that the main cave network, shop, Sonso and bakery still work.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## What next?

You have completed *Beyond the Door*, from its first bedroom to a connected world with battles, shops, quests and an optional large sanctuary. Replay from a fresh test file, then [export the completed project](../your-game/game-over-and-export.md#step-8-making-the-executable). Use the appendices and Reference as you design your own original game.
