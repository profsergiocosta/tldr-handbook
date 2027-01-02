# NPCs and advanced dialogue

!!! info "Before you begin"
    Continue the same project after Part 3. The dialogue exercise itself only needs the house from Part 2. This chapter uses **Grandma in the living room** from [Chapter 8](../your-game/leaving-home.md#step-5-grandma), and keeps the front door from [Chapter 9](../your-game/the-fall.md). First modify the house, then add Aster to the sanctuary you built in [Chapter 21B](your-first-room.md). No new room is needed. Back up your project and use a fresh test save: an existing save that already has the house key will correctly skip the new choice.

In the original version of *Beyond the Door*, Grandma gives Kris the house key as soon as they speak. Now she will ask whether Kris wants to buy bread. Accepting gives the key; refusing leaves the front door locked and lets the player ask again.

We already used signs, NPCs, talking sprites and memory flags in the house, and portraits in the meeting cave. We will deepen those ideas rather than build another room. The new concepts are **player choices, branching dialogue, and when to evaluate a choice inside a cutscene**.

![The existing living room with Grandma in her armchair, the couch and two doors](../images/living-room/preview/room_living_room_x3.png)

Keep the house, sprites and objects. Only Grandma's conversation changes there. The second exercise brings Aster into the sanctuary.

## How interaction works

When the player presses the confirm key (++z++ or ++enter++), the engine tests the character’s collision mask shifted **ahead of itself**, 2 to 14 pixels in the direction it is facing, for anything it can interact with (`objects/o_actor/Step_0.gml:98`). At the first offset with matches, eligible instances receive **User Event 0**. The character does not physically move during the scan.

![A directional interaction scan shifts the player mask forward, selects the first matching distance and dispatches User Event 0](../images/overworld/preview/interaction-scan.svg)

??? note "The engine code, if you are curious"
    ```gml
    if InputPressed(INPUT_VERB.SELECT) {
        for (var w = 2; w < 15; w ++) {
            var __xw = -lengthdir_x(w, dir + 90)
            var __yw =  lengthdir_y(w, dir + 90)

            var __interactable_instances = instance_place_list_ext(x + __xw, y + __yw,
                array_concat([o_ow_interactable, o_actor_interactable], interactable_instances), false)

            for (var i = 0; i < array_length(__interactable_instances); i ++) {
                with __interactable_instances[i] {
                    if other._checkmove()
                        event_user(0)
                }
            }
            if array_length(__interactable_instances) > 0
                break;
        }
    }
    ```

Three consequences worth internalising:

- **It scans forwards.** Face the thing you want to interact with; the engine tests shifted masks, not just the current overlap.
- **The first matching offset wins.** The loop stops at the first distance that finds anything. Several instances at that same offset may receive the event.
- **User Event 0 is the interaction event.** Everything below is just different ways of filling it in.

## The two families

| Parent | Use for | Blocks movement? |
|---|---|---|
| **`o_ow_interactable`** | props: signs, chests, scenery | yes — its parent `o_ow_depthobj` is a child of `o_block`, and it also sorts itself by depth |
| **`o_actor_interactable`** | characters that walk, animate, or need actor behaviour | yes — `collide = true` by default |

Both define the same two fields in their Create event:

```gml
interaction_code = function() {}
interaction_args = []
```

and both call it from User Event 0:

```gml
method_call(interaction_code, interaction_args)
```

So the pattern is always the same: **place the instance, fill in `interaction_code` in its Instance Creation Code.**

Grandma is an `o_ow_npc`, which belongs to the first family. She changes frames while speaking but remains seated. An `o_actor_interactable` has the actor movement system and can face different directions if its sprite data is configured. Do not change Grandma's parent: she does not need actor movement. Berto's meeting in [Chapter 23](cutscenes.md) demonstrates the difference between animating a stationary NPC and moving an actor.

## A sign

`o_ow_sign` is the minimum case. Its whole implementation is:

```gml
// objects/o_ow_sign/Create_0.gml
text = "* Undefined sign."

// objects/o_ow_sign/Other_10.gml
dialogue_start(text)
```

You used this in the bedroom with the bed and in the living room with the couch. The following is an example of what goes in the couch instance's **Creation Code** (no need to change it for Grandma's exercise):

```gml
// Instance Creation Code
text = "{col(y)}* (Someone left a cushion with a sun on it.){reset_col}{p}{e}"
```

## An NPC

### Step 1 — Reopen the existing Grandma

