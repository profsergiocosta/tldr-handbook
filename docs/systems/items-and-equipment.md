# Items and equipment

!!! info "Before you begin"
    Keep Berto's `rpg_items` and current inventory. The cave route from Chapters 15–20, the sanctuary from 21B and the return portal from Chapter 24 are already built. Complete the main-route battle exercises through Chapter 29 before adding these rewards. Append items rather than replacing Berto’s existing weapon, armour and spell.

In tlDR Engine, all items (snacks, key items, swords, defensive ribbons and magic spells) inherit from a single structure: the **`item()` constructor** (`scripts/item/item.gml`). Each kind has its own child to start from: `item_consumable()` for snacks, `item_weapon()` and `item_armor()` for equipment, `item_spell()` for spells. Items can be used from the overworld pause menu, selected during turn-based combat, equipped by specific party members, bought/sold in shops, or discovered inside chests.

If you are new to RPGs, distinguish three things: **inventory** is the bag shared by the party, **equipment** is what a particular character is currently wearing or wielding, and **spells** are abilities assigned to a party member. Picking up a weapon does not equip it; using a healing snack consumes it, whereas a spell is normally reusable subject to its rules.

In the Dark World, open the pause menu with ++c++ / ++ctrl++. Choose ITEMS to use a consumable, EQUIP to change a character's equipment, or POWER to inspect available abilities; use ITEM or MAGIC in battle. The Light World uses a separate item list and menu (see [Light World and Dark World](../overworld/light-and-dark-world.md)).

