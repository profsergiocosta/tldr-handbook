# Climbing and traversal

!!! info "Before you begin"
    Optional extension: complete Part 2 and keep a backup. Start from the save cave, not a different project. Import the cliff artwork before placing its room assets.

Part 3 continues **Beyond the Door**, the game you built in Part 2. We will extend its Dark World rather than start a new test project:

![The route for Part 3, with Crystal Cliff highlighted. This chapter opens the passage from Glowing Caves; the dashed connections are built in later chapters.](../images/expansion/preview/climbing-route.svg)

*In this chapter, connect Glowing Caves to Crystal Cliff and learn how to climb. Later chapters extend the route.*

!!! note "Testing scope"
    Keep your working Part 2 project and make a backup. The original rooms, Berto, Lumo, inventory, and save system stay in place. These optional chapters are checked against the engine source, but the new room layouts have not yet been play-tested in GameMaker. Use each test before moving on. If you followed the export chapter, the console remains available when running from the editor (see [Step 6](../your-game/game-over-and-export.md#step-6-the-console-only-while-you-build)).

## Step 1 — Import the Crystal Cliff artwork

[Download the Crystal Cliff sprites (ZIP)](../downloads/expansion-climbing.zip){ .md-button .md-button--primary }

| PNG / GameMaker sprite name (without .png) | Size | Origin |
|---|---:|---|
| [`spr_p6_rest_arch.png`](../images/expansion/spr_p6_rest_arch.png) | 40 × 40 | Top Left |
| [`spr_p6_cliff.png`](../images/expansion/spr_p6_cliff.png) | 280 × 80 | Top Left |
| [`spr_p6_bottom_exit.png`](../images/expansion/spr_p6_bottom_exit.png) | 40 × 20 | Top Left |
| [`spr_dark_wall.png`](../images/dark-world/spr_dark_wall.png) | 320 × 60 | Top Left (reuse) |
| [`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) | 20 × 20 | Top Left (reuse) |

Extract the ZIP. Create the three new Sprite assets and use **Import** in the Sprite Editor. Do not enlarge the files and do not import a sprite again if you already have it. All three new sprites are static artwork, placed on an asset layer, not solid objects.

## Step 2 — Build the new room

Create → Room, name **`room_dark_climb`**, width **320**, height **320**, grid **20 × 20**. Name and order the four layers just as in [the bedroom](../your-game/the-bedroom.md#step-1-an-empty-light-world-room): `collisions`, `Instances`, `walls`, `Background` (top to bottom). The room is taller than the usual 240-pixel camera, so the camera follows the climb. When a position is not on the 20-pixel grid, turn off snapping or type its exact X and Y in the Inspector. Use the same rule in the following rooms.

![Crystal Cliff editor plan, showing the cliff across the entire room, two automatic triggers, twelve climb tiles and two landing positions.](../images/expansion/preview/climb.svg)

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Horizontal Tile and Vertical Tile |
| walls | `spr_dark_wall` | (0, 0) | Scale 1 × 1 |
| walls | `spr_p6_cliff` | (20, 140) | Scale 1 × 1 |
| walls | `spr_p6_bottom_exit` | (140, 300) | Scale 1 × 1 |
| Instances | `o_dev_world` | (0, 0) | `WORLD_TYPE.DARK` |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_playermarker` | (160, 260) | Default |
| Instances | `o_dev_marker_land` | (160, 260) | `m_id = 0` |

Place five `o_block` instances on **collisions** (positions are top-left; scales are multipliers of the 20 × 20 block):

| Block | Position | Scale X × Y |
|---|---|---|
| Back | (0, 0) | 16 × 3 |
| Left | (0, 0) | 1 × 16 |
| Right | (300, 0) | 1 × 16 |
| Bottom | (0, 300) | 16 × 1 |
| Cliff | (20, 140) | 14 × 4 |

The bottom exit is artwork above the bottom boundary; the warp will be on the walkable row above it. The cliff's collision prevents walking straight through the rock. Leave the top arch closed until the next chapter.

## Step 3 — Open the passage from Glowing Caves

Open the existing `room_dark_rest`. **Do not move** the save crystal, the left warp, or the marker below the left tunnel. On `walls`, place `spr_p6_rest_arch` at (250, 20), over the right side of the back wall.

![The existing rest room with the original crystal and left return, plus the new right arch, warp and landing marker.](../images/expansion/preview/rest-extension.svg)

On **Instances**, add the following. Double-click each warp and set its Variables; leave the sounds empty as before.

| Room | `o_trigger_warp` position | Scale | `target_room` | `target_marker` | `exit_direction` |
|---|---|---|---|---:|---|
| `room_dark_rest` | (250, 60) | 2 × 1 | `room_dark_climb` | 0 | `DIR.UP` |
| `room_dark_climb` | (140, 280) | 2 × 1 | `room_dark_rest` | 1 | `DIR.DOWN` |

The destination markers are already ID 0 at (160, 260) in Crystal Cliff, and **new ID 1 at (270, 100)** in the rest room. Add that new `o_dev_marker_land` now. The engine searches for the ID in the destination room, not the room you are leaving.

**Test:** walk through the right arch from the rest room. You arrive below the cliff. Walk down to return to the rest room's right arch. Walking north into the rock should not yet work.

## Step 4 — Make the rock climbable

First enable climbing for this room. In the engine's `o_world` **Create** event, find the existing `global.climbing_enabled` function. By default it requires the climbing claws key item, which the Part 2 game does not give the player. Replace only that function with:

```gml
global.climbing_enabled = function() {
    return room == room_dark_climb
        || item_inventory_contains(item_key_claimbclaws);
};
```

The spelling `item_key_claimbclaws` is the engine's existing constructor. This lets the party climb in Crystal Cliff without a new item, while preserving the original item-based rule elsewhere.


![Climb tiles are grip points; automatic triggers start and finish climbing at each end.](../images/overworld/preview/climbing-wall-layout.svg)

On **collisions** place twelve unscaled `o_dev_climb_tile` instances. Their origin is at the centre, so turn off **Snap to Grid** (or enter precise X and Y values in the instance Inspector):

| Row | X positions | Y |
|---|---|---:|
| Top | 140, 160, 180 | 150 |
| 2 | 140, 160, 180 | 170 |
| 3 | 140, 160, 180 | 190 |
| Bottom | 140, 160, 180 | 210 |

These are individual grip points, not a stretched rectangle. They line up with the turquoise grips in the drawing.

On **Instances**, add two `o_dev_climb_auto` and two `o_dev_marker_climb`:

| Object | Position | Scale |
|---|---|---|
| `o_dev_climb_auto` (top) | (120, 120) | 4 × 2 |
| `o_dev_climb_auto` (bottom) | (120, 200) | 4 × 2 |
| `o_dev_marker_climb` (top) | (160, 100) | 1 × 1 |
| `o_dev_marker_climb` (bottom) | (160, 260) | 1 × 1 |

The triggers overlap the outer grip rows and stand partly on walkable ground. When walking into one, the leader jumps to the nearest grip. When climbing into the other, the leader jumps to the nearest **climb** marker. The marker at (160, 260) shares a position with the ordinary player and land markers but is a separate instance. The trigger instances themselves need no GML.

!!! tip "Three different markers"
    A player marker starts the room. A numbered land marker is the destination of a warp. A climb marker is the feet position after **climbing**, selected by distance, not by `m_id`. Do not replace one with another.

## Step 5 — Test the traversal

Run from GameMaker, or load your save in Glowing Caves.

- [ ] Walking into the lower pink trigger starts climbing; Berto fades out.
- [ ] Use the direction buttons to climb the three columns of grips.
- [ ] At the upper trigger, the leader lands at (160, 100), and Berto returns.
- [ ] Walk back down into the upper trigger, climb down, and return to Glowing Caves.
- [ ] The original left exit and save crystal still work.

If climbing never starts, check the `global.climbing_enabled` function above and the trigger's top-left coordinates. Leave charged jumps, slippery walls and gaps until the complete route works.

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

The controller switches the leader's sprite to `s_climb` and manages movement across grips rather than ordinary walk collision. The current leader must have the climbing animation fields set (the engine's default leader already does). If you later replace that leader with your own character, supply its climb, charge, jump and landing sprites too; Berto is still a follower here. See `scripts/climb/climb.gml` and `objects/o_dev_climb_controller/Step_0.gml`.


!!! success "Checkpoint — Chapter 18"
    Walk from Glowing Caves to Crystal Cliff, climb up and down with the default leader and return to the crystal. Check spawn, numbered warp marker and climb marker separately. Save a checkpoint before adding hazards.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Hazards, chases, and dodging →](hazards-and-chases.md): open the upper arch and let another mushroom patrol a dangerous cave.
