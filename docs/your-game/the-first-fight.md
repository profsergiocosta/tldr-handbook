# The first fight

!!! info "Before you begin"
    Berto can fight and cast his spell. Import Lumo's assets. Create the actor, enemy constructor, encounter and turn in dependency order; append to existing scripts if they exist.

At the end of [Berto joins the party](berto-joins.md) the character and Berto stood in
the second cave, next to a dark cave mouth on the right that did not open. In this chapter it opens. Behind
it is a third cave, full of small glowing mushrooms, and one of them is in the way:
**Lumo**, a shy mushroom who glows when it is happy and hides under its cap when it is
scared. Touch it and the first real fight starts, with Berto fighting at the
character's side.

By the end, the cave mouth works both ways, Lumo waits in front of the tunnel, touching
it starts a fight, and the fight can be won by FIGHT or by kindness: waving at Lumo
scares it, but humming a tune together with Berto calms it at once. Once the fight is
over, Lumo is gone from the cave for good.

Rooms and doors reuse the same approach as [Berto joins the party](berto-joins.md).
This is your first custom fight. You will create four pieces in dependency order:
the enemy's actor, its data sheet, the encounter, and its attack. Then place it
in the room. Later, [Mastering the Battle System](../index.md#part-5-mastering-the-battle-system)
builds a second enemy with more advanced behaviours.
You do not need those later chapters to complete Lumo.

!!! note "Berto is ready to fight"
    In a fight, every party member stands in the battle and takes a turn. The last two
    chapters got Berto ready for that: his poses and icon in
    [Berto's battle sprites](berto-battle-sprites.md), and his own weapon in
    [Berto's stats, equipment and spell](berto-stats.md). The weapon matters most:
    without one, the game stops the first time he attacks.

!!! tip "Never played a battle like this?"
    Read the [player's guide to a fight](../battle-system/overview.md#what-the-player-actually-does) before building Lumo. It explains the menu, HP, MERCY, TP, choosing actions for two allies, attack timing and the enemy's dodging phase, with Lumo as the example. Read only the conceptual section for now; the practical steps in Chapter 25 assume you have finished this chapter.

---

## What we are building

| Piece | Object | Explained in |
|---|---|---|
| The third Dark World room | `room_dark_glowcave`, with `o_dev_world` left on `WORLD_TYPE.DARK` | [The fall, Step 3](the-fall.md#step-3-the-first-dark-world-room) |
| The cave mouth, both ways | `o_trigger_warp` and `o_dev_marker_land` in each room | [Berto joins the party, Step 2](berto-joins.md#step-2-the-arch-both-ways) |
| Lumo's sheet | `rpg_enemy_lumo()`, an `enemy()` | [Building Sonso, Step 2](../battle-system/your-first-enemy.md#step-2-the-minimum-enemy-that-compiles) |
| The fight | `rpg_enc_set_lumo()`, an `enc_set()` | [Building Sonso, Step 3](../battle-system/your-first-enemy.md#step-3-the-encounter) |
| Lumo's ACTs, one with Berto | the `acts` field of the sheet | [Building Sonso, Step 7](../battle-system/your-first-enemy.md#step-7-the-acts-the-puzzle) |
| Lumo's attack | `o_turn_lumo`, a child of `o_turn` | [The enemy's attack, Step 8](../battle-system/the-enemys-attack.md#step-8-his-own-turn-object) |
| Lumo on the map | `o_actor_lumo`, a child of `o_actor_e` | [The enemy's attack, Step 11](../battle-system/the-enemys-attack.md#a-from-an-actor-on-the-map-the-canonical-way) |
| Staying beaten | a memory flag, set when the fight is won | [The bedroom, Step 4](the-bedroom.md#step-4-something-to-examine-the-desk) |

### Example drawings

There are five new pictures: the back wall of the third cave and four of Lumo. The
wall has the way back on the left (the other side of the cave mouth) and a low tunnel
on the right, which is the way on and which a later chapter opens. This is the room
with Berto where the party arrives and Lumo in front of the tunnel, enlarged three
times:

![The third Dark World room: purple rock with small glowing cyan mushrooms at its foot,
a rough cave mouth on the left, a low arched tunnel on the right, Berto standing below
the cave mouth, and Lumo, a small mushroom with a cyan cap and a cream stem, standing in
front of the tunnel](../images/dark-world/preview/room_dark_glowcave_x3.png)

And Lumo, enlarged eight times: the two frames of standing still (the cap squashes a
little and the spots glow brighter), hurt, and spared:

![Lumo four times: standing with round eyes, the same squashed one pixel with brighter
spots, hurt with screwed-up eyes and an open mouth, and spared with closed happy eyes
and pink cheeks](../images/lumo/preview/lumo_all_x8.png)

The files, at their real size and ready to **Import** in the sprite editor, are
[`spr_dark_wall_3.png`](../images/dark-world/spr_dark_wall_3.png) (320 × 60),
Lumo standing as
[`spr_lumo_idle_strip2.png`](../images/lumo/spr_lumo_idle_strip2.png) (two frames of
28 × 32), [`spr_lumo_hurt.png`](../images/lumo/spr_lumo_hurt.png) and
[`spr_lumo_spare.png`](../images/lumo/spr_lumo_spare.png) (28 × 32 each). They are
original drawings for this book, not taken from DELTARUNE.

[Download the wall and Lumo's three sprites (.zip)](../downloads/the-first-fight.zip){ .md-button }

!!! tip "No drawings yet? Borrow"
    The wall from [The fall](the-fall.md#example-drawings) works, with its arch in the
    middle (move the warps to match). Use Lumo's original supplied sprites here. In Part 5, [Building Sonso](../battle-system/your-first-enemy.md) adds a different creature with its own set of artwork.

---

## How a fight on the map works

![Map actor holds an encounter instance; encounter contains the instantiated enemy and win hook; enemy references its actor and turn object.](../images/lumo/preview/encounter-asset-relationships.svg)


This is the canonical way from
[The enemy's attack, Step 11](../battle-system/the-enemys-attack.md#a-from-an-actor-on-the-map-the-canonical-way),
followed from start to end:

1. **Lumo stands in the room** as an `o_actor_e`, an actor that carries an encounter
   in its **`encounter`** variable.
2. **The leader touches it.** Every step, the actor checks whether it overlaps the
   leader; if so, it switches to its `s_intro` picture and starts its encounter
   (`objects/o_actor_e/Step_0.gml:67-84`). The engine's default `s_intro` is a virus
   monster's (`objects/o_actor_e/Create_0.gml:3`), so Lumo sets its own.
3. **The same actor becomes the enemy in the battle.** Before creating a new body for
   the enemy, the battle looks for an actor of the enemy's `obj` near the party and
   uses it (`objects/o_enc_anim/Alarm_4.gml:5-12`). That is why the enemy sheet names
   `o_actor_lumo` as its `obj`: the Lumo on the map walks into the battle.
4. **The battle ends when no enemy is still fighting**
   (`scripts/enc_sets/enc_sets.gml:11-17`). Lumo stops fighting when it is spared or
   when its HP reaches 0.
5. **Either way, the actor is destroyed.** Spared, it flashes and is removed
   (`scripts/cutscene_shortcuts/cutscene_shortcuts.gml:61`). Beaten, it runs off to the
   right and removes itself (`scripts/enc_enemies/enc_enemies.gml:93-98` and
   `objects/o_actor_e/Step_0.gml:86-99`). The party walks back to where it stood when
   the fight started (`objects/o_enc/Step_0.gml:482-483`).

The one thing the engine does not do is remember. Lumo was placed in the room, so the
room creates it again every time you come back. Step 6 fixes that, the same way the
desk in the bedroom remembers being looked at.

---

## Step 1 — The third cave, and the way in

This is [Berto joins the party, Steps 1 and 2](berto-joins.md#step-1-the-second-cave)
again, with a new name and a new wall.

**The room.**

1. **Create → Room**, name it **`room_dark_glowcave`**. **Width `320`**, **Height
   `240`**, grid **20 × 20**, with the same four layers in [the same order as the bedroom](the-bedroom.md#step-1-an-empty-light-world-room):
   `collisions`, `Instances`, `walls`, `Background`, from top to bottom.
2. On **`Instances`**: **`o_dev_world`** at `(0, 0)`, left on **`WORLD_TYPE.DARK`**,
   and **`o_dev_playermarker`** at **`(50, 100)`**, below the cave mouth on the left.
3. **Create → Sprite**, **`spr_dark_wall_3`**, **Import**
   [`spr_dark_wall_3.png`](../images/dark-world/spr_dark_wall_3.png), origin top-left.
   On **`walls`**, drag it in at **`(0, 0)`**.
4. On **`Background`**, the **Sprite** `spr_dark_floor`, with **Horizontal Tile** and
   **Vertical Tile** ticked.
5. On **`collisions`**, four new `o_block` instances, exactly as in [the bedroom, Step 2](the-bedroom.md#step-2-floor-and-walls) (every room needs its own): back `(0, 0)` 16 × 3, left
   `(0, 0)` 1 × 12, right `(300, 0)` 1 × 12, bottom `(0, 220)` 16 × 1. The back wall
   also closes the tunnel on the right, for now.

The numbers below are for the openings in the example walls. If yours are somewhere
else, place each warp and marker by [the rule in Leaving home](leaving-home.md#step-2-the-bedroom-door-becomes-an-exit),
measured from your own opening: the warp on the row of floor right under it, as wide
as it, and the marker in the next room two tiles below that room's opening.

!!! important "Two doors, two landing markers"
    `room_dark_meeting` now has two entrances. Keep the existing
    **`o_dev_marker_land` with `m_id = 0`** below the left arch. Add a second one
    with **`m_id = 1`** below the right cave mouth (Step 9).

    A warp's **`target_marker`** selects a landing marker in its **destination
    room**, not in the room the party is leaving. Select each `o_dev_marker_land`
    instance in the Room Editor and open its **Variables** panel to set `m_id`.
    Do not change the object asset's default, or the overlapping player marker.

**From the second cave to the third.** Open **`room_dark_meeting`**. If you used the borrowed single-arch wall from Chapter 12, replace it with `spr_dark_wall_2` now and move the old warp back to `(40, 60)` and both old markers (P, L0) back to `(60, 100)`. A right-hand warp with no visible right-hand opening would be confusing.

6. On **`Instances`**, place an **`o_trigger_warp`** at **`(250, 60)`**, scale **`2`**
   × **`1`**, under the cave mouth on the right: `target_room`
   **`room_dark_glowcave`**, `target_marker` **`0`**, no sounds, `exit_direction`
   **`DIR.DOWN`**.
7. In **`room_dark_glowcave`**, place an **`o_dev_marker_land`** at **`(50, 100)`**,
   on the player marker. Its `m_id` is already `0`.

**And back.**

8. In **`room_dark_glowcave`**, place an **`o_trigger_warp`** at **`(30, 60)`**, scale
   **`2`** × **`1`**: `target_room` **`room_dark_meeting`**, `target_marker` **`1`**,
   no sounds, `exit_direction` **`DIR.DOWN`**.
9. In **`room_dark_meeting`**, place an **`o_dev_marker_land`** at **`(270, 100)`**,
   below the cave mouth, and set its **`m_id`** to **`1`**.

**Check the room in the editor.** In the example layout, the second cave should
look like this. The gold rectangles are the exit warps; the teal crosses are the landing markers. The blue ring shows the separate player marker (P), sharing the position of L0.

![Diagram of room_dark_meeting, with the left warp at (40, 60), right warp at (250, 60), landing marker 0 at (60, 100) and landing marker 1 at (270, 100). The left marker receives the party from room_dark_arrival and the right marker from room_dark_glowcave. An optional chest is marked at (120, 160).](../images/dark-world/preview/meeting-landing-markers.svg)

All four warps follow the same rule: **`target_room`** chooses the destination room,
and **`target_marker`** chooses the `o_dev_marker_land` whose `m_id` matches it in
that room.

| Warp in | Opening | `target_room` | `target_marker` |
|---|---|---|---|
| `room_dark_arrival` | Middle | `room_dark_meeting` | `0` |
| `room_dark_meeting` | Left | `room_dark_arrival` | `0` |
| `room_dark_meeting` | Right | `room_dark_glowcave` | `0` |
| `room_dark_glowcave` | Left | `room_dark_meeting` | `1` |

Marker IDs need to be distinct among landing markers **within the same room**.
It is fine to reuse `0` in different rooms. Keep one `o_dev_playermarker` per room:
it creates the party; landing markers choose where the party appears after a warp.
See [Leaving home](leaving-home.md#how-a-door-moves-the-party) for what the engine does.

**Test:** ++tab++ + ++r++ to `room_dark_meeting` (with Berto added by ++tab++ + ++p++,
or by talking to him). Walk up into the cave mouth on the right: Kris and Berto are in
the mushroom cave, below the cave mouth on the left. Walk up into it: back in the
second cave, below the cave mouth, not below the arch.

---

### Optional — Give the player a healing item before the fight

Place an instance of **`o_ow_chest`** on the `Instances` layer in `room_dark_meeting` at a free spot, for example `(120, 160)`. Open the instance's **Variables** and set `item_inside` to the expression `new item_lightcandy()`. The engine already provides this item; use it for now. [Chapter 30 — Items and equipment](../systems/items-and-equipment.md) adds separate custom rewards in later caves; you do not need those constructors yet.

The reward is optional: Light Candy also sells for 100 D$, so skip this chest if you want to test the intended shop economy using only battle rewards. If you keep it, leave space in your bag or storage before opening it; Chapter 30 upgrades this chest to prevent losing the reward when both are full.

Face the chest and press ++z++ to open it; ++c++ (or ++ctrl++) opens the overworld menu where you can check the inventory. During combat, choose **ITEM**, then the item and the character to heal. The chest opens only once per saved game state. For a quick test without a chest, hold ++tab++ + ++i++ and select an item in the console's Item Select.

---

## Step 2 — Lumo's sheet

Lumo is an `enemy()`, written like Sonso in
[Building Sonso, Steps 1 and 2](../battle-system/your-first-enemy.md#step-1-where-the-four-pieces-live).

Create the sprites and the actor object **before** writing the enemy sheet. That
way the asset names in the code already exist, and you can compile after this step.

1. Import Lumo's three sprites: **`spr_lumo_idle`** from
   [`spr_lumo_idle_strip2.png`](../images/lumo/spr_lumo_idle_strip2.png) (two frames),
   **`spr_lumo_hurt`** and **`spr_lumo_spare`**. For all three, set the **origin** to
   **Bottom Centre**, so Lumo stands on its feet. For `spr_lumo_idle`, set **Fps** to
   **4**, as for Berto's walk in
   [A new character](berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask).
2. **Create → Object**, name it **`o_actor_lumo`**, set its **Sprite** to
   **`spr_lumo_idle`** and its **Parent** to **`o_actor_e`**.
   **Add Event → Create**:

    ```gml
    event_inherited()

    s_intro = spr_lumo_hurt     // the startled picture when the party touches it
    ```

    Do not place the actor in a room or set its `encounter` yet (Step 5).
3. In the Asset Browser, **Create → Script**, name it **`rpg_enc_recruits`** (or open it if it already exists). Clear the generated template if it is a new script, and append this constructor outside any other function:

    ```gml
    function enemy_recruit_lumo(data = {progress: 0}) : enemy_recruit(data) constructor {
        need    = 2
        name    = "Lumo"
        desc    = "A shy mushroom that glows when it feels safe."
        sprite  = spr_lumo_idle
        bgcolor = c_aqua
        chapter = 1
        attack  = 2
        defense = 0
        element = "NATURE"
        like    = "Quiet songs"
        dislike = "Sudden noises"
    }
    ```

    This is Lumo's own recruitment record: sparing two individuals of this species completes it. The second Lumo arrives in Chapter 19. The default engine recruit is a sample called "Test"; using our own constructor prevents different enemy species from sharing that record. The `data` argument restores saved progress.

4. In the Asset Browser, **Create → Script**, name it **`rpg_enc_enemies`** and clear the
   default template. If the script already exists (for example, from the older edition),
   open it instead and keep its other constructors.
5. At the bottom of `rpg_enc_enemies`, write:

```gml
// scripts/rpg_enc_enemies: at the bottom of the script
function rpg_enemy_lumo() : enemy() constructor {
    name = "Lumo"
    obj  = o_actor_lumo      // the actor created in Step 2

    hp      = 40
    max_hp  = 40
    attack  = 2
    defense = 0
    carrying_money = 5
    recruit = new enemy_recruit_lumo()

    s_idle  = spr_lumo_idle
    s_hurt  = spr_lumo_hurt
    s_spare = spr_lumo_spare

    scared = false           // our own field: true after you wave at it

    dialogue = method(self, function() {
        if scared
            return "* (Lumo hides under its cap.)"
        if o_enc.turn_count == 0
            return "* H-hello...?"
        return choose("* Too... bright...", "* Are you... nice?")
    })

    turn_object = o_turn_default   // for now; Step 4 gives it its own attack
}
```

Here is what the enemy sheet does:

- **`attack = 2`** is the small cat from
  [Building Sonso, Step 2](../battle-system/your-first-enemy.md#step-2-the-minimum-enemy-that-compiles)
  ("for a harmless cat, use 2"). Lumo is meant to be easy.
- **`scared`** is a field of our own on the sheet, like Sonso's `mood`. The sheet lives
  for the whole fight, so this is where Lumo remembers being waved at
  ([Building Sonso, Step 6](../battle-system/your-first-enemy.md#step-6-giving-him-a-voice)).
- **`dialogue`** is a function bound with `method(self, ...)`, so it can read
  `scared`. It is called with no arguments, before each attack (Step 6 of the same
  chapter has the line that calls it).
- **`obj = o_actor_lumo`** points to the actor object you just created. The
  built-in `o_turn_default` is available now; Step 4 replaces it with Lumo's own
  attack, after that object has been created.

**Test:** save and press ++f5++ to check that the enemy sheet compiles. Lumo is
not in the room yet. If GameMaker reports errors for unrelated engine files even
with an empty script, first try **Build → Clean** and run again.

---

## Step 3 — The encounter, and staying beaten

The encounter says who fights, where and to what music, as in
[Building Sonso, Step 3](../battle-system/your-first-enemy.md#step-3-the-encounter).

1. Create an empty script called **`rpg_enc_sets`**, just as you created `rpg_enc_enemies`.
   If it already exists, keep its contents.
2. At the bottom, write:

```gml
// scripts/rpg_enc_sets: at the bottom of the script
function rpg_enc_set_lumo() : enc_set() constructor {
    enemies     = [ new rpg_enemy_lumo() ]   // the `new` is not optional
    enemies_pos = [ [0, 0, true] ]
    flavor      = "* A shy mushroom is in the way."
    bgm         = mus_battle

    ev_win = function() {
        memory_set("dark_world", "lumo_met", true)
    }
}
```

The first four lines specify the enemy instances, positions, introductory text and music. The new one is
**`ev_win`**, a hook the battle calls once, when it is won
(`objects/o_enc/Step_0.gml:418-420`). It sets a flag in the game's memory, the same
kind of flag as the desk's in
[The bedroom, Step 4](the-bedroom.md#step-4-something-to-examine-the-desk). Step 6
reads it.

!!! info "Why on the encounter, not on Lumo's sheet?"
    `enemy()` has an `ev_win` too, but the battle only calls it for enemies that are
    **still fighting** when it is won (`objects/o_enc/Create_0.gml:333-340`). A spared
    or beaten Lumo is not, so its own `ev_win` would never run. The encounter's
    `ev_win` is always called (`objects/o_enc/Create_0.gml:341-342`).

!!! tip "Testing from the console"
    If you want to jump straight into this fight while you work, add
    `rpg_enc_set_lumo` to the list in `o_dev_encselect`, as in
    [Building Sonso, Step 4](../battle-system/your-first-enemy.md#step-4-register-the-encounter-in-the-console-picker),
    and use ++tab++ + ++e++. Lumo then appears without its actor on the map, so add
    Berto first (++tab++ + ++p++), or he will not be in the fight.

---

## Step 4 — Lumo's attack

Lumo's attack is one soft rain: glowing spores falling slowly from the top of the box.
When Lumo is scared, they fall twice as often. It is the drizzle from Sonso's Hiss in
[The enemy's attack, Step 9](../battle-system/the-enemys-attack.md#step-9-moods-become-bullet-patterns),
slower and with nothing else.

1. **Create → Object**, **`o_turn_lumo`**, no sprite, **Parent `o_turn`**
   ([The enemy's attack, Step 8.1](../battle-system/the-enemys-attack.md#81-creating-the-object),
   including the warning about opening the parent's events by mistake).
2. Add three events. Accept when GameMaker offers to call the parent's event, so each
   one starts with `event_inherited()`. On a turn object, User Event 0 is *set the turn
   up*; the full list is in [User Events in the engine](../reference/user-events.md#battles-the-turn-object).

**User Event 0** (*Add Event → Other → User Events → User Event 0*):

```gml
event_inherited()

timer_end = 90      // the attack lasts 3 seconds (30 frames = 1 second)
```

**Step** (*Add Event → Step → Step*):

```gml
event_inherited()          // counts `timer` and ends the turn at `timer_end`

if timer == 0
    exit                   // the box is not there yet

var every = (enemy_struct.scared ? 8 : 16)     // frames between two spores

if timer % every == 0 && timer < timer_end - 20 {
    instance_create(o_enc_bullet,
        o_enc_box.x + irandom_range(-32, 32),
        o_enc_box.y - 60,
        DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
            speed: 2, direction: 270, att: 2
        })
}
```

**Destroy** (*Add Event → Destroy*):

```gml
event_inherited()               // Lumo goes back to its idle picture
instance_destroy(o_enc_bullet)  // no spores left over for the next turn
```

3. Go back to Lumo's sheet from [Step 2](#step-2-lumos-sheet): open the script
   **`rpg_enc_enemies`** and find `rpg_enemy_lumo`. Change only its last line, from
   `o_turn_default` to **`o_turn_lumo`**. The whole function then reads:

    ```gml
    // scripts/rpg_enc_enemies: rpg_enemy_lumo (from Step 2)
    function rpg_enemy_lumo() : enemy() constructor {
        name = "Lumo"
        obj  = o_actor_lumo      // the actor created in Step 2

        hp      = 40
        max_hp  = 40
        attack  = 2
        defense = 0
        carrying_money = 5
        recruit = new enemy_recruit_lumo()

        s_idle  = spr_lumo_idle
        s_hurt  = spr_lumo_hurt
        s_spare = spr_lumo_spare

        scared = false           // our own field: true after you wave at it

        dialogue = method(self, function() {
            if scared
                return "* (Lumo hides under its cap.)"
            if o_enc.turn_count == 0
                return "* H-hello...?"
            return choose("* Too... bright...", "* Are you... nice?")
        })

        turn_object = o_turn_lumo   // <-- changed: was o_turn_default
    }
    ```

What each part does is explained in
[The enemy's attack, Step 8.2](../battle-system/the-enemys-attack.md#82-the-events-one-at-a-time):
`timer` counts while the turn runs and the turn ends when it passes `timer_end`
(`objects/o_turn/Step_0.gml:1-5`), `enemy_struct` is Lumo's sheet, already filled in
when User Event 0 runs, and the parent's Destroy puts the idle picture back
(`objects/o_turn/Destroy_0.gml:5`). Sonso's turn also has a Create event and two
`__support_` calls; those are for fights with several enemies, and Lumo is alone, so
it does without them.

The spores are the engine's plain test bullet (`objects/o_enc_bullet/o_enc_bullet.yy:36-38`).
Each hit starts with base damage `5 × att`, so 10 before defense and other modifiers ([How a fight works](../battle-system/overview.md#the-bullet)).
Starting 60 pixels above the box and falling 2 pixels a frame, a spore takes about a
second to cross it, which is easy to read.

---

## Step 5 — Lumo on the map

The actor object was created in Step 2. Now that its sheet, encounter and attack
are ready, you can place it in the cave.

1. Open **`room_dark_glowcave`** and place an **`o_actor_lumo`** on **`Instances`** at
   **`(250, 130)`**, between the party and the tunnel.
2. In the actor instance's **Variables** panel, set **`encounter`** to
   **`new rpg_enc_set_lumo()`**. Leave the rest as it is.

Leaving the rest is a choice. `enable_chasing` is on by default
(`objects/o_actor_e/o_actor_e.yy:38`), which draws the red glow that marks an enemy on
the map (`objects/o_actor_e/Draw_0.gml:1-26`). But `chase_dist` is `undefined`
(`objects/o_actor_e/o_actor_e.yy:42`), so Lumo never runs at the party
(`objects/o_actor_e/Step_0.gml:15`): it is shy, and it waits to be touched. To make an
enemy that chases, see [The enemy's attack, Step 11](../battle-system/the-enemys-attack.md#a-from-an-actor-on-the-map-the-canonical-way).

**Test:** run, ++tab++ + ++r++ to `room_dark_meeting`, add Berto, and walk into the
mushroom cave. Lumo stands in front of the tunnel with a red glow, bobbing on its two
frames. Walk into it: the horn sounds, Lumo shows its startled face, and the battle
opens with Kris and Berto on the left, Lumo on the right, and "A shy mushroom is in
the way." above the menu. After your turn, Lumo says "H-hello...?" and the spores fall.
FIGHT until Lumo runs away: the battle ends and you are back in the cave, where you
started the fight, and Lumo is gone.

---

**Check the third cave after placing Lumo.** The only warp goes back to the second cave, where it selects landing marker **1** (not 0).

![Glowcave plan: left warp (30,60) targets meeting marker 1, player and landing marker 0 at (50,100), Lumo at (250,130), right tunnel closed.](../images/dark-world/preview/glowcave-first-fight-layout.svg)

## Step 6 — Staying beaten

Leave the cave and come back: Lumo is there again. The room creates every instance
placed in it each time it is entered, and nothing told this one not to. The flag from
Step 3 does.

In **`room_dark_glowcave`**, open the **Instance Creation Code** of `o_actor_lumo`:

```gml
// room_dark_glowcave, o_actor_lumo: Instance Creation Code
if memory_get("dark_world", "lumo_met") {
    instance_destroy()
    exit
}
```

It is the same check as Berto's in
[Berto joins the party, Step 3](berto-joins.md#step-3-berto-standing-in-the-cave), with
a flag in place of the party list. `memory_get` returns `undefined` for a flag that was
never set, so before the fight the test is false and Lumo stays
([Leaving home, Step 6](leaving-home.md#step-6-a-front-door-that-knows-about-grandma)
says why that is enough).

**Test:** fight Lumo, then walk out through the cave mouth and back in. The cave is
empty. Close the game and run it again: Lumo is back, because memory lives only while
the game runs. Saving it is the job of the save point, in the
[next chapter](save-and-music.md).

---

## Step 7 — The ACTs, and one with Berto

Now the puzzle. Lumo gets three ACTs: one that tells, one that looks friendly and is
wrong, and one that only works with Berto. Open the script **`rpg_enc_enemies`** again
and, inside `rpg_enemy_lumo`, add this **above the `turn_object` line** (the last line of
the function, changed in Step 4). The whole function after this step is in the box under
the code.

```gml
    // scripts/rpg_enc_enemies: inside rpg_enemy_lumo, above `turn_object`
    acts = [
        {
            name: "Check",
            desc: "Useless analysis",
            party: [],
            exec: function(slot, user) {
                encounter_scene_dialogue(
                    "* LUMO - ATK 2 DEF 0{br}{resetx}"
                  + "* A shy mushroom. Glows when it feels safe."
                )
            }
        },
        {
            name: "Wave",
            desc: "Say hi!",
            party: [],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.scared = true

                encounter_scene_dialogue("* " + party_getname(user) + " waved hello.{br}{resetx}* Lumo hid under its cap!")
            }
        },
        {
            name: "Hum",
            desc: "A quiet tune, together",
            party: ["berto"],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.scared = false

                enc_enemy_add_spare(slot, 100)   // the whole MERCY bar

                encounter_scene_dialogue("* " + party_getname(user) + " and Berto hummed a quiet tune.{br}{resetx}* Lumo's cap glowed softly.")
            }
        }
    ]
```

??? example "The whole `rpg_enemy_lumo` after this step"
    ```gml
    // scripts/rpg_enc_enemies: rpg_enemy_lumo, complete
    function rpg_enemy_lumo() : enemy() constructor {
        name = "Lumo"
        obj  = o_actor_lumo      // the actor created in Step 2

        hp      = 40
        max_hp  = 40
        attack  = 2
        defense = 0
        carrying_money = 5
        recruit = new enemy_recruit_lumo()

        s_idle  = spr_lumo_idle
        s_hurt  = spr_lumo_hurt
        s_spare = spr_lumo_spare

        scared = false           // our own field: true after you wave at it

        dialogue = method(self, function() {
            if scared
                return "* (Lumo hides under its cap.)"
            if o_enc.turn_count == 0
                return "* H-hello...?"
            return choose("* Too... bright...", "* Are you... nice?")
        })

        acts = [
            {
                name: "Check",
                desc: "Useless analysis",
                party: [],
                exec: function(slot, user) {
                    encounter_scene_dialogue(
                        "* LUMO - ATK 2 DEF 0{br}{resetx}"
                      + "* A shy mushroom. Glows when it feels safe."
                    )
                }
            },
            {
                name: "Wave",
                desc: "Say hi!",
                party: [],
                exec: function(slot, user) {
                    var me = o_enc.encounter_data.enemies[slot]
                    me.scared = true

                    encounter_scene_dialogue("* " + party_getname(user) + " waved hello.{br}{resetx}* Lumo hid under its cap!")
                }
            },
            {
                name: "Hum",
                desc: "A quiet tune, together",
                party: ["berto"],
                exec: function(slot, user) {
                    var me = o_enc.encounter_data.enemies[slot]
                    me.scared = false

                    enc_enemy_add_spare(slot, 100)   // the whole MERCY bar

                    encounter_scene_dialogue("* " + party_getname(user) + " and Berto hummed a quiet tune.{br}{resetx}* Lumo's cap glowed softly.")
                }
            }
        ]

        turn_object = o_turn_lumo   // from Step 4
    }
    ```

The rules for `exec` are in
[Building Sonso, Step 7](../battle-system/your-first-enemy.md#three-rules-about-exec):
`slot` is Lumo's place in the fight, `user` is the name of whoever chose the ACT, the
first line fetches Lumo's sheet, and the text goes through
`encounter_scene_dialogue`. What is new is **`party: ["berto"]`**:

- **It is still Kris's ACT.** In this party setup, only Kris has the ACT button; the others have MAGIC in
  that place ([Building Sonso, Step 7](../battle-system/your-first-enemy.md#what-an-act-is)).
  So `user` is Kris, and the text names Berto by hand.
- **Berto takes part.** When Kris chooses it, the battle adds the names in `party` to
  the ones acting (`scripts/enc_buttons/enc_buttons.gml:102-108`) and marks them busy
  (`:129-130`), so Berto's turn in the menu is skipped that round. If Berto has an
  `act` battle sprite, he shows it.
- **His icon is drawn next to the name** in the ACT list, from his `s_icon`
  (`objects/o_enc/Draw_64.gml:278-288`), the icon from
  [Berto's battle sprites](berto-battle-sprites.md).
- **Without Berto in the party, the ACT is not offered**: the list drops any ACT whose
  `party` names someone missing (`objects/o_enc/Create_0.gml:288-300`).

`enc_enemy_add_spare(slot, 100)` fills the MERCY bar at once
(`scripts/enc_scripts/enc_scripts.gml:83`), and when the bar is full it switches Lumo
to its spare picture, the happy one (`:110-113`). With MERCY at 100, SPARE works
(`scripts/enc_actions/enc_actions.gml:328`). And because `scared` is now `false`, the
spores slow down again.

**Test:** walk into Lumo with Kris and Berto in the active party.

1. With Kris selected, use the arrow keys to highlight **ACT**, press ++z++, select Lumo, then **Hum** and confirm. Berto must be in the party and able to act.
2. Hum uses both characters, so Berto's action selection is skipped. Lumo's MERCY fills to 100% and its happy sprite appears.
3. Dodge the spores. When the next round begins, choose **SPARE**, select Lumo and confirm. Choose **DEFEND** for any remaining character if asked for another action.
4. The battle ends peacefully, and the cave stays empty when you come back.

To test the other branch, choose **ACT → Wave** instead of Hum on the first turn, choose **DEFEND** for Berto, and dodge: Lumo hides under its cap and the spores become faster. Hum is not dependent on Wave; you can use it straight away.

!!! tip "Sparing without the right ACT"
    Pressing SPARE before MERCY is full still adds 20% each time
    (`mercy_add_pity_percent` on `enemy()`, used at
    `scripts/enc_actions/enc_actions.gml:369-370`). From 0% MERCY, five unsuccessful
    SPARE attempts fill the bar to 100%; the **sixth attempt** successfully spares
    Lumo. Attempts are actions, not necessarily battle rounds: more than one party
    member can choose SPARE in a round.

---

## Testing checklist

- [ ] The cave mouth in the second cave leads to the mushroom cave, without a sound.
- [ ] The cave mouth on the left of the mushroom cave leads back, below the cave mouth, not below the arch.
- [ ] Lumo stands in front of the tunnel, bobbing, with a red glow, and does not move.
- [ ] Touching Lumo shows its startled face and starts the battle, with Kris and Berto.
- [ ] The spores fall slowly; after **Wave** they fall twice as often.
- [ ] **Hum** shows Berto's icon, skips Berto's turn and fills the MERCY bar.
- [ ] **SPARE** with full MERCY ends the battle; so does beating Lumo with FIGHT.
- [ ] After the battle, the party is back where it started the fight, and Lumo is gone.
- [ ] Leaving and coming back, Lumo is still gone.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| Returning from the third cave puts the party below the left arch | In `room_dark_meeting`, check the right landing marker's `m_id = 1`. In `room_dark_glowcave`, the return warp must use `target_room = room_dark_meeting` and `target_marker = 1` (Step 1) |
| The game does not start: `o_actor_lumo` or `o_turn_lumo` not found | Create the actor in Step 2 before writing the sheet, and create the turn in Step 4 before referring to it |
| The battle crashes as soon as it opens | `enemies = [ rpg_enemy_lumo() ]` without `new` (Step 3) |
| Touching Lumo does nothing | Its `encounter` Variable Definition was not set, or its parent is not `o_actor_e` (Step 5) |
| The battle opens with the virus monster's startled face | The Create event of `o_actor_lumo` is missing `s_intro = spr_lumo_hurt` (Step 2) |
| A second Lumo appears in the battle, and the one on the map stays | The sheet's `obj` is not `o_actor_lumo` (Step 2), so the battle did not find the actor and made a new one |
| Lumo floats above the floor or sinks into it | The sprites' origin is not Bottom Centre (Step 2) |
| The battle never leaves Lumo's attack | `event_inherited()` is missing at the top of `o_turn_lumo`'s Step (Step 4) |
| Spores from one turn are still there in the next | The Destroy event of `o_turn_lumo` is missing (Step 4) |
| There is no **Hum** in the ACT list | Berto is not in the party, or the name in `party` is not exactly `"berto"` |
| **Hum** is in the list but cannot be chosen | Berto's HP is at 0; an ACT needs everyone it names to be up (`objects/o_enc/Draw_64.gml:281-282`) |
| The game stops when Berto attacks | Berto has no weapon; see the warning at the top of this chapter |
| Lumo is back every time you enter the cave | The Instance Creation Code is missing (Step 6), or `ev_win` sets a different flag name |
| Lumo is back after closing the game | Expected: memory lives only while the game runs, until there is a save point |

I checked every step against the engine's source, but I have not built this fight in
GameMaker. If something on screen does not match, treat it as a bug in this chapter and
please tell me.

---

## Left for later

- **Losing.** If the spores take everyone's HP, the game goes to the game over screen.
  [Game over, and exporting the game](game-over-and-export.md) explains it and makes it
  the game's own.
- **The recruit counter.** Sparing Lumo advances its own record to 1/2. Sparing the
  second Lumo in Chapter 19 completes it; defeating either can mark this species as
  LOST. Other species have separate records. Old test saves made before adding
  `enemy_recruit_lumo()` do not retroactively credit victories to Lumo: start a fresh
  test file to verify it. [Advanced patterns](../battle-system/advanced-patterns.md#how-recruits-work)
  explains the system and tests it with Sonso.
- **Spores that look like spores.** They are the engine's test bullet. A bullet with
  its own picture is in
  [Advanced patterns](../battle-system/advanced-patterns.md).
- **A fight with two Lumos.** [The arena](../battle-system/the-arena.md#step-7-two-sonsos)
  shows what changes when an encounter has more than one enemy.
- **The tunnel.** The way on is drawn on the right but blocked.
  [A save point and music of your own](save-and-music.md) opens it.


!!! success "Checkpoint — Chapter 15"
    Play the route from arrival to meeting to glowcave and back. In one fresh playthrough defeat Lumo, in another spare Lumo with ACTs; test Berto's cooperative ACT. In the peaceful test, check the recruit counter advances to 1/2. Return to the cave to confirm the resolved actor stays gone. No persistence across a restart is expected until saving.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The character and Berto won their first fight, but the game forgets everything when it
closes. **[A save point and music of your own](save-and-music.md)** come next, so that a player can stop,
come back, and find Lumo still gone.