This chapter covers the item architecture, then a step-by-step tutorial to create consumables, equipment and treasure chests along the existing route. Spells are written differently; they are in [Berto's stats, equipment and spell](../your-game/berto-stats.md#step-4-a-spell).

---

## How items work in the engine

An item is **data**, not a GameMaker instance placed in a room. Each actual item is a struct constructed with `new`. The engine uses `item()` as the base constructor and provides specialized constructors for most item categories. `ITEM_TYPE` also distinguishes inventory destinations: storage is not a separate item class, and equipped gear and spells live on party members.

![The item constructor family, inventory arrays, party gear and spells, and storage destination](../images/systems/preview/item-architecture.svg)

### The 7 Item Types (`ITEM_TYPE`)

| Type | Inventory Tab | Max Capacity | Behavior |
|---|---|---|---|
| **`ITEM_TYPE.CONSUMABLE`** | ITEMS | 12 slots | Single-use items (healing, buffs, TP items). Deleted after use (`item_delete`). |
| **`ITEM_TYPE.WEAPON`** | WEAPONS | 48 slots | Equippable weapons that increase `attack` and weapon elements. |
| **`ITEM_TYPE.ARMOR`** | ARMOR | 48 slots | Equippable defensive accessories that increase `defense` and `magic`. |
| **`ITEM_TYPE.KEY`** | KEY ITEMS | 48 slots | Plot items held separately; the default shop excludes key items from its sale categories. |
| **`ITEM_TYPE.SPELL`** | MAGIC | Bound to Party | Character abilities; battle TP costs are specified by `tp_cost`. Not stored in the shared item arrays. |
| **`ITEM_TYPE.STORAGE`** | STORAGE BOX | 12 slots/page (2 pages by default) | Separate storage array, also receives consumable overflow. |
| **`ITEM_TYPE.LIGHT`** | LIGHT ITEMS | 48 slots | Separate Light World item array; see world conversion rules. |

---

## Tutorial: Treasures along the existing route

No new room is needed. Add three rewards to the caves you already explored, and prepare one accessory for the next chapter's cafe. The equipment can be found or bought during normal play, without the developer console.

![Four original item illustrations and the two-frame treasure chest, enlarged](../images/systems/preview/item-art.png)

[Download the item artwork and chest sprite (.zip)](../downloads/starlight-items.zip){ .md-button .md-button--primary }

| Reward | Effect | Where to obtain it |
|---|---|---|
| [Star Candy](../images/systems/item_star_candy.png) | 40 HP, one ally | Mushroom Cave: chest; cafe: 8 D$ |
| [Star Cake](../images/systems/item_star_cake.png) | 50 HP, everyone | Corridor of Lights: chest; cafe: 16 D$ |
| [Starlight Sword](../images/systems/item_starlight_sword.png) | +5 AT, +2 MAGIC; Kris only | Forgotten Gate: chest beyond the switch |
| [Lumen Charm](../images/systems/item_lumen_charm.png) | +2 DEF, +1 MAGIC; either ally | Starlight Cafe: 20 D$, one available (Chapter 31) |

The four 20 × 20 transparent item illustrations are reference art for your own item UI; the default engine menus show text and their existing category/equipment icons. Only the [chest strip](../images/systems/spr_starlight_chest_strip2.png) needs importing for this exercise. Leave the original engine sprites untouched.

---

### Step 0 — Create your items script

If you already have **`rpg_items`** from [Berto's stats, equipment and spell](../your-game/berto-stats.md), open that script and append the new constructors. Otherwise, create a Script named `rpg_items` in the Asset Browser and clear its default template. Do not delete existing item or spell constructors.

![A constructor is defined, registered, instantiated with new, and added to inventory](../images/systems/preview/item-lifecycle.svg)

`item_register()` adds engine asset tags used for item discovery. It does not put anything in the player's inventory. To give an actual item, instantiate its constructor with `new` and pass the resulting struct to `item_add()` (or put it in a chest). GameMaker provides the constructor and struct syntax; the item types, registration and inventory functions are tlDR Engine conventions.

---

### Step 1 — Write a consumable healing item

Add your consumable item constructor to `rpg_items`:

```gml
function item_star_candy() : item_consumable() constructor {
    // 1. Display name: [Short Name, Long Name]
    name = ["StarCandy", "Star Candy"];

    // 2. Descriptions: [Overworld menu, Battle submenu, Action summary, Shop preview]
    desc = [
        "A sugary, glowing star candy.\nRestores 40 HP.",
        "Heals 40HP",
        "Heals 40HP",
        "A sweet star that restores 40 HP."
    ];

    use_type = ITEM_USE.INDIVIDUAL; // Targets one party member

    // 3. What happens when used in Overworld or Battle
    use = function(item_index, target_index, caller = -1) {
        // target_index points to the selected character in global.party_names
        var target_name = global.party_names[target_index];
        party_heal(target_name, 40, caller);

        // Remove item from inventory upon consumption
        item_delete(item_index);
    };

    // 4. Character reaction quotes when fed this item
    reactions = {
        kris: "(It tastes like lemon and stardust.)",
        berto: "It tastes like a tiny star!"
    };

    // 5. Economy values
    buy_price = 8;
    sell_price = 3;
}
item_register(item_star_candy);
```

---

The item index and target index are different: one selects an inventory slot, the other selects a character in `global.party_names`. Both indices are zero-based. The menu invokes the item's `use` function; `party_heal()` increases HP up to the character's maximum and `item_delete()` consumes that inventory entry. Here the third argument, `caller`, identifies the calling instance for visual feedback.

![Example with item index 0 and target index 1: heal Berto and remove one candy](../images/systems/preview/consumable-target.svg)

The `reactions` field supplies character comments in the Dark World overworld menu. The battle has its own action dialogue; do not assume the exact reactions appear in both contexts.

### Step 2 — Write a team-wide consumable

If an item should heal or affect the entire party simultaneously, set `use_type = ITEM_USE.EVERYONE` and call `party_heal_all()`:

```gml
function item_star_cake() : item_consumable() constructor {
    name = ["StarCake", "Star Cake"];
    desc = [
        "A fluffy cake decorated with star icing.\nRestores 50 HP to everyone.",
        "Heals team 50HP"
    ];

    use_type = ITEM_USE.EVERYONE; // Targets whole team

    use = function(item_index, target_index, caller = -1) {
        party_heal_all(50, caller);
        item_delete(item_index);
    };

    reactions = {
        kris: "(A little too sweet.)",
        berto: "I saved you a slice!"
    };

    buy_price = 16;
    sell_price = 5;
}
item_register(item_star_cake);
```

---

In this case the target selection is the whole party. The code calls `party_heal_all()` once and deletes only one cake, not one cake per ally.

### Step 3 — Write a custom weapon and armor

Weapons inherit from `item_weapon()` (`scripts/items_weapons/items_weapons.gml`). They provide stat boosts, weapon icons, and character whitelists.

`item_register(...)` after each constructor tags the item for the engine; every item the engine ships ends with it (`scripts/items_consumables/items_consumables.gml`), so do the same.

```gml
function item_w_starlight_sword() : item_weapon() constructor {
    name = ["Starlight Sword"];
    desc = [
        "A shimmering blade forged from fallen star fragments.\nAttack +5, Magic +2.",
        "--"
    ];

    // Who is allowed to equip this weapon
    weapon_whitelist = ["kris"];

    // Stat modifiers added to the character's base stats
    stats = {
        attack: 5,
        magic: 2,
        defense: 0
    };

    // Menu icon and UI status effect text
    icon = spr_ui_menu_icon_sword;
    effect = {
        text: "Star Power",
        sprite: spr_ui_menu_icon_up
    };

    // Character comments when inspecting this weapon in the EQUIP menu
    reactions = {
        kris: "Feels perfectly balanced.",
        berto: "I will stick with my staff."
    };

    // Dark World treasure; keep the existing Light World equipment.
    lw_counterpart = undefined;

    buy_price = 28; // Reference value; not sold in the cafe
    sell_price = 7;
}
item_register(item_w_starlight_sword);
```

---

The character has one weapon slot and two armor slots (`weapon`, `armor1`, `armor2`). The EQUIP menu filters allowed weapons using `weapon_whitelist` (armor uses `armor_blacklist`) and applies the new gear's stats after removing the previous gear's stats (`item_deapply` / `item_apply`, `objects/o_ui_menu/Step_0.gml`). A +5 attack weapon is not necessarily a +5 increase relative to the currently equipped weapon.

![Example weapon swap: attack 12 becomes 10 after removing the old +2 bonus and then 15 after applying the new +5 bonus](../images/systems/preview/equipment-swap.svg)

**Add an accessory, too.** Armor is allowed for everyone unless their name appears in its blacklist. Append this constructor to the same script. The charm stays in the Dark World inventory unless you explicitly implement a Light World counterpart.

```gml
function item_a_lumen_charm() : item_armor() constructor {
    name = ["Lumen Charm"];
    desc = ["A little crystal on a golden chain.\nDefense +2, Magic +1.",
            "--", "Defensive charm", "Defense +2, Magic +1."];
    stats = { attack: 0, defense: 2, magic: 1 };
    armor_blacklist = [];
    reactions = {
        kris: "(Warm to the touch.)",
        berto: "Now I feel a little braver!"
    };
    buy_price = 20;
    sell_price = 7;
}
item_register(item_a_lumen_charm);
```

[Complete GML for the four items](../examples/starlight-items.gml) — append these constructors to your existing `rpg_items`; do not replace the earlier Berto items. Build before placing any chest.

### Step 4 — Import the chest and place three rewards

**4A — Make the chest once.**

1. Create a new Sprite named **`spr_starlight_chest`**. Import `spr_starlight_chest_strip2.png` from the zip. Import as a horizontal strip (total PNG size 40 × 20, 2 frames), not one wide frame. Use the two 20 × 20 frames in left-to-right order (closed → open), **0 FPS**, **Bottom Centre (10, 20)**. If needed, set the origin coordinates manually.
2. Set **Collision Mask → Manual → Rectangle**: left 0, right 19, top 8, bottom 19, matching the base chest's footprint.
3. Create an Object **`o_starlight_chest`** with Sprite `spr_starlight_chest` and Parent **`o_ow_chest`**. Leave the parent's events intact. The inherited instance variable `item_inside` defines each chest's contents. Use the same child object in every room.

**4B — Place one instance per reward.** Open each existing room and select **Instances**. Set scale 1 × 1. Use the positions below (the origin is at the chest's bottom edge, not its upper-left corner). Open each instance's Variables and enter the corresponding expression for `item_inside` — not a quoted string.

| Existing room | Position | `item_inside` |
|---|---|---|
| `room_dark_glowcave` | (60, 180) | `new item_star_candy()` |
| `room_dark_crossing` | (250, 180) | `new item_star_cake()` |
| `room_dark_gate` | (220, 200) | `new item_w_starlight_sword()` |

![The Mushroom Cave: the candy chest is at (60, 180), away from the enemies and save crystal](../images/battle-system/preview/sonso-cave-plan.svg)

The candy is accessible before facing Sonso. The cake is beyond the falling-mote lane. The sword is on the eastern side of Forgotten Gate, away from the shortcut and return portal. The player must cross the gate partition before reaching it on the normal route.

![Corridor of Lights: cake chest on the safe side of the hazard lane](../images/systems/preview/crossing-loot.svg)

![Forgotten Gate: sword chest beyond the partition, clear of the return portal](../images/systems/preview/gate-loot.svg)

If you already placed the candy chest in the previous version of this chapter, reuse that instance: change its object to `o_starlight_chest` and verify its contents. Do not add a second one on top of it. For testing rewards already opened in an earlier save, use a fresh test save rather than resetting the whole game’s memory.

If you placed the optional Light Candy chest in `room_dark_meeting` in Chapter 15, upgrade that **existing instance** to `o_starlight_chest` as well. Keep its original position, scale, instance ID and `item_inside = new item_lightcandy()`; verify the expression after changing the object. Do not delete and recreate it, or add a new chest on top of it: the saved opened flag is tied to the original instance ID. If your GameMaker editor cannot change its object while preserving the ID, use the alternative below. Do not add this fourth chest if you skipped it. Each chest is a separate instance; do not duplicate a room or change the existing warps.

`o_ow_chest` automatically plays a sound, changes to frame 1, calls `item_add()`, displays the pickup text and records the opened state in memory. The parent uses the instance ID to distinguish chests. Saving persists that state across sessions.

![Default chest reward routing: bag, storage, or no space](../images/systems/preview/chest-inventory-flow.svg)

!!! warning "A full bag and storage"
    If neither the bag nor storage has capacity, the default chest still opens and records its opened state. The course uses a protected chest so a full inventory does not permanently consume any of these rewards (including the optional earlier chest once protected). **Add** **Other → User Event 0** to `o_starlight_chest` and paste the guard below. The inherited event still handles normal opening and memory.

```gml
if image_index == 0 && is_struct(item_inside) {
    var kind = item_get_type(item_inside);
    var full = item_get_count(kind) >= item_get_maxcount(kind);
    if kind == ITEM_TYPE.CONSUMABLE && full {
        full = item_get_count(ITEM_TYPE.STORAGE) >= item_get_maxcount(ITEM_TYPE.STORAGE);
    }
    if full {
        dialogue_start("* No room for this treasure.");
        exit;
    }
}
event_inherited();
```

??? tip "Alternative: protect the original chest without replacing its instance"
    If your editor cannot change its object while preserving its ID, leave the Chapter 15 chest as `o_ow_chest`. Open that instance's **Instance Creation Code** and add the following. Keep its `item_inside` variable and any unrelated setup unchanged.

    ```gml
    open_override = function() {
        var kind = item_get_type(item_inside);
        var full = item_get_count(kind) >= item_get_maxcount(kind);
        if kind == ITEM_TYPE.CONSUMABLE && full {
            full = item_get_count(ITEM_TYPE.STORAGE) >= item_get_maxcount(ITEM_TYPE.STORAGE);
        }
        if full {
            dialogue_start("* No room for this treasure.");
            return;
        }
        // Let the normal chest event open it and record its existing ID.
        open_override = undefined;
        event_user(0);
    };
    ```

    This assumes the original `item_inside = new item_lightcandy()` expression is set. The parent calls this optional function instead of its opening logic; when there is room we clear the override **before** calling User Event 0 again, so there is no recursive override. When full, we leave it installed for the next attempt. The unchanged parent handles the sprite, sound, item and memory. Test in Step 4C with a fresh file; an already opened chest in an old save should remain open and give no second reward.

### 4C — Prepare and test a full inventory

Use a separate, genuinely unused test slot, not your normal play-through. Start
through the chapter menu, then use Room Select to visit the DARK room containing
the unopened chest. For a quick test, use the [debug console](../reference/console.md)
to give yourself items:

1. Hold ++tab++ + ++i++ to open **Item Select**. Release the keys, search for the
   constructor you want (for example `item_star_candy`), then hold ++shift++ and
   press ++enter++ repeatedly. Holding Shift keeps the picker open; each
   confirmation grants one item. Press ++esc++ when done.
2. For a bag-capacity test, grant **12** consumables if the bag is empty. Additional
   consumables go to storage. Grant **24** more to fill the default two storage
   pages. If testing a weapon or armor reward, fill the corresponding unequipped
   inventory to **48** occupied slots (use `item_w_starlight_sword` or
   `item_a_ambercard` for test copies). Equipped gear does not count toward those
   inventory slots.
3. Check the actual contents. The console message alone is not proof of an
   addition; it can still print a success message when space runs out. If you
   need exact counts for a test, temporarily add these diagnostic lines to the
   target room's **Room Creation Code**, then re-enter it using Room Select:

    ```gml
    show_debug_message("Bag: " + string(item_get_count(ITEM_TYPE.CONSUMABLE)));
    show_debug_message("Storage: " + string(item_get_count(ITEM_TYPE.STORAGE)));
    show_debug_message("Weapons: " + string(item_get_count(ITEM_TYPE.WEAPON)));
    show_debug_message("Armor: " + string(item_get_count(ITEM_TYPE.ARMOR)));
    ```

    Read the GameMaker Output panel. Remove the temporary diagnostic code before
    exporting or committing your working game.
4. With both bag and storage full, interact with the unopened candy chest.
   It must display the no-room message and remain closed. Use or toss one
   candy from ITEMS (TOSS also works if everyone is at full HP), interact again and confirm that the chest opens and
   supplies exactly one reward. Repeat for the cake chest and, if present, the optional Light Candy chest (either protected variant). For the weapon chest, repeat in a separate test
   session with 48 unequipped weapons. It must stay closed; repeat with a fresh
   test session containing 47 or fewer weapons to verify it opens. Swapping two
   weapons does not free an inventory slot.
5. Quit without saving the debug inventory, or use a separate saved test slot
   if checking persistence. Restart from your real play-through for Step 5.

The guard leaves inherited memory and reward logic intact. For the shop's
consumable overflow and full-armor tests, reuse this same preparation method
in a separate test session in Chapter 31.

### Step 5 — Test along the route

Run the game (F5), preferably from a save made **before opening any of the new chests**. Revisit the rooms through their normal doors. Keep the full-inventory test and console battles separate from this play-through.

- [ ] In Mushroom Cave, open the candy chest and confirm exactly one Star Candy is added. Save at its nearby crystal **after** collecting it, if you want a repeatable test checkpoint. This saves the candy and the opened chest, but also restores HP.
- [ ] To test overworld healing, take controlled damage (for example, touch a falling mote in the Corridor of Lights and step off the lane; it damages both allies). Do not touch another save crystal before using the candy. Open ITEMS, choose an injured character and check that HP rises by up to 40, capped at maximum HP, and that one candy is removed.
- [ ] For the separate battle test, reload the checkpoint made **after** collecting the candy but before using it. If your checkpoint was made before opening the chest, reopen it first. Alternatively, grant one test Star Candy via Item Select. In a disposable session, start a Lumo battle using Encounter Select in Glowing Caves (see [Chapter 25](../battle-system/overview.md)); defend and deliberately take a hit without letting the party fall. On the next command round choose ITEM, select Star Candy and an injured ally, finish selecting the party's actions and verify healing and removal of one copy. Quit without saving practice rewards or debug inventory. Resume the real story checkpoint; the consumed candy does not reappear in the same game state.
- [ ] Cross the Corridor of Lights and if either ally is at full HP, let a mote hit the SOUL once. Step off the lane, open the cake chest and use Star Cake from ITEMS. Check that both injured allies heal by up to 50 HP, capped at their maximum, and one cake is removed.
- [ ] Open the partition in Forgotten Gate and find the sword. Equip it on Kris (Berto cannot use it); verify the stats after swapping.
- [ ] Leave and re-enter each room in the story play-through. Open chests remain open and cannot give a second reward.
- [ ] Save and reload. The inventory, equipment and opened chests are preserved.
- [ ] Once Chapter 31 is complete, buy and equip the Lumen Charm on Kris or Berto. Check +2 defense and +1 magic relative to empty armor slots.

---

## Giving and managing items via script

You can grant items directly in cutscenes, dialogue scripts, or battle rewards. `item_add()` returns pickup-message text, not a boolean success flag. The default call already redirects a full consumable bag to storage. If both destinations are full, it returns a no-space message without adding an item. The count below counts occupied item slots rather than the array length; weapons, armor and storage may contain empty slots:

```gml
// Add an item to the player's inventory
item_add(new item_star_candy());

// Check if player has inventory space for a consumable
if item_get_count(ITEM_TYPE.CONSUMABLE) < item_get_maxcount(ITEM_TYPE.CONSUMABLE) {
    item_add(new item_star_candy());
} else {
    if item_get_count(ITEM_TYPE.STORAGE) < item_get_maxcount(ITEM_TYPE.STORAGE) {
        item_add(new item_star_candy(), ITEM_TYPE.STORAGE);
    } else {
        dialogue_start("* There is no room for the candy.");
    }
}

// Check if party possesses a specific key item
if item_inventory_contains(item_key_cell_phone) {
    // Trigger special dialogue
}
```

---

## Magic spells

Spells are items too, but they inherit from `item_spell()` and their `use` function receives the caster's name instead of an inventory slot. Spells are stored in the character's `spells` array, not granted as ordinary consumables with `item_add()`. Their availability and TP cost are handled by the engine's spell/battle system. A worked damage spell, Berto's *Zap*, is in [Berto's stats, equipment and spell](../your-game/berto-stats.md#step-4-a-spell).

---

## Common problems

| Symptom | Cause |
|---|---|
| Chest opens but no item is received | `item_inside` was written as a string instead of an expression (`new item_star_candy()`) |
| Consumable is used but never disappears from inventory | Missing `item_delete(item_index)` inside the item's `use` function |
| The item does not show up where the engine lists items (for example Item Select, ++tab++ + ++i++) | `item_register(...)` is missing after the constructor; Item Select lists only registered items (`objects/o_dev_itemselect/Create_0.gml:23`) |
| Character cannot equip a weapon | Character name is missing from `weapon_whitelist` array |
| Weapon stats do not apply to attack/defense | Misspelled stats struct fields (e.g. `att` instead of `attack`) |
| Chest resets to closed every time you enter the room | Chest ID memory was overwritten or not saved properly |


!!! success "Checkpoint — Chapter 30"
    Find all three treasures on the existing cave route, test both healing items, equip the sword and verify that each chest can only be collected once. Save and reload to test inventory persistence.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Shops and vendors](shops-and-vendors.md) makes the two consumables and Lumen Charm available in a shop of your own.