1. Open **`room_living_room`** in the Room Editor.
2. On **`Instances`**, select the existing **`o_living_grandma`** at **(240, 190)** (the armchair). Keep her sprite, mask, parent `o_ow_npc` and position.
3. Double-click that instance and open **Creation Code**. Keep a copy of her old code before replacing it in Step 2. Do not create new Create or Step events in the Object Editor.
4. Leave **`o_living_front_door`**, the bedroom warp and every other instance unchanged.

![The living room from Chapter 8, with Grandma at (240, 190), the couch, the bedroom warp and the front door](../images/living-room/preview/living-room-layout-plan.svg)

The old conversation used `memory_get("house", "got_key")` to decide between a first conversation and a reminder. We will keep exactly that key. The front door already reads it, so the new conversation controls the existing progression without changing Chapter 9.

### Step 2 — Let the player decide

Replace the **entire Instance Creation Code** of Grandma in the living room with this:

```gml
// room_living_room, o_living_grandma: Instance Creation Code
link_id = 1;

interaction_code = function() {
    // A — Start the conversation.
    cutscene_create();
    cutscene_player_canmove(false);

    if memory_get("house", "got_key") {
        // The key has already been given, so no choice is needed.
        cutscene_dialogue("{link(1)}* The bakery closes at noon, dear.");
        cutscene_player_canmove(true);
        cutscene_play();
        return;
    }

    // B — Ask, then show the two choices in their own box.
    cutscene_dialogue([
        "{link(1)}* Good morning, sleepyhead!",
        "* Could you buy bread at the bakery for me?",
        "{unlink(1)}{choice(`Of course!`, `Not now`)}"
    ], "{e}");

    // C — Read the answer only when the choice dialogue has closed.
    cutscene_func(function() {
        cutscene_create();

        if global.temp_choice == 0 {
            cutscene_dialogue([
                "{link(1)}* Wonderful!",
                "* Here is the {col(y)}house key{reset_col}.",
                "* Don't lose it."
            ]);
            cutscene_func(memory_set, ["house", "got_key", true]);
        }
        else {
            cutscene_dialogue("{link(1)}* All right, dear.{s(10)} Come back when you're ready.");
        }

        // D — Finish either branch and return control.
        cutscene_player_canmove(true);
        cutscene_play();
    });

    cutscene_play();
};
```

This is an upgrade to the game, not a second Grandma. The new code replaces the old conversation; leave it in place after testing.

### Step 3 — Understand the choice and the two queues

**A — Already have the key?** The flag is checked at the start, just as in Chapter 8. If it is true, Grandma gives the reminder and the function returns after launching that short scene. If not, the scene continues to B.

**B — Present the choice.** The array supplies two spoken boxes and then one choice-only box. Every array entry except the last gets a `{p}{c}` between it and the next one (wait for confirm, then clear). In the last entry, `{unlink(1)}` disconnects the animation link before the engine draws the menu. Move left or right and confirm with ++z++.

| Menu position | Option | `global.temp_choice` |
|---|---|---:|
| Left | Of course! | 0 |
| Right | Not now | 1 |

!!! important "End a choice dialogue with `{e}`"
    The second argument to `cutscene_dialogue` is the postfix. For a choice as the final page, use `"{e}"`, not the normal `"{p}{e}"`: the menu itself already waits for confirmation. Keep the third argument at its default, `true`, so the cutscene does not continue until the dialogue has closed. The engine creates the menu in `objects/o_text_typer/Other_10.gml:215-227` and records the selected index in `objects/o_text_choicer/Destroy_0.gml:8`.

**C — React to the answer.** This is the new programming concept. `cutscene_func(function() { ... })` queues a callback, rather than running its body immediately. By the time the callback runs, the menu has recorded the selected option. Inside it, create a **new cutscene** containing the appropriate reply. This is the same pattern used by the engine's example sale sign (`objects/o_ex_ow_sale_sign/Create_0.gml:3-15`).

![Conversation flow: the existing house-key flag decides whether to ask; the chosen index decides whether to give the key or let the player try again](../images/overworld/preview/npc-memory.svg)

The first queue asks the question and waits for an answer; the second queue delivers the response. The short reminder path needs only one queue. A plain `if global.temp_choice == 0` immediately after queuing the question would read an old value, before the player has chosen anything.

