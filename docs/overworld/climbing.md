# Climbing and traversal

!!! note "Optional chapter"
    This chapter is part of *More of the world*: mechanics you can add once the game has rooms, dialogue and a fight. Nothing in Parts 1 to 5 depends on it. I checked its object, variable and function names against the engine source (tlDR Engine, November 2026), but I have not built this section in GameMaker; if a step does not behave as written, treat it as a bug in this chapter.

A climbing section is a change of movement rules: the player can move along a vertical surface instead of a walkable floor. In DELTARUNE, these sections let the leader climb while followers wait below. tlDR Engine includes a dedicated, physics-based **Climbing System** (`scripts/climb/climb.gml`, `objects/o_dev_climb_controller/`) that handles vertical movement, wall hopping, falling physics, and smooth entry/exit transitions.

This chapter explains how the climbing system works, followed by a step-by-step tutorial to build a complete vertical climbing section from scratch.

---

## How climbing works in the engine

When the player enters climbing mode, the engine shifts movement rules from top-down walking to a 2D wall-grid:

1. **Leader transitions:** The party leader switches to their climbing sprite (`s_climb`, e.g. `spr_kris_climb`) and faces upward.
2. **Followers fade out:** Other party members smoothly fade out (`party_fade_out()`) so they do not clutter the vertical climb.
3. **Wall grid navigation:** The leader moves freely across instances of `o_dev_climb_tile`. If the player reaches an edge, they can leap across gaps to nearby climb tiles.
4. **Summit exit:** Touching an automatic trigger (`o_dev_climb_auto`) while climbing, or calling `climb_stop_nearest()`, makes the leader jump onto the nearby landing marker (`o_dev_marker_climb`), reassembles the party, and restores normal walking.

---

## The five climbing objects

| Object | Layer | Purpose |
|---|---|---|
| **`o_dev_climb_tile`** | `collisions` (depth 0) | Defines an individual grip point. Place a grid of unscaled tiles. |
| **`o_dev_climb_auto`** | `Instances` (depth 300) | A trigger that starts climbing when walking, or exits to the nearest landing marker when climbing. |
| **`o_dev_climb_interact`** | `Instances` (depth 300) | An interactable trigger requiring the player to press **[CONFIRM]** to start climbing. |
| **`o_dev_climb_catcher`** | `Instances` (depth 300) | Stops climbing at the current location; useful as a catch zone at the bottom, not a marker-directed summit exit. |
| **`o_dev_marker_climb`** | `Instances` (depth 300) | The exact spot where the player lands on solid ground after finishing a climb. |

---

## Tutorial: Your first climbing wall in 5 steps

Let's build a 200-pixel vertical wall climb with a floor entry trigger, climbable grip tiles, a gap to leap over, and a summit landing where Susie and followers rejoin you.

![A climbing wall with individual 20 by 20 grips, bottom automatic trigger, summit trigger overlapping the top row, and separate ground landing markers outside both triggers.](../images/overworld/preview/climbing-wall-layout.svg)

### Step 0 — Prepare the room layers

1. Open your room in the GameMaker Room Editor.
2. Ensure you have your standard layers:
   - **`t_foreground`** (depth `-4000`) — for any vines or awnings in front of the climber.
   - **`collisions`** (depth `0`) — where climb tiles and walls live.
   - **`Instances`** (depth `300`) — where controllers, triggers, and markers live.
   - **`t_buildings`** / **`t_road`** (depth `600`–`1000`) — for wall and floor tiles.

### Step 1 — Place the climbable tiles (`o_dev_climb_tile`)

1. Select the **`collisions`** layer (depth `0`).
2. Place individual, unscaled **`o_dev_climb_tile`** instances in a 20 × 20 grid across the climbable wall. Their sprite origin is **Middle Centre (10, 10)** (`sprites/spr_dev_climb_tile/spr_dev_climb_tile.yy`), so align their centres rather than their upper-left corners. The controller searches for nearby tiles and moves towards their positions, so one giant stretched instance is not a grid of grips.
3. First test a continuous grid. Then remove one tile to create a small gap and test a charged jump.

Each climb tile has default properties in `objects/o_dev_climb_tile/Create_0.gml`:
```gml
can_climb = true;        // Solid grip
display_outline = true;  // Displays border in debug view
```

### Step 2 — Place the entrance trigger (`o_dev_climb_auto`)

1. Select the **`Instances`** layer (depth `300`).
2. Drag **`o_dev_climb_auto`** directly onto the floor at the base of your climbable wall.
3. Stretch its width to match the bottom edge of the wall.

When Kris steps onto this trigger, `climb_start_nearest()` fires automatically:
- Plays `snd_wing` and `snd_noise`.
- Kris hops onto the wall and switches to `spr_kris_climb`.
- Susie, Ralsei, and other followers fade out smoothly.

