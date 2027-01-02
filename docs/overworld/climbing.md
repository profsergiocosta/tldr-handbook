# Climbing and traversal

!!! info "Before you begin"
    Complete Part 2 and keep a backup. This is the first required extension on the main route to the bakery in Chapter 24. Start from the save cave, not a different project. Import the cliff artwork before placing its room assets.

Part 3 continues **Beyond the Door**, the game you built in Part 2. We will extend its Dark World rather than start a new test project:

![The route for Part 3, with Crystal Cliff highlighted. This chapter opens the passage from Glowing Caves; the dashed connections are built in later chapters. The diagram focuses on the cave route through Chapter 20; Chapter 21B adds the sanctuary branch from Glowing Caves.](../images/expansion/preview/climbing-route.svg)

*In this chapter, connect Glowing Caves to Crystal Cliff, climb the rock and use a one-way slope to descend quickly. Later chapters extend the route.*

!!! note "Testing scope"
    Keep your working Part 2 project and make a backup. The original rooms, Berto, Lumo, inventory, and save system stay in place. These chapters form the main route to the Light World in Chapter 24 and are checked against the engine source, but the new room layouts have not yet been play-tested in GameMaker. Use each test before moving on. If you followed the export chapter, the console remains available when running from the editor (see [Step 6](../your-game/game-over-and-export.md#step-6-the-console-only-while-you-build)).

## Step 1 — Import the Crystal Cliff artwork

<!-- example-zip: expansion-climbing -->

[Download the Crystal Cliff sprites (ZIP)](../downloads/expansion-climbing.zip){ .md-button .md-button--primary }

| PNG / GameMaker sprite name (without .png) | Size | Origin |
|---|---:|---|
| [`spr_p6_rest_arch.png`](../images/expansion/spr_p6_rest_arch.png) | 40 × 40 | Top Left |
| [`spr_p6_cliff.png`](../images/expansion/spr_p6_cliff.png) | 280 × 80 | Top Left |
| [`spr_p6_bottom_exit.png`](../images/expansion/spr_p6_bottom_exit.png) | 40 × 20 | Top Left |
| [`spr_dark_wall.png`](../images/dark-world/spr_dark_wall.png) | 320 × 60 | Top Left (reuse) |
| [`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) | 20 × 20 | Top Left (reuse) |

Extract the ZIP. Create the three new Sprite assets and use **Import** in the Sprite Editor. Do not enlarge the files and do not import a sprite again if you already have it. All three new sprites are static artwork, placed on an asset layer, not solid objects. The ZIP also includes the slope and Berto slide sprites: leave those two for Step 6.

## Step 2 — Build the new room

Create → Room, name **`room_dark_climb`**, width **320**, height **320**, grid **20 × 20**. Name and order the four layers just as in [the bedroom](../your-game/the-bedroom.md#step-1-an-empty-light-world-room): `collisions`, `Instances`, `walls`, `Background` (top to bottom). The room is taller than the usual 240-pixel camera, so the camera follows the climb. When a position is not on the 20-pixel grid, turn off snapping or type its exact X and Y in the Inspector. Use the same rule in the following rooms.

For now, build only the scenery, normal collision and the player/warp markers in the tables below. The [completed room plan](#4d-enable-climbing-and-check-the-complete-room) in Step 4 shows additional climbing objects; do not place or activate the climb triggers yet.

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Horizontal Tile and Vertical Tile |
| walls | `spr_dark_wall` | (0, 0) | Scale 1 × 1 |
| walls | `spr_p6_cliff` | (20, 140) | Scale 1 × 1 |
| walls | `spr_p6_bottom_exit` | (140, 300) | Scale 1 × 1 |
| Instances | `o_dev_world` | (0, 0) | `WORLD_TYPE.DARK` |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_playermarker` | (160, 260) | Default |
| Instances | `o_dev_marker_land` | (160, 260) | `m_id = 0` (warp destination, not a climb exit) |

Place five `o_block` instances on **collisions** (positions are top-left; scales are multipliers of the 20 × 20 block):

| Block | Position | Scale X × Y |
|---|---|---|
| Back | (0, 0) | 16 × 3 |
| Left | (0, 0) | 1 × 16 |
| Right | (300, 0) | 1 × 16 |
| Bottom | (0, 300) | 16 × 1 |
| Cliff | (20, 140) | 14 × 4 |

![Collision setup: one continuous o_block at (20, 140), scale 14 × 4, covering the entire 280 × 80 cliff. The twelve grip objects will overlap its centre in Step 4; keep it intact until the climbing test is complete.](../images/expansion/preview/cliff-collision-and-grips.svg)

**For Steps 2–5, keep the cliff as one continuous collision block.** The whole rock blocks normal walking, including the central route. In Step 4 you will place twelve separate grip objects **on top of** this same block; do not create a gap or add additional blocks around the grips. You will open a separate descent lane on the right in Step 6, after testing the climb.

The player marker and land marker are **two separate instances**, even though they have the same position. The climb exit is a third object that you will add at this position in Step 4.

The bottom exit is artwork above the bottom boundary; the warp will be on the walkable row above it. The cliff's collision prevents walking straight through the rock. Leave the top arch closed until the next chapter.

## Step 3 — Open the passage from Glowing Caves

### 3A — Extend the existing rest room (artwork)

Open **`room_dark_rest`** in the Asset Browser. This is **Glowing Caves**, the fourth Dark World room you built in [Chapter 16 — A Save Point and Music](../your-game/save-and-music.md). It is not `room_dark_glowcave` (the mushroom cave), and you do not create another room.

Your existing room should look like this: one arch on the left, a save crystal on the floor and a closed wall on the right.

![Original room_dark_rest, with a single left arch and the save crystal, before adding the new right arch.](../images/dark-world/preview/room_dark_rest_x3.png){ width="480" }

1. Keep the existing **`spr_dark_wall_4`** at **`(0, 0)`** on the **`walls`** asset layer. Do not replace or edit that 320 × 60 sprite.
2. Use the separate **[`spr_p6_rest_arch.png`](../images/expansion/spr_p6_rest_arch.png)** from the ZIP in Step 1. If you have not imported it yet, create a Sprite named **`spr_p6_rest_arch`**, import the PNG, and set its origin to **Top Left (0, 0)**. Its size is **40 × 40**.
3. Select **`walls`** in the Room Editor and drag `spr_p6_rest_arch` from the Asset Browser into the room, **on top of** the existing wall sprite. Set **X = `250`**, **Y = `20`**, and **scale = `1 × 1`**. X = 250 is not on the 20-pixel grid: disable Snap to Grid or enter the position in the Inspector. If the new arch is hidden, make sure it is drawn in front of the old wall on the asset layer.
4. Leave the save crystal, original left warp, player marker, landing marker 0 and all four `o_block` instances unchanged. The added arch is only artwork; keep the back wall collision intact.

At this point the room has a new right arch, but it does not lead anywhere yet. In the plan below, the **gold outline** marks the added sprite.

![room_dark_rest after the extension: the new spr_p6_rest_arch at (250, 20), the new right warp at (250, 60), and landing marker 1 at (270, 100).](../images/expansion/preview/rest-extension.svg)

### 3B — Connect the new arch to Crystal Cliff

The right arch is 40 pixels wide, so the new warp is two 20-pixel tiles wide. Put it on the floor immediately below the arch, not inside the solid back wall. On **Instances**, add the following two `o_trigger_warp` instances, one in each room. Double-click each warp and set its Variables; leave the sounds empty as before.

| Room | `o_trigger_warp` position | Scale | `target_room` | `target_marker` | `exit_direction` |
|---|---|---|---|---:|---|
| `room_dark_rest` | (250, 60) | 2 × 1 | `room_dark_climb` | 0 | `DIR.UP` |
| `room_dark_climb` | (140, 280) | 2 × 1 | `room_dark_rest` | 1 | `DIR.DOWN` |

The **warp** landing marker (`o_dev_marker_land`) in Crystal Cliff was already placed in Step 2. This is not the similarly named `o_dev_marker_climb`, which will only be added in Step 4. The warp never looks for a climb marker. Add **one new** `o_dev_marker_land` on **Instances** in `room_dark_rest` at **(270, 100)** and set **`m_id = 1`**. Do not renumber the original marker 0. The engine looks for the ID in the destination room, not the room you are leaving.

| Room | Landing marker position | `m_id` | Action |
|---|---|---:|---|
| `room_dark_rest` | (50, 100) | 0 | Keep the original |
| `room_dark_rest` | (270, 100) | 1 | Add this marker |
| `room_dark_climb` | (160, 260) | 0 | Already added in Step 2 |

**Test:** walk through the right arch from the rest room. You arrive below the cliff. Walk down to return to the rest room's right arch. Walking north into the rock should not yet work.

## Step 4 — Make the rock climbable

**Open `room_dark_climb` in the Room Editor first.** All sixteen climbing instances below belong in Crystal Cliff, not in `room_dark_rest` or `room_dark_glowcave`. If you have already placed some correctly, keep them and add only those that are missing.

The cliff sprite is just a picture. The `o_block` prevents ordinary walking through the rock. To climb it, the engine needs three additional kinds of **existing objects** from the Asset Browser:

| Object | Count | Role |
|---|---:|---|
| `o_dev_climb_tile` | 12 | Individual grip points; where the leader attaches and moves. |
| `o_dev_marker_climb` | 2 | Feet positions on walkable ground; where the leader lands after climbing. |
| `o_dev_climb_auto` | 2 | Automatic triggers that start or end climbing. |

Do not create new object resources or import sprites for these; the engine already provides them under `@Engine` → `objects` → `dev`. Search for the exact object name in the Asset Browser. The triggers and markers are invisible when the game runs, even though their editor sprites help you place them.

### 4A — Place the twelve grip objects

1. Select the **`collisions` instance layer** in `room_dark_climb` (not the `walls` asset layer or a tileset).
2. Find the **object** `o_dev_climb_tile`. Drag it into the room twelve times, one instance per turquoise grip in the cliff artwork. Keep all twelve at `scale X = 1`, `scale Y = 1`. Do not stretch a single tile across the entire cliff.
3. Double-click each instance and type the exact **X** and **Y** in its Inspector. The object uses a 20 × 20 sprite with a **Middle Centre** origin, so its position corresponds to the centre of its grip. Turn off Snap to Grid: all four Y coordinates are ten pixels off the 20-pixel grid lines.

| Row | Left grip (X, Y) | Centre grip (X, Y) | Right grip (X, Y) |
|---|---|---|---|
| Top | (140, 150) | (160, 150) | (180, 150) |
| 2 | (140, 170) | (160, 170) | (180, 170) |
| 3 | (140, 190) | (160, 190) | (180, 190) |
| Bottom | (140, 210) | (160, 210) | (180, 210) |

Check the layer's instances: there must be **12 actual `o_dev_climb_tile` objects**, not just twelve visible grips drawn in `spr_p6_cliff`. For this first test, keep the single cliff `o_block` at (20, 140), scale 14 × 4, underneath all twelve grip instances. The 3 × 4 grip array occupies only the central 60 × 80 pixels of that continuous 280 × 80 collision rectangle. The engine searches for the objects themselves, not for pixels in the artwork.

### 4B — Place the two climb landing markers

Select the **`Instances`** layer. Locate the **object `o_dev_marker_climb`** and drag it in twice:

| Object | Position | Scale | Purpose |
|---|---|---|---|
| `o_dev_marker_climb` (top) | (160, 100) | 1 × 1 | Land above the rock. |
| `o_dev_marker_climb` (bottom) | (160, 260) | 1 × 1 | Land below the rock. |

Leave their Variables at their defaults. The engine already assigns the marker type `climb`. Unlike warp markers, climb markers do **not** need distinct `m_id` values: the engine chooses the nearest marker of type `climb`.

!!! warning "Three separate instances at (160, 260)"
    At the bottom of Crystal Cliff, these three object instances share exactly the same coordinates on `Instances`:

    | Object | Created in | Used for |
    |---|---|---|
    | `o_dev_playermarker` | Step 2 | Starting the room directly |
    | `o_dev_marker_land` (`m_id = 0`) | Step 2 | Arriving from `room_dark_rest` through a warp |
    | `o_dev_marker_climb` | Step 4B | Landing after climbing down |

    Add the third instance without replacing or deleting the others. Because they overlap, select them individually in the layer's instance list rather than by clicking the same point repeatedly.

### 4C — Place the automatic climb triggers

Only after the grips and both climb landing markers are in place, add two **`o_dev_climb_auto`** objects on **`Instances`**.

| Object | Top-left position | Scale X × Y | Area |
|---|---|---|---|
| `o_dev_climb_auto` (top) | (120, 120) | 4 × 2 | 80 × 40 |
| `o_dev_climb_auto` (bottom) | (120, 200) | 4 × 2 | 80 × 40 |

These use a top-left origin. The upper trigger spans x = 120–200, y = 120–160; the lower one spans x = 120–200, y = 200–240. Each overlaps the nearest grip row and extends onto walkable ground. Leave their default Variables and Creation Code unchanged. Do not use `o_trigger_warp` here.

When the leader walks into a trigger, it calls `climb_start_nearest()` to jump onto the nearest grip. The same kind of trigger, reached while climbing, calls `climb_stop_nearest()` to jump to the nearest climb landing marker. Neither trigger needs a destination room or manually assigned ID.

### 4D — Enable climbing and check the complete room

Now that all the objects exist, enable climbing for this room. In the engine's `o_world` **Create** event, find the existing `global.climbing_enabled` function. By default it requires the climbing claws key item, which the Part 2 game does not give the player. Replace only that function with:

```gml
global.climbing_enabled = function() {
    return room == room_dark_climb
        || item_inventory_contains(item_key_claimbclaws);
};
```

The spelling `item_key_claimbclaws` is the engine's existing constructor. This lets the party climb in Crystal Cliff without a new item, while preserving the original item-based rule elsewhere.

![Complete room_dark_climb after Step 4: twelve cyan grip objects, two pink trigger rectangles, top and bottom climb markers and the three coincident markers at the bottom.](../images/expansion/preview/climb.svg)

Compare the diagram with your Room Editor. At this stage, the blue outline marks the **single, uninterrupted cliff collision block**; each cyan square is one grip instance placed over it. The markers are on the walkable floor, outside the trigger rectangles. The bottom warp still returns to the save cave. The north arch remains closed until Chapter 19.

## Step 5 — Test climbing

Run from GameMaker, or load your save in Glowing Caves.

- [ ] Walking into the lower pink trigger starts climbing; Berto fades out.
- [ ] Use the direction buttons to climb the three columns of grips.
- [ ] At the upper trigger, the leader lands at (160, 100), and Berto returns.
- [ ] Walk back down into the upper trigger, climb down, and return to Glowing Caves.
- [ ] The original left exit and save crystal still work.

If climbing never starts, check the `global.climbing_enabled` function above and the trigger's top-left coordinates. Leave charged jumps, slippery walls and gaps until the complete route works.

### Troubleshooting: error when entering the climb trigger

If the game reports **`Unable to find instance for object index -4`** in `climb_start_nearest` at the line `var target_x = target_block.x;`, the engine has found **no active `o_dev_climb_tile` instance in the current room**. It calls `instance_nearest(..., o_dev_climb_tile)`, which returned `noone` (the value -4); it then tried to read that nonexistent instance's X coordinate.

This is a missing grip-object problem, not a missing warp marker. Confirm that the room is `room_dark_climb` and that Step 4A added the actual objects. Do not fix it by changing `m_id` or by adding extra `o_dev_marker_land` objects.

If the error instead says `climb_stop_nearest error: couldn't find a climb end marker in the current room`, check the **two `o_dev_marker_climb` instances** in Step 4B. That is a different failure: the engine has started climbing but cannot find a marker of type `climb` when ending it.

**Optional diagnostic:** if you cannot tell whether your editor placement worked, open the **Room Creation Code** of `room_dark_climb` (not an object Create event) and temporarily append:

```gml
show_debug_message("Climb tiles: " + string(instance_number(o_dev_climb_tile)));
show_debug_message("Climb markers: " + string(instance_number(o_dev_marker_climb)));
show_debug_message("Climb triggers: " + string(instance_number(o_dev_climb_auto)));
```

Run and enter Crystal Cliff. The GameMaker **Output** panel should show `Climb tiles: 12`, `Climb markers: 2` and `Climb triggers: 2` before you touch a trigger. A count of zero identifies the missing object type. Correct the room placement, then remove the three diagnostic lines. Do not replace the engine's climbing functions just to hide this error.

### Troubleshooting: Berto grabs a grip but cannot climb

!!! warning "Walking works, but climbing does not"
    If Berto enters his climbing pose but cannot move to the next grip, try the same climb with the default leader (Kris). If Kris climbs normally, check Berto's collision mask before changing the room, the slope or the engine.

    In `o_actor_berto`, the Collision Mask must explicitly be `spr_berto_down`, not Same as Sprite or the new slide or climbing sprite. Open `spr_berto_down` and verify the 20 × 40 frame, origin **(10, 39)** and Manual Rectangle mask: **Left 3, Right 17, Top 31, Bottom 38** (15 × 8 pixels). See [Chapter 10 — Step 1](../your-game/berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask).

    A larger mask can overlap two neighbouring grips. The controller's `__find_tile` method uses `instance_place` to identify the current grip; it then excludes that grip from its search for the next one. In a play-test, correcting Berto's mask and origin resolved this exact symptom. There is no need to move the twelve grip objects if Kris already climbs normally.

## How climbing works in the engine

| Object / function | Role |
|---|---|
| `o_dev_climb_tile` | One unscaled grip point |
| `o_dev_climb_auto` | Automatic start or end of a climb |
| `o_dev_climb_interact` | Alternative start by pressing confirm |
| `o_dev_climb_catcher` | Catch and stop a climb at the current location |
| `o_dev_marker_climb` | Feet position on solid ground |
| `climb_start_nearest()` | Jump to the nearest grip |
| `climb_stop_nearest()` | Jump to the nearest climb landing marker |

The controller switches the leader's sprite to `s_climb` and manages movement across grips rather than ordinary walk collision. The current leader must have the climbing animation fields set (the engine's default leader already does). Berto is still a follower in the main route; the optional section below explains how to test him as a leader and give him his own climbing sprites. See `scripts/climb/climb.gml` and `objects/o_dev_climb_controller/Step_0.gml`.


## Step 6 — Make a quick way down

Climbing brings the party to the upper floor. But why make the player climb every time they want to revisit the save crystal? Add a **one-way descent** on the right side of the same cliff. Now the party can climb in the centre on the way up and slide down the right-hand slope on the way back. The slope does not unlock a door or change rooms; it connects the two heights of Crystal Cliff.

After the normal climb works, open **`room_dark_climb`** again. Keep the twelve grips, both pink climb triggers, both climb markers and the bottom warp unchanged.

### 6A — Import the two slope assets

Both PNGs are in the Crystal Cliff ZIP from Step 1. Create these Sprite assets and import the corresponding real-size PNGs.

| PNG / Sprite asset name (without .png) | Frame size | Frames | Origin |
|---|---:|---:|---|
| [`spr_p6_cliff_slide.png`](../images/expansion/spr_p6_cliff_slide.png) | 40 × 120 | 1 | Top Left (0, 0) |
| [`spr_berto_slide.png`](../images/berto/spr_berto_slide.png) | 20 × 40 | 1 | (10, 39) |

Set Berto's animation speed to **0 FPS**: this single sliding pose is displayed while the engine moves him downhill. The engine automatically looks up `spr_berto_slide` through Berto's existing party sprite name. The default leader already has a slide pose. Keep the Collision Mask of `o_actor_berto` set to `spr_berto_down`; do not change it to the new slide sprite.

![Berto’s new one-frame downhill slide pose, enlarged six times.](../images/berto/preview/slide-pose.png){ width="120" }

If you duplicated Berto's walking frame as a temporary slide sprite in an earlier edition, import the new PNG into that existing asset instead of creating a duplicate, and check its origin and speed.

### 6B — Open a lane through the rock

On **`collisions`**, select the existing cliff block at **(20, 140)**. Change its Scale X from **14** to **11**, leaving Scale Y at **4**. Add **one new `o_block`** at **(280, 140)**, Scale X = **1**, Scale Y = **4**.

| Cliff collision | Position (top-left) | Scale X × Y | Width × height |
|---|---|---|---|
| Existing block (resize) | (20, 140) | 11 × 4 | 220 × 80 |
| New right rock block | (280, 140) | 1 × 4 | 20 × 80 |

The gap between the two blocks is **40 pixels wide**, from x = 240 to x = 280. All twelve grips still overlap the left rock block. Keep the four boundary blocks, so there are six ordinary `o_block` instances altogether. Do not leave the original 14 × 4 block beneath the new gap or add collision inside the lane.

### 6C — Place the slope and its trigger

| Layer | Sprite or object | Position (top-left) | Scale X × Y |
|---|---|---|---|
| `walls` | `spr_p6_cliff_slide` (sprite) | (240, 120) | 1 × 1 |
| `Instances` | `o_trigger_slide` (existing object) | (240, 120) | 2 × 6 |

Drag the slope artwork onto **`walls`**, in front of the existing cliff image. It covers the lane across the rock plus the approach and exit. Do not replace the original `spr_p6_cliff`. The arrows show the downward direction.

The trigger's editor sprite is 20 × 20 with a Top Left origin. Scaling it to **2 × 6** makes one continuous **40 × 120** area matching the artwork. Leave its Variables and Creation Code unchanged. Unlike the twelve individual climbing grips, this is **one scaled trigger**, not twelve separate objects. No extra landing marker, warp or cutscene is needed.

![Crystal Cliff after Step 6: central grips and climb triggers unchanged; the right rock is split around a 40-pixel-wide clear slide lane from (240, 120) to (280, 240). The downhill arrow leads onto the lower floor, not to another room.](../images/expansion/preview/cliff-slide.svg)

### 6D — Test the descent

1. Enter Crystal Cliff from Glowing Caves and climb the middle route as before.
2. From the upper landing at (160, 100), walk right toward x = 260, then down into the golden-arrow slope.
3. The engine should switch the party to their slide poses, push them down and restore normal walking beyond the bottom of the trigger, on the lower floor near y = 240. The exact feet position depends on the actor's collision mask and movement.
4. Walk left toward the original bottom exit and return to the crystal. Try entering the slope from below: you should be pushed back down instead of reaching the upper floor. Use the central grips to climb again.
5. Verify the rock on both sides of the slope still blocks normal walking, and that climbing normally in the middle still works in either direction.

If the party gets stuck, check the two cliff blocks' sizes, the trigger's 2 × 6 scale and the unobstructed lower floor. If Berto turns into another character, check the exact `spr_berto_slide` name. In the next chapter, returning from the Corridor of Lights to the upper floor gives this descent an everyday use.

**How it works:** `o_trigger_slide` temporarily overrides the actor's walking sprite with `s_slide`, disables ordinary vertical input by default, and moves the leader down by `global.slide_speed` each Step while the trigger is active. Its exit event restores normal movement. Followers also use their own slide poses. Because this is automatic movement, keep the whole descent and landing clear of solid objects.

!!! success "Checkpoint — Chapter 18"
    Walk from Glowing Caves to Crystal Cliff, climb up and down with the default leader, then use the new slope to descend and return to the crystal. Check spawn, numbered warp marker and climb marker separately. Save a checkpoint before adding hazards.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Optional — What if Berto is the leader?

The rooms, grips, triggers and climb markers you built work with **any party leader**. The climbing controller uses `get_leader()`, which returns the actor corresponding to the first name in `global.party_names`. When Berto is a follower, he fades out during the climb and reappears at the exit; he does not climb beside the leader.

Berto can climb as the player character instead. There is one visual catch: `o_actor_berto` inherits its climbing sprite fields from `o_actor`, which initializes them with Kris's climbing sprites. Until you override those fields, Berto may appear to turn into Kris while climbing.

### Test Berto as the leader

1. Use an unused test save, or make a backup before changing the party.
2. Enter Crystal Cliff (`room_dark_climb`) and stand on the floor away from both automatic climb triggers.
3. Open **Party Select** (++tab++ + ++p++). Make sure Berto is already in the active party. Remove Kris and any other members until **Berto is the only remaining character**; never remove the last party member. Close the selector. Berto now occupies the leader position.
4. Walk into the lower trigger and ascend the wall. Check that the controls, jump onto the grips, top landing and descent work. If you see Kris's poses, that is the inherited sprite fallback, not a problem with the room.

Do not change the main game's story or save this temporary test over your progress. Reload your normal save afterwards. To make a custom game's protagonist Berto from the beginning, see [Party members — the default party](../reference/party-member.md); changing the first member in a chapter's `PARTY_NAMES` default affects new saves, not existing ones. The original Beyond the Door story still assumes Kris meets Berto later.

### Give Berto his own climbing appearance

Open the **Create** event of `o_actor_berto`, which you made in [Chapter 11](../your-game/berto-party-member.md). The climbing fields belong to the actor instance, **not** the battle-sprite struct or the `party_m_berto` constructor. Keep `event_inherited()`, `name = "berto"`, `is_party = true` and any other custom setup.

<!-- example-zip: berto-climbing -->

[Download Berto's climbing sprites (ZIP)](../downloads/berto-climbing.zip){ .md-button .md-button--primary }

The ZIP contains ten transparent, real-size horizontal PNG strips, with **27 frames in total**. These original animations use Berto's green hair, jacket, backpack and boots. They replace the inherited climbing artwork only; keep his existing walking, ball and battle sprites.

![Berto's ten new climbing animations, showing every frame at four times the native pixel size.](../images/berto/preview/climbing-poses.png)

*From top to bottom: moving on the wall, three charge directions, three jump directions, two landing directions, and slipping.*

#### Import the ten strips

1. Extract the ZIP. In the Asset Browser, create a separate **Sprite** for each row of the table. Use the Sprite asset name exactly as written (without `_stripN.png`).
2. Open each Sprite and click **Import**. Select the matching PNG. GameMaker recognizes the `_stripN` suffix and splits the horizontal strip into N frames. Check the frame count and individual frame size; do not resize the image.
3. In the Sprite Editor, choose **Custom** origin, type the X and Y coordinates in the table, and set the animation speed in **frames per second** (not frames per game frame). The charge and landing sprites use 0 FPS because the controller selects or holds their frames.
4. Leave the Collision Mask of **`o_actor_berto`** set to `spr_berto_down` as in Chapter 11. These new sprites are for drawing Berto, not for replacing his overworld collision mask.

| GameMaker Sprite asset | PNG to import | Frame size | Frames | FPS | Origin (X, Y) |
|---|---|---:|---:|---:|---|
| `spr_berto_climb` | [PNG strip](../images/berto/spr_berto_climb_strip4.png) | 29 × 42 | 4 | 4 | (15, 25) |
| `spr_berto_climb_charge` | [PNG strip](../images/berto/spr_berto_climb_charge_strip3.png) | 26 × 40 | 3 | 0 | (14, 22) |
| `spr_berto_climb_charge_left` | [PNG strip](../images/berto/spr_berto_climb_charge_left_strip3.png) | 25 × 40 | 3 | 0 | (14, 22) |
| `spr_berto_climb_charge_right` | [PNG strip](../images/berto/spr_berto_climb_charge_right_strip3.png) | 25 × 40 | 3 | 0 | (14, 22) |
| `spr_berto_climb_jump_left` | [PNG strip](../images/berto/spr_berto_climb_jump_left_strip2.png) | 30 × 39 | 2 | 8 | (16, 23) |
| `spr_berto_climb_jump_right` | [PNG strip](../images/berto/spr_berto_climb_jump_right_strip2.png) | 30 × 39 | 2 | 8 | (14, 23) |
| `spr_berto_climb_jump_up` | [PNG strip](../images/berto/spr_berto_climb_jump_up_strip3.png) | 26 × 41 | 3 | 8 | (14, 23) |
| `spr_berto_climb_land_left` | [PNG strip](../images/berto/spr_berto_climb_land_left_strip2.png) | 30 × 39 | 2 | 0 | (14, 23) |
| `spr_berto_climb_land_right` | [PNG strip](../images/berto/spr_berto_climb_land_right_strip2.png) | 30 × 39 | 2 | 0 | (14, 23) |
| `spr_berto_climb_slip_fall` | [PNG strip](../images/berto/spr_berto_climb_slip_fall_strip3.png) | 26 × 44 | 3 | 6 | (13, 24) |

!!! important "The origin is not Bottom Centre"
    Unlike Berto's walking sprite, these climbing sprites are drawn around the contact point on the wall. The controller places the leader at the grip position (with a two-pixel vertical offset). Use the **custom origin from each row**, even when two frames look similar; otherwise Berto can appear to jump sideways or vertically when changing states. Do not change the grip positions to compensate for an incorrect sprite origin.

#### Connect the sprites to Berto

**Only after all ten new Sprite assets exist**, append these assignments to the Create event of `o_actor_berto`. If you previously used the walking sprite as a temporary substitute, replace those ten assignments rather than keeping both sets:

```gml
// o_actor_berto — Create (after the inherited event and actor setup)
s_climb              = spr_berto_climb;
s_climb_charge       = spr_berto_climb_charge;
s_climb_charge_left  = spr_berto_climb_charge_left;
s_climb_charge_right = spr_berto_climb_charge_right;
s_climb_jump_left    = spr_berto_climb_jump_left;
s_climb_jump_right   = spr_berto_climb_jump_right;
s_climb_jump_up      = spr_berto_climb_jump_up;
s_climb_land_left    = spr_berto_climb_land_left;
s_climb_land_right   = spr_berto_climb_land_right;
s_climb_slip_fall    = spr_berto_climb_slip_fall;
```

Use the previously supplied [Berto ball sprite in Chapter 9](../your-game/the-fall.md#a-custom-protagonist-optional) for the jump onto and off the wall, if you have not imported it yet. The engine loads `s_ball` through the party's existing `s_name = "berto"` mapping.

**Test:** replay the ascent and descent with Berto as leader, including charge and directional jump when there is a safe destination. Check that the correct animation remains in use, that his contact point stays aligned with a grip, and that he returns to ordinary walking on both floors. No changes to the twelve grips, the two triggers or the two climb landing markers are required.

The actor fields and sprite settings were checked against the engine source; the PNGs were checked for frame dimensions, count and transparent borders. The new animations have not yet been play-tested in GameMaker.

## Next

[Hazards, chases, and dodging →](hazards-and-chases.md): open the upper arch and let another mushroom patrol a dangerous cave.