**D — Finish cleanly.** The player was explicitly frozen at the beginning, so both endings must restore movement. The refusal does not set a flag; the next press of ++z++ offers the question again. Acceptance queues `memory_set` after the gift dialogue finishes, just as before. The key is a story flag here, not a new inventory item.

!!! warning "Do not restore movement in the first queue after the callback"
    The callback starts a new scene with its own waiting period. The first queue can finish immediately after launching it. Restore movement only in the second queue (or in the separate already-has-key path). Otherwise you can release the explicit movement lock too early.

### Step 4 — Test the story, not just the menu

Run from a **fresh test save/new game**, before receiving the house key. Room Select changes the current room but does not clear saved flags, so a later save is not a valid test of the initial choice.

1. Walk from the bedroom to the living room and try the front door. It should be locked.
2. Face Grandma and press ++z++. Read the question. The two choices appear in a separate box; use the arrow keys and ++z++ to choose **Not now**.
3. Read the reply, then walk around to confirm control has returned. The front door must still be locked. Speak to Grandma again: the choice should reappear.
4. Choose **Of course!**. Read the key-gift text to the end. Grandma's mouth should move while her lines type and stop at pauses for confirmation.
5. Talk again: only the bakery reminder appears. Visit the bedroom and return to the living room: she still remembers giving you the key.
6. Face the front door and press ++z++. On this fresh file, the regular door-opening and fall scene from Chapter 9 should play. No change to its code was needed.

Once this works, use the existing save point later in the game to save your progress. An existing save that already has the key correctly takes the reminder path; this upgrade does not invalidate it.

## Dialogue markup

Text is not plain: it is a small language that the text typer reads as it types. Tags are written in braces. We used some of these in earlier chapters; here are the ones most useful for upgrading the conversation.

| Tag | Effect |
|---|---|
| `{p}` | wait for the player to press confirm |
| `{c}` | clear the current box and continue |
| `{e}` | end the dialogue |
| `{br}{resetx}` | start a new line at the left margin |
| `{col(y)}` … `{reset_col}` | yellow text, then restore the previous colour |
| `{char(name, n)}` | the speaking character's face, expression `n` |
| `{link(1)}` / `{unlink(1)}` | connect or disconnect Grandma's talking animation (her `link_id` is 1) |
| `{choice(a, b)}` | show a two-option menu |
| `{s(10)}` | pause the typing for 10 frames |
| `{speed(2)}` | type one character every two frames (larger numbers are slower) |
| `{eff(wave,1,4)}` / `{eff_reset}` | apply a wave effect to subsequent characters, then stop applying it |

