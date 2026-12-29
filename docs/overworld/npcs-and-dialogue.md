# NPCs and dialogue

!!! info "Before you begin"
    Use the existing sanctuary guide and sign from Chapter 22. Keep their object definitions; replace or temporarily alter the instance code only for the exercise.

Everything the player can talk to, read or open goes through one mechanism. Learn it once and signs, NPCs, chests and examinable scenery all work the same way.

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

## A sign

`o_ow_sign` is the minimum case. Its whole implementation is:

```gml
// objects/o_ow_sign/Create_0.gml
text = "* Undefined sign."

// objects/o_ow_sign/Other_10.gml
dialogue_start(text)
```

So all you do in the room is set the text:

```gml
// Instance Creation Code
text = "{col(y)}* Welcome to the test square.{col(w)}{p}{e}"
```

## An NPC

Use the existing sanctuary guide from the preceding chapter for this exercise.
Replace its Instance Creation Code rather than adding a second NPC at the same
position. The example below uses a different memory key, so it demonstrates a
new conversation. To restore the earlier conversation, restore its original
code from the preceding chapter after the experiment.

`o_ow_npc` inherits from `o_ow_interactable` and adds a talking animation: while `talking` is true it plays its sprite, and when the text stops it returns to frame 0 (`objects/o_ow_npc/Step_0.gml`).

For anything beyond a single line, open a **cutscene**:

```gml
// Instance Creation Code of an o_ow_npc
interaction_code = function() {
    cutscene_create()

    if memory_get("npcs", "sanctuary_guide")
        cutscene_dialogue("{char(gerson, 1)}* You again?{p}{e}")
    else {
        cutscene_dialogue("{char(gerson, 0)}* Hello, stranger.{p}{e}")
        cutscene_func(memory_set, ["npcs", "sanctuary_guide", true])
    }

    cutscene_play()
}
```

`cutscene_create()` starts a list of things to happen, each `cutscene_*` call adds one (a dialogue box, a function call, a pause), and `cutscene_play()` runs the list in order. [Cutscenes and camera](cutscenes.md) builds a full scene with them, and the [cutscene reference](../reference/cutscene-functions.md) lists the functions.

`memory_get` / `memory_set` read and write flags by category and identifier. A descriptive, unique string such as `"sanctuary_guide"` keeps the key stable even if you replace the room instance. This flag is set after the first dialogue finishes; it persists across room visits and is included when you save the game.

![First conversation sets a memory flag after dialogue, later conversations read the same key and take another branch](../images/overworld/preview/npc-memory.svg)

!!! tip "Linking the talking animation"
    The `{link(...)}` markup tag ties the typing text to an NPC so it animates while speaking, and `{unlink(...)}` stops it. See `objects/o_text_typer/Other_10.gml:182`.

## Dialogue markup

Text is not plain: it is a small language that the text typer reads as it types. Tags are written in braces. Five are enough to start:

| Tag | Effect |
|---|---|
| `{p}` | wait for the player to press confirm |
| `{e}` | end the dialogue |
| `{br}{resetx}` | start a new line at the left margin |
| `{col(y)}` … `{col(w)}` | yellow text, then back to white |
| `{char(name, n)}` | the speaking character's face, expression `n` |

So `"{col(y)}* Welcome.{col(w)}{p}{e}"` is one box with a yellow line.

![Markup tokens set yellow, print a visible line, restore white, wait for confirm and end the dialogue](../images/overworld/preview/dialogue-markup.svg)

Every tag, the colour names and how to put a comma inside an argument are in the [dialogue markup reference](../reference/dialogue-markup.md).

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

## Environmental text: the prophecy mural (`o_ow_prophecy`)

Murals and sacred inscriptions use **`o_ow_prophecy`**, which draws glowing text over a picture instead of in a dialogue box. It does not wait for the confirm key: it is invisible until the room's lighting is turned on with `lighting_on()`, usually from a trigger (`objects/o_ow_prophecy/Step_0.gml`). [The sanctuary](your-first-room.md#step-5-the-prophecy-mural) builds one, step by step.

## Chests and other props

`o_ow_chest` follows the same recipe: it is an `o_ow_interactable` that gives an item and remembers it was opened ([Items and equipment](../systems/items-and-equipment.md#step-4-place-a-treasure-chest-in-your-room-o_ow_chest) places one). When you need a new kind of prop, the fastest route is:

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
| The NPC forgets it met you | the flag was never set, the identifiers do not match, or the game was reloaded from an earlier save |
| Accents missing only in battle bubbles | `{preset(enemy_text)}` uses a different font — see [More about fonts](../appendix/fonts.md#font_dotumche-the-enemy-bubble) |


!!! success "Checkpoint — Chapter 23"
    Talk to the guide twice, leave and re-enter and try again; check portraits and the memory flag. Restore the earlier conversation if using these snippets as experiments. The sanctuary connection should still work.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Cutscenes and camera](cutscenes.md): a list of steps that makes characters move and talk in a scripted scene.
