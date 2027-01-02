# How a fight works

!!! info "Before you begin"
    The conceptual guide below can be read at any time. For the practical steps starting at Step 1, keep the same *Beyond the Door* project. You need Lumo's complete fight from [Chapter 15](../your-game/the-first-fight.md), including the **Check**, **Wave** and **Hum** ACTs, and Kris and Berto in the party. In the linear course, the sanctuary and return portal are already built; these combat exercises do not change them. If you finished Chapter 24 in the Light World, return to the caves before testing combat.

You have already made a fight. Now we will use that same fight to understand its implementation, and make two small improvements that remain in the game:

- The battle text will respond to Lumo's mood and MERCY, instead of repeating the introduction every round.
- The engine will show which party member Lumo is about to target.

We will also trace a round using GameMaker's Output panel. No new room, enemy, sprite or attack object is needed.

## Start here — the fight from the player's point of view { #what-the-player-actually-does }

You do not need to have played DELTARUNE to understand this chapter. A fight in this style combines two very different games: a **turn-based role-playing game** (decide what the team will do) and a **real-time dodging game** (survive what the enemy does in response). Unlike many RPGs, reducing the opponent's health to zero is not the only way to win. Learning what the creature wants can be just as important as learning to dodge.

A **party** is the team you control (Kris and Berto in our project). An **enemy** is one opponent (Lumo). An **encounter** is the whole battle: the opponents, music, rules, and eventual outcome. A **round** is one cycle of decisions and their consequences, normally followed by an enemy attack. A fight can have many rounds.

### The three parts of every round

![Three player-facing phases of a round and six available action types; ACT and MAGIC share a slot](../images/battle-system/preview/player-round.svg)

