# Items and equipment

In tlDR Engine, all items (snacks, key items, swords, defensive ribbons and magic spells) inherit from a single structure: the **`item()` constructor** (`scripts/item/item.gml`). Each kind has its own child to start from: `item_consumable()` for snacks, `item_weapon()` and `item_armor()` for equipment, `item_spell()` for spells. Items can be used from the overworld pause menu, selected during turn-based combat, equipped by specific party members, bought/sold in shops, or discovered inside chests.

This chapter covers the item architecture, then a step-by-step tutorial to create consumables, a weapon and a treasure chest. Spells are written differently; they are in [Berto's stats, equipment and spell](../your-game/berto-stats.md#step-4-a-spell).

---

## How items work in the engine

Every item is an instance of a struct inheriting from `item()`:

```mermaid
graph TD
    A["item() base struct"] --> B["Consumables (ITEM_TYPE.CONSUMABLE)"]
    A --> C["Weapons (ITEM_TYPE.WEAPON)"]
    A --> D["Armors (ITEM_TYPE.ARMOR)"]
    A --> E["Key Items (ITEM_TYPE.KEY)"]
    A --> F["Spells (ITEM_TYPE.SPELL)"]
    A --> G["Storage (ITEM_TYPE.STORAGE)"]
    A --> H["Light World (ITEM_TYPE.LIGHT)"]
```

### The 7 Item Types (`ITEM_TYPE`)

| Type | Inventory Tab | Max Capacity | Behavior |
|---|---|---|---|
| **`ITEM_TYPE.CONSUMABLE`** | ITEMS | 12 slots | Single-use items (healing, buffs, TP items). Deleted after use (`item_delete`). |
| **`ITEM_TYPE.WEAPON`** | WEAPONS | 48 slots | Equippable weapons that increase `attack` and weapon elements. |
| **`ITEM_TYPE.ARMOR`** | ARMOR | 48 slots | Equippable defensive accessories that increase `defense` and `magic`. |
| **`ITEM_TYPE.KEY`** | KEY ITEMS | 48 slots | Plot items that cannot be dropped or sold to vendors. |
| **`ITEM_TYPE.SPELL`** | MAGIC | Bound to Party | Spells that consume TP (`tp_cost`) in battle or out-of-battle. |
| **`ITEM_TYPE.STORAGE`** | STORAGE BOX | 12 slots/page | Items stored in dimensional boxes or Castle Town chests. |
| **`ITEM_TYPE.LIGHT`** | LIGHT ITEMS | 48 slots | Items held while in the Light World. |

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

### Step 4 — Place a treasure chest in your room (`o_ow_chest`)

1. Open your room in the GameMaker Room Editor.
2. Select the **`Instances`** layer (depth `300`).
3. Drag an instance of **`o_ow_chest`** onto the floor.
4. In the Inspector, open its **Variable Definitions**:
   - Set **`item_inside`** to your struct instantiation:
     ```gml
     new item_star_candy()
     ```
   - An `o_ow_chest` holds one item. For anything else (money, a cutscene), set `open_override` to a function in the Creation Code — it is called instead of the normal opening (`objects/o_ow_chest/Create_0.gml`).

`o_ow_chest` handles everything automatically (`objects/o_ow_chest/`):
- Plays the opening sound (`snd_locker`) and shakes the screen.
- Adds the item to inventory with `item_add()` and shows the pickup text.
- Records the chest as opened (`memory_flick(state_group, id, true)`, with `state_group = "chests_open"`) so it stays open when you come back.

Test with room in the inventory: `item_add()` sends a consumable to storage if the bag is full. If both are full, the default chest still records itself as opened; a custom chest that guarantees pickup needs its own capacity check before opening.

---

### Step 5 — Test and verify checklist

Run your game (`F5`) and test:

- [ ] Approaching `o_ow_chest` and pressing confirm opens the chest and displays the pickup text.
- [ ] Opening the pause menu (`[C]` / `[CTRL]`) shows `StarCandy` in your **ITEMS** tab.
- [ ] Using the item heals the selected character's HP and displays their custom reaction quote. In battle, choose **ITEM**, select the item and its target, and confirm.
- [ ] Opening the chest a second time shows it remains empty and already opened.
- [ ] In the **EQUIP** menu, Kris can equip `Starlight Sword` and their attack stat increases by +5. (To get the sword without a shop, put `new item_w_starlight_sword()` in a second chest, or hold ++tab++ + ++i++ for Item Select.)

---

## Giving and managing items via script

You can grant items directly in cutscenes, dialogue scripts, or battle rewards. `item_add()` returns pickup-message text, not a boolean success flag. The default call already redirects a full consumable bag to storage:

```gml
// Add an item to the player's inventory
item_add(new item_star_candy());

// Check if player has inventory space for a consumable
if item_get_count(ITEM_TYPE.CONSUMABLE) < item_get_maxcount(ITEM_TYPE.CONSUMABLE) {
    item_add(new item_star_candy());
} else {
    // Inventory full — send to storage or show dialogue
    item_add(new item_star_candy(), ITEM_TYPE.STORAGE);
}

// Check if party possesses a specific key item
if item_inventory_contains(item_key_cell_phone) {
    // Trigger special dialogue
}
```

---

## Magic spells

Spells are items too, but they inherit from `item_spell()` and their `use` function receives the caster's name instead of an inventory slot. A worked damage spell, Berto's *Zap*, is in [Berto's stats, equipment and spell](../your-game/berto-stats.md#step-4-a-spell).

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

## Next

[Shops and vendors](shops-and-vendors.md) sells these items in a shop of your own.
