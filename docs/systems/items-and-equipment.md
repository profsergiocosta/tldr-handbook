# Items and equipment

!!! info "Before you begin"
    Keep Berto's `rpg_items` and current inventory. The mushroom cave is accessible; append items rather than replacing the existing weapon, armour and spell.

In tlDR Engine, all items (snacks, key items, swords, defensive ribbons and magic spells) inherit from a single structure: the **`item()` constructor** (`scripts/item/item.gml`). Each kind has its own child to start from: `item_consumable()` for snacks, `item_weapon()` and `item_armor()` for equipment, `item_spell()` for spells. Items can be used from the overworld pause menu, selected during turn-based combat, equipped by specific party members, bought/sold in shops, or discovered inside chests.

If you are new to RPGs, distinguish three things: **inventory** is the bag shared by the party, **equipment** is what a particular character is currently wearing or wielding, and **spells** are abilities assigned to a party member. Picking up a weapon does not equip it; using a healing snack consumes it, whereas a spell is normally reusable subject to its rules.

In the Dark World, open the pause menu with ++c++ / ++ctrl++. Choose ITEMS to use a consumable, EQUIP to change a character's equipment, or POWER to inspect available abilities; use ITEM or MAGIC in battle. The Light World uses a separate item list and menu (see [Light World and Dark World](../overworld/light-and-dark-world.md)).

This chapter covers the item architecture, then a step-by-step tutorial to create consumables, a weapon and a treasure chest. Spells are written differently; they are in [Berto's stats, equipment and spell](../your-game/berto-stats.md#step-4-a-spell).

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

## Tutorial: Your first item & chest in 5 steps

Let's create:
1. A single-target consumable snack that heals 80 HP and triggers unique party dialogue quotes.
2. A party-wide feast item that heals the entire team.
3. A custom weapon for Kris that boosts attack.
4. An overworld treasure chest (`o_ow_chest`) in your room that awards the item when opened.

(Step 0 makes the script, Steps 1 to 4 make the four things, and Step 5 tests them.)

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
        "A sugary, glowing star candy.\nRestores 80 HP.",
        "Heals 80HP",
        "Heals 80HP",
        "A sweet star that restores 80 HP."
    ];
    
    use_type = ITEM_USE.INDIVIDUAL; // Targets one party member
    
    // 3. What happens when used in Overworld or Battle
    use = function(item_index, target_index, caller = -1) {
        // target_index points to the selected character in global.party_names
        var target_name = global.party_names[target_index];
        party_heal(target_name, 80, caller);
        
        // Remove item from inventory upon consumption
        item_delete(item_index);
    };
    
    // 4. Character reaction quotes when fed this item
    reactions = {
        kris: "(It tastes like lemon and stardust.)",
        susie: "Hell yeah, crunchy!",
        ralsei: "It's so sparkly and sweet!",
        noelle: "(Reminds me of holiday lights...)"
    };
    
    // 5. Economy values
    buy_price = 120;
    sell_price = 40;
}
item_register(item_star_candy);
```

---

The item index and target index are different: one selects an inventory slot, the other selects a character in `global.party_names`. Both indices are zero-based. The menu invokes the item's `use` function; `party_heal()` increases HP up to the character's maximum and `item_delete()` consumes that inventory entry. Here the third argument, `caller`, identifies the calling instance for visual feedback.

![Example with item index 0 and target index 1: heal Susie and remove one candy](../images/systems/preview/consumable-target.svg)

The `reactions` field supplies character comments in the Dark World overworld menu. The battle has its own action dialogue; do not assume the exact reactions appear in both contexts.

### Step 2 — Write a team-wide consumable

If an item should heal or affect the entire party simultaneously (like the Top Cake or Spin Cake), set `use_type = ITEM_USE.EVERYONE` and call `party_heal_all()`:

```gml
function item_star_cake() : item_consumable() constructor {
    name = ["StarCake", "Star Cake"];
    desc = [
        "A fluffy cake decorated with star icing.\nRestores 100 HP to everyone.",
        "Heals team 100HP"
    ];
    
    use_type = ITEM_USE.EVERYONE; // Targets whole team
    
    use = function(item_index, target_index, caller = -1) {
        party_heal_all(100, caller);
        item_delete(item_index);
    };
    
    reactions = {
        susie: "Gimme the biggest slice!!",
        ralsei: "Delicious! Thank you, Kris!",
        noelle: "Mmm! It's so warm and fluffy!"
    };
    
    buy_price = 300;
    sell_price = 100;
}
item_register(item_star_cake);
```

---

In this case the target selection is the whole party. The code calls `party_heal_all()` once and deletes only one cake, not one cake per ally.

### Step 3 — Write a custom weapon (`item_weapon`)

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
        susie: "Pfft, too shiny for me.",
        ralsei: "What a radiant blade!",
        noelle: "(It glows so brightly...)"
    };
    
    // Light World counterpart (e.g. transforms into a shiny gel pen)
    lw_counterpart = item_w_lw_pencil;
    
    buy_price = 450;
    sell_price = 150;
}
item_register(item_w_starlight_sword);
```

