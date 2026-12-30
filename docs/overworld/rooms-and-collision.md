# Reference: rooms and collision

[The sanctuary](your-first-room.md) builds a room step by step. This page has the details behind each object it uses, for when you need them.

A tlDR room is a normal GameMaker room with a handful of conventions layered on top. This reference page covers the objects every room needs, how the layers are meant to be stacked, how walls work, and how to move the player between rooms.

## The two objects every room needs

Drop these into any new room and it will boot:

| Object | Why |
|---|---|
| **`o_dev_world`** | The controller. It calls `world_switch(world)` on creation, which sets `global.world` and converts party equipment accordingly. Place it in each room to select that room’s world; the global game setup belongs to `o_world`. |
| **`o_dev_playermarker`** | Where the party spawns. It creates the leader with `party_leader_create(...)` and then every other member behind them, and automatically points the camera at the leader. |

`o_dev_world` has one Variable Definition worth knowing: **`world`**, which is `WORLD_TYPE.DARK` by default. Set it to `WORLD_TYPE.LIGHT` for Light World rooms — party sprites and equipment switch accordingly (`scripts/party_scripts/party_scripts.gml:268`).

!!! danger "Do not place `o_camera`"
    The engine creates the camera itself; a second one turns the screen black. See [The sanctuary](your-first-room.md#step-1-the-two-essential-objects).

!!! tip "Start from an example room"
    `room_ex_city`, `room_ex_church` and `room_ex_dforest` are the engine's own rooms and they are the real documentation. Duplicating one and gutting it is usually faster than building from an empty room.

## Layer layout

Rooms are organised by depth, and the engine's own rooms follow a consistent order. This is `room_ex_city`, top to bottom:

| Depth | Layer | Kind | Contents |
|---:|---|---|---|
| `-4000` | `t_foreground` | tiles | tiles drawn **over** the player — awnings, treetops, foreground clutter |
| `0` | `collisions` | instances | `o_block` and `o_block_diag` — the walls |
| `200` | `decor` | instances | props that do not block |
| `300` | `Instances` | instances | NPCs, triggers, the player marker, `o_dev_world` |
| `400` | `area` | folder | grouping only |
| `500` | `t_buildingstop` | tiles | |
| `600` | `t_buildings` | tiles | |
| `700` | `t_grounddecor` | tiles | |
| `800` | `t_roaddecor` | tiles | |
| `1000` | `t_road` | tiles | |
| `1200` | `Background` | background | flat colour behind everything |

Remember: **in GameMaker, a larger depth is further back.** The foreground tile layer is at `-4000` precisely so it draws in front of the party.

You do not have to match these numbers. For the layers behind the party only the **order** matters, because the party, NPCs and signs set their own depth every step, `-2000 - y` (`objects/o_actor/Step_2.gml:1`, `objects/o_ow_depthobj/Step_2.gml:1`), which puts them in front of every layer above `-2000`. A layer that must cover them, like the foreground, needs a depth typed below `-2000`; the engine uses `-4000`.

## Walls

Collision is instance-based, not tile-based. Two objects do the work:

| Object | Shape |
|---|---|
| **`o_block`** | Axis-aligned rectangles. The workhorse. |
| **`o_block_diag`** | Diagonals — slopes the player slides along. |

Place them on the `collisions` layer, stretch them over whatever should be solid, and that is it. They are invisible at runtime.

### The `collide` flag

`o_block` has exactly one variable, set in its Create event:

```gml
// objects/o_block/Create_0.gml
collide = true
```

The player's movement code checks it on every instance it touches (`objects/o_actor/Step_0.gml:182`), which means **you can turn a wall off at runtime**:

```gml
// a door that opens
with (my_door_block)
    collide = false;
```

This is much simpler than destroying and recreating instances, and it keeps the wall in the room editor where you can see it.

### How movement resolves collisions

Worth knowing, because it explains some behaviour that otherwise looks like a bug. The player moves in sub-pixel steps and tests each axis independently (`objects/o_actor/Step_0.gml:176` and `:196`). Horizontal first, then vertical. That is why you slide along a wall instead of sticking to it when you push into it diagonally.

Diagonal blocks get a second pass (`:231`) that also checks whether a regular `o_block` is interfering, so a diagonal that meets a straight wall behaves sensibly at the join.

!!! warning "Blocks are not for the battle arena"
    The soul inside a battle collides with `o_enc_box_solid`, not `o_block`. They are separate systems — see [The arena](../battle-system/the-arena.md).

## Moving between rooms

### The simple way

Anywhere you can run code:

```gml
room_goto(room_my_next_area);
```

Fine for prototyping, but the party will spawn at that room's `o_dev_playermarker`, which is rarely where you want them to arrive. A room with no player marker creates nobody at all (`objects/o_dev_playermarker/Other_4.gml:1-4`).

### The proper way: warp triggers

Use **`o_trigger_warp`**. It fades out, changes room, and then places the leader at a **landing marker** with a chosen facing direction (`objects/o_trigger_warp/Alarm_0.gml`):

```gml
party_leader_warp(MARKER_LAND, target_marker, exit_direction ?? savedir);
```

So the recipe for a doorway is:

1. Put an **`o_dev_marker_land`** in the destination room where the player should appear, and give it an `m_id`.
2. Put an **`o_trigger_warp`** in the source room over the doorway.
3. Fill in its Variable Definitions: the target room, the target marker's `m_id`, and the facing direction on arrival.
4. Stretch it (see below).

Give landing markers distinct IDs within each destination room. For two doors into the same room, use two separate landing markers, for example `m_id = 0` and `m_id = 1`, and set the incoming warps to those IDs. The reverse route needs its own warp and destination marker. See the [two-door diagram](../your-game/the-first-fight.md#step-1-the-third-cave-and-the-way-in).

`MARKER_LAND` is just the string `"land"` (`scripts/macro_markers/macro_markers.gml:4`) — markers are grouped by kind, and landing spots are one kind.

## Beyond the Door transition checklist

![Complete route through all story rooms and the optional sanctuary](../images/overworld/preview/beyond-the-door-world.svg)

This table describes the finished game, including Chapters 18–24 and the optional Chapter 32. During earlier chapters, later doors do not exist yet. For custom artwork, measure the actual door position and keep the marker outside its trigger. All entries use `o_trigger_warp` on Instances unless explicitly stated.

| Ch. | Source room | Warp position / scale | Destination room | `target_marker` | Landing position | Direction |
|---:|---|---|---|---:|---|---|
| 8 | bedroom | (140, 60), 2×1 | living_room | 0 | (60, 100) | DOWN |
| 8 | living_room | (40, 60), 2×1 | bedroom | 0 | (160, 100) | DOWN |
| 12 | dark_arrival | (140, 60), 2×1 | dark_meeting | 0 | (60, 100) | DOWN |
| 12 | dark_meeting | (40, 60), 2×1 | dark_arrival | 0 | (160, 100) | DOWN |
| 15 | dark_meeting | (250, 60), 2×1 | dark_glowcave | 0 | (50, 100) | DOWN |
| 15 | dark_glowcave | (30, 60), 2×1 | dark_meeting | 1 | (270, 100) | DOWN |
| 16 | dark_glowcave | (250, 60), 2×1 | dark_rest | 0 | (50, 100) | DOWN |
| 16 | dark_rest | (30, 60), 2×1 | dark_glowcave | 1 | (280, 100) | DOWN |
| 18 | dark_rest | (250, 60), 2×1 | dark_climb | 0 | (160, 260) | UP |
| 18 | dark_climb | (140, 280), 2×1 | dark_rest | 1 | (270, 100) | DOWN |
| 19 | dark_climb | (140, 60), 2×1 | dark_crossing | 0 | (60, 100) | DOWN |
| 19 | dark_crossing | (40, 60), 2×1 | dark_climb | 1 | (160, 100) | DOWN |
| 20 | dark_crossing | (250, 60), 2×1 | dark_gate | 0 | (60, 100) | DOWN |
| 20 | dark_gate | (40, 60), 2×1 | dark_crossing | 1 | (270, 100) | DOWN |
| 24 | dark_gate | (250, 190), 2×1 | light_bakery | 0 | (276, 100) | DOWN |
| 24 | light_bakery | (256, 60), 2×1 | living_room | 1 | (280, 100) | DOWN |
| 32 | dark_rest | (140, 200), 2×1 | sanctuary | 0 | (560, 270) | LEFT |
| 32 | sanctuary | (580, 240), 1×3 | dark_rest | 2 | (160, 180) | UP |

Room names in the table omit the shared `room_` prefix only to fit the screen. Enter the complete asset names in GameMaker. Directions are values of `DIR`, e.g. `DIR.DOWN`. Each destination needs one distinct `o_dev_marker_land` with `m_id` equal to the target number. Do not confuse it with the player or climb marker.

Other transitions use different mechanisms:

| Ch. | Entrance | Destination | How the landing works |
|---:|---|---|---|
| 9 | Living Room front door interaction | Arrival | Cutscene changes room; player marker (160, 150); fall scene plays once. |
| 20 | Glowing Caves shortcut at (240, 190) | Forgotten Gate | Shortcut menu after gate unlocked; player marker (60, 100), not a numbered warp. |
| 20 | Forgotten Gate shortcut at (270, 80) | Glowing Caves | Shortcut menu; player marker (50, 100). |
| 31 | Mira at (200, 120) in Glowing Caves | engine shop room | `shop_start()` opens `room_shop`, not a new exploration room. |
| 31 | EXIT from the cafe | Glowing Caves | `return_marker_id = 3`, landing (200, 150). |

For room-by-room placement plans, follow the chapter that introduces the room. Keep a separate player marker for Room Select and normal room initialization.

## Triggers

`o_trigger` runs your code when the player walks into it. It is the general-purpose "something happens here" object. Put the code in the instance's **Instance Creation Code**:

```gml
trigger_code = function() {
    cutscene_create();
    cutscene_dialogue("* (The floor creaks.)");
    cutscene_play();
}

trigger_exit_code = function() {
    triggered = false;      // re-arm when the player leaves
}
```

Three things about triggers cause almost all the confusion, and none of them are about the code.

### 1. Stretch the instance

`spr_trigger` is **20×20 pixels** with its origin at the top-left corner, and `o_trigger` is invisible at runtime. A default-sized trigger is a tiny invisible square the player walks straight past.

The engine's own triggers are all stretched. In `room_ex_church`:

| Instance | scaleX | scaleY | Actual size |
|---|---|---|---|
| `inst_64FAB75A` | 7.0 | 2.0 | 140 × 40 |
| `inst_2B13ACD5` | 7.0 | 2.0 | 140 × 40 |
| `inst_2838B310` | 5.0 | 2.0 | 100 × 40 |

Drag the instance handles in the room editor until it covers the whole passage.

### 2. `o_trigger` fires once

The entry event sets `triggered = true` and **nothing in the engine sets it back**. The exit event only touches `trigger_exit` (`objects/o_trigger/Other_11.gml`). If you want it to fire again, reset it yourself in `trigger_exit_code`, as in the snippet above — this is the engine's own idiom (`rooms/room_ex_church/InstanceCreationCode_inst_2B13ACD5.gml:13`).

One-shot is often what you want, though. A trigger that starts a boss fight should not restart it when the player walks back.

### 3. The player must be in control

With `controlled_activation = true` (the default), the trigger only fires when `get_leader()._checkmove()` is true (`objects/o_trigger/Step_0.gml:4`). That function requires `moveable_console`, `moveable_dialogue`, `moveable_battle` and several others to all be true (`objects/o_actor/Create_0.gml:213`).

In practice: **while you are holding ++tab++ for the console, no trigger fires.** If you want a trigger that works regardless — room edges, for instance — set `controlled_activation = false` in the Creation Code.

!!! tip "30-second diagnosis"
    Put `show_debug_message(">>> TRIGGER FIRED")` as the first line of `trigger_code`. If it never prints in the Output window while you walk over it, the problem is collision (1) or control (3), not your code.

## Common problems

| Symptom | Cause |
|---|---|
| The room is black and nothing responds | no `o_dev_world` in the room |
| The screen is pitch black even with `o_dev_world` | you placed an `o_camera` in the room — delete it (`o_camera` is a global singleton) |
| The party never appears | no `o_dev_playermarker` |
| The player walks through a wall | a collision instance is missing, its mask or scale does not cover the wall, or `collide` was set to `false` (the layer name itself does not control collision) |
| A trigger never fires | the instance is still 20×20 — stretch it |
| A trigger fires once and never again | expected; reset `triggered` in `trigger_exit_code` |
| No trigger fires while you are testing | you are holding ++tab++ (the console) |
| Foreground tiles draw behind the player | depth is positive; foreground needs a negative depth |
| Warping lands the party in the wrong spot | the destination has no `o_dev_marker_land` with the `m_id` you referenced |
