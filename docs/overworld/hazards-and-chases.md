# Hazards, chases, and dodging

!!! note "Optional chapter"
    This chapter is part of *More of the world*: mechanics you can add once the game has rooms, dialogue and a fight. Nothing in Parts 1 to 5 depends on it. I checked its object, variable and function names against the engine source (tlDR Engine, November 2026), but I have not built this section in GameMaker; if a step does not behave as written, treat it as a bug in this chapter.

Overworld gameplay in DELTARUNE is dynamic and hazardous: enemies roam along patrol paths, spot the party with an exclamation mark, and chase you down. Furthermore, certain areas switch into a **real-time bullet-dodging mode** directly on the map — dodging speeding cars in Cyber City or dancing shadows in the Forest without opening the turn-based battle screen.

tlDR Engine implements both systems:
1. **Enemy Overworld Actors** (`o_actor_e`, `o_trigger_enemy_chase`) — patrol paths, distance-based chasing, and battle initialization.
2. **Overworld Dodging System** (`scripts/dodge/dodge.gml`, `o_trigger_dodge`, `o_dodge_controller`) — real-time red SOUL control, ambient bullet collision, and map darken shaders.

This chapter explains both systems, followed by a hands-on tutorial to set up an enemy patrol and a real-time hazard street crossing.

---

## How overworld enemies and dodging work

```mermaid
graph LR
    A["Patrol: o_actor_e on Path"] -->|Player enters chase_dist| B["Alert: snd_exclamation"]
    B -->|Chase Player| C["Contact: enc_start()"]
    D["Step into o_trigger_dodge"] -->|dodge_on()| E["Red SOUL appears on Map"]
    E -->|Dodge o_dodge_bullet| F["Real-time Damage"]
```

1. **Enemy roaming:** An enemy derived from `o_actor_e` can follow a predefined Path. If the party leader enters `chase_dist` (or enters an `o_trigger_enemy_chase`), the enemy alerts with `snd_exclamation` and sprints toward Kris. Touching the enemy starts the battle encounter (`enc_start`).
2. **Real-time dodging:** Stepping into an `o_trigger_dodge` activates `dodge_on()`. Kris's red SOUL (`o_dodge_soul`) appears on the map, background elements configured for dodge dimming can darken (`dodge_darken_self()`), and hazards parented to `o_dodge_bullet` damage party HP directly in real-time.

---

## Tutorial: Your first hazard and chase in 5 steps

Let's build a hazardous hallway with two connected challenges:
1. A roaming enemy patrolling back and forth along a hallway that chases the player when spotted.
2. A street crossing where stepping onto the asphalt spawns the red SOUL to dodge oncoming hazards.

---

### Step 0 — Create the patrol path asset

1. In the GameMaker **Asset Browser**, right-click `Paths` → **Create** → **Path**.
2. Name it **`path_corridor_patrol`**.
3. In the Path Editor:
   - Click to add Point 0 at `(70, 120)`.
   - Click to add Point 1 at `(250, 120)` (adjust both points to fit your actual hallway).
   - Set **Connection** to `Straight Lines` and check **Closed**, so the path returns to its starting point.
   - Precision: `1`.

This creates a 180-pixel horizontal route with a return segment. The engine starts idle paths with absolute coordinates and `path_action_continue` (`objects/o_actor_e/Alarm_0.gml`); do not leave an open path expecting it to reverse automatically.

---

### Step 1 — Place the roaming enemy (`o_actor_e`)

1. Open your room in the Room Editor and select the **`Instances`** layer (depth `300`).
2. Drag an instance of **`o_actor_e_killercar`** into your hallway near the path. It inherits the base enemy, which has no sprite of its own, and provides a visible test actor.
3. In the Inspector, open its instance **Variables**:

| Variable | Value | Explanation |
|---|---|---|
| **`idle_path`** | `path_corridor_patrol` | The path created in Step 0. |
| **`idle_path_spd`** | `2` | Pacing speed. |
| **`chase_dist`** | `60` | Detection radius in pixels. |
| **`chase_spd`** | `4` | Sprint speed when chasing Kris. |
| **`encounter`** | `new enc_set_ex()` | The encounter struct triggered on contact. |

When the room boots, the enemy walks back and forth along the path. If Kris walks within 60px, it alerts with an exclamation mark and chases Kris. This test uses a distance threshold, not a line-of-sight system; do not rely on walls automatically hiding the player.

---

### Step 2 — Place the dodge zone (`o_trigger_dodge`)

1. In the next section of the hallway (e.g. a road or obstacle floor), select the **`Instances`** layer.
2. Drag an instance of **`o_trigger_dodge`** onto the floor.
3. Stretch its bounding box (`scaleX` and `scaleY`) to cover the entire hazardous floor.

