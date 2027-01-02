# The enemy's attack

!!! info "Before you begin"
    Sonso's enemy and encounter from Chapter 26 compile and work. His encounter still uses the default turn; create his four-event custom turn when instructed in Step 8. Do not modify Lumo's turn.

Direct continuation of [Building Sonso](your-first-enemy.md). There, Sonso got a
sheet, an encounter, a voice and three ACTs, but he still attacks with one stationary
bullet. This chapter gives him claws: his own turn object (step 8), a bullet pattern
for each mood (step 9), some polish (step 10), and finally a place in the mushroom cave
(step 11). The steps keep their numbers from the previous chapter, so a reference such
as "step 4" means that chapter's step 4.

The objects behind a turn (the box, the soul, the bullet and the order of events) are
described in [How a fight works](overview.md). You do not need to read it first; the
steps link to the part they rely on.

---

## Step 8 — His own turn object

Until now the cat uses `o_turn_default` — one stationary bullet. Time to give him
claws.

### 8.1 Creating the object

1. In the **Asset Browser**, right-click your **Objects** folder → **Create →
   Object**.
2. A new object opens in the workspace with a name field at the top-left. Type
   **`o_turn_sonso`** and press ++enter++.
3. **Sprite: leave it empty.** It is an invisible controller — it draws nothing.
4. **Parent: `o_turn`.** The **Parent** field is a little below Sprite in the
   same panel. Click *No Object Selected*, and pick `o_turn` from the list that
   opens. **This is the easiest step to forget and nothing works without it** —
   no `timer`, no `enemy_struct`, no `__support_destroy_check()`.
5. Save (++ctrl+s++).

Then point the enemy sheet at it, back in `rpg_enc_enemies` — replace the
`turn_object` line:

```gml
    turn_object = o_turn_sonso
```

!!! danger "The event you open may be the PARENT's"
    Once the Parent is set, `o_turn_sonso`'s event list also shows the events
    inherited from `o_turn`. Clicking one opens **`o_turn`'s** code — which is
    why you may find yourself staring at a Create event full of `buff = 0`,
    `pattern_pool = [1]` and `__support_init_default = function() { ... }`. That
    is the engine's code.

    Always check the **tab title** of the code window: it must say
    `o_turn_sonso : Create`, not `o_turn : Create`. Typing over `o_turn` breaks
    the turn for **every** enemy in the game.

### 8.2 The events, one at a time

![Timeline of turn object creation, initialization, box creation, attack start, counting frames and cleanup](../images/battle-system/preview/turn-object-timeline.svg)

Four events. In the object editor there is an **Add Event** button; each event
you add opens its own code tab.

Because `o_turn` already has these events, GameMaker will notice you are
overriding an inherited event and offer to call the parent's version — **accept**.
It writes `event_inherited();` on the first line, which is exactly what you want.
If it does not ask, type that line yourself.

#### Event 1 — Create

**Add Event → Create.** Paste:

```gml
event_inherited()

_side = choose(-1, 1)   // which side the first swipe comes from
```

One variable for now. Rolling it in Create rather than Step makes each fight
start differently without being random mid-turn.

#### Event 2 — User Event 0

**Add Event → Other → User Events → User Event 0.** Paste:

```gml
event_inherited()
__support_init_default()

// this turn's pattern IS the cat's mood
pattern = enemy_struct.mood

if !am_support {
    switch pattern {
        case "annoyed":
            timer_end = 150            // 5s — longest and densest
            shorten_by_tension = false // keep the scheduled pounce reliable
            break
        case "curious": timer_end = 90  break   // 3s — almost affectionate
        default:        timer_end = 120 break   // 4s
    }
}
```

This is the turn's **init**, and it is where character meets mechanic: this
turn's `pattern` literally becomes the cat's mood.

Two non-obvious things:

