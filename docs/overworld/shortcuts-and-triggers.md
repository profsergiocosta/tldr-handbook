# Shortcut doors and mechanisms

!!! note "Optional chapter"
    This chapter is part of *More of the world*: mechanics you can add once the game has rooms, dialogue and a fight. Nothing in Parts 1 to 5 depends on it. I checked its object, variable and function names against the engine source (tlDR Engine, November 2026), but I have not built this section in GameMaker; if a step does not behave as written, treat it as a bug in this chapter.

Room mechanisms make exploration more interactive: a shortcut door offers fast travel, a slope changes movement, a switch opens a passage, and a looping room wraps the camera and party to the opposite side. DELTARUNE uses versions of these ideas.

This chapter explains how each mechanism works, followed by a step-by-step tutorial to build a functioning fast-travel door, a cliff dust slide, and an interactive switch puzzle.

---

## How overworld mechanisms work

![Shortcut door uses a menu and room_goto, so the party spawns at the player marker; a warp trigger selects a numbered landing marker in its destination.](../images/overworld/preview/shortcut-versus-warp.svg)

1. **Shortcut Doors:** An `o_ow_shortcut_door` displays animated flaming borders (`spr_ow_shortcut_door_fire`). When investigated, it queries its room list, opens a formatted dialogue choice, plays door sound effects, and transitions cleanly between rooms.
2. **Dust Sliders:** Stepping onto `o_trigger_slide` pulls the leader downward at `global.slide_speed`, switches party members to their sliding poses (`s_slide`), and continuously spawns dust particles (`spr_eff_slidedust`).
3. **Interactive Switches:** Triggers and NPCs toggle variables at runtime (e.g. flipping `collide = false` on an `o_block` to open a locked gate).

---

## Tutorial: Your first shortcut door & dust slide in 5 steps

Let's build a sanctuary hub containing two core DELTARUNE mechanisms:
1. A flaming fast-travel shortcut door that links to two destination rooms.
2. A steep hill slope where walking over the ledge sends Kris and Susie sliding downward with dust clouds.

---

### Step 0 — Prepare the room

1. Open your room in the Room Editor.
2. Ensure you have your standard layers (`collisions` at depth `0`, `decor` at depth `200`, `Instances` at depth `300`).

---

### Step 1 — Place the shortcut door (`o_ow_shortcut_door`)

1. Select the **`Instances`** layer (or `decor` at depth `200`).
2. Drag an instance of **`o_ow_shortcut_door`** against a north wall.
3. Open its instance **Variables** in the Inspector:

| Variable | Value | Explanation |
|---|---|---|
| **`current_room_name`** | Sanctuary | The final choice; selecting it shows that you are already here. |
| **`room_1`** | `room_test_main` | Destination Room 1 asset. |
| **`room_1_name`** | Test Zone Entrance | Label displayed in the choice menu for Room 1. |
| **`room_2`** | `room_ex_city` | Destination Room 2 asset. |
| **`room_2_name`** | Cyber City | Label displayed in the choice menu for Room 2. |

When the player investigates the door, the engine automatically compiles the choices into `{choice("`Test Zone Entrance`", "`Cyber City`", "`Sanctuary`")}`, fades the screen with `fader_fade()`, plays `snd_dooropen` and `snd_doorclose`, and warps cleanly to the destination.

---

### Step 2 — Place a player marker in destination rooms { #step-2-place-a-landing-marker-in-destination-rooms }

