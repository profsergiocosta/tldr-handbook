# Building a second enemy: Sonso { #your-first-enemy }

!!! info "Before you begin"
    Use the existing working Lumo scripts and the mushroom cave (`room_dark_glowcave`) from Chapter 15. Keep the sanctuary and all other existing rooms unchanged. Create Sonso's actor before referring to it. Append both constructors and preserve the existing debug-picker entries.

After Lumo, build a more expressive fight, in seven steps. The enemy gets a sheet,
an encounter, a voice and the ACTs that make him a puzzle;
[The enemy's attack](the-enemys-attack.md) continues with steps 8 to 11, his bullet
patterns and his place in the world.

Every click is written down, every step ends with something you can **run**, and you
never write more than about twenty lines without testing. The GameMaker words used
here (script, object, event, Parent, constructor) are explained in
[GameMaker in twenty minutes](../getting-started/gamemaker-basics.md), and MERCY and
ACTs in [What kind of game is this](../getting-started/what-kind-of-game.md).

---

## What we are building

Return to the mushroom cave from [The first fight](../your-game/the-first-fight.md), where Lumo first met the party. After Lumo's encounter is resolved, a new visitor appears: **SONSO**, a stray cat who decided the cave belongs to him.

He is a cat guarding his favourite patch of mushrooms — and the design joke
is that **the obvious button is the wrong one**. The player will try to `Call`
the cat ("here, kitty"), because that is what you do with a cat. Sonso will flatten his ears, offended, and attack harder.

What works is the opposite: **`Ignore`**. Look away. Then he comes to you on his
own.

That is the heart of this genre — the enemy is not a bag of HP, it is a small
social puzzle. And the best part: his **mood** changes the **bullet pattern**.
The player learns they made a mistake not by reading text, but because the attack
got worse.

| Mood | How you get there | What he says | The attack |
|---|---|---|---|
| `calm` (initial) | start of the fight | "does nothing, deliberately" | **Swipes** — three horizontal claw marks, alternating sides |
| `annoyed` | use **Call** | "hisses, ears back" | **Hiss** — fast drizzle plus a **blue pounce** (let go of the stick!) |
| `curious` | use **Ignore** | "pretends to look elsewhere" | **Purr** — an **orange** ring closing in slowly (do not stand still!) |

Two uses of `Ignore` (+50 MERCY each) and he relaxes. Peaceful ending.

### Where the enemies live

We will reuse the caves, not create any new rooms for combat. These are the story encounters on the completed map; the developer encounter picker is only for practice.

| Encounter | Room | Instance position | When it appears |
|---|---|---|---|
| Lumo | `room_dark_glowcave` | (250, 130) | First visit, until `lumo_met` |
| Mushroom patrol | `room_dark_crossing` | (80, 170) | Chapter 19; until `patrol_met` |
| Sonso | `room_dark_glowcave` | (220, 160) | On a later visit, after Lumo; until `sonso_met` (Chapter 27) |
| Two cats (optional challenge) | `room_dark_meeting` | (220, 170) | After Berto joins and Sonso is resolved; until `sonso_pair_met` (Chapter 28) |

![Mushroom cave plan: original Lumo, Sonso on a later visit, and the future chest.](../images/battle-system/preview/sonso-cave-plan.svg)

After the return to the Light World in Chapter 24, walk from the bakery into the living room and through the front door again. The earlier cave route is still available. The mushroom cave is the third cave, reached through the right arch of the meeting cave. Sonso is a side encounter there, not a mandatory new story room. Place him only in Chapter 27, after his custom attack works.

!!! tip "Why a cat?"
    Because the mechanic *is* the character. You never have to write a line of
    dialogue saying the cat is proud — the player finds out by getting hit. When
    you invent your own enemy, start there: **which human behaviour becomes a
    button rule?**

---

## Step 1 — Where the four pieces live

An enemy is not one file. It is four pieces in four places. Think of the sheet as data, the actor as the visible body, the turn as behavior and the encounter as the container that combines them.

![The encounter constructs enemy data, which references the actor and turn object and their respective parents](../images/battle-system/preview/enemy-pieces.svg)

| Piece | What it is | Where you write it | Name we will use |
|---|---|---|---|
| The enemy **sheet** (`enemy()`) | stats, sprites, dialogue, ACTs | the existing script `rpg_enc_enemies` | `rpg_enemy_sonso()` |
| The **encounter** (`enc_set()`) | which enemies, which music | the existing script `rpg_enc_sets` | `rpg_enc_set_sonso()` |
| The **turn** | the bullet pattern | a new **object**, parent `o_turn` | `o_turn_sonso` |
| The **actor** | the body on screen | a new **object**, parent `o_actor_e` | `o_actor_sonso` |

Both custom scripts already exist in Beyond the Door, because you created them for Lumo in Chapter 15. In a fresh practice project, you would create them. The engine keeps its built-in systems in scripts like `enc_enemies` and its examples in `ex_`-prefixed scripts (`ex_enc_enemies`, `ex_enc_sets`). By keeping your game content in dedicated scripts and actor objects, you reduce conflicts with future engine updates.

Create the actor first, append the enemy constructor below, add the encounter constructor in Step 3, and create the turn object from scratch in Step 8 of the next chapter.

### Import Sonso's original sprites { #for-sprites-we-borrow-the-cat-that-already-exists }

Sonso is a stocky cave cat: purple fur, amber eyes and a small turquoise bead. His palette echoes the violet cave walls and Lumo's glowing cap, but his silhouette and personality are his own. The five sprite assets below are original drawings for *Beyond the Door*.

[Download Sonso's sprites (.zip)](../downloads/sonso-sprites.zip){ .md-button .md-button--primary }

![Sonso sprite preview: four idle frames across the top; hurt, annoyed, curious and spared across the bottom.](../images/sonso/preview/sonso_all_x6.png)

| Import this PNG | Sprite asset name | Frame size | Frames | Playback |
|---|---|---|---:|---|
| [`spr_sonso_idle_strip4.png`](../images/sonso/spr_sonso_idle_strip4.png) | `spr_sonso_idle` | 48 × 32 | 4 | 4 FPS |
| [`spr_sonso_hurt.png`](../images/sonso/spr_sonso_hurt.png) | `spr_sonso_hurt` | 48 × 32 | 1 | 0 FPS |
| [`spr_sonso_annoyed.png`](../images/sonso/spr_sonso_annoyed.png) | `spr_sonso_annoyed` | 48 × 32 | 1 | 0 FPS |
| [`spr_sonso_curious.png`](../images/sonso/spr_sonso_curious.png) | `spr_sonso_curious` | 48 × 32 | 1 | 0 FPS |
| [`spr_sonso_spare.png`](../images/sonso/spr_sonso_spare.png) | `spr_sonso_spare` | 48 × 32 | 1 | 0 FPS |

1. Unzip the bundle. In **Sprites → Create Sprite**, create the five assets with exactly the names in the table. Use **Import** for each PNG; the idle file is a horizontal strip of **192 × 32** pixels. GameMaker should detect the `_strip4` suffix and split it into four frames. If it imports as one image, split it into four horizontal cells of 48 × 32 in the sprite editor.
2. For all five sprites set **Origin → Bottom Centre (24, 31)**. All paws share the same ground line so switching expression does not move the cat.
3. Set the **idle** animation speed to **4 frames per second**.
4. For `spr_sonso_idle`, set **Collision Mask → Mode: Manual, Type: Rectangle**: left **9**, right **36**, top **25**, bottom **31**. This 28 × 7 rectangle covers only the paws and lower body. In the object below, we will explicitly select this sprite as the collision mask so the hurt expression and raised tail do not change the contact area.

The irritated and curious images are used in Step 6–7 when we connect the graphics to Sonso's mood. For now, just import all five.

!!! tip "Already built Sonso with placeholder artwork?"
    Import these five assets, update the Sprite and Collision Mask of `o_actor_sonso`, and its `s_intro` in Step 1 below. If you have already completed Chapter 27, first install [Sonso's recruit constructor](../examples/sonso-recruit.gml) in `rpg_enc_recruits` (do not duplicate it), then replace only the existing Sonso enemy constructor with the [complete updated enemy source](../examples/sonso-enemy.gml); keep the encounter constructor, its victory flag, the turn object and Lumo's code. If you are still working through this chapter, follow Steps 2–7 in order.

### Create the actor object: `o_actor_sonso`

Create the actor **before** writing the enemy constructor that references it. If a script names an object or sprite that does not exist in the Asset Browser yet, the compiler may fail even if the function has never been called. For this first pass the attack uses the existing `o_turn_default`; do not reference `o_turn_sonso` until you create it in [Chapter 27, Step 8](the-enemys-attack.md#step-8-his-own-turn-object). Every enemy needs an actor representation in the world and battle. By creating a dedicated object inheriting from `o_actor_e`, your custom enemy stays cleanly decoupled from engine files and always has a valid sprite from birth:

1. In the **Asset Browser** (on the right-hand side), right-click **Objects** → **Create** → **Object**.
2. Name it **`o_actor_sonso`** and press ++enter++.
3. In its inspector on the left, click **Parent** and choose **`o_actor_e`** (it will inherit all movement, chasing, and collision code automatically).
4. Set its **Sprite** to **`spr_sonso_idle`**. Set its **Collision Mask** explicitly to **`spr_sonso_idle`** (not Same as Sprite).
5. Click **Add Event** → **Create**. In the code window that opens, enter:
   ```gml
   event_inherited()

   s_intro = spr_sonso_hurt
   ```

!!! question "Why `s_intro`?"
    When Kris touches an enemy on the overworld map, the encounter initiates with a tension horn sound (`snd_tensionhorn`) and the enemy briefly flashes an alert/hurt reaction pose (`s_intro`) before the screen transitions into the battle arena.
    The engine's base object `o_actor_e` defaults `s_intro` to `spr_e_virovirokun_hurt`. Overriding `s_intro = spr_sonso_hurt` ensures Sonso displays his own startled cat reaction rather than the engine's default virus monster!

### Open the enemy script: `rpg_enc_enemies` { #create-the-first-script-rpg_enc_enemies }

You already have this script from Lumo. Open **`rpg_enc_enemies`** in the Asset Browser
and scroll to the end. Add Sonso's constructor **after the last closing brace**.
Do not clear the script: Lumo and the earlier rooms depend on his constructor.

If you are doing this chapter in a separate practice project, create a Script of
that name and clear only the default template of the newly created script.

!!! tip "A compiler error even with an empty script?"
    Save and build after creating the actor and before adding the constructor. If a blank script still leads to errors in unrelated engine files, consult [compiler troubleshooting](../getting-started/gamemaker-basics.md#when-a-blank-script-seems-to-break-compilation). Do not modify the engine just to remove cascading errors.

!!! tip "Adding more enemies later"
    Whenever you create another enemy in the future, you do not need a new
    script — simply open `rpg_enc_enemies`, scroll to the very bottom, and write
    after the last `}`. A single script can hold as many functions and
    constructors as you like.

!!! warning "A wrong sprite name stops the build; a wrong field name does not"
    See [the rule that avoids 90% of the pain](../getting-started/gamemaker-basics.md#structs-and-constructors).

---

## Step 2 — The minimum enemy that compiles

Open the existing `rpg_enc_recruits` from Chapter 15 (create a script with that name if you are in a separate practice project). Append this function outside Lumo's constructor. Leave Lumo's record intact.

```gml
function enemy_recruit_sonso(data = {progress: 0}) : enemy_recruit(data) constructor {
    need    = 1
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
```

Sonso has a different recruit constructor from Lumo, so their progress and LOST status are independent. One Sonso is enough on the main route.

Append this to the end of your existing `rpg_enc_enemies` script, outside the braces of Lumo’s constructor (or into the blank script in a separate practice project), then save with ++ctrl+s++:

```gml
function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
    obj  = o_actor_sonso      // our custom actor with spr_sonso_idle assigned

    // stats
    hp      = 400
    max_hp  = 400             // mind the underscore: maxhp does NOT exist
    attack  = 4
    defense = 1
    carrying_money = 12
    recruit = new enemy_recruit_sonso()

    // original sprites imported in Step 1
    s_idle  = spr_sonso_idle
    s_hurt  = spr_sonso_hurt
    s_spare = spr_sonso_spare

    dialogue = "* Meow."

    turn_object = o_turn_default   // for now: one stationary bullet
}
```

That is the whole enemy. Everything else — `mercy`, `acts`, `can_spare`, the
hooks — comes from the `enemy()` base with usable defaults
(`scripts/enc_enemies/enc_enemies.gml:1`).

The first line, `function rpg_enemy_sonso() : enemy() constructor {`, is the shape
every enemy starts with: a constructor that inherits from `enemy()`, so you only write
what differs. [Structs and constructors](../getting-started/gamemaker-basics.md#structs-and-constructors)
explains each word.

!!! info "About `attack = 4`"
    `attack` is a **stat**, not damage: 4 costs about **20 HP** per hit (the formula
    is in [How a fight works](overview.md#the-bullet)). For a harmless cat, use 2.

### Check that it compiles

Press ++f5++. You do not need to find the cat yet — this check is strictly to verify that the file has valid GML syntax without typos.

!!! note "The cat is not playable or visible yet"
    At this stage, you have only written the creature's data blueprint (`enemy()`).
    You cannot encounter or battle Sonso yet! An enemy requires an **encounter** (`enc_set()`, created in Step 3) and registration in the developer console picker (Step 4). You will test the encounter in-game using the ++tab++ + ++e++ debug menu in **Step 5**.

If a red error appears in the **Output** tab at the bottom, read the line number it names and fix the typo before going on.

Close the game window when it opens.

---

## Step 3 — The encounter

An `enemy()` is a creature sheet. It cannot start a fight on its own — a fight is
an **encounter**, which says *which* creatures, standing *where*, with *what*
music.

Just like the enemy sheet, encounters live in their own script.

### Open the encounter script: `rpg_enc_sets` { #create-the-encounter-script-rpg_enc_sets }

Open the existing **`rpg_enc_sets`** from Lumo, and append the new constructor below
after the last closing brace. Keep Lumo's encounter and the patrol encounter (if
you made it). If this is a standalone practice project, create the script first.

```gml
function rpg_enc_set_sonso() : enc_set() constructor {
    debug_name = "sonso"

    enemies = [ new rpg_enemy_sonso() ]     // note the `new`

    flavor = "* A cat has claimed the mushroom cave."

    enemies_pos = [ [0, 0, true] ]          // [x, y, relative to default spot]
    bgm = mus_battle
}
```

Save (++ctrl+s++).

Same shape as before: inherit from `enc_set()`
(`scripts/enc_sets/enc_sets.gml:1`), override only what differs.

**`new rpg_enemy_sonso()`** is the constructor call from step 2. The `new` is not
optional — without it you store the blueprint instead of a cat, and the fight
crashes when it tries to read `hp`.

!!! warning "`flavor` belongs to `enc_set()`, not `enemy()`"
    It is the **encounter's** text, shown above the menu each round — not the
    creature's speech. Put `flavor` inside `enemy()` and it simply does nothing,
    with no error. The creature's line is `dialogue`, and it appears in a bubble.

!!! info "`debug_name` does nothing"
    It is declared on the base struct and **never read anywhere in the engine** —
    grep the whole project and you will not find a single use. Write it for your
    own benefit if you like, but it is not the name the console shows you. That
    comes from step 4.

---

## Step 4 — Register the encounter in the console picker

Your encounter exists, but nothing in the game knows about it yet. The console's
picker reads from a **hand-written list** in the engine — new encounters do not
appear by themselves.

1. In the **Asset Browser** → **Objects**, find **`o_dev_encselect`** and
   double-click it.
2. The object editor opens, showing a list of its events on the left. Click
   **`Create`**.
3. You will see this array (`objects/o_dev_encselect/Create_0.gml:3`), with the
   engine's own invitation in the comment:

```gml
item_list = [
	enc_set_ex,
	enc_set_virovirokun,
	ex_enc_set_shadowguys,
    ex_enc_set_spawn,
]
// feel free to add your encounters to the item list
```

4. Append your encounter as one more entry. Preserve all existing entries, including Lumo and any patrol you registered; the following shows the original list plus Sonso as an example:

```gml
item_list = [
	enc_set_ex,
	enc_set_virovirokun,
	ex_enc_set_shadowguys,
    ex_enc_set_spawn,
    rpg_enc_set_sonso,      // ←— yours
]
```

5. Save (++ctrl+s++).

![Picker stores the encounter constructor; selecting it creates an encounter, which constructs its enemy data](../images/battle-system/preview/constructor-reference.svg)

!!! danger "No `new`, no quotes, no parentheses"
    Write `rpg_enc_set_sonso` bare. The picker stores the **function itself** and
    calls `new _item()._start()` when you confirm
    (`objects/o_dev_encselect/Create_0.gml:14`). Writing `"rpg_enc_set_sonso"`
    or `rpg_enc_set_sonso()` breaks it in a way the compiler will not catch.

!!! info "The name you will see in the list is the function name"
    The picker labels each entry with `script_get_name()`
    (`objects/o_dev_encselect/Create_0.gml:20`), so it will read
    **`rpg_enc_set_sonso`**, not `"sonso"`. It appears under the
    **uncategorized** heading, because `o_dev_encselect` sets no categories.

This is the step nobody tells you about. Skipping it produces the most
demoralising possible symptom — everything compiles, nothing is wrong, and your
enemy is simply not there.

---

## Step 5 — Run it

1. Press ++f5++, select your chapter and an unused test file, and use Room Select to reach the DARK save cave (`room_dark_rest` / Glowing Caves). Add Berto using Party Select if needed. This room has no enemy actor to accidentally reuse. Do not save practice victories.
2. When the game window has focus, **hold ++tab++**. The `tab+` box appears
   top-left.
3. Still holding ++tab++, **hold ++e++** until the little bar fills.
4. The picker opens. Move with ++up++ / ++down++ to **`rpg_enc_set_sonso`** and
   press ++enter++.

The fight opens immediately. You should see the cat and the five-button menu. After confirming actions, look for the "* Meow." bubble and a black box with one stationary bullet.

**This loop is how you will work for the rest of this chapter and the next:** edit →
++f5++ → ++tab++ + ++e++ → pick the cat. **Do not place the actor in the room until Step 11.**

### If it did not work

| What you see | What it means |
|---|---|
| The game does not start; red text in **Output** | A compile error. The message names the file and line. |
| The `tab+` box never appears | The game window does not have focus — click it once. |
| `rpg_enc_set_sonso` is not in the list | Step 4 was skipped, or you wrote it with quotes/parentheses. |
| It is in the list but confirming does nothing | You wrote `new rpg_enc_set_sonso` in `item_list`. |
| The fight opens and instantly crashes | `enemies = [ rpg_enemy_sonso() ]` — the `new` is missing in step 3. |

!!! tip "Two cats at once"
    An encounter can hold several enemies, and they behave in a way you might not
    expect. [The arena](the-arena.md#step-7-two-sonsos) covers it, once Sonso is finished.

---

## Step 6 — Giving him a voice

Now the cat gets state. We keep the mood **on the enemy struct itself** — GML
structs accept new fields without complaint, and the `enemy()` survives the whole
fight, so it is the right place for short-term memory.

Back in `rpg_enc_enemies`, replace `dialogue = "* Meow."` with this, and add the
two new fields and the `set_mood()` method above it:

```gml
    // --- Sonso's own state (our fields, not the engine's) ---
    mood  = "calm"      // "calm" | "annoyed" | "curious"
    calls = 0           // how many times the player insisted on calling

    // Change both the battle data and the actor's visible pose.
    set_mood = method(self, function(value) {
        mood = value
        switch mood {
            case "annoyed": s_idle = spr_sonso_annoyed; break
            case "curious": s_idle = spr_sonso_curious; break
            default:        s_idle = spr_sonso_idle; break
        }
        if actor_id != -1 && instance_exists(actor_id) {
            actor_id.sprite_index = s_idle
            actor_id.image_index = 0
            actor_id.image_speed = 1
        }
    })

    dialogue = method(self, function() {
        switch mood {
            case "annoyed":
                return "* Sonso hisses. His ears are flat."

            case "curious":
                return "* Sonso tries not to look interested."

            default:
                if o_enc.turn_count == 0
                    return "* A cat stares at you. He is not impressed."

                return choose(
                    "* Sonso licks a paw.",
                    "* Sonso yawns.",
                    "* Sonso does nothing. On purpose."
                )
        }
    })
```

Three things matter here.

**Data and appearance are separate.** Changing `mood` alone changes the dialogue and attack rule but does not change what GameMaker draws. `set_mood()` updates `s_idle` and the battle actor currently on screen. The four-frame idle loops again if the mood returns to calm. The engine still draws `s_hurt` temporarily on a hit and switches to `s_spare` on a successful SPARE.

**Why `method(self, ...)`?** Because the function reads `mood`, a field of the
enemy itself. `method(self, ...)` binds the function to the struct so `mood`
resolves. It is the idiom the engine uses
(`scripts/enc_enemies/enc_enemies.gml:363`).

**`dialogue` receives no arguments.** The base struct's comment says it "can
accept the slot as arg0", but the call site is
`variable_callable_to_value(enemies[i].dialogue)` — with **no arguments**
(`objects/o_enc/Step_0.gml:269`). Writing `function(slot)` gives you `undefined`.
If you need the index, use `self.slot`, which the engine fills in
(`objects/o_enc_anim/Alarm_1.gml:69`).

The encounter's `flavor` can react too. Back in `rpg_enc_sets`, replace the
`flavor` string with a function:

```gml
    flavor = function() {
        if o_enc.turn_count == 0
            return "* A cat has claimed the mushroom cave."

        switch o_enc.encounter_data.enemies[0].mood {
            case "annoyed": return "* The cave air is tense. And furry."
            case "curious": return "* Sonso approaches from the mushrooms."
            default:        return "* The cave smells faintly of catnip."
        }
    }
```

**Test.** The text does not change yet — nothing touches the mood — but round 0
already reads differently from the rest.

### Checkpoint: what the enemy file should look like now

If your braces have drifted, compare against this. The enemy sheet is one function; keep the separate recruit constructor from Step 2 in `rpg_enc_recruits`:

```gml
function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
    obj  = o_actor_sonso      // our custom actor with spr_sonso_idle assigned

    // stats
    hp      = 400
    max_hp  = 400             // mind the underscore: maxhp does NOT exist
    attack  = 4
    defense = 1
    carrying_money = 12
    recruit = new enemy_recruit_sonso()

    // original sprites imported in Step 1
    s_idle  = spr_sonso_idle
    s_hurt  = spr_sonso_hurt
    s_spare = spr_sonso_spare

    // --- Sonso's own state (our fields, not the engine's) ---
    mood  = "calm"      // "calm" | "annoyed" | "curious"
    calls = 0           // how many times the player insisted on calling

    // Change both the battle data and the actor's visible pose.
    set_mood = method(self, function(value) {
        mood = value
        switch mood {
            case "annoyed": s_idle = spr_sonso_annoyed; break
            case "curious": s_idle = spr_sonso_curious; break
            default:        s_idle = spr_sonso_idle; break
        }
        if actor_id != -1 && instance_exists(actor_id) {
            actor_id.sprite_index = s_idle
            actor_id.image_index = 0
            actor_id.image_speed = 1
        }
    })

    dialogue = method(self, function() {
        switch mood {
            case "annoyed":
                return "* Sonso hisses. His ears are flat."

            case "curious":
                return "* Sonso tries not to look interested."

            default:
                if o_enc.turn_count == 0
                    return "* A cat stares at you. He is not impressed."

                return choose(
                    "* Sonso licks a paw.",
                    "* Sonso yawns.",
                    "* Sonso does nothing. On purpose."
                )
        }
    })

    turn_object = o_turn_default   // for now: one stationary bullet
}
```

---

## Step 7 — The ACTs: the puzzle

### What an ACT is

In the battle menu, **ACT** is the second of the five buttons, right after FIGHT, for a character who has the ACT spell. It is a programmable action: Sonso’s three ACTs do not deal damage, but a custom action can do whatever its code defines.
While `FIGHT` removes HP and `ITEM` uses inventory, ACT opens a submenu of
**actions written specifically for that creature**: Check, Call, Ignore,
Compliment, Dance, whatever the scene needs.

That is where the peaceful route runs: the right ACT fills the **MERCY** bar, and
MERCY at 100 makes **SPARE** succeed if the enemy has `can_spare = true`. In a solo party, pick Ignore in two successive rounds, survive each attack, then choose SPARE. With multiple allies, an ally can select SPARE in the same round as the final ACT because ACTs execute first.

![A trace of two Ignore actions raising Sonso’s MERCY from zero to 50 and 100, followed by SPARE; Call changes mood without increasing MERCY](../images/battle-system/preview/sonso-act-trace.svg)

### Where the code goes

`acts` is **a field of the `enemy()` struct**, like `hp` or `s_idle`. It goes
**inside** the function you wrote in step 2. The following is a placement sketch only (the ellipses are not valid GML). Paste the complete ACT array from the next section instead:

```gml
function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
    hp   = 400
    // ... everything else you already wrote ...

    acts = [        // ←— HERE, still inside the constructor's braces
        { ... },    // each struct is one button in the submenu
        { ... },
    ]
}                   // ←— the brace that closes the constructor
```

It is an **array of structs**: each `{ ... }` is a button, in the order you write
them. The `enemy()` base ships with a sample "Check" ACT, and whatever you write
**replaces the whole array**.

!!! warning "Only Kris has ACT in the default party"
    The other default characters show MAGIC in that slot. A custom character can use ACT by carrying `item_s_act` in their spells. If you test with Susie and cannot
    find ACT, that is why ([The menu](../getting-started/what-kind-of-game.md#the-menu)
    has the details and the field that gives others an action).

### Sonso's three ACTs

One that informs, one that **looks** right and is wrong, and one that looks
useless and is the answer:

```gml
    acts = [
        {
            name: "Check",
            desc: "Useless analysis",
            party: [],
            exec: function(slot, user) {
                encounter_scene_dialogue(
                    "* SONSO - ATK 4 DEF 1{br}{resetx}"
                  + "* Stray cat. Decides for himself who he likes.{br}{resetx}"
                  + "* Hates being called."
                )
            }
        },
        {
            name: "Call",
            desc: "Here, kitty kitty",
            party: [],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.calls ++
                me.set_mood("annoyed")

                audio_play(snd_ui_cant_select)

                if me.calls == 1
                    encounter_scene_dialogue("* " + party_getname(user) + " called Sonso.{br}{resetx}* His ears went flat.")
                else
                    encounter_scene_dialogue("* " + party_getname(user) + " called again.{br}{resetx}* Now he is OFFENDED.")
            }
        },
        {
            name: "Ignore",
            desc: "Stare intently at literally anything else",
            party: [],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.set_mood("curious")

                enc_enemy_add_spare(slot, 50)   // half the MERCY bar

                encounter_scene_dialogue("* " + party_getname(user) + " stared at nothing.{br}{resetx}* Sonso perked up.")
            }
        }
    ]
```

### Three rules about `exec`

**The signature is `function(slot, user)`.** `slot` is the enemy's index in
`o_enc.encounter_data.enemies`; `user` is the **name** of whoever acted, a string
(`"kris"`, `"susie"`). The engine calls it as
`method_call(act.exec, array_concat([target, acting_member], exec_args))`
(`scripts/enc_actions/enc_actions.gml:93`). Extra arguments come from the
`exec_args` field.

**Inside `exec`, `self` is NOT the enemy.** Unlike `dialogue`, this function sits
inside a *struct literal* in the middle of an array, so it is not bound to the
`enemy()`. That is why the first line is always
`var me = o_enc.encounter_data.enemies[slot]`.

**Text uses `encounter_scene_dialogue()`, never `dialogue_start()`.** The latter
is the overworld box and opens in the wrong place. `{br}{resetx}` is the pair the
engine uses to break a line and return to the left margin.

!!! info "The `party` field decides who sees the ACT"
    `[]` = no additional required members. `["susie"]` = requires Susie in the party. `["susie", "ralsei"]` = a joint ACT
    requiring both in the party. `-1` = a whole-party ACT. Listing someone who is
    not in the party simply hides it, with no error.

**Test.** Use `Call`: the ears fold and his eyes narrow immediately. On the next dialogue his line changes. Use `Ignore`: the eyes open and he looks interested. Use `Ignore` twice and
the **SPARE** button lights up. Spare him — the cat should switch to
`spr_sonso_spare` and the fight ends.

---


## Complete code — Chapter 26

This is the end of Chapter 26: the original cat artwork, three ACTs and the default turn. No map actor, custom turn object or world-progress flag yet. Use this earlier snapshot only if you have not started Chapter 27.

[Download the Chapter 26 code (.zip)](../downloads/sonso-code-ch26.zip){ .md-button .md-button--primary }

<!-- code-zip: sonso-code-ch26 -->

| Destination | Complete GML |
|---|---|
| `o_actor_sonso` → Create | [sonso-actor-create.gml](../examples/sonso-actor-create.gml) |
| `rpg_enc_recruits` → `enemy_recruit_sonso()` | [sonso-recruit.gml](../examples/sonso-recruit.gml) |
| `rpg_enc_enemies` → `rpg_enemy_sonso()` | [sonso-enemy-ch26.gml](../examples/sonso-enemy-ch26.gml) |
| `rpg_enc_sets` → `rpg_enc_set_sonso()` | [sonso-encounter.gml](../examples/sonso-encounter.gml) |

<!-- end-code-zip -->

These are plain-text source snippets, not GameMaker asset packages. Open the files and paste into the named event, instance Creation Code or constructor. Add or replace only the named constructors inside shared scripts (one definition of each); never overwrite Lumo, Berto or other game content. The recruit file uses the main-route requirement of one Sonso; if you later choose the optional three-cat recruitment exercise, keep that intentional change. Keep the artwork, parent, mask, room placement and console picker settings from the chapter. The snapshots are checked against the written instructions, not compiled or play-tested in GameMaker.

!!! success "Checkpoint — Chapter 26"
    Start Sonso through Encounter Select in a DARK room. Test Call, Ignore, both mood sprites, the hurt pose, and MERCY; verify a Lumo encounter can still be started on a fresh test file. Sparing Sonso should complete Sonso's own 1/1 recruit record (RECRUITED at a Dark World save crystal) without advancing Lumo's. The Chapter 29 test checks both records together. The next chapter adds Sonso's attack and places him on the map.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

Sonso talks, reacts to Call and Ignore, and can be spared, but he still attacks with
one stationary bullet. [The enemy's attack](the-enemys-attack.md) gives him his own
turn object, a bullet pattern for each mood, and a place in the mushroom cave. Its end
has a table of common problems for both chapters.
