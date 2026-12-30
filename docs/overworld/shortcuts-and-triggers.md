# Shortcut doors and mechanisms

!!! info "Before you begin"
    Chapter 19's Corridor of Lights must connect to Crystal Cliff in both directions. Keep its right arch closed until Step 2. Use a separate test save, chosen through your own chapter's menus. If you jump straight to a room with Room Select, [CONTINUE may load the engine's default room instead](../your-game/game-over-and-export.md#what-continue-brings-back). Load or save a test file first.

Beyond the Corridor of Lights, an old gate blocks the party. A nearby switch opens it, revealing a slope and a shortcut door at the right arch, leading back to the save crystal in Glowing Caves. We will use ordinary collision, one persistent flag, and an engine-provided travel menu.

![The route through the caves, with the unlockable shortcut from Forgotten Gate to the save crystal in Glowing Caves.](../images/expansion/preview/expansion-route.svg)

## Why build a shortcut?

The first time through these caves, the player follows the long route: climbing the cliff, crossing the corridor and opening the gate. Once the gate is open, the shortcut doors connect the Forgotten Gate directly to the familiar save room. From then on, the party can return in either direction without repeating those challenges. This completes a loop through the caves: the right arch of Forgotten Gate is the shortcut itself, not an unfinished passage to a fifth cave. Chapter 21 takes place back in Glowing Caves; [Chapter 24](light-and-dark-world.md) later adds a separate portal on the eastern floor to return to the Light World.

| Exit from Forgotten Gate | How to use it | Destination |
|---|---|---|
| Left arch | Walk into the ordinary warp | Corridor of Lights (`room_dark_crossing`), marker 1 at (270, 100) |
| Right arch, beyond the gate | Face the shortcut door, press ++z++, choose Glowing Caves | `room_dark_rest`, player marker at (50, 100) |

The return shortcut in Glowing Caves leads to Forgotten Gate's player marker at (60, 100). There is no separate normal warp beneath the right arch in Forgotten Gate.

This is a **level-design** technique as well as a programming exercise. Unlocking a useful new connection rewards exploration and changes how the existing world can be traversed. In this chapter, the switch changes the gate's appearance and collision, a memory flag remembers that it is open, and the shortcut provides fast travel between rooms.

![A shortcut selects a room and spawns the party at its player marker; an ordinary warp selects a numbered landing marker in the destination.](../images/overworld/preview/shortcut-versus-warp.svg)

## Room plan — finished layout

The new room is **Forgotten Gate**, `room_dark_gate`. This is the complete Room Editor layout at the end of the chapter (with the optional slide). It shows the exact coordinates of all placed objects, the six ordinary collision blocks and the special gate instance.

![Complete Forgotten Gate room plan: 320 by 240 pixels, four outside collision blocks and two partition blocks, a gate in the gap, a switch on the left, the optional slide and shortcut door directly beneath the right arch, the left warp and the entry markers.](../images/expansion/preview/gate.svg)

**Do not place everything at once.** Use the complete plan as a reference, then follow Steps 1–6 in order. Build and test the empty room, connect the ordinary warps, make the gate work, optionally add the slide, and finally install and test the two shortcut doors. You will also extend two existing rooms without changing their existing exits:

| Room | What changes in this chapter |
|---|---|
| `room_dark_crossing` | Add one right-arch warp and landing marker 1 (Step 2) |
| `room_dark_gate` | Build the new room and its mechanisms (Steps 1–5) |
| `room_dark_rest` | Add only one shortcut door, unlocked by the gate flag (Step 5) |

## Step 1 — Build the Forgotten Gate

### 1A — Import the artwork and set the masks

[Download the Forgotten Gate sprites (ZIP)](../downloads/expansion-mechanisms.zip){ .md-button .md-button--primary }

| File | GameMaker Sprite asset | Frame size | Frames | Origin (X, Y) |
|---|---|---|---:|---|
| [Partition PNG](../images/expansion/spr_p6_partition.png) | `spr_p6_partition` | 20 × 160 | 1 | Top Left (0, 0) |
| [Gate PNG](../images/expansion/spr_p6_gate.png) | `spr_p6_gate` | 20 × 40 | 1 | Top Left (0, 0) |
| [Switch strip](../images/expansion/spr_p6_switch_strip2.png) | `spr_p6_switch` | 20 × 20 | 2 | (10, 19) |
| [Slide PNG](../images/expansion/spr_p6_slide.png) | `spr_p6_slide` | 40 × 40 | 1 | Top Left (0, 0) |
| [Shortcut strip](../images/expansion/spr_p6_shortcut_strip2.png) | `spr_p6_shortcut` | 40 × 40 | 2 | (20, 39) |
| [Wall PNG](../images/dark-world/spr_dark_wall_2.png) | `spr_dark_wall_2` | 320 × 60 | 1 | Top Left (reuse) |
| [Floor PNG](../images/dark-world/spr_dark_floor.png) | `spr_dark_floor` | 20 × 20 | 1 | Top Left (reuse) |

Extract the ZIP. Create the five new Sprite assets, then use **Import** on each. The two PNG files ending in `_strip2` contain two frames side by side; GameMaker splits them automatically. Name the assets as shown in the second column, without the `_strip2` suffix. Check the size of **one frame**, not the entire PNG. Set the switch and shortcut animation speeds to **0 FPS**; the objects select their appearance in code. For these two upright sprites, use Bottom Centre and type the exact origin in the table if the preset places the origin one pixel lower.

The shortcut now uses weathered purple stone and turquoise runes to match the cave walls. If you already built this chapter using the earlier door, re-import the updated shortcut strip into your **existing** `spr_p6_shortcut` asset. Its name, two 40 × 40 frames, origin and mask stay the same; check these settings after importing. Then update the Create event and gate-room instance in Step 5.

The partition and slide are decorative sprites on the **walls** asset layer. They do not need custom collision masks. The gate, switch and shortcut are objects, so their masks matter: open each of the three Sprite assets in the Sprite Editor, expand **Collision Mask**, choose **Mode = Manual** and **Type = Rectangle**, then enter:

| Sprite | Left | Right | Top | Bottom | Mask size |
|---|---:|---:|---:|---:|---|
| `spr_p6_gate` | 0 | 19 | 0 | 39 | 20 × 40 |
| `spr_p6_switch` | 3 | 16 | 12 | 19 | 14 × 8 |
| `spr_p6_shortcut` | 2 | 37 | 28 | 39 | 36 × 12 |

![The three custom collision masks and origins illustrated using the actual gate, switch and shortcut artwork, at enlarged pixel scale.](../images/expansion/preview/gate-masks.svg)

The gate blocks its entire opening. The switch and door need only a small solid base, so the character can approach and interact with them without their entire artwork blocking movement. The coordinates are inclusive (as in the [Berto collision mask](../your-game/berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask)).

### 1B — Build the room shell

Create → Room, name it **`room_dark_gate`**, width **320**, height **240**, grid **20 × 20**. Create or rename the four layers in this order, top to bottom: **`collisions`** (Instance Layer), **`Instances`** (Instance Layer), **`walls`** (Asset Layer), **`Background`** (Background Layer). Keep the same types and order as in Chapter 19.

![Forgotten Gate after Step 1B: room artwork, entry markers and six ordinary collision blocks, with a 20 by 40 pixel gap left open in the partition. No gate, switch, slide, door or warp has been placed yet.](../images/expansion/preview/gate-shell.svg)

Place only these assets and instances:

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Horizontal Tile and Vertical Tile |
| walls | `spr_dark_wall_2` | (0, 0) | 1 × 1 |
| walls | `spr_p6_partition` | (160, 60) | 1 × 1 |
| Instances | `o_dev_world` | (0, 0) | `WORLD_TYPE.DARK` |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_playermarker` | (60, 100) | Default |
| Instances | `o_dev_marker_land` | (60, 100) | `m_id = 0` (a second, separate instance) |

The partition PNG is **one 20 × 160 sprite** with a transparent gap in its middle. Do not duplicate it or scale it. On **`collisions`**, place six separate `o_block` instances, one per row. Their origin is Top Left; set the position and scale in the instance Inspector. All scales are relative to the ordinary 20 × 20 helper sprite:

| Block | Position | Scale X × Y | Occupied size |
|---|---|---|---|
| Back | (0, 0) | 16 × 3 | 320 × 60 |
| Left | (0, 0) | 1 × 12 | 20 × 240 |
| Right | (300, 0) | 1 × 12 | 20 × 240 |
| Bottom | (0, 220) | 16 × 1 | 320 × 20 |
| Upper partition | (160, 60) | 1 × 4 | 20 × 80 |
| Lower partition | (160, 180) | 1 × 2 | 20 × 40 |

!!! important "Leave the middle gap empty"
    Unlike the continuous collision beneath the climb grips in Chapter 18, **split the partition collision here**. The upper block covers y = 60 to 140, the lower block covers y = 180 to 220. The gap at **(160, 140)** is 20 × 40 pixels. Do not place an ordinary `o_block` inside it. Step 3 adds a different object that will be able to enable and disable its own collision.

**Test the empty room:** Run, choose your chapter and load your test slot, then use ++tab++ + ++r++ to visit `room_dark_gate`. The party should appear at (60, 100). Check that the room's four sides and both sections of the partition block movement, but that you can walk east and west through the gap. The two arches are still inactive. The left one will receive its ordinary warp in Step 2 and the right one will receive its shortcut door in Step 5. There is no switch, sliding or shortcut yet.

## Step 2 — Connect the corridor and the gate room

### 2A — Prepare the destination markers

Open **`room_dark_crossing`** from Chapter 19. Keep the left warp, player marker and marker 0, patrol and dodge objects. On **`Instances`**, add **one new `o_dev_marker_land`** below the right arch at **(270, 100)**. Disable snapping or type the coordinates in the Inspector; X = 270 is halfway between two grid lines. Set **`m_id = 1`** in its Variables. Do not move or renumber the existing marker 0.

| Room | Position | Object | Action |
|---|---|---|---|
| `room_dark_crossing` | (60, 100) | Player marker and land marker 0 | Keep both |
| `room_dark_crossing` | (270, 100) | Land marker 1 | Add |
| `room_dark_gate` | (60, 100) | Player marker and land marker 0 | Already added in Step 1B |

### 2B — Add the two ordinary warps

In each room, select **`Instances`**, place one existing `o_trigger_warp`, and set its position and X/Y scale in the Inspector. The warp's editor sprite is 20 × 20; a 2 × 1 scale covers the 40 × 20 area just below the arch. Open the newly placed instance's **Variables** and set the values in the table. Leave `enter_sound` and `exit_sound` empty.

| Source room | Warp position | Scale X × Y | `target_room` | `target_marker` | `exit_direction` |
|---|---|---|---|---:|---|
| `room_dark_crossing` (right arch) | (250, 60) | 2 × 1 | `room_dark_gate` | 0 | `DIR.DOWN` |
| `room_dark_gate` (left arch) | (40, 60) | 2 × 1 | `room_dark_crossing` | 1 | `DIR.DOWN` |

![Corridor right warp targets Forgotten Gate marker 0; the gate room's left warp targets corridor marker 1. The gate room marker overlaps its player marker, but each remains a separate instance.](../images/expansion/preview/crossing-gate.svg)

A warp's `target_marker` always refers to the **destination** room. Keep the back-wall collision in both rooms: the triggers lie on the walkable floor immediately below the arches.

**Test the passage both ways:** from the corridor, walk into its right arch. You arrive at (60, 100) in Forgotten Gate. Walk back north through the left arch and you should arrive at (270, 100) on the eastern side of the corridor, not at its left entry. Return to Forgotten Gate. The partition gap should still be walkable, and its right arch still inactive until Step 5.

## Step 3 — Make a gate that can open

The partition is already blocked by two ordinary collision blocks, except for the gap. We need two **new Object assets**: a gate that blocks that gap until opened, and a switch that remembers the unlock.

### 3A — Create and place the gate

In the Asset Browser, Create → Object, name **`o_cave_gate`**. Set its properties exactly as follows:

| Object editor property | Value |
|---|---|
| Sprite | `spr_p6_gate` |
| Collision Mask | `spr_p6_gate` |
| Parent | `o_block` |
| Visible | **Checked** |
| Solid / Persistent | Unchecked |

Unlike its invisible parent, this object draws the gate artwork itself. The engine's actors check the inherited `collide` field, not GameMaker's Solid checkbox. Add **Event → Create**:

```gml
event_inherited();
var gate_open = (memory_get("dark_world", "gate_open") == true);
collide = !gate_open;
visible = collide;
```

`event_inherited()` initializes the same collision field ordinary `o_block` instances use. The flag is absent in a new game, so the gate is visible and solid until the switch records `true`. We deliberately change **both** `collide` and `visible`: hiding an object does not by itself turn off its collision.

Open **`room_dark_gate`**, select **`collisions`**, drag in **one `o_cave_gate`** at **(160, 140)**, scale **1 × 1**. Its sprite is already 20 × 40, so do not scale it 1 × 2 like an ordinary block. Keep the room's collision layer visible; normal blocks are invisible during play by themselves.

**Test just the gate:** if the flag is not set in your test file, the gap is now filled with the golden gate and you cannot walk through it. Do not add any extra decorative `spr_p6_gate` on `walls`: that artwork would remain after opening the object.

### 3B — Create and place the switch

Create → Object, name **`o_gate_switch`**:

| Object editor property | Value |
|---|---|
| Sprite | `spr_p6_switch` |
| Collision Mask | `spr_p6_switch` |
| Parent | `o_ow_interactable` |
| Visible | Checked |
| Solid / Persistent | Unchecked |

Use the interactable parent, **not** `o_ow_npc`: the NPC's animation would reset the frame. The parent already provides collision at its base, depth sorting and interaction when the leader faces it and presses confirm. Add **Event → Create**:

```gml
event_inherited();
image_speed = 0;
image_index = (memory_get("dark_world", "gate_open") == true) ? 1 : 0;

interaction_code = function() {
    if memory_get("dark_world", "gate_open") == true {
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

This is **one Create event**, not a Create event plus a separate interaction event. The inherited User Event 0 calls your `interaction_code`. The first visit starts on frame 0 (amber), and pressing the switch stores the flag and changes it to frame 1 (cyan). The `with` block finds the gate instance in the current room and disables its artwork and collision.

Place **one `o_gate_switch`** on **`Instances`** in **`room_dark_gate`**, at **(110, 140)**, scale 1 × 1. Enter X = 110 in the Inspector (off the 20-pixel grid). The location is the sprite's **bottom-centre** origin, not its top-left corner. Approach the switch's base from the south or side, face it, and press ++z++.

![Room crop before and after activating the switch. The upper and lower partition blocks remain, while the separate gold gate at (160, 140) becomes invisible and non-blocking. The switch changes from its amber frame to cyan.](../images/expansion/preview/gate-states.svg)

### 3C — Test the unlock and its memory

| State | Flag | Gate | Switch |
|---|---|---|---|
| Before interaction | Unset (or false) | Visible, blocks gap | Frame 0 |
| After interaction | True | Invisible, gap walkable | Frame 1 |
| Leave and re-enter | True | Still open | Still frame 1 |
| Reload a save made after unlocking | True | Still open | Still frame 1 |

1. Test the closed gate first. Activate the switch and check for the dialogue and frame change.
2. Walk through the opening, in both directions. The partition above and below must still block movement.
3. Press the switch again; it should say the gate is already open.
4. Leave via the left arch and re-enter. The Create events read the same flag, so both objects should stay in the open state.

The flag lives in the game's memory until you save. It survives changing rooms, but it survives application restarts only if you **save the game at a crystal after unlocking it**. Reloading an older save may correctly restore the closed gate. Use a different test slot or a backup to repeat the closed-gate test; do not wipe your main game's save.

## Step 4 — Add an optional slide

This step is optional and is not needed to unlock the shortcut. The slide forces the party down while they overlap its area. Skip both the slide artwork and trigger if you prefer normal exploration.

### 4A — Prepare Berto's slide sprite

The engine switches each sliding party member to its `s_slide` sprite. It loads Berto's pose automatically from the name `spr_berto_slide`, just as it finds his walking sprites. Kris already has a slide pose in the engine.

For a simple first version using **your existing Berto artwork**:

1. In the Asset Browser, right-click `spr_berto_down` → Duplicate. Rename the duplicate **`spr_berto_slide`**.
2. Open the duplicate in the Sprite Editor. Keep only frame 0 (remove the other three frames from the duplicate, not the original).
3. Check that it is 20 × 40, with origin **(10, 39)**, and set its animation speed to 0 FPS.

This is a stationary placeholder while the engine moves the character; it is not a custom crouching or sliding animation. Keep `o_actor_berto`'s Collision Mask set to the original `spr_berto_down`. You can replace the placeholder with original slide art later. If you use a different custom party member, prepare their matching slide sprite as well.

### 4B — Place the slope and trigger

In **`room_dark_gate`**, on **`walls`**, place the sprite `spr_p6_slide` at **(200, 120)**, scale 1 × 1. On **`Instances`**, place the existing `o_trigger_slide` at exactly **(200, 120)**, scale **2 × 2**. Its 20 × 20 editor sprite becomes a 40 × 40 trigger matching the artwork.

![Optional slide placement on the eastern floor of Forgotten Gate: one scaled trigger at (200, 120), matching the 40 by 40 floor art, with a downward slide and free space to walk around it.](../images/expansion/preview/gate-slide.svg)

Leave the trigger's Variables and Creation Code at their defaults. Do not place a collision block over the slope or below it; the engine moves the leader down during the slide and returns the party to ordinary movement upon exit.

**Test:** after the gate opens, enter the slope from above. The leader slides down and followers use their slide poses. Once off the bottom, normal movement returns. You can walk north around the slope on either side. After placing the shortcut door in Step 5, check the slide again. If Berto appears as a placeholder sprite or another character, check `spr_berto_slide` and its exact name, or remove the optional trigger until the pose is ready.

## Step 5 — Add a two-way shortcut

The ordinary arch warps remain in place. We will add one door **at the right arch of Forgotten Gate**, beyond the locked partition, and a matching door in the existing save room. These doors finish the loop. The left arch continues to lead back to the Corridor of Lights, then Crystal Cliff.

### 5A — Create the shortcut door object

Create → Object, name **`o_p6_shortcut_door`**:

| Object editor property | Value |
|---|---|
| Sprite | `spr_p6_shortcut` |
| Collision Mask | `spr_p6_shortcut` |
| Parent | `o_ow_shortcut_door` |
| Visible | Checked |
| Solid / Persistent | Unchecked |

Add **Event → Create**:

```gml
event_inherited();
image_speed = 0;
image_index = 0;
door_draw_offset_y = 0;
// Keep the engine's menu, but draw only our own door frames.
drawer = function(sprite_index, image_index, x, y,
                  image_xscale, image_yscale, image_angle,
                  image_blend, image_alpha) {
    draw_sprite_ext(sprite_index, image_index,
                    x, y + door_draw_offset_y,
                    image_xscale, image_yscale, image_angle,
                    image_blend, image_alpha);
};
```

The parent's Create event builds the list of destinations from the instance's Variables. Its inherited User Event 0 shows the travel menu, opens the door (frame 1) and changes rooms. Its inherited Draw event calls `drawer`; replacing only this function removes the example fire artwork so it draws your own door frames. The `door_draw_offset_y` variable lets us move the artwork vertically without moving its collision mask or interaction point. Do **not** add a new Draw event, User Event 0 or an ordinary warp next to the door.

### 5B — Place one instance in each room

Open **`room_dark_gate`** and add **one instance** on **`Instances`** at **(270, 80)**, scale **1 × 1**, directly in front of the right arch. The door's bottom-centre origin puts its interaction base on the walkable floor, below the back wall (which ends at y = 60). This door is the exit to Glowing Caves. Leave the back-wall collision in place and **do not add an `o_trigger_warp` below this arch**: the door's interaction handles the transition.

Select this **gate-room instance**, open **Instance Creation Code** and enter:

```gml
door_draw_offset_y = -20;
```

In the game, the door is drawn 20 pixels higher, fitting into the existing stone arch rather than looking like a smaller door standing in front of it. The Room Editor still shows the sprite at its actual instance position; only its drawing changes at runtime. The collision remains at (270, 80) so the party can approach from below and press ++z++. Do not move the instance into the wall.

![Right arch in Forgotten Gate: the stone door artwork is raised by 20 pixels in-game, while its original interaction mask and instance position remain on the walkable floor.](../images/expansion/preview/gate-shortcut-arch.svg)

!!! note "If you built the earlier layout"
    Move your existing gate-room shortcut door from (240, 190) or (260, 190) to (270, 80). Keep its Variables and object code. If you also installed the earlier ordinary right-arch warp to the separate lantern room, remove that warp at (250, 60) from Forgotten Gate and its now-unused marker 1 at (270, 100), but retain marker 0 and the left warp. You do not have to delete the old lantern room or any custom work. The revised route does not use it.

Then open **`room_dark_rest`** — this is **Glowing Caves**, the save room from Chapter 16, extended in Chapter 18, **not** `room_dark_glowcave` (the earlier mushroom cave). Add **one instance of the same object** on **`Instances`** at **(240, 190)**, scale 1 × 1. This door is freestanding, so leave its drawing offset at the default 0.

![Glowing Caves after Step 5: keep the two existing arch warps, both landing markers and the save crystal; add only the new shortcut door at (240, 190).](../images/expansion/preview/rest-shortcut.svg)

Both instances use the sprite's **bottom-centre origin (20, 39)**. Disable snapping or type X = 270 for Forgotten Gate and Y = 190 for Glowing Caves in the Inspector. Leave all earlier collision blocks, the crystal and both ordinary warps untouched.

Select each placed **instance** in its own room, open its **Variables** and set the following values. The two name fields are Strings: enter the display text, without GML quotation marks. For `room_1`, select the actual Room asset, not a string.

| Variable | Instance in `room_dark_gate` | Instance in `room_dark_rest` |
|---|---|---|
| `current_room_name` | Forgotten Gate | Glowing Caves |
| `room_1` | `room_dark_rest` | `room_dark_gate` |
| `room_1_name` | Glowing Caves | Forgotten Gate |

Leave `room_2`, `room_3` and their names empty. Do not change the shared Object's Variable Definitions: that would give both instances the same destination.

### 5C — Hide the return door until the gate opens

Select the door instance **in `room_dark_rest` only**. Open **Instance Creation Code** (not the object's Create event), and add:

```gml
if memory_get("dark_world", "gate_open") != true {
    instance_destroy();
    exit;
}
```

The rest room has no shortcut before the gate is unlocked. When you visit it after opening the gate, the room creates the matching door and this code leaves it there. The door in Forgotten Gate is already behind the closed partition, so on the normal route the player cannot reach it until the switch opens the gate. Do not copy this destruction code to the gate-room door, or it may disappear before the switch can be used.

| Instance | Instance Creation Code | Before unlock | After unlock |
|---|---|---|---|
| Forgotten Gate | Drawing offset from Step 5B only | Door visible on the right, beyond the closed gate | Door still visible |
| Glowing Caves | Memory check above only | Door absent | Door present |

Neither instance's Creation Code belongs in the shared object's Create event. Arriving in Forgotten Gate through the return shortcut places the party on the **left** side at (60, 100). After a normal unlock, the central gate is open and the switch is cyan.

!!! important "Shortcut versus warp"
    The built-in shortcut calls `room_goto`, not a numbered warp. It arrives at the destination's **player marker**: (50, 100) in Glowing Caves or (60, 100) in Forgotten Gate. Do not add another player marker or give the door a `target_marker`. The open gate is on the path from Forgotten Gate's player marker back to the eastern area; the memory flag keeps it passable.

### 5D — Test the two directions

1. With a fresh test file before unlocking, visit Glowing Caves: the matching door must not be present yet. Follow the long route to Forgotten Gate.
2. Use the switch, cross the opened partition and approach the right-arch door from below. Face up, press ++z++, and choose **Glowing Caves** from its menu. Choosing the current room leaves you there.
3. You arrive at Glowing Caves' player marker. The new door now exists near the crystal. Approach the crystal, confirm **Save** in your test slot, and close the save menu; healing alone does not save the flag.
4. Walk to the new door, face it and press ++z++. Choose **Forgotten Gate**. You arrive at its player marker, on the left side, and can walk through the still-open gate to the eastern side.
5. Close and restart the game. Choose your chapter and load the test slot you saved after unlocking. Check the door is present in Glowing Caves, and that the gate stays open when you return through it.

## Step 6 — Final test

Compare the completed room against the [finished room plan](#room-plan-finished-layout), then verify:

- [ ] The ordinary left warp and corridor's right warp work in both directions.
- [ ] The six ordinary blocks stay solid; only the special gate opens the central gap.
- [ ] The switch changes frame, opens the gate and remembers the state across room changes.
- [ ] The optional slope (if added) restores normal movement when you leave it.
- [ ] Both shortcut doors lead to their respective player markers after unlocking.
- [ ] Saving at the crystal and reloading preserves the flag and keeps the shortcut available.
- [ ] The right arch contains the shortcut door; it returns to Glowing Caves without a separate warp or additional room.

### If something does not work

| Symptom | Check |
|---|---|
| The partition gap is blocked even with the gate open | Remove any ordinary collision block in the gap. Keep the two partition blocks at (160, 60) and (160, 180). |
| The gate disappears but still blocks movement | Set `collide = false` as well as `visible = false`; check that the object has `o_block` as parent. |
| The gate never disappears visually | Only the gate object should draw `spr_p6_gate`. Remove a separately placed copy of the gate art on `walls`. |
| The switch does not respond or changes frames by itself | Check `o_ow_interactable` as parent, its base collision mask, `event_inherited()`, the interaction function, and 0 FPS. |
| Returning to the corridor puts you on its left side | The gate room's ordinary warp targets marker 1 in `room_dark_crossing`, at (270, 100), not marker 0. |
| The shortcut menu has the wrong destination | Check the Variables on each placed instance, not on the shared object. Select the correct Room asset for `room_1`. |
| The door looks too low in the right arch | In the gate-room instance only, set `door_draw_offset_y = -20;` in Instance Creation Code, and use the updated shared Create event. Keep the instance at (270, 80). |
| The gate-room shortcut door never appears | Check that its Instance Creation Code contains only the drawing offset, not the rest-room destruction code. Also check Visible and the inherited Draw event. |
| The rest room door is missing | Activate the switch, then enter `room_dark_rest`; check the exact flag `dark_world` / `gate_open` in both the switch and the door's Instance Creation Code. |
| The gate closes after reopening the game | Save at the crystal after unlocking and reload the same slot. A save from before unlocking should have a closed gate. |
| CONTINUE after defeat returns to an engine test room | Start through your chapter's menu, select a test slot and save at a crystal. See [Chapter 17](../your-game/game-over-and-export.md#what-continue-brings-back). |

## Further exploration — looping rooms

Looping a room is a separate mechanic, not needed for this route. See the engine's example `room_ex_infinity_room` and its room creation code. In a looping room, move the camera and every party member by the same horizontal offset, then interpolate the followers.

![Transposing the camera and party together to wrap an endless room.](../images/overworld/preview/looping-room-transpose.svg)

!!! success "Checkpoint — Chapter 20"
    Approach the closed partition, use the switch and verify that collision changes with the artwork. Reach the rest cave via the new shortcut and return using its room menu. Save, reload and verify that the flag keeps the gate open.

    Finish the chapter back at the Glowing Caves crystal, ready to add lighting to that room in Chapter 21.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Lighting and atmosphere →](lighting-and-atmosphere.md): take the right-arch shortcut back to Glowing Caves and add atmospheric effects to the existing save room, without creating another cave.