### Step 3 — Place the summit trigger (`o_dev_climb_auto`) { #step-3-place-the-summit-catcher-o_dev_climb_catcher }

1. Still on the **`Instances`** layer, drag another **`o_dev_climb_auto`** to the very top edge of the climbing wall.
2. Stretch its width so Kris cannot climb past the summit without touching it.

When Kris reaches this trigger while climbing, `climb_stop_nearest()` initiates the landing sequence. Keep the entry and exit triggers far enough apart for the transitions to finish.

### Step 4 — Place the landing marker (`o_dev_marker_climb`)

1. Drag **`o_dev_marker_climb`** onto the solid floor just above the ledge where you want Kris to stand.
2. Add another `o_dev_marker_climb` on walkable floor at the bottom for the return journey. Keep both landing spots clear of `o_block` walls and outside the auto triggers so landing does not immediately start another climb. An optional `o_dev_climb_catcher` at the bottom stops climbing at the current position if a falling player reaches it.

When the summit trigger detects the climber:
- Kris leaps from the wall onto `o_dev_marker_climb` with `actor_movement_jump_into`.
- Normal top-down movement is restored.
- Followers fade back in and line up behind Kris (`party_fade_in()`).

### Step 5 — Add a slippery obstacle (Optional)

To create an obstacle (e.g. loose bricks, spikes, or electric vines):
1. Replace one grip tile, rather than overlapping a working tile with an obstacle tile.
2. Open its **Instance Creation Code** and write:
   ```gml
   can_climb = false;
   ```

The controller excludes this tile as a valid grip. Test a charged jump around the gap and provide a safe route back down.

---

## Testing checklist

Run your game (`F5`) and test the climbing sequence:

- [ ] Walking onto `o_dev_climb_auto` hops Kris onto the wall with a whoosh sound.
- [ ] Party followers fade out cleanly without lingering on screen.
- [ ] Pressing `[UP]`, `[DOWN]`, `[LEFT]`, `[RIGHT]` crawls across `o_dev_climb_tile` instances.
- [ ] Holding ++z++ while aiming toward a gap, then releasing it, leaps toward a reachable grip.
- [ ] Reaching the summit `o_dev_climb_auto` hops Kris toward the nearest `o_dev_marker_climb`.
- [ ] Normal movement resumes and party followers fade back in cleanly.

---

## Climbing controls & mechanics

![Centres of adjacent grips are 20 pixels apart; with one grip missing, the next valid centre is 40 pixels away. Use a charged jump to reach a valid grip.](../images/overworld/preview/climbing-grip-gap.svg)

Start with a complete grid, then remove one interior tile. Do not put the missing or disabled grip at the entry: the initial jump uses the nearest tile, without checking `can_climb` (`scripts/climb/climb.gml`).

The climbing controller (`objects/o_dev_climb_controller/`) manages physics while on the wall:

| Action | Control | Engine behavior |
|---|---|---|
| **Up / Down / Left / Right** | Arrow Keys | Crawls across adjacent `o_dev_climb_tile` instances (`move_reach = 23`). |
| **Wall Leap** | Direction + hold and release ++z++ | Charges reach (up to `jump_reach_max = 50`, with search margin) and jumps to a reachable grip. |
| **Speed Boost** | Charged jump | Temporary boost after a successful charged jump (`speed_boost_timer`). |
| **Falling** | Lose a valid grip | During a fall, gravity applies (`leader_gravity = 0.2`, `leader_terminal_velocity = 6`). |

---

## Customizing climbing via script

You can inspect or trigger climbing states from your own cutscenes and triggers:

```gml
// Check if the player is currently climbing
if climb_check() {
    // Disable interaction prompts during climbing
}

// Programmatically start a climb towards the closest wall
climb_start_nearest();

// Programmatically eject the player to the nearest ground marker
climb_stop_nearest();
```

---

## Common problems

| Symptom | Cause |
|---|---|
| Player walks past the wall without climbing | `o_dev_climb_auto` trigger was not placed at the floor entry, or `o_dev_climb_tile` is too far away |
| Calling `climb_stop_nearest()` crashes the game | Missing `o_dev_marker_climb` in the room — the engine cannot find a landing destination |
| Player gets stuck at the top ledge and cannot walk | The summit auto trigger is missing or does not overlap the top grip area |
| Followers remain invisible after climbing | `climb_stop_nearest()` was bypassed or `party_fade_in()` was not called |
| Player cannot jump across a gap | The next grip is too far away, disabled, or the jump was not charged enough |

## Next

[Hazards, chases, and dodging](hazards-and-chases.md): enemies that patrol and chase on the map, and dodging with the soul outside a battle.
