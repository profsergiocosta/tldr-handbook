# Light World and Dark World

!!! info "Before you begin"
    Complete the game through Chapter 21A, including the open partition and the shortcut in Forgotten Gate. Keep your working bedroom, living room and caves, together with Berto's party data. Complete Chapter 21B’s sanctuary, Chapter 22’s choice-based Grandma and Aster, and Chapter 23’s recruitment and sanctuary camera scenes before continuing. Back up your project and use a test save.

When Grandma asked Kris to buy bread in [Chapter 8](../your-game/leaving-home.md), nobody expected a journey underground. The party has now crossed the caves, opened the Forgotten Gate and found the way back. In this chapter we finish that first adventure: **open a passage to the Starlight Bakery in the Light World**.

The same game supports both worlds. We will observe the change during a real story transition, not by temporarily changing the world of an existing cave.

![The journey from Grandma's house through the caves, the shortcut loop, and the new Light World bakery](../images/bakery/preview/return-route.svg)

**Keep the shortcut.** It still returns to Glowing Caves; the new portal is a separate exit on the eastern side of the gate room. The normal route requires the player to open the partition, so the bakery is a reward for completing the Dark World journey.

!!! tip "Visit the sanctuary before returning home"
    If you are in Forgotten Gate, take the unlocked shortcut to Glowing Caves. If you are already at the crystal, go straight to the central bottom passage. Enter the sanctuary and step onto the carpet to watch Berto’s scene. If you completed and saved that scene in Chapter 23, it correctly does not repeat; the compass and exits still work. Continue north to reveal the compass (Aster’s conversation is optional). Return through the eastern passage, save at the crystal, and take the shortcut back to Forgotten Gate. The portal remains on the lower-right side of Forgotten Gate, exactly where Step 3 places it. There is no new warp, mandatory item or prophecy flag required for this visit.

## Step 1 — Import the new artwork

![The Starlight Bakery: warm walls, a bread display, a counter and a friendly baker](../images/bakery/preview/room_bakery_x3.png)

[Download the new room, portal and Berto's Light World sprites (.zip)](../downloads/light-world-return.zip){ .md-button .md-button--primary }

Import the nine original PNG files. Create the Sprite assets with the names below, **not** the filename including the `_strip4` suffix. Set each origin explicitly after import.

| File | Sprite asset | Frame size | Frames | Origin | FPS |
|---|---|---|---:|---|---:|
| [Bakery wall](../images/bakery/spr_bakery_wall.png) | `spr_bakery_wall` | 320 × 60 | 1 | (0, 0) | 0 |
| [Bakery floor](../images/bakery/spr_bakery_floor.png) | `spr_bakery_floor` | 20 × 20 | 1 | (0, 0) | 0 |
| [Pastry counter](../images/bakery/spr_bakery_counter.png) | `spr_bakery_counter` | 120 × 40 | 1 | (0, 0) | 0 |
| [Baker](../images/bakery/spr_bakery_vendor.png) | `spr_bakery_vendor` | 24 × 40 | 1 | (12, 39) | 0 |
| [Return portal](../images/bakery/spr_dark_return_portal.png) | `spr_dark_return_portal` | 40 × 40 | 1 | (0, 0) | 0 |
| [Berto down](../images/bakery/spr_berto_down_light_strip4.png) | `spr_berto_down_light` | 20 × 40 | 4 | (10, 39) | 4 |
| [Berto up](../images/bakery/spr_berto_up_light_strip4.png) | `spr_berto_up_light` | 20 × 40 | 4 | (10, 39) | 4 |
| [Berto left](../images/bakery/spr_berto_left_light_strip4.png) | `spr_berto_left_light` | 20 × 40 | 4 | (9, 39) | 4 |
| [Berto right](../images/bakery/spr_berto_right_light_strip4.png) | `spr_berto_right_light` | 20 × 40 | 4 | (10, 39) | 4 |

The wall, floor, counter and portal are placed as artwork, not as objects. They do not need masks because separate blocks and triggers handle movement. For `spr_bakery_vendor` set a **Manual, Rectangle** collision mask: left 6, right 17, top 31, bottom 38 (12 × 8 pixels). For the four Berto strips retain the same origins and ground masks as in [Chapter 10](../your-game/berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask); `spr_berto_down_light` uses left 3, right 17, top 31, bottom 38. Keep the existing actor's mask set to `spr_berto_down`.

![Berto in ordinary clothes, four walking frames in each direction](../images/bakery/preview/berto-light-walk.png)

!!! important "Do not replace Berto's Dark World assets"
    Keep the four original strips in the project. Import the four `_light` strips as additional assets. The origin X is 9 for left and 10 for the other directions; the Y origin is 39 in all four. If you accidentally use Top Left, the sprite jumps when the engine swaps it, even if the actor's coordinates stay the same.

## Step 2 — Create the Light World destination first

Create **Room → `room_light_bakery`**, width **320**, height **240**, grid **20 × 20**. In top-to-bottom order create or rename the same four layers from the house: **collisions** (Instance Layer), **Instances** (Instance Layer), **walls** (Asset Layer), **Background** (Background Layer).

![Bakery plan with all placements and masks. The player and the landing marker share (276, 100); the baker stands at (210, 130). The door warp returns home.](../images/bakery/preview/bakery-layout.svg)

### 2A — Artwork and collisions

| Layer | Asset or object | Position | Scale / setting |
|---|---|---|---|
| Background | `spr_bakery_floor` | (0, 0) | Horizontal Tile and Vertical Tile ticked; white colour |
| walls | `spr_bakery_wall` | (0, 0) | 1 × 1 |
| walls | `spr_bakery_counter` | (60, 80) | 1 × 1 |
| collisions | `o_block` (back) | (0, 0) | 16 × 3 |
| collisions | `o_block` (left) | (0, 0) | 1 × 12 |
| collisions | `o_block` (right) | (300, 0) | 1 × 12 |
| collisions | `o_block` (bottom) | (0, 220) | 16 × 1 |
| collisions | `o_block` (counter base) | (60, 100) | 6 × 1 |

The 120 × 40 counter has a solid lower half (120 × 20), so the block starts at y = 100. Do not block the whole floor or place another room-size collision object.

### 2B — Two distinct markers and the world controller

On **Instances**, place the following engine objects. Create the world controller before the player marker, and set the instance Variables as shown.

| Object | Position | Variables |
|---|---|---|
| `o_dev_world` | (0, 0) | `world = WORLD_TYPE.LIGHT` |
| `o_dev_playermarker` | (276, 100) | defaults |
| `o_dev_marker_land` | (276, 100) | `m_id = 0` |

The two markers have different jobs even though they occupy the same point. The player marker creates the party when the room starts; landing marker 0 is the destination of the portal's warp. Type the off-grid X coordinate into the Inspector. The blue bakery door in the wall is centred approximately at x = 276; this position keeps the players' feet clear of the doorway trigger that we add later.

**Test:** run with your existing party in a test slot and use ++tab++ + ++r++ to visit `room_light_bakery`. Kris and Berto appear in ordinary clothes. Try all four directions, open the menu with ++c++ and check that the counter and outer walls prevent walking through them. Do not change the world of the caves just to make this test work.

### 2C — A baker, ready for the later shop chapter

Create **Object → `o_bakery_vendor`**, Sprite = `spr_bakery_vendor`, Parent = `o_ow_npc`. Keep the sprite's feet mask. Add no Create or Step event of its own. Place **one** instance on **Instances** at **(210, 130)**. She stands beside the display case, so the player can reach her from the open floor.

Double-click her instance and paste this **Instance Creation Code**:

```gml
interaction_code = function() {
    if memory_get("house", "got_bread") {
        dialogue_start("* I hope Grandma enjoys the bread!");
        return;
    }

    cutscene_create();
    cutscene_player_canmove(false);
    cutscene_dialogue([
        "* Welcome to the Starlight Bakery!",
        "* You two look like you've had quite a day.",
        "* Here is the bread for Grandma."
    ]);
    cutscene_func(memory_set, ["house", "got_bread", true]);
    cutscene_player_canmove(true);
    cutscene_play();
};
```

The baker gives the bread once through a story flag, not a new inventory item. This lets the story end without requiring Light World transactions. Later, [Shops and vendors](../systems/shops-and-vendors.md) builds a Dark World counterpart of this character in Glowing Caves, using the engine’s Dark Dollar transaction system. In the Light World she remains a friendly NPC; Light World transactions are a separate extension.

**Test:** face the baker and press ++z++. The Light World dialogue box appears. The sprite is one frame, so she is stationary; no new portrait or talking animation is required.

## Step 3 — Add a return portal in Forgotten Gate

Open **`room_dark_gate`**, not the save room. Keep its two existing northern arches, left warp, markers, switch, partition and right-arch shortcut to Glowing Caves. Keep the shortcut instance at **(270, 80)** with its existing `door_draw_offset_y = -20`; it is the north-east stone door to Glowing Caves, not the portal to the bakery. Use the area reserved in Chapter 20, in the **lower-right corner**, for the separate exit to the Light World.

![Forgotten Gate after the new exit: the north-east stone door is the shortcut to Glowing Caves, the lower-right freestanding portal at (250, 150) and its warp at (250, 190) form the exit to the Light World](../images/bakery/preview/gate-portal-plan.svg)

1. Select **walls** and place `spr_dark_return_portal` at **(250, 150)**, scale 1 × 1, Top Left origin. It occupies x = 250–289 and y = 150–189.
2. On **collisions**, add one `o_block` at **(250, 170)**, scale **2 × 1**. This blocks the base of the artwork, not the approaching trigger.
3. On **Instances**, add one `o_trigger_warp` at **(250, 190)**, scale **2 × 1**. This is the 40 × 20 strip directly in front of the portal. Select the instance and set:

    | Variable | Value |
    |---|---|
    | `target_room` | `room_light_bakery` |
    | `target_marker` | `0` |
    | `enter_sound` | leave empty |
    | `exit_sound` | leave empty |
    | `exit_direction` | `DIR.DOWN` |

4. On this new warp instance only, add in **Instance Creation Code**:

    ```gml
    trigger_code = function() {
        music_stop_all();
    };
    ```

    The existing warp executes its inherited trigger code before fading and changing rooms (`objects/o_trigger_warp/Other_10.gml:2-13`), so the cave soundtrack does not carry into the bakery. We leave the bakery quiet for now.

**Why no new custom portal object?** The artwork is an asset, the block gives it a solid base, and the warp already implements the fade, room change and landing marker. The unlocked partition is what prevents access to the portal on the normal route. Do not destroy the portal when the switch has not yet been used: the gate is opened in this same room, and a destroyed instance would not automatically appear when the switch is pressed.

**Test:** from Glowing Caves, follow the cliff → corridor → gate route, or, after unlocking the gate normally, take the shortcut from Glowing Caves. Open the switch if needed. Cross to the eastern side, confirm that the old north-east door still returns to Glowing Caves, then walk up from the south into the new portal. The screen fades to black and the party appears below the bakery door at (276, 100), in the Light World. Neither the switch flag nor the party roster should be reset.

## Step 4 — Let the bakery door return to the house

Do not leave a completed trip in a room with no way out. The blue door in the bakery leads back to Grandma's house (the ordinary street journey is implied). This also allows us to revisit the caves later by using the house's existing front door.

1. In **`room_living_room`**, add one **`o_dev_marker_land`** on **Instances** at **(280, 100)** with **`m_id = 1`**. Keep the original marker 0 at (60, 100) for the bedroom doorway and keep the original player marker unchanged.
2. In **`room_light_bakery`**, add an **`o_trigger_warp`** on **Instances** at **(256, 60)** (scale **2 × 1**), directly below the blue door drawn in the wall.
3. Set this new warp's Variables:

    | Variable | Value |
    |---|---|
    | `target_room` | `room_living_room` |
    | `target_marker` | `1` |
    | `enter_sound` | `snd_dooropen` |
    | `exit_sound` | `snd_doorclose` |
    | `exit_direction` | `DIR.DOWN` |

No separate doorway sprite is needed: it is already part of the new bakery wall. The existing front door in the living room stays interactive and still leads to the Dark World; keep the cumulative [Chapter 16 front-door code](../examples/front-door-ch16.gml). If you built the door before its return branch was added, replace its Instance Creation Code with that file now. It preserves both the Chapter 9 return branch and the Chapter 16 music fades. The first visit still runs the discovery and fall; subsequent visits use a short fade and the same arrival room.

**Test:** walk into the bakery door. Arrive in the living room beside its original front door, with Berto still following, in ordinary clothes. Grandma remembers giving the key. Interact with the front door again: the short return branch opens it without the discovery dialogue or falling sound; the existing landing trigger fades in without replaying the fall. You can revisit the caves and the portal. The bakery is a Light World epilogue. Chapter 31 adds a separate Starlight Cafe in the Dark World, using Dark Dollars and battle equipment; the baker here remains a dialogue NPC.

---

## Step 4B — Finish Grandma's errand

The door to the house already works. Now the story should recognise why the player travelled. Open the **existing** `o_living_grandma` instance in `room_living_room` and its Instance Creation Code from [Chapter 22](npcs-and-dialogue.md#step-2-let-the-player-decide). Keep its `link_id`, choice dialogue and key logic. Inside `interaction_code`, immediately **after** `cutscene_player_canmove(false);` and **before** the `if memory_get("house", "got_key")` branch, insert:

```gml
if memory_get("house", "got_bread") {
    if memory_get("house", "errand_complete") {
        cutscene_dialogue("{link(1)}* Have another slice, both of you.");
    }
    else {
        cutscene_dialogue([
            "{link(1)}* There you are! And you brought a friend.",
            "* Thank you for the bread, dear.",
            "* Sit down. You can tell me about your adventure."
        ]);
        cutscene_dialogue("* (Grandma's errand is complete. You can still explore the caves.)");
        cutscene_func(memory_set, ["house", "errand_complete", true]);
        cutscene_func(function() {
            save_complete();
        });
    }
    cutscene_player_canmove(true);
    cutscene_play();
    return;
}
```

**Complete code:** if you followed an earlier version of the book or are unsure where to insert the branch, replace the entire Grandma Instance Creation Code with [grandma-ch24.gml](../examples/grandma-ch24.gml). It includes the key check, the refusal/acceptance choice, both movement locks and the new bread-completion branch. Do not paste both versions.

This branch runs first because a player who has bread also normally has the key. Grandma confirms the main errand once per active story state. Talking to her again gives the shorter reply. Players who return without speaking to the baker still receive the original reminder and may go back.

`save_complete()` writes the current slot's separate completion record (see `scripts/save/save.gml:244-246`). It does **not** replace the ordinary crystal save or change the startup room. The game intentionally remains explorable after completing the main errand; the cat, treasures and cafe are subsequent discoveries, not a second ending. The sanctuary remains accessible for revisits. Save again at the crystal on a later visit to persist the ordinary memory flags. If you reload an earlier crystal save, you can repeat the errand-completion dialogue; the completion record remains separate. This also keeps Chapters 25–31 available for continued development.

!!! note "An empty save slot is not always a fresh test"
    The regular crystal save restores the room, party and memory flags. The separate completion record is used by the chapter/save selection screens. The save menu's Erase operation calls `save_delete()`, which removes the normal save but not the completion record (`scripts/save/save.gml:202-208`). Choose a genuinely unused test slot or disposable system profile. For a test slot only, the engine provides `save_erase_completion(slot, chapter)` (`scripts/save/save.gml:248-254`); it removes that slot's completion record, not its normal save. Do not erase your real progress. You can inspect `save_is_slot_completed()` in a temporary `show_debug_message` at the end of the completion callback, then remove the message.

**Test:** return home without collecting bread, then return after talking to the baker. The first case gives a reminder, the second confirms the errand. Speak again, check control returns, and confirm the front door uses the short return branch. Save at Glowing Caves, quit and reload. Return to Grandma and verify the shorter reply persists. Also check the separate completion record in your test slot.

## What makes a room a Light World room

Compare the `o_dev_world` instances in the rooms you have built.

| Room | World controller's `world` |
|---|---|
| `room_bedroom` and `room_living_room` | `WORLD_TYPE.LIGHT` |
| `room_dark_arrival`, `room_dark_rest`, `room_dark_gate`, the other caves and `room_sanctuary` | `WORLD_TYPE.DARK` |
| `room_light_bakery` | `WORLD_TYPE.LIGHT` |

When the destination room loads, `o_dev_world` calls `world_switch(world)` in its Create event. That sets `global.world` and calls `convert_leader_equipment()` only if the world actually changes (`scripts/misc/misc.gml:287-293`). The player marker then creates a leader and followers in the Room Start event (`objects/o_dev_playermarker/Other_4.gml:1-4`). This is why you do not need code in the portal to manually change Berto or Kris's sprites.

`world_switch` does **not** remove anyone from the party. The same `global.party_names` is used in the bakery. The rooms' artwork does not change automatically either: you made a new room for the bakery.

## What changes in the Light World

Open the menu and compare the two worlds in the same play-through: immediately before using the portal and immediately after arriving in the bakery.

| Feature | Dark World | Light World |
|---|---|---|
| Berto's clothes | Adventurer outfit | Casual shirt and jeans |
| Pause menu | Full Dark World menu | Smaller Light World menu |
| Stats and equipment | Party battle stats and magical equipment | Leader's Light World stats and equipment |
| Walking base speed | 2 pixels per frame | 3 pixels per frame (`objects/o_actor/Create_0.gml:15`) |
| Dialogue | Dark World frame | Light World frame (`scripts/misc/misc.gml:91-106`) |
| Party roster | Kris and Berto | The same Kris and Berto |

## How the engine picks the Light World sprite

The engine appends `_light` to the state used by the party sprite lookup (`scripts/party_scripts/party_scripts.gml:264-272`). In the default sprite scheme, the normal Berto sprites are `spr_berto_down`, `spr_berto_up`, `spr_berto_left` and `spr_berto_right`. Adding the four `_light` assets is enough for the lookup to find the new clothes.

![World sprite selection: the room sets global.world, Dark uses the normal sprite and Light first tries the light suffix, falling back to the normal sprite if needed](../images/overworld/preview/world-sprite-lookup.svg)

![Berto's Dark World and Light World walking sheets side by side](../images/bakery/preview/berto-world-comparison.png)

If a `_light` asset does not exist, the engine's `asset_get_index_state` falls back to the unstated sprite (`scripts/custom/custom.gml:353`). So a missing Light World sprite is not necessarily a crash: that direction can still display Berto's old outfit. Use the exact names and test every direction.

## Equipment in the Light World

When the world changes, `convert_leader_equipment()` reads the **leader's** Dark World equipment's `lw_counterpart` and populates separate Light World equipment slots (`global.lw_weapon` and `global.lw_armor`). It does not delete the equipped Dark World items. An undefined counterpart does not necessarily clear an already-populated slot.

**Observe first:** if Kris is the leader and has the engine's Wood Blade equipped, the corresponding Light World equipment is Pencil; the Wood Blade constructor already assigns `lw_counterpart = item_w_lw_pencil` (`scripts/items_weapons/items_weapons.gml:66-90`). Compare the Dark World EQUIP menu with the Light World STAT screen after arrival. If you equipped Kris with a different weapon, check the counterpart it defines.

![Two item constructors reference each other through lw_counterpart and dw_counterpart, while the engine uses separate Light World equipment and inventory](../images/overworld/preview/item-counterparts.svg)

### Optional experiment — Berto's staff becomes his sketching pencil

If you use Berto as leader in your own game, give his custom staff a counterpart. This is an extra exercise, **not required for Berto as a follower**.

In the existing `item_w_berto_staff` constructor in `rpg_items`, add only the following line (do not redefine the constructor or its stats):

```gml
lw_counterpart = item_w_berto_pencil;
```

After that constructor and its existing registration, add a new constructor:

```gml
function item_w_berto_pencil() : item_weapon() constructor {
    name = ["Sketching Pencil"];
    desc = ["* Berto's favourite pencil.", "--"];
    stats = { attack: 1 };
    weapon_whitelist = ["berto"];
    dw_counterpart = item_w_berto_staff;
}
item_register(item_w_berto_pencil);
```

These fields take **constructor references**, not strings. Check both new and old names. This example only displays the counterpart in the Light World equipment slot; it does not implement a new pencil-use menu action. On the return to the Dark World, the engine converts entries of `global.lw_items` that have a `dw_counterpart`. The equipped Dark World weapon is already retained in the party data, so do not manually replace it on returning. Use a separate test save with Berto actually leading if you try the experiment.

## Common problems

| Symptom | Likely cause |
|---|---|
| The portal is unreachable | The gate switch is still off or a normal block was placed in the partition gap; complete Chapter 20 |
| Walking into the portal does nothing | Check the new warp position (250, 190), scale 2 × 1 and that the artwork is separate |
| The old shortcut takes me to the bakery | The Chapter 20 door was altered by mistake; restore its destination to Glowing Caves and add a separate warp |
| The party lands at the wrong place | The bakery is missing landing marker 0, or the home return warp does not select marker 1 |
| Berto still wears his cave outfit | The four `_light` sprite assets are missing, misnamed or were imported with `_strip4` in their asset name |
| Berto jumps when changing directions | Check each sprite's exact feet origin in the import table |
| The Dark World menu opens in the bakery | The bakery's `o_dev_world` is missing or not LIGHT |
| The staff does not appear as a pencil | Only the leader's equipment is converted, and a counterpart must be defined |
| The bakery is silent | Intended for this chapter; the exit warp stops the cave music |

!!! success "Checkpoint — Chapter 24"
    In a test save, travel from the house through the complete Dark World route to Forgotten Gate. Unlock the switch, test the original shortcut, visit the sanctuary for the camera scene (unless already recorded) and compass, return via Glowing Caves and the shortcut, and then enter the new portal. Compare the menu, equipment and all four walking directions in the bakery; talk to the baker and return home via the blue door. Verify that Berto remains in the party, Grandma recognises the bread and creates the completion record; the short return to the caves preserves the party and flags. Save and reload to check that the completed errand persists.

    Save at the existing cave crystal when you revisit the Dark World and [save a progress checkpoint](../getting-started/installation.md#saving-your-progress). The steps have been checked against the engine source; the new room and transition still need a real GameMaker play-through.

## Next

The first story arc is complete. Part 5 starts with [How a fight works](../battle-system/overview.md), where we deepen the combat system from the game you have already built. The sanctuary you have already built remains available without changing any exits or save markers.