`o_trigger_dodge` handles all state management automatically (`objects/o_trigger_dodge/Create_0.gml`):
- **Entering:** Calls `dodge_on()` → Spawns `o_dodge_soul` over Kris and enables real-time damage.
- **Exiting:** Calls `dodge_off()` → Destroys `o_dodge_soul` and restores normal overworld control.

---

### Step 3 — Create an overworld hazard bullet (`o_hazard_car`)

Let's make a simple moving obstacle that crosses the road and damages the red SOUL:

1. In the Asset Browser, create an Object named **`o_hazard_car`**.
2. Set its **Parent** to **`o_dodge_bullet`** (`objects/o_dodge_bullet/`).
3. Set its **Sprite** — `spr_e_killercar` works for testing, or draw your own. The sprite's collision mask is what hits the SOUL.
4. Add a **Create Event**:
   ```gml
   event_inherited(); // Set up the inherited hazard
   dmg = 10;          // Gentler than the parent default of 60
   spd = 5;
   ```
5. Add a **Step Event**:
   ```gml
   // Move horizontally across the road
   x -= spd;
   
   // Destroy when offscreen
   if x < -50
       instance_destroy();
   ```

---

### Step 4 — Place a hazard spawner in the room

The spawner is a small object of its own that uses an **alarm** to make a car every 40
frames ([Alarms](../getting-started/gamemaker-basics.md#alarms) explains them). An alarm
belongs to its instance, so it stops by itself when the room ends and the spawner goes
with it.

1. Create an Object named **`o_hazard_spawner`**, with no sprite and no parent.
2. Add a **Create Event**:
   ```gml
   alarm[0] = 40      // the first car in 40 frames
   ```
3. Add an **Alarm 0** event (*Add Event → Alarm → Alarm 0*):
   ```gml
   // make a car only while the dodge zone is on
   if instance_exists(o_dodge_controller) && o_dodge_controller.dodge_mode
       instance_create(o_hazard_car, x, y, depth)

   alarm[0] = 40      // and count down again for the next one
   ```
4. Place one **`o_hazard_spawner`** on the `Instances` layer at the right edge of the road,
   where the cars should come in.

!!! warning "Why not `time_source_create`"
    GameMaker's time sources are not tied to a room or an instance: one started here keeps
    firing after the player leaves, and then reads the `x` and `y` of a spawner that no
    longer exists. The engine stops its own time sources by hand when a room ends
    (`objects/o_intro_legend/Other_5.gml`). An alarm needs none of that.

---

The overworld SOUL checks contact with the hazard, which damages the party and destroys itself (`objects/o_dodge_bullet/Other_11.gml`). The default map dodge system does not award TP for grazing; that mechanic belongs to battle bullets.

### Step 5 — Test and verify checklist

Run your game (`F5`) and test both mechanics:

- [ ] The enemy paces smoothly back and forth along its path.
- [ ] Approaching the enemy triggers `snd_exclamation` and starts an active pursuit.
- [ ] Touching the enemy transitions cleanly into the turn-based battle encounter (`enc_set_ex`).
- [ ] Stepping into `o_trigger_dodge` summons Kris's red SOUL and dims any background configured to react to dodge mode.
- [ ] Touching an oncoming hazard car flashes the SOUL with invulnerability frames and reduces party HP.

- [ ] Stepping out of `o_trigger_dodge` smoothly removes the SOUL and brightens the screen.

---

## Darkening background props (`dodge_darken_self`)

To make trees, signs, and background buildings visually react to the overworld dodge mode (dimming when the battle zone activates, just like in Cyber City), call `dodge_darken_self()` in their **Draw Event**:

```gml
// Draw Event of your custom prop or sign
draw_self();
dodge_darken_self(); // Applies the overworld combat dark shader overlay
```

---

## Overworld Game Over (`dodge_gameover`)

If party HP reaches zero during overworld dodging, the engine executes `dodge_gameover()` (`scripts/dodge/dodge.gml:34`):

```gml
function dodge_gameover() {
    // 1. Captures application_surface as a frozen screenshot
    // 2. Plays snd_hurt and cuts all music
    // 3. Spawns the soul shatter particle effect
    // 4. Transitions directly to room_gameover
}
```

---

## Common problems

| Symptom | Cause |
|---|---|
| Enemy touches player but battle never starts | `encounter` field on `o_actor_e` is not initialized or invalid |
| Enemy does not chase when player approaches | `chase_dist` is too small, or the enemy is stuck inside an `o_block` collision |
| Red SOUL does not appear in hazard zone | Check the `o_trigger_dodge` area and player actor; the actor creates the dodge controller automatically |
| Dodging remains stuck on after leaving the area | `o_trigger_dodge` was deleted or did not execute `trigger_exit_code` |
| Overworld bullets do not deal damage | The bullet object was not parented to `o_dodge_bullet` |

## Next

[Shortcut doors and mechanisms](shortcuts-and-triggers.md): fast-travel doors, slides, switches and looping rooms.