1. **Choose (your team's turn).** The game waits while you decide what each available party member will do. There is no need to rush. Use left/right to select a command, up/down to select a target or submenu entry, and ++z++ / ++enter++ to confirm. Use ++x++ / ++shift++ to go back before the choices are complete. You are not just choosing one command for the entire party. Normally you select Kris's action, then Berto's.
2. **Resolve.** After all available characters have a command, the game performs those actions. You see dialogue, animations, healing, damage or changes in MERCY. Some actions require another input (the timing challenge for FIGHT). Confirm the dialogue boxes as they appear. If the last enemy has been defeated or spared, you have already won; there is no compulsory counterattack.
3. **Dodge (the enemy's turn).** If the battle continues, an arena opens and the enemy sends hazards towards a single red heart, called the **soul**. Move it with the arrow keys to avoid damage until the attack ends. This part is real-time, not a menu. When the arena closes, a new round begins.

The enemy's attack is not a separate battle. The menu choices can change the very next attack: an enemy might be frightened, calmed down, or defeated before it gets to attack. If you survive, you can use what you learned to make a better decision next round.

### Read the three resources: HP, MERCY and TP

![A conceptual resource diagram: HP belongs to each character and enemy, MERCY belongs to each enemy, and TP is shared by the party](../images/battle-system/preview/battle-resources.svg)

These values do different jobs. Do not confuse them.

| Resource | Belongs to | What it means |
|---|---|---|
| **HP (Hit Points)** | Each ally and each enemy | Health. A successful damaging attack lowers the target's HP; healing restores an ally's HP. |
| **MERCY** | Each enemy | How close that enemy is to being ready for SPARE. A bar at 100% means an ordinary sparable enemy can be spared. Its HP may still be full. |
| **TP (Tension Points)** | The whole party | A shared battle resource, displayed from 0 to 100%. Spend it on spells; earn it by defending, well-timed attacks and narrowly avoiding bullets. |

For our Lumo fight, the enemy starts with **40/40 HP** and **0% MERCY**. A successful Hum can change MERCY to 100% without removing a single HP. Conversely, FIGHT or Zap can bring its HP to zero without increasing MERCY. Those are two different approaches to ending the encounter.

TP normally starts at zero at the beginning of a new encounter and carries over from round to round *within* that encounter. For instance, Berto's **Zap** costs 16% TP. If you have 0%, you cannot select it; if you have 16%, you can spend that amount. A DEFEND command normally grants 16 percentage points of TP as soon as you select it. The next character can spend that TP in the same menu, even before the enemy attacks. DEFEND's protection is personal; the TP it grants is shared. Do not mistake the TP bar for a health bar or an enemy's mercy bar.

### The five commands you see in the menu

There are **five slots**, not six: Kris has ACT in the second slot; Berto has MAGIC in our project. FIGHT, ITEM, SPARE and DEFEND are common to both. The engine chooses ACT for a character with the `item_s_act` spell; other characters have MAGIC.

| Command | How to use it | When to choose it |
|---|---|---|
| **FIGHT** | Select FIGHT → enemy → confirm; later, press the confirm key as the moving marker reaches the target on the timing gauge. | Reduce HP. A well-timed hit is stronger; missing the timing can waste an attack. |
| **ACT** | Select ACT → enemy → an available action such as Check, Wave or Hum. | Learn about the enemy or change its behaviour. Some ACTs increase MERCY; others do not. |
| **MAGIC** | Select MAGIC → spell → appropriate target. | Use a character's special ability. Berto's Zap damages an enemy for 16 TP; other spells may heal or pacify instead. |
| **ITEM** | Select ITEM → an available item → target, if required. | Heal an injured ally with a consumable (e.g. Light Candy from Chapter 15's optional chest). A consumed item leaves the inventory. |
| **SPARE** | Select SPARE → enemy. | Remove an enemy peacefully, usually once its MERCY is at 100%. This is a separate action, not a consequence of choosing ACT alone. |
| **DEFEND** | Select DEFEND and confirm. No target is required. | Use a character's action to gain TP and reduce that character's incoming damage to roughly two thirds for this round. It does not make the party invulnerable. |

!!! tip "Two different real-time challenges"
    FIGHT and dodging are easy to mix up. When **you** attack, press confirm at the right moment on the timing gauge; you do not move the soul to hit the enemy. When **the enemy** attacks, move the soul to avoid contact; you do not press FIGHT to shoot back.

![A comparison of the outgoing attack timing gauge and the incoming attack arena, with an example target and damage to Berto](../images/battle-system/preview/attack-vs-dodge.svg)

If two allies choose FIGHT in the same round, the engine displays timing markers for the fighters. Watch each marker and press confirm as it reaches the target; markers arriving together can be resolved together. Your weapon, effective attack stat, the enemy's defense and your timing affect damage. The engine also grants some TP for successful timed attacks. A spell such as Berto's Zap does not use that timing challenge; it runs its own spell behaviour.

### Why choosing two actions is not the same as taking two turns

Kris and Berto typically select an action each, then both actions are resolved before the single enemy attack phase. Their order is not simply the order you pressed buttons. The engine resolves ACT before ITEM, MAGIC (called *power* in the code), SPARE and then FIGHT. DEFEND is applied immediately during selection, not as an attack animation at the end.

A cooperative ACT consumes the participating allies' actions for that round. Lumo's Hum needs Berto, so after selecting it with Kris the menu skips Berto. You cannot also make Berto cast Zap or spare Lumo during that round. If Berto is absent or DOWN, Hum is unavailable.

This matters when designing an enemy: a single-character ACT can fill its MERCY just before a different character's queued SPARE, winning in the same round. With Lumo's **two-character** Hum, neither is free to choose SPARE until the next round.

### Example 1 — Win by understanding Lumo

Imagine you meet Lumo without knowing the answer to its ACT puzzle. Start with both characters healthy. The following is a practice sequence, not the shortest solution:

| Round | Kris's decision | Berto's decision | What happens |
|---|---|---|---|
| 1 | ACT → Check | DEFEND | Read about Lumo; it is still calm, MERCY stays at 0%; TP increases. Dodge the slow spores. |
| 2 | ACT → Wave | DEFEND | Lumo is frightened, but MERCY does not increase. The spores fall twice as frequently. Dodge them. |
| 3 | ACT → Hum | Participates in Hum | Lumo calms down, MERCY jumps to 100%, HP is still 40. Dodge the slower spores. |
| 4 | SPARE → Lumo | DEFEND if asked | Lumo leaves peacefully. Since it was the only enemy, no further spore attack happens. |

You can use Hum right away if both allies are available. Wave is not a prerequisite; it is a demonstration of how the wrong social action changes an enemy's behaviour. The party doesn't have to attack Lumo first. Chapter 15's `lumo_met` flag records either outcome, but a peaceful resolution also advances Lumo's recruitment counter.

!!! note "What if MERCY is not full?"
    By default the engine awards 20 percentage points of MERCY for an unsuccessful SPARE on an ordinary sparable enemy. The attempt that raises MERCY to 100% is still unsuccessful; another SPARE action is needed. That can even be another ally's SPARE later in the same round. This fallback is configurable, not the intended solution to Lumo's puzzle.

### Example 2 — Win by dealing damage

In a fresh rehearsal, try **FIGHT → Lumo** with Kris and **FIGHT → Lumo** with Berto. After confirming both, perform the timing challenge. Watch Lumo's HP decrease. Depending on your timing and equipment, Lumo may already be defeated in the first round. If it survives, dodge and make another decision.

Alternatively, select **DEFEND** with Kris first. That supplies the 16 TP Berto needs, so choose **MAGIC → Zap → Lumo** with Berto. Zap deals damage without the timing gauge and can defeat this low-HP opponent in one cast. There is no requirement to choose an ACT before using FIGHT or MAGIC.

A defeated Lumo runs away; regular damage is not automatically a fatal attack. This still counts as a victory, but using damage to defeat it can mark its recruitment record as LOST. Do not confuse **winning the encounter** with **recruiting the creature**. Later, [Advanced patterns](advanced-patterns.md#how-recruits-work) explains how recruit records work.

!!! info "TIRED is a separate condition"
    With the normal enemy defaults, reducing HP below half can make a surviving enemy TIRED. That does not fill MERCY. Some spells (such as the engine's Pacify) can spare a TIRED enemy without full MERCY. Berto's Zap is a damaging spell, not Pacify; you do not need to give him new magic for this chapter.

### What happens when the enemy attacks?

There is only one soul even though there are two party members. Bullets collide with that soul, not with the character sprites standing outside the arena. Before the attack, the engine can select which member will receive damage. In Lumo's default encounter the target is one conscious ally, chosen randomly. If Berto is the target, a hit on the soul reduces **Berto's** HP; if Kris is the target, it reduces **Kris's** HP. You will enable an indicator for this in Step 2.

- **Avoid ordinary bullets:** move sideways between Lumo's falling spores. Holding the cancel key slows the soul for precise movement. You do not have to collect, destroy or shoot the spores.
- **Graze:** let a spore pass close to the soul without touching it. This can earn TP and shorten the attack. The safe option for a beginner is simply dodging; grazing is a risk/reward mechanic, not required for victory.
- **Getting hit:** one collision can deal damage to the target, then the soul has a short period of invincibility. You are not instantly defeated by one contact. Watch both HP bars, especially the targeted character.
- **Survive until the attack ends:** Lumo's turn object starts with a 90-frame time limit (about three seconds at 30 FPS), potentially shortened by grazing. Do not try to leave the arena; wait for it to close.

Chapter 27 introduces bullets that require standing still or moving on contact. Lumo's spores use the ordinary SOLID rule: dodge them. The underlying logic is explained in **The soul** and **Graze** later in this chapter.

### What happens at the end of the round or the fight?

- If an ally's HP drops to zero or less, that ally becomes **DOWN** and cannot choose an action. In this engine a newly downed ally can have negative HP; a small amount of recovery at the end of each round gradually helps them get back up. A healing item or suitable spell can also help. With both characters needed for Hum, you may have to wait or heal before trying it.
- If at least one ally is still up and an enemy remains, you get another menu. MERCY, HP, TP and the enemy's temporary state from the previous round carry into the next.
- If the encounter's win condition is satisfied (normally no enemies left fighting), the win logic runs, rewards are displayed and control returns to exploration. For Lumo the win hook records `lumo_met`, so the map encounter does not return. Save afterward if you want that progress to survive restarting.
- If every ally is DOWN, the engine starts Game Over. Continuing depends on the save/checkpoint you configured in [Game over and export](../your-game/game-over-and-export.md); it is not a new round of the current battle.

### Think as a game designer

The important design decisions are not only which sprites to draw or how many bullets to spawn. Decide what **two different successful strategies** feel like, what information the player receives from Check or the enemy's dialogue, which ACT changes its mood, how it retaliates, and whether the player can afford a spell. Lumo is a deliberately small example: waving makes the same attack harder, humming makes it safer and makes a peaceful victory possible. You are designing a conversation through both text and gameplay.

The work you did in Chapters 12–15 is already organised along these lines:

| What the player experiences | Where you define it in the project |
|---|---|
| Kris and Berto's stats, equipment, poses and abilities | Party data and item/spell constructors (Chapters 12–14) |
| Lumo's HP, MERCY, ACT responses and mood | `rpg_enemy_lumo()` in `rpg_enc_enemies` |
| Who appears, battle music, menu text and what happens after winning | `rpg_enc_set_lumo()` in `rpg_enc_sets` |
| The real-time attack, its duration and how mood changes the spores | `o_turn_lumo` |
| How the encounter starts during exploration | `o_actor_lumo` in `room_dark_glowcave` |

You define the enemy's personality and rules; the engine manages the menu, action queue, soul, damage, timing and encounter lifecycle. This separation is why you do not have to program a new battle system for every creature.

Now that you know what the player experiences, we can replay the fight and connect those decisions to the engine. No new assets are needed.

---

## Step 1 — Revisit Lumo without starting over

If you saved after winning the fight, Lumo is gone and the `lumo_met` flag is recorded in your save. Do not delete that flag, remove the Instance Creation Code or start the whole adventure again just to study this chapter.

Instead, use the engine's **Encounter Select** while running from the editor. This starts a new instance of the existing encounter and does not depend on the defeated actor being present in the room.

1. In the Asset Browser, open **Objects → `o_dev_encselect` → Create**. Find the existing `item_list` array.
2. If `rpg_enc_set_lumo` is already in the list (Chapter 15's optional test), leave it alone. Otherwise, append it to that list before the closing bracket. Here is the stock list with Lumo added:

    ```gml
    item_list = [
        enc_set_ex,
        enc_set_virovirokun,
        ex_enc_set_shadowguys,
        ex_enc_set_spawn,
        rpg_enc_set_lumo,
    ]
    ```

    Keep all other entries you have added. The entry is a **constructor reference**, not a string, not a call with parentheses, and not `new`. Leave the rest of the Create event unchanged. The picker creates a fresh encounter when you select it (`objects/o_dev_encselect/Create_0.gml:11-14`).

3. Back up your save and use a disposable test slot or an unsaved practice session. Run the game from the editor, load a save with Kris and Berto, and go to the existing **Glowing Caves** (`room_dark_rest`). Use the crystal to heal if needed, or use ++tab++ + ++r++ to select that room with the party already assembled. Do not start there on a new slot without first setting up the party.
4. Hold ++tab++ and press ++e++. Find **`rpg_enc_set_lumo`** in Encounter Select and confirm with ++z++. If Berto is not in the party, use ++tab++ + ++p++ before starting the fight.

!!! warning "The picker is a developer tool, not a rematch feature"
    It creates a real battle, including rewards, HP changes, item consumption, recruitment and the original win hook. It can therefore change your saved progress if you save afterward. Practice in Glowing Caves, where there is no Lumo actor to reuse, **do not save the test results**, and restart/reload your real checkpoint when done. If you choose to test from the map instead, use a save made before Lumo's first fight. The console is not part of a normal exported playthrough.

**First test:** choose **ACT → Check** for Kris, **DEFEND** for Berto, and dodge. On the next menu, notice that the same introduction still appears. Choose **Wave** this time; the spores become more frequent, but the menu text still does not change. We will improve that feedback.

!!! info "The game runs at 30 FPS"
    `options/main/options_main.yy` sets `option_game_speed: 30`, and nothing calls `game_set_speed` anywhere. Every frame count in this book assumes 30. `timer_end = 60` is **two** seconds, not one.

## Step 2 — Give the player useful feedback

Open the existing **Script → `rpg_enc_sets`**, find **`rpg_enc_set_lumo`** and replace only its original line:

```gml
flavor = "* A shy mushroom is in the way."
```

with the following two fields:

```gml
display_target = true

flavor = method(self, function() {
    var lumo = enemies[0];

    if lumo.mercy >= 100 && lumo.can_spare
        return "* Lumo feels safe. Try sparing it.";
    if lumo.scared
        return "* Lumo trembles beneath its cap.";

    return "* A shy mushroom is in the way.";
});
```

Keep the enemy array, positions, music and existing `ev_win` flag exactly as they were. Do not paste another constructor of the same name. Open the complete version below if you want to compare your code (before any temporary diagnostic code).

??? example "Complete encounter constructor after the upgrade"
    ```gml
    function rpg_enc_set_lumo() : enc_set() constructor {
        enemies     = [new rpg_enemy_lumo()]
        enemies_pos = [[0, 0, true]]
        bgm         = mus_lumo
        display_target = true

        flavor = method(self, function() {
            var lumo = enemies[0];

            if lumo.mercy >= 100 && lumo.can_spare
                return "* Lumo feels safe. Try sparing it.";
            if lumo.scared
                return "* Lumo trembles beneath its cap.";

            return "* A shy mushroom is in the way.";
        });

        ev_win = function() {
            memory_set("dark_world", "lumo_met", true)
        }
    }
    ```

![The Lumo encounter as a three-round exercise: Wave changes the fear state; Hum calms Lumo and fills MERCY; Spare wins without another attack.](../images/battle-system/preview/lumo-round-trace.svg)

**Why this works:**

- `flavor` is the text in the action menu; `dialogue` is Lumo's speech before the attack. They are distinct. `enc_get_flavor()` accepts a string or function (`scripts/enc_scripts/enc_scripts.gml:227-228`). The battle caches the result for the current menu and clears it when the round is reset (`objects/o_enc/Step_0.gml:59-65`, `objects/o_enc/Other_11.gml:1-4`). This lets the *next* menu reflect the player's previous ACT, without changing the original ACTs.
- `method(self, ...)` binds the function to the encounter, so `enemies[0]` refers to its first enemy struct: Lumo. The enemy's `scared` and `mercy` fields are the same data the ACTs modify. The function is read-only: do not award items, add MERCY or change flags from inside it.
- `display_target = true` tells the engine to draw an indicator on the chosen character during the enemy dialogue, before the dodge phase (`objects/o_enc/Step_0.gml:288-320`). The default `target_calculation` is `ENC_TARGET.RANDOM`, so one conscious party member is selected. The change is presentation only: it does not increase damage or target both members.

**Test:** restart, load the test session and open Encounter Select again. Play this exact sequence:

| Round (player-facing) | Kris | Berto | What to check |
|---|---|---|---|
| 1 | ACT → Wave | DEFEND | Fear changes; the indicator shows the target, spores are faster. Berto's DEFEND provides TP and reduces damage if he is targeted. |
| 2 | ACT → Hum | Taken by Hum | The menu describes Lumo trembling. Hum fills MERCY and slows the spores. |
| 3 | SPARE → Lumo | DEFEND if asked | The menu hints that Lumo can be spared. The fight ends without another spore phase. |

Keep both characters above 0 HP so Hum can be used. If you get hit too often, reload the test checkpoint. The exact target may change between rounds; if a target is knocked out, the engine can recalculate it. The two improvements also work in the ordinary story fight when Lumo has not yet been defeated.

---

!!! note "GameMaker mechanics versus engine conventions"
    GameMaker supplies objects, Create/Step/Destroy, User Events, collision masks and functions such as `instance_create_depth()`. The tlDR Engine supplies the battle state machine, custom constructors, `o_enc`, `o_turn`, and the meaning of User Events 0, 1 and 2 in a turn. Those numbers are **not** special battle events built into GameMaker.

## Who owns what

![The encounter controller coordinates enemy data and actors, attack controllers and bullets, arena, soul and grazer; arrows are not object inheritance](../images/battle-system/preview/battle-objects.svg)

| Phase | Object |
|---|---|
| Encounter controller and menu | `o_enc` |
| The arena (visual + surface) | `o_enc_box` |
| The arena walls | `o_enc_box_solid` — `o_enc_box`'s parent |
| The heart | `o_enc_soul` |
| The graze ring around it | `o_enc_soul_grazer` |
| The bullets | `o_enc_bullet`, one instance each |
| Lumo’s attack | `o_turn_lumo` (child of `o_turn`) |

## `o_enc` — the conductor

When the party touches Lumo on the map, `o_actor_lumo` inherits the trigger logic from `o_actor_e` ([Chapter 15](../your-game/the-first-fight.md#how-a-fight-on-the-map-works)). Encounter Select skips this collision and starts the same kind of encounter directly.

`enc_start(set)` creates an `o_enc_anim`, which leads to `o_enc` after the battle intro. The controller holds the battle state until the encounter ends:

```gml
o_enc.turn_count      // which round (0, 1, 2…)
o_enc.encounter_data  // the enc_set() in use, with its enemies[] array
o_enc.tp              // the magic bar, 0–100, fed by grazing
o_enc.turn_objects    // turn object slots per enemy (identical turns may merge)
o_enc.mybox           // the arena instance for this turn
o_enc.mysoul          // the soul instance for this turn
```

## The real order of events

Follow the sequence from `objects/o_enc/Step_0.gml` while replaying Lumo. The numbers of the User Events are conventions of the engine, not their execution order:

![Battle state sequence with early win and game-over exits, highlighting when turn objects and the arena are created](../images/battle-system/preview/battle-states.svg)

| Engine state | What happens, in order |
|---|---|
| **MENU** | Choose actions. DEFEND sets the party state and adds TP immediately. |
| **EXEC** | `ev_party_exec` → ACT, ITEM, MAGIC (power), SPARE, FIGHT actions in order. A win may skip the rest of the round. |
| **DIALOGUE** | `ev_pre_dialogue` → create turn objects → User Event 0 → `ev_dialogue` → choose targets → wait for dialogue to finish. |
| **TURN** | `ev_turn` → create box and soul → User Event 2 → wait for opening → User Event 1 → `ev_turn_start` → run attack → close box. |
| **POST_TURN** | Increment `turn_count` → `ev_post_turn` → reset selection and return to MENU. |


DEFEND is handled when you choose it in the menu; the queued DEFEND action is filtered out before execution (`scripts/enc_buttons/enc_buttons.gml:395-407`, `objects/o_enc/Create_0.gml:266-283`).

Two traps:

- **The turn object is created before `ev_turn_start`**, not after. If you need to configure it from an enemy hook, the right place is `ev_dialogue` — or the turn object's own User Events.
- **`turn_count` has already been incremented when `ev_post_turn` runs.** Inside that hook it holds the *next* round's number.

And note what ends a turn: not a timer on `o_enc`, but **no fighting enemy having a surviving turn object**. While such a turn is active, the box stays open. Identical turn objects may merge during initialization (see [Two Sonsos](the-arena.md#step-7-two-sonsos)).

## Step 3 — Watch the round events in GameMaker

The diagram above is a model of the engine, not another block of GML to paste. To verify it, temporarily insert the following **inside the same** `rpg_enc_set_lumo` constructor, just before its existing `ev_win` hook. These four hooks are called by the encounter controller; they are not GameMaker events you add through the Object Editor.

```gml
ev_party_exec = function() {
    show_debug_message("Lumo | EXEC: " + string(o_enc.turn_count));
};

ev_dialogue = function() {
    show_debug_message("Lumo | DIALOGUE: turn="
        + (instance_exists(o_turn_lumo) ? "yes" : "no")
        + ", box=" + (instance_exists(o_enc_box) ? "yes" : "no"));
};

ev_turn_start = function() {
    show_debug_message("Lumo | TURN: box="
        + (instance_exists(o_enc_box) ? "yes" : "no"));
};

ev_post_turn = function() {
    show_debug_message("Lumo | POST_TURN: next index="
        + string(o_enc.turn_count)
        + ", TP=" + string(o_enc.tp));
};
```

Save, run the game from the editor and use Encounter Select again. In GameMaker, open the **Output** panel below the workspace (not the in-game console). Search for lines starting with `Lumo |`. Choose Wave and DEFEND, survive the attack, and look for this sequence (the TP value is only an example):

```text
Lumo | EXEC: 0
Lumo | DIALOGUE: turn=yes, box=no
Lumo | TURN: box=yes
Lumo | POST_TURN: next index=1, TP=16
```

The first round is index **0**. DEFEND has already given TP during menu selection. The turn object exists during DIALOGUE, **before** the box opens. At POST_TURN the counter is already 1: the index of the next round, not the completed one. Graze can change the TP value.

Now use Hum and then SPARE. When SPARE ends the battle in EXEC, there is no subsequent DIALOGUE/TURN/POST_TURN for that round. This is what an early victory looks like in the trace.

**Remove the four diagnostic hooks after testing**; retain `display_target`, the new `flavor` function and the original `ev_win`. The printed messages were only for learning, not part of the game. Restart/reload your real save instead of saving the practice encounter's rewards.

---

## The box

During Lumo's spore phase, the engine places the box at the centre of the battle area. It is 75 × 75 by default. The four fields below are instance values to inspect, not code to paste or a new sprite/object definition:

```gml
o_enc_box.x        // centre X
o_enc_box.y        // centre Y
o_enc_box.width    // 75
o_enc_box.height   // 75
```

The walls are **`o_enc_box_solid`**, which is `o_enc_box`'s *parent* — the soul collides against the parent object, so any extra `o_enc_box_solid` instance becomes a wall inside the arena. The box's mask is a **hollow** outline (`spr_enc_box_mask`); a filled mask would leave nowhere to stand.

**Bullets ignore the walls entirely.** Nothing keeps a bullet inside the box. What decides whether it is *drawn* clipped is the `inside` field, not its position.

## The soul

```gml
o_enc_soul.x          // horizontal position
o_enc_soul.y          // vertical position
o_enc_soul.moving     // true only if input was given AND the soul actually moved
o_enc_soul.i_frames   // invincibility frames remaining
o_enc_soul.spd        // internal speed setting (8); holding cancel halves it
```

The default red soul moves in quarter-pixel steps, so `spd = 8` gives two pixels per frame on one axis when unobstructed. Holding cancel halves the speed. Blue and orange **bullets** test whether it actually moved; pressing into a wall alone is not movement.

Collision is detected by the **soul**, not the bullet — the engine checks it in Step, rather than using a GameMaker Collision event:

```gml
// objects/o_enc_soul/Step_0.gml
if place_meeting(x, y, o_enc_bullet) {
    with instance_place(x, y, o_enc_bullet) {
        event_user(0);     // the bullet's "I hit something" event
    }
}
```

So **User Event 0 on `o_enc_bullet` is the hit event**. That is where the engine checks the colour rule, applies invincibility frames and deals damage. The single red soul represents the whole party: check the HP of the character whose target indicator you saw. While invincible, a contact does not cause another hit. Chapter 27 will introduce the coloured patterns; Lumo's existing spores are SOLID.

## Graze

![Three schematic contact situations: miss, graze, and collision with the soul](../images/battle-system/preview/graze-hit.svg)

A second object, **`o_enc_soul_grazer`**, follows the soul with a larger area. Passing a **`SOLID`** bullet close enough to overlap the grazer without being hit is the way to earn two rewards:

1. **TP** — the bullet's `graze` value (default 2) is added to `o_enc.tp`, capped at 100. TP pays for spells.
2. **A shorter turn** — the bullet's `time_points` (default 5) is subtracted from `timer_end` on eligible live turn objects with `shorten_by_tension = true`, a numeric timer limit and more than 10 frames remaining.

Rules the engine enforces:

- Only `SOLID` bullets. Blue and orange are worth nothing.
- Repeated grazing of the currently tracked bullet pays `graze/12` and `time_points/30`, encouraging the player to approach new bullets.
- No grazing while invincible (`i_frames > 0`), and none in the first 10 frames tracked by the encounter’s `turn_timer`.
- The ring's **size** comes from the grazer sprite's scale, and grows with equipped items (`item_a_pink_ribbon` +20%, `item_a_twin_ribbon` +25%, capped at 2.5×).

!!! info "Why graze exists"
    Graze rewards getting close rather than just hiding in a corner. After adding the feedback, use another Lumo rehearsal to choose **Check** and **DEFEND**, then let one slow spore pass close beside the soul without hitting you. Watch TP increase and listen for the graze sound. DEFEND alone gives TP before the box opens (16 in the default mode); do not confuse this with the extra TP from your graze. Repeat with Wave if you want a denser pattern. No code modification is needed to observe this.

## The bullet

Lumo creates instances of this base object in its own Step. The `Step` event of `o_enc_bullet` is **empty**: movement is GameMaker's native `speed`/`direction`. The defaults (`objects/o_enc_bullet/Create_0.gml`):

```gml
enum BULLET_COLOR { SOLID, BLUE, ORANGE }   // defined in the bullet's own Create

graze       = 2                     // TP granted when grazed
att         = 6                     // attack STAT, not damage
inv         = global.enc_soul_inv   // i-frames granted on hit (40)
time_points = 5                     // frames a graze cuts from the turn

color       = BULLET_COLOR.SOLID
destroy     = true                  // vanish on hit — SOLID only
element     = ""
inside      = false                 // draw clipped inside the box?
```

!!! warning "`att` is not damage"
    Damage starts at `5 * att`, subtracts 1–3 per defense point depending on the target’s HP thresholds, is multiplied by 2/3 if defending, then applies elemental resistance and rounds with a minimum of 1 (`scripts/party_hp/party_hp.gml:225`). Lumo uses `att: 2`, so a hit starts at **10 HP** before reductions, not 2. Think of it on the same scale as an enemy's `attack` stat.

Compare the defaults with the creation code you already wrote in `o_turn_lumo` (Step event). The final struct overrides the values on **that individual spore** after its Create event:

```gml
// Existing Lumo code — read it; do not add another spawn.
instance_create(o_enc_bullet,
    o_enc_box.x + irandom_range(-32, 32),
    o_enc_box.y - 60,
    DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
        speed: 2, direction: 270, att: 2
    })
```

`speed: 2` moves it two pixels each step and `direction: 270` points down; `att: 2` replaces the default 6. The other bullet fields (including `graze` and `time_points`) remain inherited defaults. The engine helper `instance_create()` applies this struct after Create (`scripts/custom/custom.gml:315-325`); this is not GameMaker's built-in `instance_create_depth()`.

`inside` does **not** control where a bullet spawns. It controls whether it is drawn onto the box's surface — that is, **clipped by the walls** (`objects/o_enc_bullet/Draw_0.gml`). Draw order comes from depth:

```gml
DEPTH_ENCOUNTER.BULLETS_OUTSIDE  // -6500 — in front of everything, soul included
DEPTH_ENCOUNTER.SOUL             // -6400
DEPTH_ENCOUNTER.BOX              // -6300
DEPTH_ENCOUNTER.BULLETS_INSIDE   // -6200 — behind the box frame
```

The bullet's **drawing** lives in User Event 1 (`Other_11.gml`), not `Draw`. In a child bullet object: override `Other_11` for looks, `Other_10` for the hit, `Step_0` for movement.

## The turn object

You already wrote one: **`o_turn_lumo`**. It inherits from `o_turn`, is created during DIALOGUE, and destroying it is how Lumo's attack finishes. Open it from the Asset Browser and compare your three events (User Event 0, Step and Destroy) with the complete lifecycle below. The other events are inherited; do not create duplicates just because they appear in this table.

| Event | File | When | For |
|---|---|---|---|
| Create | `Create_0.gml` | once, on birth | your variables |
| User Event 0 | `Other_10.gml` | once, right after Create | **init** — `timer_end`, `pattern_pool` |
| User Event 2 | `Other_12.gml` | once, when box and soul exist | the arena; the base picks `pattern` here |
| User Event 1 | `Other_11.gml` | once, when the turn actually starts | starts the timer; can spawn bullets |
| Step | `Step_0.gml` | every frame | continuous logic |
| Destroy | `Destroy_0.gml` | on destruction | clean up |

Two separate mechanisms end a turn, and they are easy to confuse:

**`timer_end`** lives in the *parent's* Step, inherited via `event_inherited()`:

```gml
// objects/o_turn/Step_0.gml
if turn_started
    timer ++
if !is_undefined(timer_end) && timer > timer_end
    instance_destroy()
```

`timer` counts **up**, and only after User Event 1. With `timer_end = undefined` the turn never ends on its own.

**Connect this to your code.** Lumo sets `timer_end = 90` in User Event 0 (roughly three seconds before graze). Its Step calls `event_inherited()` and exits while `timer == 0`. Once User Event 1 sets `turn_started = true`, the timer advances: the Step spawns spores every 16 frames when calm or 8 when scared, and stops spawning in the last 20 frames. User Event 2 is inherited and selects a pattern, although Lumo does not use that pattern yet. Remember to distinguish the duration of the dodge phase from the time spent opening and closing the arena.

**`__support_destroy_check()`** does **not** look at `timer_end`. It exists for support enemies (`am_support = true`): it destroys this turn when no *main* turn is left (`objects/o_turn/Create_0.gml:31`). On a normal turn it does nothing.

!!! danger "Clean up the bullets you create"
    Leaving the box does not automatically destroy a bullet. Lumo's Destroy event calls `instance_destroy(o_enc_bullet)`, which is sufficient in this one-enemy exercise. It destroys **all** instances of the bullet class, including other enemies' bullets if there are several. Do not blindly copy that cleanup into multi-enemy attacks; later chapters show how to track and destroy only the bullets belonging to each attack. Keep the original cleanup for Lumo's solo fight for now.

## Where to go next

- [Building Sonso](your-first-enemy.md) and [The enemy's attack](the-enemys-attack.md) — build one end to end.
- [The arena](the-arena.md) — make the box part of the performance.
- [Reference](../reference/enemy-struct.md) — the field tables.

!!! success "Checkpoint — Chapter 25"
    Complete the three-round Wave → Hum → SPARE exercise in a test session. Check that the menu text changes, the target indicator appears, and the round trace confirms the event order. Try one graze. Remove the temporary diagnostic hooks, keep the two encounter improvements, and return to your real save without recording the practice rewards.

    No new room or sprite was needed. These edits were checked against the engine source, but the new encounter feedback and trace still need a GameMaker play-through. [Save a progress checkpoint](../getting-started/installation.md#saving-your-progress) for the project files.

## Next

Continue to [Chapter 26 — Building Sonso](your-first-enemy.md) after the Lumo exercise passes.
