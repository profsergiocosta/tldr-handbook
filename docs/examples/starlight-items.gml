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