Remember that `link_id` only needs to distinguish the active NPCs in this room.
You can use 1 again in another room with non-persistent NPCs. See the
[two-speaker example in Chapter 8](../your-game/leaving-home.md#her-object).

The acceptance branch already highlights the house key with `{col(y)}` and restores the previous colour with `{reset_col}`. The refusal contains a timed pause, `{s(10)}`. Both are presentation choices, not new game states.

![Markup tokens set yellow, print a visible line, restore white, wait for confirm and end the dialogue](../images/overworld/preview/dialogue-markup.svg)

**Optional experiment:** in the acceptance branch, replace only its first dialogue line with this one; keep the remaining lines and the flag:

```gml
"{link(1)}* {eff(wave,1,4)}Wonderful!{eff_reset}",
```

Or use `{speed(2)}` before a short phrase, followed by `{speed(1)}` to return to the normal typing interval. The next line should have no wave effect and the key should still be granted. These tags change text presentation, not the dialogue's decision logic.

Every tag, the colour names and how to put a comma inside an argument are in the [dialogue markup reference](../reference/dialogue-markup.md).

??? note "Beyond two choices"
    The engine also provides `cutscene_choicer([...])`, which opens a choice box and waits by default. It accepts strings or `new text_typer_choice(...)` structs for custom colours and selectable/disabled entries. The menu maps indices 0–3 to left, right, up and down. The two-option `{choice(...)}` tag is sufficient for Grandma; a more complex menu can be useful for a quest or a vendor.

!!! tip "Writing with accents?"
    If your game is in Portuguese or another language with accents, do [Fonts and accents](../getting-started/fonts-and-accents.md) before you write much dialogue: out of the box, accented letters simply vanish.

!!! warning "`{preset(...)}` changes the font"
    `{preset(enemy_text)}` sets `font = loc_font("enc")` (`objects/o_text_typer/Other_10.gml:99`), which resolves to a **different font asset** from ordinary dialogue. If some text renders without accents while the rest is fine, look for a preset. [More about fonts](../appendix/fonts.md#font_dotumche-the-enemy-bubble) fixes that font.

## Which function starts the text?

Three entry points, and they behave differently:

| Function | Use when | Notes |
|---|---|---|
| `dialogue_start(text)` | a single box from a prop | returns the instance; freezes the player unless you pass `allow_movement` |
| `cutscene_dialogue(text)` | inside a cutscene | queued, waits for the player |
| `encounter_scene_dialogue(text)` | **inside a battle** (Part 5) | wraps the text in a cutscene that pauses the fight |

Using the wrong one is a classic bug: `dialogue_start()` inside a battle opens the overworld box in the wrong place. In combat, always `encounter_scene_dialogue()`.

## Second exercise — Aster, a guide NPC with memory and portrait { #step-4-a-guide-npc-with-memory-and-portrait }

For the editor changes, open **`room_sanctuary`** from [Chapter 21B](your-first-room.md). Import the guide and portrait sprites from its artwork bundle if needed. Let us add Aster, an original crystal guardian who gives directions and remembers when you speak to them again. Keep the sign, altar, lighting and eastern warp unchanged; do not create another room. If Aster already exists from the previous edition, compare and test the existing instance instead of adding another.

!!! note "Talking to Aster is optional for the player"
    Aster gives a hint about the golden path. This is a dialogue-only interaction: the memory flag changes what Aster says on later visits, but does not unlock the shrine, grant an item, or start Berto's cutscene. The altar and the return passage work even if the player never talks to Aster. Build the NPC to practise dialogue and persistent memory; speaking to the NPC is not required to progress.

!!! important "Portrait origin is different from the walking sprite"
    Open **`spr_face_sanctuary_guide`** in the Sprite Editor. Verify two frames, each **54 × 62**, and set the origin to **Middle Centre (27, 31)**. Do not use the Bottom Centre origin of `spr_sanctuary_guide` here. A portrait anchored at its feet will stick out above the dialogue frame. The engine draws portraits at an offset from the text anchor in `objects/o_text_face/Draw_64.gml`, expecting a centred portrait.

First, register the new dialogue portrait. Append this to the existing `rpg_party` script without removing Berto’s constructor:

```gml
function typer_char_aster() : typer_char() constructor {
    name = "aster";
    face_sprite = spr_face_sanctuary_guide;
    voice = snd_text;
}
```

In **`o_world` → Game Start**, below `new typer_char_berto().__initialize()`, add `new typer_char_aster().__initialize();` once. The two portrait frames are 0 (neutral) and 1 (smiling).

1. Create an object named **`o_sanctuary_guide`** with Parent **`o_ow_npc`**. Set
   its Sprite in the **Object Editor** to **`spr_sanctuary_guide`**. Give it no custom events; its parent supplies the behaviour.
2. On the **`Instances`** layer, place the new object at `(400, 320)`.
3. Open its **Instance Creation Code** and paste:

```gml
interaction_code = function() {
    cutscene_create()

    if memory_get("sanctuary", "guide_met") {
        cutscene_dialogue("{char(aster, 1)}* The compass still shines. Take your time.")
    } else {
        cutscene_dialogue([
            "{char(aster, 0)}* Welcome, travellers.",
            "{char(aster, 0)}* Follow the golden path to wake the compass."
        ])
        cutscene_func(memory_set, ["sanctuary", "guide_met", true])
    }

    cutscene_play()
}
```

### Why this works:
- `memory_get(category, key)` checks a persistent flag.
- `cutscene_func(memory_set, ["sanctuary", "guide_met", true])` queues the flag update inside the cutscene sequence so it only sets once the line finishes.
- `{char(name, expression)}` loads the character's portrait and facial expression in the text box.
- Passing an array to `cutscene_dialogue` makes each string a separate page. The engine inserts `{p}{c}` between pages and appends `{p}{e}` at the end by default. There is no need to type those commands manually here.

!!! warning "A line break is not a new dialogue page"
    `{br}` moves the text down, but it does not clear the box. With a portrait, the text has less horizontal space, so automatic wrapping can create more lines than the box can hold. Keep each page short (aim for at most three visible lines in the standard overworld box). Use the array form above to split a longer speech, and test with the portrait visible. See [Dialogue markup](#dialogue-markup) above.

**Test:** Talk to the NPC. The first welcome should fit inside the dialogue frame, then pressing confirm should show the second page, with the portrait still entirely inside the frame. Talk to Aster a second time: they should give the shorter follow-up line with expression 1.

If you already spoke to Aster and saved, the memory flag may skip the welcome. To retest, load a save from before meeting Aster, or temporarily add `memory_set("sanctuary", "guide_met", false)` just before the `interaction_code` definition in the guide's Instance Creation Code. Remove that temporary line after testing so future visits preserve the memory.

---

## Environmental text: the prophecy mural (`o_ow_prophecy`)

Murals and sacred inscriptions use **`o_ow_prophecy`**, which draws glowing text over a picture instead of in a dialogue box. It does not wait for the confirm key: it is invisible until the room's lighting is turned on with `lighting_on()`, usually from a trigger (`objects/o_ow_prophecy/Step_0.gml`). You already built one at the [sanctuary altar](your-first-room.md#step-5-the-prophecy-mural) in Chapter 21B. Compare the automatic environmental text when approaching the shrine with Aster’s confirm-key dialogue.

## Chests and other props

`o_ow_chest` follows the same recipe: it is an `o_ow_interactable` that gives an item and remembers it was opened ([Items and equipment](../systems/items-and-equipment.md#step-4-import-the-chest-and-place-three-rewards) places one). When you need a new kind of prop, the fastest route is:

1. Create an object, parent it to **`o_ow_interactable`**.
2. `event_inherited()` first line of Create.
3. Set `interaction_code` per instance in the room, or once in the object's Create if every instance behaves the same.

Both parents can block movement. Use **`o_actor_interactable`** when the object needs the actor movement and animation system, rather than merely because it is solid.

## Common problems

| Symptom | Cause |
|---|---|
| Nothing happens when you press confirm | the player is facing away, is too far away, or the object is not in the interactable list (usually through one of the two parents) |
| It only works from one side | expected — the scan is directional; the player must face it |
| The dialogue box opens in the wrong place during a fight | used `dialogue_start()` instead of `encounter_scene_dialogue()` |
| The NPC does not animate while talking | `talking` is never set — give the NPC a `link_id` and put the matching `{link(...)}` tag in the text ([Leaving home](../your-game/leaving-home.md#her-object) does it step by step) |
| The text prints the tags literally | a typo in the tag name; unknown commands are not errors |
| Grandma never offers the choice | your test save already has `house/got_key`; start a fresh test file |
| The wrong response plays before a choice is made | the condition was evaluated while building the first queue instead of in the callback; keep `cutscene_func(function() { ... })` |
| After selecting an option, another confirmation is needed before the reply | the choice dialogue has the default `"{p}{e}"` postfix; replace it with `"{e}"` |
| Grandma moves her mouth while the choices are displayed | put `{unlink(1)}` before the choice tag and `{link(1)}` at the start of her reply |
| Kris cannot move after the reply | the second queue is missing `cutscene_player_canmove(true)` or `cutscene_play()` |
| The front door opens after refusing, or stays locked after accepting | confirm that you changed only Grandma and queued `memory_set` for `"house", "got_key", true` only on acceptance; an old save might already have the key |
| Aster’s portrait extends above the frame or the text extends below it | Use Middle Centre (27, 31) on the 54 × 62 portrait and split long speeches into separate pages |
| Accents missing only in battle bubbles | `{preset(enemy_text)}` uses a different font — see [More about fonts](../appendix/fonts.md#font_dotumche-the-enemy-bubble) |


!!! success "Checkpoint — Chapter 22"
    On a fresh test file, refuse first and verify that the front door is still locked. Then accept and read the gift to the end. Check that Grandma offers only the reminder after you revisit the living room, animation and controls work, and the existing door takes Kris into the Dark World. Keep the upgraded conversation.

    Return to the sanctuary, talk to Aster twice, and check the portrait, shorter follow-up line and altar. Talking to Aster is not required to reveal the prophecy. For a normal-route test, continue from the house through the caves, recruit Berto, reach Glowing Caves and enter the central bottom passage. After meeting Aster, return east to Glowing Caves, save at the crystal, reload and revisit Aster to verify the remembered greeting. The sequence of exercises has been reorganized; verify it in GameMaker on a fresh test slot.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Cutscenes and camera](cutscenes.md): return to the meeting cave and turn the original Berto recruitment into a scripted encounter with movement, expressions and sound. Then revisit the sanctuary for a larger camera movement with Berto already in the party.