---

The character has one weapon slot and two armor slots (`weapon`, `armor1`, `armor2`). The EQUIP menu filters allowed weapons using `weapon_whitelist` (armor uses `armor_blacklist`) and applies the new gear's stats after removing the previous gear's stats (`item_deapply` / `item_apply`, `objects/o_ui_menu/Step_0.gml`). A +5 attack weapon is not necessarily a +5 increase relative to the currently equipped weapon.

![Example weapon swap: attack 12 becomes 10 after removing the old +2 bonus and then 15 after applying the new +5 bonus](../images/systems/preview/equipment-swap.svg)

### Step 4 — Place a treasure chest in your room (`o_ow_chest`)

1. Open the existing mushroom cave (`room_dark_glowcave`) in the GameMaker Room Editor.
2. Select the **`Instances`** layer; keep its existing depth.
3. Place a new **`o_ow_chest`** at **(60, 180)**, away from both passages and the Sonso instance. Keep the existing cave objects (including any earlier chest in the meeting cave) unchanged.
4. In the Inspector, open its **Variable Definitions**:
   - Set **`item_inside`** to your struct instantiation:
     ```gml
     new item_star_candy()
     ```
   - An `o_ow_chest` holds one item. For anything else (money, a cutscene), set `open_override` to a function in the Creation Code — it is called instead of the normal opening (`objects/o_ow_chest/Create_0.gml`).

![The mushroom cave plan reserves the lower-left position (60, 180) for the new chest.](../images/battle-system/preview/sonso-cave-plan.svg)

`o_ow_chest` handles everything automatically (`objects/o_ow_chest/`):
- Plays the opening sound (`snd_locker`) and shakes the screen.
- Adds the item to inventory with `item_add()` and shows the pickup text.
- Records the chest as opened (`memory_flick(state_group, id, true)`, with `state_group = "chests_open"`) so it stays open when you come back.

![Chest reward routing: bag, storage, or no space; the default chest records the opened state in every case](../images/systems/preview/chest-inventory-flow.svg)

Test with room in the inventory: `item_add()` sends a consumable to storage if the bag is full. If both are full, the default chest still records itself as opened; a custom chest that guarantees pickup needs its own capacity check before opening. Chest memory survives room visits; save the game to persist it across sessions. If you set `open_override`, it replaces the default interaction, so you are responsible for the opening animation/state, sound and memory as well as the reward.

---

### Step 5 — Test and verify checklist

Run your game (`F5`) and test:

- [ ] Approaching `o_ow_chest` and pressing confirm opens the chest and displays the pickup text.
- [ ] Opening the pause menu (`[C]` / `[CTRL]`) shows `StarCandy` in your **ITEMS** tab.
- [ ] With a character below max HP, using the item heals them (up to max HP), removes it from the bag and displays their custom reaction in the Dark World menu. In battle, choose **ITEM**, select the item and its target, and confirm.
- [ ] Opening the chest a second time shows it remains empty and already opened.
- [ ] In the **EQUIP** menu, Kris can equip `Starlight Sword` and their attack includes the new +5 bonus instead of the previous weapon bonus. (To get the sword without a shop, put `new item_w_starlight_sword()` in a second chest, or hold ++tab++ + ++i++ for Item Select.)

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
    Open the new chest in the mushroom cave, verify the reward in the menu, test healing from a reduced-HP state, equip the new weapon, and check that a second interaction does not grant a duplicate. Save and reload to test inventory persistence.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Shops and vendors](shops-and-vendors.md) sells these items in a shop of your own.
