# Advanced patterns

!!! info "Before you begin"
    Sonso's five-event turn object and permanent arena from Chapter 28 work. Implement the first exercise below in the story fight; all following recipes are optional alternatives. Checkpoint the main version before experimenting.

Everything here builds on [Building Sonso](your-first-enemy.md), [The enemy's attack](the-enemys-attack.md) and [The arena](the-arena.md).

## Main exercise — Sonso's curved claws

The calm attack already sends three parallel projectiles from alternating sides. Give those projectiles a small, predictable curved motion; the annoyed and curious patterns remain unchanged. We will use a dedicated child of the bullet object, not edit the base class.

![Three original claw projectiles curve gently across the rectangular arena](../images/battle-system/preview/sonso-curved-claws.svg)

[Download the claw sprite (.zip)](../downloads/sonso-claws.zip){ .md-button }

1. Create Sprite `spr_sonso_claw`; import [spr_sonso_claw.png](../images/battle-system/spr_sonso_claw.png), 9 × 5, one frame, Middle Centre (4, 2), 0 FPS. Set a manual rectangle mask to left 1, right 7, top 1, bottom 3.
2. Create Object `o_bullet_sonso_claw`, sprite `spr_sonso_claw`, Parent `o_enc_bullet`. Add **Create**, accepting the inherited event:

    ```gml
    event_inherited();
    age = 0;
    heading = undefined;
    ```

3. Add **Step**:

    ```gml
    event_inherited();
    if is_undefined(heading)
        heading = direction;
    age++;
    direction = heading + dsin(age * 8) * 7;
    image_xscale = (heading == 180 ? -1 : 1);
    ```

    The instance's initial direction is supplied after Create by the existing spawn code. Capture it on the first Step. The sine changes the heading by at most seven degrees; it does not accumulate endless rotation or chase the soul.

4. Open **`o_turn_sonso` → Step**. Inside the `pattern == "calm"` branch only, change the existing projectile creation from `instance_create(o_enc_bullet, ...)` to `instance_create(o_bullet_sonso_claw, ...)`. Keep the existing coordinates, speed, damage, graze and alternating direction. Do not paste the ellipsis into GML. Do not change the other two patterns or the Destroy event from Chapter 28: its existing `instance_destroy(o_enc_bullet)` also removes instances of child objects. This is appropriate for the solo encounter and the default merged attack; independent turn controllers need owner-specific cleanup, as explained below.

5. Start a fresh test encounter. Choose **Check** (calm), **Call** (annoyed), then **Ignore** (curious, 50% MERCY); survive each attack. Choose **Ignore** again (100% MERCY), then **SPARE**. If an ally selects SPARE in the same round as the second Ignore, the ACT executes first. The custom claws appear only in calm; the original blue and orange rules still apply. On a separate fresh story test file, resolve Lumo, leave and revisit the mushroom cave, then meet Sonso to verify the upgraded attack and flag.

**Keep this object and the single replacement in the final game.** The following techniques are optional recipes. Practice on a disposable variant or restore your saved revision before moving on; do not replace Sonso's finished attack with unrelated demonstration code.

---

## Custom bullets

`o_enc_bullet` is a base class. A child object inherits the colour rules, the graze logic, the damage handling and the clipping behaviour, and lets you override exactly the part you want.

Create an object with **Parent: `o_enc_bullet`**, then override one of three events:

| Override | To change | Remember |
|---|---|---|
| `Step_0.gml` | movement | `event_inherited()` first — the base Step is empty, but that will not always be true |
| `Other_11.gml` | **how it looks** | this is the draw event, not `Draw` |
| `Other_10.gml` | **what happens on hit** | this is where colour, i-frames and damage are handled |

![Custom bullets inherit the base and selectively override Step, User Event 1 for drawing, or User Event 0 for hits](../images/battle-system/preview/custom-bullet-events.svg)

The base's `Draw_0` decides *where* to draw — screen or box surface — and then calls `event_user(1)`. That is why custom visuals go in `Other_11`.

### A minimal custom bullet

```gml
// o_bullet_feather / Create_0.gml   (Parent: o_enc_bullet)
event_inherited()

att   = 3
graze = 4
wobble = random(360)
```

```gml
// o_bullet_feather / Step_0.gml
event_inherited()

wobble += 4
direction += dsin(wobble) * 3      // drifts side to side as it falls
```

```gml
// o_bullet_feather / Other_11.gml
image_angle = direction - 90
draw_self()
```

### Homing done properly

Recalculating `direction` directly toward the soul every frame can make a fast projectile nearly impossible to dodge. If you want a tracking attack, give the player an opportunity to react and limit the projectile’s speed or turn rate.

The engine's own homing bullet, `o_enc_bullet_dark`, does something better: it accepts a `homing_target` in its creation struct and limits heading changes in Step (adjusting by four degrees when the angular difference exceeds two). Read its Create and Step events; the exact direction calculation is specific to that attack. A generic homing bullet can use the same idea of limiting the turn rate.

For most cases, **aim once at spawn**:

```gml
instance_create(o_enc_bullet, xx, yy, DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
    speed: 3,
    direction: point_direction(xx, yy, o_enc_soul.x, o_enc_soul.y)
})
```

That reads as "aimed" to the player, and it is dodgeable.

---

## Animated bullet paths

`speed`/`direction` handles straight lines. For anything else, animate a bullet's fields with the engine's `animate()` function.

`o_ex_turn_complex_box` uses this to make a bullet sweep back and forth forever:

```gml
var inst = instance_create(o_enc_bullet, o_enc.mybox.x, o_enc.mybox.y + 10,
                           DEPTH_ENCOUNTER.BULLETS_INSIDE, { inside: true })

var a = animate(inst.x - 40, inst.x + 40, 60, anime_curve.cubic_in_out, inst, "x", false)
a._add(inst.x - 40, 60, anime_curve.cubic_in_out)
a._start()

anime_set_loop(a, true)
```

![Three alternatives: aim once at the initial target position, gradually steer a path, or animate x across timed keyframes](../images/battle-system/preview/bullet-paths.svg)

The pattern is: `animate(...)` with `start = false`, chain more keyframes with `_add`, then `_start()`. `anime_set_loop` makes it repeat.

Available curves are in `anime_curve` (`scripts/anime_functions/anime_functions.gml`): `linear`, `quad_*`, `cubic_*`, `quart_*`, `quint_*`, `expo_*`, `sine_*`, `circ_*`, `back_*`, `elastic_*`, `bounce_*`, `hold` — each with `_in`, `_out` and `_in_out` variants.

!!! tip "`inside: true` for contained patterns"
    A bullet with `inside: true` is drawn onto the box's surface, so it is **clipped by the walls**. Combined with an animated path, that is how you get bullets that visibly live inside the arena rather than flying through it.

---

## Multiple attack patterns per enemy

An enemy with one attack gets boring by round three. The `o_turn` base has a built-in mechanism for variety.

```gml
// Create_0.gml
event_inherited()

pattern_pool = ["swipes", "hiss", "purr"]
assign_unique_patterns = true      // default
```

The base's **User Event 2** shuffles the pool and assigns `pattern` — using `??=`, so it only fills a pattern you have not already set. With `assign_unique_patterns` on, several enemies of the same type try to get *different* patterns rather than all rolling the same one.

![Pattern selection uses a preassigned state value when present or chooses from the pool when undefined](../images/battle-system/preview/pattern-selection.svg)

Then branch in the Step, exactly as Sonso branches on mood:

```gml
if pattern == "swipes" { ... }
else if pattern == "hiss" { ... }
else if pattern == "purr" { ... }
```

!!! info "Mood and pool are not mutually exclusive"
    Sonso sets `pattern` from `enemy_struct.mood` in User Event 0, which means the pool never fires. That is deliberate — his attack is driven by state, not chance. If you want *both*, use the mood to choose a **sub-pool**:

    ```gml
    // Other_10.gml
    pattern_pool = (enemy_struct.mood == "annoyed")
        ? ["hiss_fast", "hiss_wall"]
        : ["swipes", "purr"]
    ```

    Leave `pattern` undefined and let User Event 2 roll from the narrowed pool.

---

## Support enemies

Some enemies should not have their own turn — they augment someone else's. That is what `am_support` is for.

`__support_init_default()` marks this turn as support if any non-support turn object already exists. `__support_destroy_check()` then destroys it once no main turn remains. The net effect: **a support enemy adds bullets to whatever the main enemy is doing, and disappears when the main attack ends.**

The template is `o_turn_default_dark`. It sets `timer_end = undefined` in Create — an important step because the base default is 60. Here is a shorter main-turn version (the engine example uses a longer limit):

![Timeline of a main attack and a support attack that ends after checking that the last main turn ended](../images/battle-system/preview/support-lifetime.svg)

```gml
// Create_0.gml
event_inherited()
timer_end = undefined
```

```gml
// Other_10.gml
event_inherited()
__support_init_default()

if !am_support
    timer_end = 60          // only a MAIN turn gets a timer
                            // support turns leave timer_end undefined
```

```gml
// Step_0.gml
event_inherited()

if timer == 0
    exit

var _period = clamp(25 - (5 * buff), 15, 25)
if timer % _period == 0 {
    instance_create(o_enc_bullet_dark, /* … */)
}

__support_destroy_check();
```

Note the shape: the support turn has **no automatic timer limit** (its elapsed `timer` still counts up). It lives exactly as long as the main attack does.

---

## Difficulty that scales with the encounter

Two counters are handed to every turn object in User Event 0:

| Field | Meaning |
|---|---|
| `buff` | how many **identical** turn objects were merged into this one — 0 when the enemy is alone |
| `debuff` | how many **other** turn objects (of any type) were alive at init |

`buff` goes up when you put two of the same enemy in an encounter; `debuff` goes up when the enemy is fighting alongside different creatures.

Use them instead of writing separate patterns:

```gml
var _period = clamp(30 - 8 * buff, 14, 30)      // denser with more of the same
var _damage = max(2, 4 - debuff)                 // gentler in a crowded fight
```

This is how one enemy definition covers "alone", "in a pair" and "in a mixed group" without branching.

---

## Driving the enemy's sprite during its attack

`enemy_struct.actor_id` is the on-screen instance of the enemy this turn belongs to. Animating it during the attack is what makes a pattern feel like it came *from* the creature.

`o_ex_turn_dentos` does this with cutscene calls, which queue neatly instead of fighting the Step:

```gml
// Step_0.gml
event_inherited()
var inst = enemy_struct.actor_id

if pattern == "explosions" {
    if timer > 0 {
        if timer % 60 == (enemy_index * 20) % 60 {
            current_cutscene = cutscene_create()

            cutscene_set_variable(inst, "image_speed", 0)
            cutscene_set_variable(inst, "image_index", 3)
            cutscene_animate(0, 3, 10, "linear", inst, "shake")
            cutscene_sleep(15)
            cutscene_set_variable(inst, "image_index", 0)
            cutscene_animate(3, 0, 20, "linear", inst, "shake")

            cutscene_func(function() { /* Spawn your bullet here. */ })

            cutscene_play()
        }
    }
}
```

Two things to steal from this:

**`(enemy_index * 20) % 60`** staggers the attack when several of the same enemy are on the field, so they do not all fire on the same frame.

**`shake`** is a field on `o_ow_depthobj`, which every actor inherits — animating it from 0 to 3 and back is a ready-made recoil.

Simpler, without cutscenes:

```gml
if timer == 20 {
    enemy_struct.actor_id.sprite_index = spr_my_enemy_attack
    enemy_struct.actor_id.image_index  = 0
}
```

The parent's Destroy returns the sprite to idle for you — as long as your Destroy calls `event_inherited()`.

!!! tip "Drawing the enemy in front of the bullets"
    Set `actor_id.depth_override` to bring the attacking enemy forward, as `o_ex_turn_sguy` does:

    ```gml
    var o = enemy_struct.actor_id
    o.depth_override = DEPTH_ENCOUNTER.BULLETS_OUTSIDE - (o.y - guipos_y())
    o.depth = o.depth_override
    ```

    Set it back to `undefined` when the attack ends.

---

## Ending a turn on a condition

`timer_end` covers most attacks. When the turn should last exactly as long as the pattern does, set `timer_end = undefined` and destroy the object yourself:

```gml
// Other_10.gml
event_inherited()
__support_init_default()
timer_end = undefined            // disable the automatic ending
```

```gml
// Step_0.gml
event_inherited()
if timer == 0 exit

// ... spawn bullets ...

if timer > 30 && !instance_exists(o_enc_bullet)
    instance_destroy()           // ends when the last bullet is gone

__support_destroy_check()
```

This example assumes only one controller creates bullets. Give projectiles an explicit lifetime or an offscreen cleanup rule so the condition can become true. In a multi-controller fight, track each turn’s own bullet IDs instead of waiting for all bullets of the parent type.

!!! danger "The most common way to freeze a battle"
    `timer_end = undefined` with no exit condition means the turn never ends and the fight locks up. If you use it, write the `instance_destroy()` in the same sitting. The console command `encounter_end` gets you out while testing.

---

## Making graze part of the design

Every bullet carries two numbers that shape how the player *wants* to move:

| Field | Default | Effect |
|---|---|---|
| `graze` | 2 | TP awarded for brushing past |
| `time_points` | 5 | frames cut from `timer_end` for brushing past |

Turning these up on wide, slow bullets invites the player into the pattern. Turning them down — or to zero — on a dense curtain says *this one is not for showing off*.

`time_points` only applies to turn objects with `shorten_by_tension = true` (the default). Set it to `false` on a scripted attack whose timing must not change.

!!! info "The design test"
    If a pattern cannot be grazed, it provides no TP through that route. The player can still gain TP through DEFEND or other mechanics. Plan where TP should come from rather than accidentally starving spell users. Ask of every attack: **where is the reward for playing close?**

---

## Reusable helper objects

For anything with its own lifetime — a warning marker, a laser charging up, a projectile that spawns other projectiles — make a separate object rather than tracking state in the turn.

`o_ex_bullet_dentos_eye` is the pattern: a bullet that, at a certain point, spawns a different bullet:

```gml
// Step_0.gml of the parent bullet
instance_create(o_ex_bullet_dentos_diamond, x, y, depth, {
    speed: .2,
    direction: /* … */
})
```

Just remember the cleanup rule: **your turn object's Destroy is responsible for everything it spawned.** If the helper can outlive the turn, destroy it there too:

```gml
// Destroy_0.gml
event_inherited()
instance_destroy(o_enc_bullet)
instance_destroy(o_my_helper_object)
```

---

## The engine's own `instance_create`

The engine overrides `instance_create` (`scripts/custom/custom.gml:315`):

```gml
function instance_create(obj, xx = 0, yy = 0, dpth = 0, post_var_struct = {})
```

Two things differ from what you might expect, and both matter:

1. The struct is applied **after** the Create event runs, so it overrides defaults instead of being overwritten by them.
2. It only assigns fields that **already exist** on the instance. Inventing a new field in the struct is **silently ignored**.

![The wrapper invokes native creation and the Create event first, then applies existing fields and ignores undeclared fields](../images/battle-system/preview/post-create-values.svg)

That second rule catches everyone once. If you need to attach your own data to an instance, either declare the variable in that object's Create event first, or assign it after creation:

```gml
var inst = instance_create(o_enc_bullet, xx, yy, depth);
inst.my_own_field = 5;    // works; passing it in the struct would not
```

---

## Recruits

In DELTARUNE Chapter 2, sparing the same kind of enemy enough times recruits it to Castle Town. tlDR Engine tracks recruit progress in `scripts/recruits/recruits.gml`.

### How recruits work

An enemy is recruitable when its `recruit` field holds a recruit struct. The base `enemy()` sets `recruit = new enemy_recruit()`; the engine's own enemies can override it (`scripts/enc_enemies/enc_enemies.gml:261`). Recruit structs inherit from `enemy_recruit()`, whose `need` field is how many individuals of that species must be spared (default `2`). The engine matches records by **constructor type**, not the display name (`recruit_is_same` and `recruit_lose` in `scripts/recruits/recruits.gml`). That is why we created separate constructors in Chapters 15 and 26.

Open `rpg_enc_recruits` and inspect the existing Sonso constructor. Do not create a second copy:

```gml
// scripts/rpg_enc_recruits/rpg_enc_recruits.gml
function enemy_recruit_sonso(data = {progress: 0}) : enemy_recruit(data) constructor {
    need    = 1                 // one cat on the main route
    name    = "Sonso"
    desc    = "A cave cat that likes being ignored."
    sprite  = spr_sonso_idle
    bgcolor = c_orange
    chapter = 1
    attack  = 4
    defense = 1
    element = "NONE"
    like    = "Being ignored"
    dislike = "Being called"
}

// inside rpg_enemy_sonso()
recruit = new enemy_recruit_sonso()
```

Sparing advances progress with `recruit_advance(enemy)` (`scripts/recruits/recruits.gml:3`), called from the spare cutscene in `scripts/cutscene_shortcuts/cutscene_shortcuts.gml`. Defeating a recruitable enemy calls `recruit_lose`, after which it can no longer be recruited (`recruit_islost`).

**Test through the game:** use a fresh file with both recruit constructors installed before any fights. Spare the original Lumo and the patrol Lumo to reach 2/2; spare Sonso in Mushroom Cave to reach 1/1. At a Dark World save crystal open **Recruits** and check that the two species have independent records (the menu displays RECRUITED instead of the completed fraction). In a separate test file, defeat Lumo and spare Sonso: Lumo's LOST status must not prevent Sonso's recruitment. The Recruits list only shows records that have been added, so a species defeated before it was ever spared may simply be absent; use the script check below if you need to verify LOST explicitly. The individual encounter flags still control whether each actor returns to its room. Save and reload a disposable file to verify that the records persist. Old victories do not retroactively grant progress to a new recruit constructor.

**Optional extension:** if you retained the two-cat encounter in [Chapter 28](the-arena.md#optional-put-the-two-cat-encounter-on-the-map), change Sonso's `need` from 1 to 3 **before starting a fresh test file**. Spare all three Sonso individuals (one in Mushroom Cave and two in the meeting cave). The 3/3 target applies only to that variant; otherwise keep 1. No recruitment town or additional room is required.

### Checking recruit status in scripts

All the recruit functions take an **enemy struct**:

```gml
var _sonso = new rpg_enemy_sonso();

if recruit_isrecruited(_sonso) {
    // Spawn the NPC in your town room!
}
var _progress = recruit_get_progress(_sonso);   // how many spares so far
var _need     = recruit_getneed(_sonso);        // how many it takes
var _lost     = recruit_islost(_sonso);         // whether recruitment was lost
```

---

## A checklist for a new attack

Before you call a pattern finished:

- [ ] Can it be dodged cleanly once the player understands it?
- [ ] Does the first second give time to react — nothing spawns on top of the soul?
- [ ] Is there somewhere worth grazing?
- [ ] If it uses `BLUE` or `ORANGE`, does the pattern clearly teach the contact rule, with enough warning and a fair response window?
- [ ] Does it look like it came from *this* creature, and not from a bullet library?
- [ ] Does the turn object clean up everything it spawned?
- [ ] Does the turn actually end — every path, including the ones you did not plan?


## Complete code — Chapter 29

The final main-route version of Sonso: Chapter 28 arena plus curved claws in calm. Create and configure `o_bullet_sonso_claw` and import its sprite before replacing the turn Step. Keep the original blue and orange projectiles in the other patterns. No other optional patterns are included.

[Download the Chapter 29 code (.zip)](../downloads/sonso-code-ch29.zip){ .md-button .md-button--primary }

<!-- code-zip: sonso-code-ch29 -->

| Destination | Complete GML |
|---|---|
| `o_actor_sonso` → Create | [sonso-actor-create.gml](../examples/sonso-actor-create.gml) |
| `rpg_enc_recruits` → `enemy_recruit_sonso()` | [sonso-recruit.gml](../examples/sonso-recruit.gml) |
| `rpg_enc_enemies` → `rpg_enemy_sonso()` | [sonso-enemy.gml](../examples/sonso-enemy.gml) |
| `rpg_enc_sets` → `rpg_enc_set_sonso()` | [sonso-encounter-world.gml](../examples/sonso-encounter-world.gml) |
| `room_dark_glowcave` → Sonso instance Creation Code | [sonso-world-instance.gml](../examples/sonso-world-instance.gml) |
| `o_turn_sonso` → Create | [sonso-create-ch28.gml](../examples/sonso-create-ch28.gml) |
| `o_turn_sonso` → User Event 0 | [sonso-user-event-0.gml](../examples/sonso-user-event-0.gml) |
| `o_turn_sonso` → User Event 2 | [sonso-user-event-2-ch28.gml](../examples/sonso-user-event-2-ch28.gml) |
| `o_turn_sonso` → Step | [sonso-step-ch29.gml](../examples/sonso-step-ch29.gml) |
| `o_turn_sonso` → Destroy | [sonso-destroy-ch28.gml](../examples/sonso-destroy-ch28.gml) |
| `o_bullet_sonso_claw` → Create | [sonso-claw-create.gml](../examples/sonso-claw-create.gml) |
| `o_bullet_sonso_claw` → Step | [sonso-claw-step.gml](../examples/sonso-claw-step.gml) |

<!-- end-code-zip -->

These are plain-text source snippets, not GameMaker asset packages. Open the files and paste into the named event, instance Creation Code or constructor. Add or replace only the named constructors inside shared scripts (one definition of each); never overwrite Lumo, Berto or other game content. The recruit file uses the main-route requirement of one Sonso; if you later choose the optional three-cat recruitment exercise, keep that intentional change. Keep the artwork, parent, mask, room placement and console picker settings from the chapter. The snapshots are checked against the written instructions, not compiled or play-tested in GameMaker.

!!! success "Checkpoint — Chapter 29"
    Keep Sonso’s curved claws, Chapter 28 arena, three mood attacks and cleanup. Test two consecutive rounds and both FIGHT and peaceful victory in fresh test sessions. Test optional recipes only in isolated practice; remove unfinished variants.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

Part 6 starts with [Items and equipment](../systems/items-and-equipment.md): add rewards, equipment and a treasure chest to the world you already built.
