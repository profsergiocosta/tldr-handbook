# Hazards, chases, and dodging

!!! info "Before you begin"
    Crystal Cliff must be traversable in both directions; keep the existing Lumo definitions. Use a disposable test file for damage and patrol tests.

The top of Crystal Cliff leads into the **Corridor of Lights**. This time the party meets another mushroom like Lumo, then crosses a glowing lane where crystal fragments fall. These are two different ways of creating danger: a chase starts a separate battle; a dodge zone keeps the action on the map. Build and test each stage in order: the empty room, the two-way passage, the patrol, then the dodge trigger and its falling crystals.

![A chase leads to a battle, while a dodge zone reduces party HP directly on the map.](../images/overworld/preview/patrol-versus-dodge.svg)

## Room plan — finished layout

See exactly what the finished **`room_dark_crossing`** should look like in the Room Editor. The grid, coordinates and legend identify every placed object, including the four collision blocks, the two overlapping entry markers, the left warp, the patrol, the dodge trigger and the spawner.

![Complete room_dark_crossing editor plan: 320 by 240 pixels, four collision blocks, World and Music, player and landing markers, left warp, Lumo and patrol path, dodge trigger and spawner. The right arch has no warp yet.](../images/expansion/preview/crossing.svg)

**This is your reference for the finished room, not the first step.** Create and test the objects in the order below; do not place any motes manually.

## Step 1 — Create the corridor

### 1A — Import the artwork and configure the mote mask

[Download the Corridor of Lights sprites (ZIP)](../downloads/expansion-hazards.zip){ .md-button .md-button--primary }