**`enemy_struct` is already filled in.** The engine creates the turn object
passing `{enemy_index, enemy_struct}` in the creation struct and only *then*
calls User Event 0 (`objects/o_enc/Step_0.gml:264` creates it, `:281` calls the event).

**Your `pattern` will not be overwritten.** The `o_turn` base draws a `pattern`
from `pattern_pool` later, in User Event 2 — but with `??=`, so **only if it is
still `undefined`** (`objects/o_turn/Other_12.gml:11`). Yours wins.

#### Event 3 — Step

**Add Event → Step → Step.** Paste:

```gml
event_inherited()          // ← THIS is what makes timer_end work

if timer == 0
    exit                   // wait until the attack starts

// (bullet patterns arrive in step 9)

__support_destroy_check()
```

**`event_inherited()` here is mandatory.** The `timer` that counts and the
`timer_end` that ends the turn live in the parent's Step
(`objects/o_turn/Step_0.gml:1`). Forget it and the turn never ends, freezing the
battle.

**`if timer == 0 exit` is not decoration either.** The turn object is created
during `DIALOGUE`, several frames before `o_enc.mybox` exists, and its Step runs
the whole time. It is the engine's own idiom — see
`objects/o_turn_default_dark/Step_0.gml`.

#### Event 4 — Destroy

**Add Event → Destroy.** Paste:

```gml
event_inherited()               // returns the enemy to its idle sprite
instance_destroy(o_enc_bullet)  // and collects orphaned bullets
```

**Cleaning up bullets is not optional. This tutorial currently has one attack controller: `instance_destroy(o_enc_bullet)` removes all bullets of that parent type. If several independent turns run together later, track the IDs of the bullets each turn creates and destroy only its own.** Nothing in the engine collects them —
they fly out of the box and keep existing. Without this line, round two starts
with round one's litter crossing the screen. The engine does this in
`o_ex_turn_complex_box/Destroy_0.gml`.

**`event_inherited()` matters here too.** The parent's Destroy returns the enemy
to its idle sprite (`objects/o_turn/Destroy_0.gml:5`). Without it, an enemy that
changed sprite mid-attack stays frozen in the attack pose. `o_turn_default`
forgets this call — it only gets away with it because it never changes anyone's
sprite.

!!! info "The two events you should NOT create"
    `o_turn` also has **User Event 1** (sets `turn_started = true`, which is what
    starts the `timer`) and **User Event 2** (draws `pattern` from
    `pattern_pool`). Sonso needs neither — **do not add them** and let the parent
    handle it. Adding User Event 1 and forgetting `event_inherited()` freezes the
    battle.

### 8.3 Test

Save everything (++ctrl+s++) and run. The cat now attacks with… nothing, for 3 to
5 seconds depending on mood. But the box opens and closes on its own, which is
exactly what we wanted to confirm before writing any pattern.

!!! tip "If the battle freezes and never comes back"
    Hold ++tab++ + ++w++ (`encounter_end`) to break out without killing the game.
    Then check that `event_inherited()` is the first line of your Step.

---

## Step 9 — Moods become bullet patterns

