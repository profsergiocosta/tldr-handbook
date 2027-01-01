# Reference: tiles and tilesets

Tiles are plain GameMaker tiles — the engine adds no custom tile system. What it does add is a set of conventions about how many layers you use and what depth each one sits at, and those conventions are worth following because collision, depth sorting and the foreground effect all assume them.

## The grid

Every tileset in the project uses **20 × 20 pixel** tiles:

| Tileset | Used by |
|---|---|
| `tile_ex_ow_city`, `_edges`, `_path`, `_road`, `_street` | the city example |
| `tile_ex_church`, `_library`, `_secondary` | the church example |
| `tile_ex_dforest`, `_battle` | the dark forest example |
| `tile_ow_battle` | battle backdrops |
| `tile_dev_climb` | the climbing sections |

20×20 is not arbitrary: the game view is 320 × 240, so a screen is exactly 16 × 12 tiles. Designing rooms in multiples of a screen keeps camera transitions clean.

!!! note "World art is drawn at 1×"
    The world is a **320 × 240** view (`GAME_W` / `GAME_H` in `scripts/game_info/game_info.gml`) scaled up to the window, so tiles and sprites are authored at their on-screen pixel size: a tile is 20 × 20, Kris is 19 × 38. Only the interface (Draw GUI) works on a **640 × 480** canvas (`GAME_W_GUI` / `GAME_H_GUI`), twice the size. Match the existing tilesets — 20 × 20 tiles, no extra scaling.

## Layer conventions

The layers of `room_ex_city`, with their depths, are in [Rooms and collision](rooms-and-collision.md#layer-layout).

The naming is a convention too: tile layers are prefixed `t_`, which makes them easy to pick out in the layer panel once a room has fifteen of them.

### Reading the layer order

**Larger depth is further back.** The background is at `1200`, the road at `1000`, buildings in front of that, and the foreground at `-4000` so it covers everything including the party.

**Collisions sit at depth 0**, between the foreground and the props. The depth of that layer does not affect collision — `o_block` is found by object, not by layer — but keeping it at 0 in every room means you can copy instances between rooms without them jumping in front of your buildings.

**Instances at 300** does not decide where the party and NPCs are drawn. They set their own depth every step, `-2000 - y` (`objects/o_actor/Step_2.gml:1`, `objects/o_ow_depthobj/Step_2.gml:1`), so they are in front of every tile layer except the foreground. Anything they should walk *behind* goes on the foreground layer, or becomes a depth-sorted object (below).

## Painting efficiently

Choose a Tiles layer in the Room Editor to reveal the layer-specific painting tools. Use **Rectangle** for large rectangular regions, **Line** for rows and columns, and **Pencil** for individual details. Select multiple tiles in the palette to paint with a composite brush.

Chapter 21B’s sanctuary lesson has an [illustrated guide to the painting tools](your-first-room.md#paint-many-tiles-at-once), including how to fill a 312-tile floor in one mouse drag. The [GameMaker manual](https://manual.gamemaker.io/lts/en/The_Asset_Editors/Room_Properties/Layer_Properties.htm) explains the full toolbox.

## Building a room

A practical order that avoids rework. ([The sanctuary](your-first-room.md) places `o_dev_world` and the player marker first, so that you can walk around from the start; either order works.)

1. **Background layer** — a flat colour close to your final palette. It shows through every gap you have not filled yet, so a sensible colour makes the room readable while you work.
2. **Ground tiles** (`t_road`, `t_grounddecor`) — the walkable surface.
3. **Structures** (`t_buildings`, `t_buildingstop`) — split into two layers so the tops of buildings can overlap the bottoms of the ones behind.
4. **Collisions** — only now. Stretch `o_block` over everything solid. Do this after the art so you can see what you are blocking.
5. **Instances** — NPCs, signs, triggers, `o_dev_world`, `o_dev_playermarker`. **Not** `o_camera` ([why](your-first-room.md#step-1-the-two-essential-objects)).
6. **Foreground** (`t_foreground`) — awnings, treetops, anything the player should walk behind.

!!! tip "Collision does not follow tiles"
    Painting a wall tile does not create a wall. Every solid surface needs an `o_block` instance over it. This feels redundant at first and pays off immediately: you can make a wall passable at runtime by flipping `collide` on one instance, without touching the art.

## Depth-sorted props

For an object that the player should walk both in front of and behind — a lamp post, a pillar, a bush — do not use a tile. Use an object parented to **`o_ow_depthobj`**, which the engine sorts by its `y` position. `o_ow_interactable` already inherits from it, so any sign or NPC is depth-sorted for free.

`o_ow_depthobj` also carries a couple of extras you may want:

```gml
shake = 0                 // offset for shake effects
can_reflect = false       // whether the object draws a mirrored reflection
reflection_code = ...     // how it draws that reflection
s_lightalpha = 0          // lighting integration
```

## Parallax

`o_ow_parallax` moves a layer against the camera to fake distance. Useful for skylines and far backgrounds. `o_ex_infinity_parallaxer` in the examples shows a looping variant.

Parallax is a background layer job, not a tile layer job — put it behind everything, at a depth greater than your furthest tile layer.

## Common problems

| Symptom | Cause |
|---|---|
| The player walks in front of a roof or treetop that should cover them | every layer with a depth above `-2000` is behind the party (they are at `-2000 - y`); put that part on the foreground layer, with a depth typed below `-2000`, or make it a depth-sorted object |
| Foreground tiles draw behind the player | the layer has a positive depth — foreground needs a negative one |
| The player walks through a painted wall | tiles are not solid; add `o_block` |
| Tiles have hairline gaps when the camera moves | the camera is at a fractional position, or the room size is not a multiple of the tile size |
| A prop always draws in front of the player | it is not parented to `o_ow_depthobj` |
| A new tileset looks blurry or doubled | tiles not 20 × 20, or the sprite was scaled when imported — match the existing tilesets |