| Sprite | Size | Origin |
|---|---:|---|
| [`spr_p6_crossing.png`](../images/expansion/spr_p6_crossing.png) | 80 × 160 | Top Left |
| [`spr_p6_mote.png`](../images/expansion/spr_p6_mote.png) | 16 × 16 | Middle Centre (8, 8) |
| [`spr_dark_wall_2.png`](../images/dark-world/spr_dark_wall_2.png) | 320 × 60 | Top Left (reuse) |
| [`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) | 20 × 20 | Top Left (reuse) |

Extract the ZIP. In the Asset Browser, create two new **Sprite** assets named `spr_p6_crossing` and `spr_p6_mote`. Import the corresponding PNGs and set the origins in the table. Both are single-frame sprites; do not stretch or import them as a strip. The wall and floor already exist from Part 2; reuse those assets.

The crossing sprite is simply the artwork painted on the floor. The mote sprite represents each small falling crystal. Unlike the floor artwork, the crystal needs a collision mask. Set it up now so the projectile object in Step 4B can reuse this Sprite directly:

1. Open **`spr_p6_mote`** in the Sprite Editor. Check its size is 16 × 16 and its origin is **Middle Centre (8, 8)**.
2. Expand **Collision Mask**. Set **Mode = Manual**, **Type = Rectangle**, and enter **Left 3**, **Right 12**, **Top 3**, **Bottom 12**.
3. Check the rectangle in the preview: it covers 10 × 10 pixels (the endpoints count). The luminous fringe outside the rectangle is visual decoration, not a hit.

![Mote sprite enlarged with a 16 by 16 pixel grid, its custom 10 by 10 mask at left 3, right 12, top 3, bottom 12 and centred origin at 8, 8.](../images/expansion/preview/mote-mask.svg)

### 1B — Build the room shell

Create **Room** → **`room_dark_crossing`**, width **320**, height **240**, grid **20 × 20**. Create or rename the four layers in this order, top to bottom: **`collisions`** (Instance Layer), **`Instances`** (Instance Layer), **`walls`** (Asset Layer), **`Background`** (Background Layer). These are the same layer types as Crystal Cliff.

Use this room plan as a reference while placing the artwork, collision blocks and initial markers. It shows the room **at the end of Step 1B**, before adding any warps, patrols or dodge triggers.

![Initial room_dark_crossing layout: the dark floor, two arches, walkable glowing lane at (120, 60), four wall collision blocks, the World and Music instances and both entry markers at (60, 100).](../images/expansion/preview/crossing-shell.svg)

*P / L0 represents two separate instances at the same position. The yellow outline identifies the glowing artwork, not a collision mask. The [finished room plan above](#room-plan-finished-layout) shows the additional objects you will build and test later.*

Place only the artwork, controllers and markers in this table for now.

| Layer | Sprite or object | Position | Settings |
|---|---|---|---|
| Background | `spr_dark_floor` | (0, 0) | Horizontal Tile and Vertical Tile |
| walls | `spr_dark_wall_2` | (0, 0) | 1 × 1 |
| walls | `spr_p6_crossing` | (120, 60) | 1 × 1; keep it as artwork |
| Instances | `o_dev_world` | (0, 0) | `WORLD_TYPE.DARK` |
| Instances | `o_dev_music` | (20, 0) | `mus = mus_caves` |
| Instances | `o_dev_playermarker` | (60, 100) | Default |
| Instances | `o_dev_marker_land` | (60, 100) | `m_id = 0` (separate from the player marker) |

On **`collisions`**, drag in four separate **`o_block`** objects. Each has a 20 × 20 sprite with Top Left origin. Set its X, Y and scale in the instance Inspector:

| Block | Position | Scale X × Y |
|---|---|---|
| Back | (0, 0) | 16 × 3 |
| Left | (0, 0) | 1 × 12 |
| Right | (300, 0) | 1 × 12 |
| Bottom | (0, 220) | 16 × 1 |

**Do not add any collision blocks over the glowing lane.** It extends from x = 120 to 200 and y = 60 to 220 (80 × 160 pixels), covering the full walkable height. Unlike the climb wall in Chapter 18, this is walkable ground: the party must be able to walk across it normally. Keep the continuous back wall collision, even though both arches are drawn in the artwork. Each passage is opened by adding a warp just below its arch, not by deleting part of the collision block.

**Test the empty room:** run the game, use Room Select (++tab++ + ++r++) to enter `room_dark_crossing`, and walk across the glowing floor in both directions. You should spawn at (60, 100), hear the cave music, and be stopped by all four walls. There should be no enemy, red SOUL or falling fragment yet. If the lane is impassable, check that you placed the sprite on `walls`, not an extra `o_block`.


## Step 2 — Connect Crystal Cliff and the corridor

### 2A — Place the destination markers

Open **`room_dark_climb`** from Chapter 18. Do not change the lower exit to Glowing Caves or any climbing or slide objects. On **`Instances`**, add **one new `o_dev_marker_land`** at **(160, 100)** and set **`m_id = 1`** in its Variables.

There is already an `o_dev_marker_climb` at that point from [Chapter 18, Step 4B](climbing.md#4b-place-the-two-climb-landing-markers). Keep it: the two different instances share coordinates but serve different purposes. The existing bottom warp marker 0 also remains exactly where it is.

| Room | Position | Object | Action |
|---|---|---|---|
| `room_dark_climb` | (160, 100) | `o_dev_marker_climb` | Keep, exit from climbing up |
| `room_dark_climb` | (160, 100) | `o_dev_marker_land`, ID 1 | Add, arrival from the corridor |
| `room_dark_climb` | (160, 260) | `o_dev_marker_land`, ID 0 | Keep, arrival from Glowing Caves |
| `room_dark_crossing` | (60, 100) | `o_dev_marker_land`, ID 0 | Already placed in Step 1B; overlaps its player marker |

### 2B — Place one warp in each room

Open the respective room and select **`Instances`**. Drag in `o_trigger_warp`, set its position and scale in the instance Inspector, then double-click the instance and set its **Variables**. Each trigger is 40 × 20 pixels (scale a 20 × 20 trigger by 2 × 1), placed on the walkable row directly below the arch. Set both sounds to empty.

| Source room | Warp position | Scale | `target_room` | `target_marker` | `exit_direction` |
|---|---|---|---|---:|---|
| `room_dark_climb` (upper arch) | (140, 60) | 2 × 1 | `room_dark_crossing` | 0 | `DIR.DOWN` |
| `room_dark_crossing` (left arch) | (40, 60) | 2 × 1 | `room_dark_climb` | 1 | `DIR.DOWN` |

![Crystal Cliff upper warp targets corridor marker 0. The corridor left warp targets cliff marker 1, separate from the existing climb marker at the same position.](../images/expansion/preview/cliff-crossing.svg)

The `target_marker` is the ID **in the destination room**. It is not the nearest marker and it is not the source room's ID. `DIR.DOWN` is the direction the leader faces on arrival, away from the upper arch.

**Test both directions before adding any hazards:** from Glowing Caves, climb up Crystal Cliff, walk through the top arch and arrive at (60, 100) in the corridor. Walk north into the corridor's left arch and arrive at (160, 100) above the cliff. Use the right-hand slope to descend to the lower floor, then return to the save room. The corridor's right arch remains closed until Chapter 20.

## Step 3 — Reuse the mushroom enemy

A **patrol** is an enemy following a predefined route while the player is nearby; a **chase** starts when it notices the leader and switches from the route to pursuing the party. Contact starts a separate battle. We will build it in isolation before introducing the dodge zone.

### 3A — Create the separate encounter

You already made the sprite, actor, enemy data, turn object and fight in [Chapter 15 — The first fight](../your-game/the-first-fight.md). Do **not** create another mushroom sprite, actor object or battle turn. Open the existing **`rpg_enc_sets`** script in the Asset Browser. Append this second constructor after the closing brace of your existing constructor; do not replace the first one:

```gml
function rpg_enc_set_lumo_patrol() : rpg_enc_set_lumo() constructor {
    flavor = "* A restless mushroom patrols the corridor.";
    ev_win = function() {
        memory_set("dark_world", "patrol_met", true);
    }
}
```

This constructor inherits the enemies, battle rules and music from `rpg_enc_set_lumo()` but overrides the victory callback. It represents a different individual of the same species.

| Encounter | Placed in | Victory flag |
|---|---|---|
| `rpg_enc_set_lumo()` | `room_dark_glowcave` | `dark_world / lumo_met` |
| `rpg_enc_set_lumo_patrol()` | `room_dark_crossing` | `dark_world / patrol_met` |

Winning against the first Lumo does not defeat this one. This chapter creates a second **instance** of the same actor object, with a different encounter and different flag. Both encounters intentionally share `enemy_recruit_lumo()` from Chapter 15: sparing both individuals on a fresh playthrough completes Lumo's 2/2 recruit record. Defeating either may mark Lumo LOST, but does not affect other species. The room flags above track individual encounters, not recruit progress.

### 3B — Draw its patrol path

1. In the Asset Browser, right-click the **Paths** group → **Create → Path**. Name the new Path asset **`path_cave_patrol`**.
2. Open the Path Editor. Set the connection to **Straight Lines**, and enable **Closed** so the end connects back to the start.
3. Add two points in this order. The points are not on the room's 20-pixel grid: disable snapping in the Path Editor or edit each point's coordinates to match the table precisely. Speed is the point's percentage, not the actor's movement speed.

| Point | X | Y | Speed (%) |
|---|---:|---:|---:|
| 0 | 70 | 150 | 100 |
| 1 | 90 | 190 | 100 |

![Path layout in the western part of the corridor: two connected points at (70, 150) and (90, 190). The actor is not placed until Step 3C.](../images/expansion/preview/patrol-path.svg)

The path is an asset, not a sprite or instance, so do not drag it onto a room layer. The actor will be linked to it in Step 3C. The two-point closed path returns along the same line. The engine starts the path with absolute room coordinates, so the points go at exactly these room positions. A closed path returns to its start without shifting the route across the map.

### 3C — Place and configure the actor

Open `room_dark_crossing`. From the Asset Browser, drag **the existing `o_actor_lumo` object** (the parent remains `o_actor_e`) onto **`Instances`** at **(80, 170)**. Turn off grid snapping or type the coordinates in the Inspector: Y = 170 is halfway between two 20-pixel grid lines.

![Corridor after placing the patrol: the left warp and entry markers remain, and one Lumo actor is added at (80, 170) between the two patrol points. No dodge trigger or spawner has been placed.](../images/expansion/preview/crossing-patrol.svg)

The gold line illustrates the Path asset, not a new object to place in the room. Double-click this newly placed **instance**, not the global object, and open **Variables**.

| Variable | Value | What it does |
|---|---|---|
| `idle_path` | `path_cave_patrol` (select the Path asset) | Route before noticing the player |
| `idle_path_spd` | 2 | Patrol speed, in pixels per step at 100% point speed |
| `idle_path_autopos` | True | Starts at the nearest point on the path |
| `idle_path_autodir` | True | Faces according to path movement |
| `enable_chasing` | True | Enables chase behavior |
| `chase_dist` | 38 | Distance at which it notices the leader |
| `chase_spd` | 4 | Chase speed in pixels per step |
| `can_idle_encounter` | True | Contact can start an encounter even before a chase |
| `encounter` | `new rpg_enc_set_lumo_patrol()` | Creates this encounter struct, not the original's |

Leave the other variables at their defaults. Type the constructor expression into the `encounter` variable exactly as shown, without quotation marks. Do not change the Variables of the original actor in `room_dark_glowcave`.

### 3D — Remember when the patrol is defeated

With the new actor instance selected in `room_dark_crossing`, open its **Instance Creation Code** and add:

```gml
if memory_get("dark_world", "patrol_met") {
    instance_destroy();
    exit;
}
```

This code belongs to this placed instance only, not the Create event of `o_actor_lumo`. That is why the original mushroom's memory flag is unaffected. The first time the room is entered, the flag is unset; after a battle victory, the defeated patrol is removed on the next room entry. Save at a crystal to preserve the memory across restarts.

### 3E — Test the patrol before building the dodge zone

- Enter from Crystal Cliff. Watch the mushroom follow its diagonal route between points 0 and 1.
- Walk toward it until it notices the leader. The parent `o_actor_e` shows an alert for 30 game steps, then it chases.
- Contact starts the battle from Step 3A. Win by fighting or sparing, then leave and re-enter. Check that only this patrol is gone.
- Save from a disposable test file if you want to check persistence across restarts.

!!! note "A patrol path is not a chase boundary"
    The path controls idle movement. When the actor detects the player, it ends the path and moves directly toward the leader, respecting normal blocking objects. The engine does not automatically check line of sight or restrict the actor to the western side. Test the patrol first, before the dodge challenge. The patrol can follow you into the lane once both systems are installed; Step 4D tests this combination. A dedicated `o_trigger_enemy_chase` area can restrict a later design, but is not needed for the basic room layout.

## Step 4 — Turn the glowing lane into a dodge zone

Unlike the chase, this challenge does not enter a separate battle. It keeps normal overworld movement and creates a red SOUL on the leader to detect incoming hazards. Three different object types work together:

| Object | How many you place in the room | Role |
|---|---:|---|
| `o_trigger_dodge` | 1 | Starts or stops dodge mode when the leader enters or leaves |
| `o_p6_mote_spawner` | 1 | Automatically creates a falling mote at intervals |
| `o_p6_mote` | 0 | Each projectile is created by the spawner, moves and can damage the party |

The glowing `spr_p6_crossing` sprite is still scenery. The engine already provides the dodge controller and the SOUL; do not add those controllers or a SOUL object manually.

### 4A — Activate the dodge zone (no GML)

In **`room_dark_crossing`**, select **`Instances`** and drag the existing object **`o_trigger_dodge`** onto the lane. Set the following values in the Inspector:

| Position (Top Left) | Scale X × Y | Resulting area |
|---|---|---|
| (120, 60) | 4 × 8 | 80 × 160 pixels |

Its editor sprite is 20 × 20 pixels, so its area exactly matches the `spr_p6_crossing` artwork. Unlike the twelve climb grip objects in the previous chapter, **this is one scaled trigger**, not 32 separate instances. The trigger has default code that calls `dodge_on()` and `dodge_off()`; leave its Variables and Creation Code unchanged. It does not block movement.

![Step 4A: exactly one pink dodge trigger covers the full 80 by 160 walkable lane. No spawner or falling motes yet.](../images/expansion/preview/dodge-trigger.svg)

**Test now, before writing the spawner:** walk onto the lane. The room darkens and the SOUL appears over the leader. You still walk with the normal direction controls. Walk out through either side; the SOUL and darkening fade away. No damage or falling mote should appear yet — the trigger only changes the mode.

### 4B — Create the falling mote object

In the Asset Browser, **Create → Object** and name it **`o_p6_mote`**. Set:

| Object editor property | Value |
|---|---|
| Sprite | `spr_p6_mote` |
| Collision Mask | `spr_p6_mote` (the manual rectangle from Step 1A) |
| Parent | `o_dodge_bullet` |
| Visible | Checked |
| Solid / Persistent | Unchecked |

The parent is the **overworld** projectile object, not `o_enc_bullet`, which belongs to turn-based fights. Leave the parent itself unchanged. Add each of the following events separately to your new object.

**Event 1 — Create** (Add Event → Create):

```gml
event_inherited();
dmg = 10;
spd = 3;
```

The inherited event sets up the base projectile. We then override the default damage (the parent's default is 60) and introduce our own speed of 3 pixels per game step.

**Event 2 — Step** (Add Event → Step → Step):

```gml
// Clear motes outside dodge mode or when a battle begins.
if (!(instance_exists(o_dodge_controller) && o_dodge_controller.dodge_mode)
    || instance_exists(o_enc) || instance_exists(o_enc_anim)) {
    instance_destroy();
    exit;
}

y += spd;

// The lane ends at y = 220. Remove the mote once its 16px sprite is past it.
if y >= 228 {
    instance_destroy();
}
```

The room's Y axis increases downward. This moves the mote straight down; no path asset is needed. Once it is fully past the lane, it destroys itself. The first check also clears existing motes when the mode ends or a battle starts. The spawner in Step 4C uses the same battle exclusion.

**Event 3 — Other → User Events → User Event 1:**

```gml
// The SOUL can remain visible briefly during a transition.
if (instance_exists(o_dodge_controller)
    && o_dodge_controller.dodge_mode
    && !instance_exists(o_enc)
    && !instance_exists(o_enc_anim)) {
    event_inherited();
}
else {
    instance_destroy();
}
```

The engine's `o_dodge_soul` checks collisions against children of `o_dodge_bullet` and calls User Event 1. The parent event damages the party and destroys the bullet; our check preserves that behavior only while dodge mode is active and no battle is starting or running. This is **not** a separate Collision event with the player. Without the inherited call, the mote would look correct but do no damage.

You have now defined a projectile asset, but there is still nothing new to drag into the room. The next step creates and places its spawner.

### 4C — Create the object that spawns the motes

**Create → Object**, name **`o_p6_mote_spawner`**. Leave **Sprite = None** and **Parent = None**, Solid and Persistent unchecked. It is an invisible timer, not a projectile or a trigger.

**Event 1 — Create:**

```gml
alarm[0] = 40;
```

**Event 2 — Alarm 0** (Add Event → Alarm → Alarm 0):

```gml
if (instance_exists(o_dodge_controller)
    && o_dodge_controller.dodge_mode
    && !instance_exists(o_enc)
    && !instance_exists(o_enc_anim)) {
    instance_create(o_p6_mote, x, y, depth);
}

alarm[0] = 40;
```

The Create event starts a countdown. When Alarm 0 fires, it creates a mote only if dodge mode is active and no battle is starting or running. Setting `alarm[0] = 40` again restarts the timer. At the reference project's 30 game steps per second, that is approximately 1.33 seconds between attempts. The new mote uses the spawner's position; it then moves independently because of its own Step event.

Place **one instance of `o_p6_mote_spawner`** in `room_dark_crossing` on **`Instances`**, at **(160, 55)**, scale 1 × 1. Y = 55 is five pixels above the lane, so turn off Snap to Grid and type the exact position. Leave its instance Variables and Creation Code unchanged.

![Step 4C: one invisible spawner at (160, 55) above the existing pink trigger. The diamonds and downward arrow illustrate motes at run time, not instances to place in the editor.](../images/expansion/preview/dodge-lane-layout.svg)

**Do not place `o_p6_mote` itself in the room.** The spawner creates all of those instances while the game is running. No mote should fall while the SOUL is off. If you see one permanent mote in the editor, remove that placed projectile, not the spawner.

### 4D — Test the complete dodge challenge

Compare the Room Editor with the [complete room plan](#room-plan-finished-layout) at the beginning of this chapter. Verify that every placed instance has the correct position, scale and layer before running the final test.

Use an expendable test save and defeat the patrol first to isolate the dodge system.

1. Enter the lane and wait briefly for fragments. They should move down the centre at X = 160. The timer runs even while dodge mode is off, so the wait after entering can be anywhere from almost zero to 40 game steps.
2. Move out of the falling line and watch the fragments pass. Cross the middle of the lane in a gap between motes to reach the eastern floor.
3. Deliberately let one mote touch the red SOUL, and check the HP display. In this overworld system the value `dmg = 10` is the damage applied to each active party member in ordinary conditions; the engine gives the leader brief invulnerability to avoid continuous contact damage.
4. Leave the lane. Check that spawning stops, remaining motes disappear and the SOUL fades out. Re-enter and confirm the challenge starts again.
5. Return to Glowing Caves and heal at the existing save crystal. The usual battle TP graze mechanic is not part of this overworld system.

**Integration test — keep the patrol alive this time.** Reload a disposable checkpoint from before resolving the patrol (do not use the saved result of the isolated test). Let it notice you, lead it into the glowing lane and deliberately allow contact while a mote is falling. Expect the overworld projectiles to disappear as the encounter begins, and only the battle's own hazards to deal damage. Win or spare the patrol, then leave the lane and enter it again: the SOUL and motes should turn off and on correctly. Check that the original Lumo's individual encounter flag is unchanged. In a peaceful story test in which the original Lumo was also spared, verify Lumo is marked RECRUITED in Recruits at the save crystal (2/2). Do not save debug battles into your story file.

If the transition behaves differently in your installed engine, test the individual systems again and check the Step/User Event 1 guards and spawner condition before continuing. This combined test needs a real GameMaker run.

The lane itself is walkable. You do not need to defeat every mote or create a separate encounter. Vary `spd`, `dmg` and the alarm interval only after the basic version works.

### 4E — Overworld Game Over (`dodge_gameover`) { #overworld-game-over-dodge_gameover }

An overworld hazard attacks the party, not just its leader. The defeat condition is every active party member at 1 HP or less; as long as another member has more than 1 HP, a downed member is held at 1 HP. The engine's `dodge_gameover()` transitions to the game-over room. Your save and CONTINUE work as described in [Game over, and exporting the game](../your-game/game-over-and-export.md).

## Step 5 — Final test

### If something does not work

| Symptom | Check |
|---|---|
| The glowing lane is solid | The crossing is artwork; remove only the unintended extra `o_block` covering it. Keep the surrounding wall blocks. |
| The left return lands in the wrong place | The corridor warp targets `room_dark_climb`, marker 1, at the top of the cliff. Check the type of marker, not just its position. |
| The mushroom stands still | Set `idle_path` to the Path asset in the new actor instance, with `idle_path_spd = 2`; check Closed and both points. |
| The mushroom follows the route but never chases | Check `enable_chasing = True`, `chase_dist = 38`, and that the leader is close enough. |
| The first mushroom disappears instead of the patrol | The new encounter must use `patrol_met`, and only the corridor instance should check that flag. |
| The room does not darken or show the SOUL | Check the existing `o_trigger_dodge`, (120, 60), scale 4 × 8; the sprite alone does nothing. |
| The SOUL appears but nothing falls | Check that `o_p6_mote_spawner` is placed at (160, 55), and that Create and Alarm 0 are separate events. Wait at least 40 steps. |
| A mote is visible but not harmful | Check its parent `o_dodge_bullet`, its manual mask and inherited User Event 1. Contact is with the red SOUL, not the whole character sprite. |
| Damage continues after leaving | Use the Step cleanup and User Event 1 guard from Step 4B; check the trigger is confined to the lane. |

### Check the whole route

- [ ] Return from the corridor to Crystal Cliff and descend to the crystal.
- [ ] The patrol starts a battle; its independent memory flag survives leaving the room.
- [ ] The red SOUL only appears when you enter the lane.
- [ ] Colliding with a mote hurts the party; leaving the lane restores exploration.
- [ ] The right arch is closed for now.

For a custom prop that should darken during dodge mode, use `draw_self()` followed by `dodge_darken_self()` in its Draw event. The floor artwork does not need a Draw event.

!!! success "Checkpoint — Chapter 19"
    Cross the corridor in both directions. Trigger the patrol's encounter, win/spare it, verify that original Lumo still has independent memory, and confirm the red SOUL/damage only functions in the dodge zone. Repeat from before the patrol battle and check the transition into and out of an encounter inside the lane.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Shortcut doors and mechanisms →](shortcuts-and-triggers.md): open the right arch, find a switch and unlock the way to a shortcut door.