This shortcut calls `room_goto` without the landing-marker warp used by `o_trigger_warp` (`objects/o_ow_shortcut_door/Other_10.gml`). Open each target room and ensure it has an **`o_dev_playermarker`** at a suitable spawn position. There should be one per room; the examples already have one. You do not need a landing marker for this shortcut. To arrive at a particular door, use [a warp trigger with a matching landing ID](rooms-and-collision.md#the-proper-way-warp-triggers) instead.

---

### Step 3 — Build a slope dust slide (`o_trigger_slide`)

1. Back in your hub room, place a cliff ledge with floor tiles at the top and floor tiles at the bottom.
2. Select the **`Instances`** layer.
3. Drag an instance of **`o_trigger_slide`** onto the slope.
4. Stretch its bounding box so it spans the entire width of the ledge and the full height down to the lower floor.

`o_trigger_slide` requires **zero code**:
- As soon as Kris steps onto it, the trigger adds downward movement each step. Left/right steering remains available; up/down input is disabled by default while sliding (`objects/o_actor/Step_0.gml:76-90`).
- Susie, Ralsei, and other party members automatically switch to their sliding sprites (`spr_susie_slide`).
- Slidedust particles (`spr_eff_slidedust`) emit under everyone's feet.
- When reaching the bottom, followers smoothly interpolate back into following line (`party_member_interpolate()`).

---

### Step 4 — Add an interactive switch that opens a gate

![Before interacting, the gate collision blocks the passage and the switch is frame zero; after interacting, collide is false and the switch is frame one. Gate artwork and persisted memory are separate.](../images/overworld/preview/switch-gate-collision.svg)

Let's place a switch that unlocks a passage by removing collision:

1. Select the **`collisions`** layer and place an `o_block` across an archway. Double-click the instance and change its **name** at the top of the instance window to `inst_iron_gate` — that name is what the code below refers to.
2. Create an Object named **`o_gate_switch`**, **Sprite** `spr_ex_ow_church_switch` (two frames, off and on, that do not play by themselves: its speed is 0), **Parent** **`o_ow_interactable`**. That is how the engine's own switch is made (`o_ex_ow_church_switch`). Do not use `o_ow_npc` here: an NPC goes back to frame 0 whenever it is not talking (`objects/o_ow_npc/Step_0.gml:4-8`), so the switch would flip back at once.
3. Select the **`Instances`** layer, place an **`o_gate_switch`**, and in its **Instance Creation Code** write:

```gml
interaction_code = function() {
    // Flip switch sprite frame
    image_index = 1;
    audio_play(snd_ui_select);
    
    // Open the iron gate by turning off collision
    with (inst_iron_gate) {
        collide = false;
    }
    
    // Play a brief dialogue
    cutscene_create();
    cutscene_dialogue("* The iron gate clicked and unlocked!");
    cutscene_play();
};
```

---

The switch changes this instance in the current room session. To keep a gate open after leaving and re-entering, store its state in memory (see [NPCs and dialogue](npcs-and-dialogue.md)) and restore the gate from that state. If you drew a gate on another layer or object, also update its artwork: setting `collide = false` only changes whether movement is blocked.

## Step 5 — Test and verify checklist

Run your game (`F5`) and test the mechanisms:

- [ ] Approaching `o_ow_shortcut_door` and pressing confirm opens the destination choice box.
- [ ] Selecting a destination plays door audio, fades out, and spawns the party in the new room.
- [ ] Walking over the cliff ledge activates `o_trigger_slide`.
- [ ] Kris and followers slide together with dust puff particles.
- [ ] Exiting the slide restores normal top-down walking smoothly.
- [ ] Interacting with the switch unlocks the iron gate wall without errors.

---

## Endless looping rooms (`room_ex_infinity_room`)

![Before and after a leftward room wrap, party members keep their relative positions and the camera is shifted by the same room_width minus 80 offset.](../images/overworld/preview/looping-room-transpose.svg)

To create an infinite wrapping room where crossing the left border wraps smoothly to the right (you can add the reverse afterward):

1. In the room's **Room Creation Code**, define the coordinate transposition:
   ```gml
   global.__transpose_player = function(dx, dy) {
       o_camera.x += dx;
       o_camera.y += dy;
       
       for (var i = 0; i < party_length(true); i++) {
           var inst = party_get_inst(global.party_names[i]);
           inst.x += dx;
           inst.y += dy;
           party_member_interpolate(global.party_names[i]);
       }
   };
   ```

2. Place an `o_trigger` on the left border (`inst_edge_left`):
   ```gml
   trigger_code = function() {
       triggered = false;
       if (get_leader().x - get_leader().xprevious) < 0 {
           global.__transpose_player(room_width - 80, 0);
       }
   };
   ```

---

For the reverse route, place a second trigger on the right border. Test for positive horizontal movement and pass `-(room_width - 80)` to the same transpose function. Put the triggers and destination positions far enough apart that the wrapped player does not immediately retrigger the other border.

## Common problems

| Symptom | Cause |
|---|---|
| Shortcut door does not show destination names | Target room asset is missing or invalid in Variable Definitions |
| Player gets stuck sliding at the bottom of a slope | `o_trigger_slide` was placed overlapping an `o_block` collision wall |
| Party members desync after sliding | `party_member_interpolate()` was interrupted or followers lacked `s_slide` sprite |
| Infinite room wrap causes visual jitter | Camera was not transposed by the exact same `(dx, dy)` as party members |
| Switch opens gate, but player cannot walk through | `inst_iron_gate` was not found or `collide = false` was called on the wrong instance |

## Next

[Lighting and atmosphere](lighting-and-atmosphere.md): dark rooms, torches, reflections, footsteps and music.