Everything goes in the object's **Step** event, between the `exit` guard and
`__support_destroy_check()`. The bullets are made with `instance_create`, the engine's own version: the
struct of values you pass is applied after the bullet's Create event, and a field the
bullet does not already have is silently ignored
([details](advanced-patterns.md#the-engines-own-instance_create)). The game runs at **30 frames per second**
(`options/main/options_main.yy:13`), so **30 frames is one second**.

![Three representative patterns with directions: alternating horizontal solids, falling solids with a blue wall, and ten orange bullets converging](../images/battle-system/preview/sonso-patterns.svg)

The shapes below are illustrated schematically. Think in terms of **spawn position**, **direction**, **speed**, **frequency** and **contact rule**, not individual frames of a character animation. GameMaker’s native direction convention is 0° right, 90° up, 180° left and 270° down.

### Mood `calm` — the Swipes

Three parallel claw marks entering from one side, then the other. The **gap
between the claws** is the path — the player has to read where it is and position
for it.

```gml
if pattern == "calm" {
    if timer % 30 == 0 && timer < timer_end - 30 {
        _side *= -1                              // alternate left/right
        var _gap = irandom_range(-20, 20)        // where the row group is centred

        for (var i = -1; i <= 1; i ++) {
            instance_create(o_enc_bullet,
                o_enc_box.x + 80 * _side,
                o_enc_box.y + _gap + i * 26,
                DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                    speed: 3,
                    direction: (_side == 1 ? 180 : 0),
                    att: 4
                })
        }
    }
}
```

`_side * 80` spawns them **outside** the box, which is 75px wide. That is
deliberate: a bullet that appears on top of the soul is unfair. The player needs
to see it coming.

### Mood `annoyed` — the Hiss

You called the cat. Now he fills you with fur and pounces.

```gml
else if pattern == "annoyed" {
    // 1) fast drizzle from above
    if timer % 10 == 0 && timer < timer_end - 50 {
        instance_create(o_enc_bullet,
            o_enc_box.x + irandom_range(-32, 32),
            o_enc_box.y - 60,
            DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                speed: 4, direction: 270, att: 4
            })
    }

    // 2) THE POUNCE: a BLUE wall crosses the whole box
    if timer == timer_end - 45 {
        audio_play(snd_spawn_attack)

        instance_create(o_enc_bullet,
            o_enc_box.x - 100, o_enc_box.y,
            DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                color: BULLET_COLOR.BLUE,
                speed: 4, direction: 0, att: 5,
                image_xscale: 1.5, image_yscale: 6    // 22 x 90 px — undodgeable
            })
    }
}
```

!!! warning "Blue is the opposite of what it looks like"
    In tlDR, **`BLUE` only hurts a soul that is moving**
    (`objects/o_enc_bullet/Other_10.gml:4`). There is no platforming, no jump —
    the soul is always red and always moves the same. The correct response to a
    blue bullet is to **release the movement keys or stick**.

    And that is why the wall is 90px tall in a 75px box: if it can be dodged, the
    player dodges it and never learns the rule. A teaching pattern **can** span the entire arena, so the intended response is standing still rather than running around it. Telegraph it clearly, and test whether the earlier falling bullets have cleared the path.

### Mood `curious` — the Purr

You ignored him and he came closer. The attack becomes a slow orange
encirclement: he circles you, and you cannot freeze.

```gml
else if pattern == "curious" {
    if timer == 10 {
        for (var i = 0; i < 10; i ++) {
            var _ang = i * 36                      // 360/10

            instance_create(o_enc_bullet,
                o_enc_box.x + lengthdir_x(90, _ang),
                o_enc_box.y + lengthdir_y(90, _ang),
                DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                    color: BULLET_COLOR.ORANGE,
                    speed: 1, direction: _ang + 180,
                    att: 3
                })
        }
    }
}
```

`ORANGE` mirrors blue: **it only hurts a soul that is standing still**
(`objects/o_enc_bullet/Other_10.gml:7`). A slowly closing ring is the perfect
setting, because the player's instinct is to shrink toward the centre and wait —
exactly what can cause a hit. The orange rule checks actual movement, not merely whether a direction key is held.

!!! info "Why does the friendly mood get the harder attack?"
    It is not harder, it is **slower**. `curious` lasts 3 seconds with 10 bullets
    at speed 1; `annoyed` lasts 5 seconds and spits one bullet every 10 frames.
    The emotional reading still holds: the annoyed cat is a storm, the curious one
    is a lazy circling. Difficulty depends on density, time, speed, available space and whether the player can understand the rule.

**Test all three.** Enter the fight and watch the Swipes. Use `Call` and take a
beating. Use `Ignore` and watch the encirclement. This is the moment the enemy
stops being a table of numbers and becomes a character.

---

!!! tip "A note on exact timer comparisons"
    The Hiss uses `timer == timer_end - 45`. Grazing can change `timer_end`, including by fractional amounts, so Step 8 disables tension shortening specifically for this mood. The other moods keep the usual shortening rule. If you adapt the duration dynamically, use a one-time flag and a threshold instead of exact equality.

## Step 10 — Polish

### 10.1 The cat reacts to being hit

**Where:** inside `rpg_enemy_sonso()`, in `rpg_enc_enemies` — it is a struct field
like any other:

```gml
function rpg_enemy_sonso() : enemy() constructor {
    // ... name, hp, sprites, mood, dialogue, acts ...

    ev_hurt = method(self, function() {      // ←— HERE, inside the constructor
        if hp <= max_hp * 0.4 {
            if mood != "annoyed"
                set_mood("annoyed")
            enc_enemy_set_tired(slot, true)
        }
    })
}
```

`ev_hurt` is one of the `enemy()` **hooks**: fields the engine calls at specific
moments. They all ship disabled (`-1`) and come alive the moment you assign a
function. The others are `ev_init`, `ev_pre_dialogue`, `ev_dialogue`, `ev_turn`,
`ev_turn_start`, `ev_post_turn`, `ev_party_exec` and `ev_win`
(`scripts/enc_enemies/enc_enemies.gml:67`).

`enc_enemy_set_tired` marks the enemy **TIRED** — a state mercy spells look for
(`scripts/enc_scripts/enc_scripts.gml:129`). Mood and TIRED are different states:
even if Call already made Sonso annoyed, low HP must still mark him TIRED.

!!! warning "`ev_hurt` runs BEFORE damage is applied"
    Look at the order in `scripts/enc_scripts/enc_scripts.gml:31` — the hook is
    called, and only then comes `enemy_struct.hp -= hurt`. The `hp` you read
    inside is the value from *before* this hit, so the cat only gets annoyed on
    the blow *after* the one that crossed 40%. For "he notices he is losing" that
    is actually great — it reads as a reaction. If you need the exact
    post-damage value, use `ev_post_turn`.

    Also, `ev_hurt` is called with **no arguments** (`enemy_struct.ev_hurt()`).
    Writing `function(dmg)` gives you `undefined`.

### 10.2 Rewarding graze

**Where:** in `o_turn_sonso`'s **Step** event, inside the `pattern == "calm"`
block. This is not new code — it adds two fields to the `instance_create` you
already wrote:

```gml
        for (var i = -1; i <= 1; i ++) {
            instance_create(o_enc_bullet,
                o_enc_box.x + 80 * _side,
                o_enc_box.y + _gap + i * 26,
                DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
                    speed: 3,
                    direction: (_side == 1 ? 180 : 0),
                    att: 4,
                    graze: 4,          // ←— new: double TP
                    time_points: 8     // ←— new: cuts more off the turn
                })
        }
```

!!! info "What grazing is"
    Passing so close to a bullet that you almost get hit. It fills the TP bar and
    shortens the turn; [Graze](overview.md#graze) has the rules and why the genre has it.

The default `graze` is 2 (`objects/o_enc_bullet/Create_0.gml:7`). The Swipes are
wide and slow, easy to brush — doubling the prize is the engine saying *come on
through the middle*.

### 10.3 How to test what you just did

Neither of these shows itself. You have to provoke it, and playing whole fights
over and over is the slow way.

#### The general trick: a throwaway debug ACT

Add a fourth, temporary ACT:

```gml
        {
            name: "DEBUG",
            desc: "testing only - delete later",
            party: [],
            exec: function(slot, user) {
                var me = o_enc.encounter_data.enemies[slot]
                me.set_mood("annoyed")        // swap: "calm" | "annoyed" | "curious"
                enc_enemy_set_tired(slot, true)
            }
        },
```

It jumps straight to the state you want to see. It is also the fastest way to
check all three bullet patterns from step 9. **Delete it before you call the
enemy finished.**

#### Testing `ev_hurt`

The trigger is HP ≤ 40% — with `max_hp = 400`, 160 or less. The hook reads the HP from
**before** the hit, so the mood changes on the first hit that starts at 160 or below,
and you see it the round after, if Sonso is still standing. That is why he has 400 HP and
not a smaller number. Kris's damage is his attack times the timing accuracy, divided by
20, minus three times the enemy's defence (`objects/o_enc_fightstick/Other_11.gml:31-33`):
about 67 for an ordinary hit on Sonso, up to about 100 for a perfect one. With 60 HP, say,
the cat would fall to the first or second hit, before the hook ever saw a low number;
with 400, Kris alone needs about five FIGHTs to get him there, and he survives the hit
that turns him.

Five rounds is slow for a test, so start him **already below the line**, and keep
`max_hp` as it is:

```gml
    hp     = 120
    max_hp = 400
```

120 is below 40% of 400, so the very first FIGHT runs the hook with a low HP, and no
single hit from Kris takes 120. Repeat with another temporary encounter at 120 HP: use **Call** first (so Sonso is already annoyed), then FIGHT with Kris. The TIRED mark must appear in both tests. Put `hp = 400` back after the tests. Let **only Kris** use FIGHT that round (the others
DEFEND, or take them out of the party with ++tab++ + ++p++), because two hits can.
What to watch for **after that hit**:

| Signal | Where to look |
|---|---|
| The enemy's name turns **cyan-blue** | the enemy list in the menu |
| A TIRED icon (`spr_ui_enc_tiredmark`) appears next to the name | same |
| The status now reads `(Tired)` | same |
| Sonso returns from the hurt pose to the annoyed pose | the enemy sprite |
| The line becomes "Sonso hisses. His ears are flat." | the speech bubble |
| The flavor becomes "The cave air is tense. And furry." | above the menu |
| The attack becomes the **Hiss** | the dodging phase |

If the name does not change colour, `ev_hurt` did not run: put
`show_debug_message("ev_hurt ran!")` as its first line and watch the **Output**
window.

#### Testing graze

Graze is too subtle to judge at its final value. **Exaggerate first, calibrate
later:**

1. Temporarily change `graze: 4` to **`graze: 40`**. One brush now fills nearly
   half the TP bar — impossible to miss.
2. Enter the fight and skim past the Swipes without touching them.
3. Watch for **three** signals at once: the sound (`snd_graze`), the ring
   flashing around the heart, and the **TP bar** climbing on the left.
4. Now change `time_points: 8` to **`time_points: 30`** and notice the turn
   ending visibly earlier when you play close.
5. Return to the real values and tune to taste.

!!! warning "If graze simply never happens"
    - Is the bullet `BLUE` or `ORANGE`? **Only `SOLID` grazes.**
    - Did you take a hit recently? The grazer is disabled during i-frames.
    - Is it the very start of the turn? The grazer only arms after
      `o_enc.turn_timer > 10`.
    - Are you brushing the **same** bullet repeatedly? From the second time on it
      pays `graze/12`.

#### The test that actually matters

Once both work, play the whole fight once with **no** debug and answer: *can you
tell the cat's mood changed without reading the text?* If the answer is no, the
problem is not the code — the three bullet patterns are still too similar to each
other.

### 10.4 Balancing: the numbers that matter

| If testing showed… | Change… |
|---|---|
| the party dies too fast | the bullets' `att` — damage is `5*att`, so 4 → 3 is 5 fewer points per hit |
| the turn drags | `timer_end` in User Event 0 (30 frames = 1s) |
| it is impossible to dodge | the spacing between bullets, not their speed |
| the player never gains TP | the bullets pass too far away — bring the pattern closer to the soul |
| the fight takes too long | the enemy's `hp`, or give more MERCY per ACT |

---

### Complete Sonso code (end of Step 10)

If you have lost track of the incremental changes, these copies consolidate Steps 2–10, without the temporary DEBUG ACT. Create the assets described in Step 1 and Step 8 first. Add or replace **only the named Sonso constructors** in each shared script: leave Lumo and all other functions intact. In the turn object, replace the contents of the four named events. Do not add User Event 2 yet.

| Destination | Complete GML |
|---|---|
| `rpg_enc_recruits` → `enemy_recruit_sonso()` | [sonso-recruit.gml](../examples/sonso-recruit.gml) |
| Script `rpg_enc_enemies` | [`rpg_enemy_sonso()`](../examples/sonso-enemy.gml) |
| Script `rpg_enc_sets` | [`rpg_enc_set_sonso()`](../examples/sonso-encounter.gml) |
| `o_turn_sonso` → Create | [Create](../examples/sonso-create.gml) |
| `o_turn_sonso` → Other → User Event 0 | [User Event 0](../examples/sonso-user-event-0.gml) |
| `o_turn_sonso` → Step → Step | [Step](../examples/sonso-step.gml) |
| `o_turn_sonso` → Destroy | [Destroy](../examples/sonso-destroy.gml) |

Open the files as plain text and copy into the corresponding GameMaker editors; they are source snippets, not importable asset packages. Register the encounter in the picker as before and test all three moods and SPARE before placing Sonso in the room. The files are assembled from the chapter's examples and statically checked, not play-tested in GameMaker.

## Step 11 — Putting the cat in the world

Return to **`room_dark_glowcave`**, the existing mushroom cave from [Chapter 15](../your-game/the-first-fight.md). Keep its two warps, both landing markers, the save crystal at (110, 150), and Lumo's original instance. Sonso appears on a **later visit**, only after Lumo's fight has been resolved. No new room is required.

![Actor contact, room trigger and direct script or debug picker each start the same encounter definition](../images/battle-system/preview/encounter-entry.svg)

### A. From an actor on the map (the canonical way)

First, in the existing `rpg_enc_set_sonso()` constructor in `rpg_enc_sets`, add this field before its closing brace:

```gml
    ev_win = function() {
        memory_set("dark_world", "sonso_met", true)
    }
```

As with Lumo, this remembers both a successful SPARE and a victory by FIGHT. The earlier complete source example builds the fight; this is the extra field that connects it to world progress. Test-only victories also write that flag to the active save state, so use an unused test slot and do not save a debug victory if you want to test the overworld encounter.

1. Open **`room_dark_glowcave`** in the Room Editor.
2. Select the **Instances** layer. Place one **`o_actor_sonso`** at **(220, 160)**. Leave the two upper passages and their markers untouched.
3. Open its **Variables** and set `encounter` = `new rpg_enc_set_sonso()`, `enable_chasing` = `true`. Leave `chase_dist` undefined for now, so the cat waits to be touched. Set `chase_dist = 60` later if you want him to chase the party.
4. In this **placed instance's Creation Code**, not in the actor object's Create event, enter:

```gml
if !memory_get("dark_world", "lumo_met") ||
   memory_get("dark_world", "sonso_met") {
    instance_destroy()
    exit
}
```

![Mushroom cave placement: the existing Lumo instance and the new Sonso are in separate locations; only one is present according to the flags. The future chest location is reserved.](../images/battle-system/preview/sonso-cave-plan.svg)

Touching Sonso starts the fight. On the Room Editor canvas, the visible sprite is the idle cat imported in Chapter 26. The actor on the map is reused as the battle enemy (`objects/o_enc_anim/Alarm_4.gml` tries `actor_find` before creating a new one). His `s_intro` from Step 1 supplies the startled pose.

**Test the story route:** start a fresh test file, resolve Lumo, leave the mushroom cave and return. Sonso should now be waiting. Defeat or spare him, return to the room and confirm he is absent. The original warp to Glowing Caves still works. Save and reload to check that the two memory flags persist.

### B. From a room trigger (alternative practice) { #b-from-an-altar-trigger }

If you prefer an ambush, try this as a separate temporary exercise in a test copy, **instead of** placing Sonso as an actor. Do not leave both encounter starters in the finished game.

1. In `room_dark_glowcave`, select **Instances** and drag in an **`o_trigger`** at **(140, 140)**. Set scale X = 2, Y = 1.
2. Open the placed trigger's **Instance Creation Code**:

```gml
trigger_code = function() {
    if memory_get("dark_world", "lumo_met") &&
       !memory_get("dark_world", "sonso_met")
        enc_start(new rpg_enc_set_sonso())
}

trigger_exit_code = function() {
    triggered = false
}
```

The rectangle is the trigger's activation region. Walk into it without holding ++tab++. Clearing `triggered` on exit allows it to detect another entry, but the victory flag now prevents another fight after Sonso has been resolved. The party may finish the fight standing on the trigger; walk off it before trying it again. Remove the temporary trigger after testing and keep the actor route for this book.

### C. From code, anywhere

```gml
enc_start(new rpg_enc_set_sonso())

// exactly identical to:
new rpg_enc_set_sonso()._start()
```

`_start()` is only sugar: the method calls `enc_start(self)`
(`scripts/enc_sets/enc_sets.gml:59`), and `enc_start` is what actually spawns the
fight (`scripts/enc_scripts/enc_scripts.gml:157`).

!!! tip "You can leave the console entry in"
    Nothing forces you to remove `rpg_enc_set_sonso` from `o_dev_encselect`'s
    `item_list` once the cat is in a room. Keeping it there means you can always
    jump straight into the fight to test a change, without walking through the cave.

---

## Common problems

| Symptom | Cause |
|---|---|
| `spr_xxx not defined` at compile time | an asset that does not exist — check the name in the Asset Browser |
| The encounter is missing from the picker | you did not add it to `item_list` in `o_dev_encselect` (step 4 of [Building Sonso](your-first-enemy.md#step-4-register-the-encounter-in-the-console-picker)) |
| It is in the picker but confirming does nothing | you wrote it with `new`, quotes, or parentheses in `item_list` |
| The picker shows `rpg_enc_set_sonso`, not "sonso" | correct — the list labels entries with the **function name**; `debug_name` is never read |
| The console does nothing when you type | it is not a text prompt — **hold** ++tab++ and **hold** the letter |
| The fight crashes the moment it opens | `new` missing in `enemies = [ new rpg_enemy_sonso() ]` |
| Accents do not appear | fonts ship with range 32–127 — see [Fonts and accents](../getting-started/fonts-and-accents.md) |
| Fixed a font and the enemy bubble is still wrong | the bubble uses `font_dotumche`, not the one you fixed — see [More about fonts](../appendix/fonts.md#font_dotumche-the-enemy-bubble) |
| The battle freezes and never leaves the turn | missing `event_inherited()` in the turn object's Step |
| You edited `o_turn` by accident and every fight broke | you were in the parent's tab — check the tab title says `o_turn_sonso` |
| Bullets from the last round appear in the next | missing `instance_destroy(o_enc_bullet)` in Destroy |
| The HP bar is wrong | you wrote `maxhp` instead of `max_hp` |
| The ACT appears but does nothing | you used `func:` instead of `exec:` |
| The ACT's text opens the overworld box | you used `dialogue_start()` instead of `encounter_scene_dialogue()` |
| `mood` always resets | you created a fresh `enemy()` each round, or read a copy instead of `o_enc.encounter_data.enemies[slot]` |
| The turn ignores the mood | `pattern` was set after User Event 2, and the parent's `??=` already filled it |
| The blue bullet hurts nobody | correct behaviour — `BLUE` only hits a soul that is **moving** |
| Crash while drawing the MERCY bar | `can_spare` was written as a function; it must be a bool |
| A field you wrote is ignored | wrong name — GML structs accept anything without complaint |
| The trigger does not start the fight | the instance is still 20×20 — stretch it |
| The trigger worked once and never again | `triggered` never resets on its own; clear it in `trigger_exit_code` |
| No trigger fires while you test | you are holding ++tab++ |

---

## Taking this to your next enemy

Sonso is a mould. Change the theme and the structure repeats:

1. **Pick a human behaviour**, not a monster. Proud, timid, chatty, sleepy,
   needy.
2. **Find the button that looks right and is wrong.** That is what turns a menu
   into a puzzle.
3. **Store the mood in a field on the `enemy()`** and have `dialogue`, `flavor`
   and `pattern` all read it. One variable, three channels of communication.
4. **Use bullet colour as grammar**: `SOLID` = dodge, `BLUE` = stop, `ORANGE` =
   move. A small blue bullet teaches nothing; a blue wall teaches on the first
   try.
5. **Make the peaceful route the faster one.** If killing is always more
   efficient, the player will kill, and all of your writing goes in the bin.

And the workflow itself is reusable: **four pieces, register it in the picker,
then never leave the edit → ++f5++ → ++tab++ + ++e++ loop until the fight is
finished.** Rooms come last.

Next: [The arena](the-arena.md), where the box itself joins the performance.

## Complete code — Chapter 27

This is the end of Step 11, including the world-progress flag and the cave instance guard. Unlike the earlier Step 10 checkpoint, it is ready for the story encounter. Create the turn object described in Step 8; User Event 2 is added in Chapter 28.

[Download the Chapter 27 code (.zip)](../downloads/sonso-code-ch27.zip){ .md-button .md-button--primary }

<!-- code-zip: sonso-code-ch27 -->

| Destination | Complete GML |
|---|---|
| `o_actor_sonso` → Create | [sonso-actor-create.gml](../examples/sonso-actor-create.gml) |
| `rpg_enc_recruits` → `enemy_recruit_sonso()` | [sonso-recruit.gml](../examples/sonso-recruit.gml) |
| `rpg_enc_enemies` → `rpg_enemy_sonso()` | [sonso-enemy.gml](../examples/sonso-enemy.gml) |
| `rpg_enc_sets` → `rpg_enc_set_sonso()` | [sonso-encounter-world.gml](../examples/sonso-encounter-world.gml) |
| `room_dark_glowcave` → Sonso instance Creation Code | [sonso-world-instance.gml](../examples/sonso-world-instance.gml) |
| `o_turn_sonso` → Create | [sonso-create.gml](../examples/sonso-create.gml) |
| `o_turn_sonso` → User Event 0 | [sonso-user-event-0.gml](../examples/sonso-user-event-0.gml) |
| `o_turn_sonso` → Step | [sonso-step.gml](../examples/sonso-step.gml) |
| `o_turn_sonso` → Destroy | [sonso-destroy.gml](../examples/sonso-destroy.gml) |

<!-- end-code-zip -->

These are plain-text source snippets, not GameMaker asset packages. Open the files and paste into the named event, instance Creation Code or constructor. Add or replace only the named constructors inside shared scripts (one definition of each); never overwrite Lumo, Berto or other game content. The recruit file uses the main-route requirement of one Sonso; if you later choose the optional three-cat recruitment exercise, keep that intentional change. Keep the artwork, parent, mask, room placement and console picker settings from the chapter. The snapshots are checked against the written instructions, not compiled or play-tested in GameMaker.

!!! success "Checkpoint — Chapter 27"
    Test each mood's attack in separate rounds. Confirm the blue/orange rules, clean-up between rounds and the map encounter. Remove temporary debug ACTs/test exaggerations before moving on. Lumo must still behave normally.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

Continue to [Chapter 28 — The arena](the-arena.md) after Sonso’s map encounter and custom turn pass.
