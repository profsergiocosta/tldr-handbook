# Shops and vendors

!!! info "Before you begin"
    The custom items from Chapter 30 compile. Return to Glowing Caves (`room_dark_rest`) with the lighting from Chapter 21A and the sanctuary passage from 21B. Keep its existing passages, save crystal, pool and shortcut. Use a separate return marker for the shop.

A shop is a place where players exchange their in-game money (Dark Dollars, D$) for items. Selling exchanges owned items back for money; talking does not normally change money or inventory. A shopkeeper can also be a character who reveals information about the world.

Before programming a store, distinguish **catalog** (what the store offers), **stock** (how many are left), **inventory** (what the party owns) and **money** (the balance in the active save). Buying an accessory puts it in the armor inventory; the player still needs to equip it, as in [Items and equipment](items-and-equipment.md).

tlDR Engine implements two distinct shopping systems:
1. **Full Dedicated Shop Rooms** (`shop_start()`) — transitions to the dedicated shop screen (`o_shop`) with an animated shopkeeper, buy/sell menus, conversation topics, and contextual dialogue reactions.
2. **Overworld Shops / Vending Machines** (`shop_ow_start()`) — opens the same shop menu controller as an overlay in the current room, without a room transition. Configure the options to make it a simple vending machine if desired.

This chapter covers the shop architecture, followed by a step-by-step tutorial to create a custom vendor and vending machine.

---

## How the shop system works

A shop is defined as a struct inheriting from **`shop()`** (`scripts/shops/shops.gml`). The shop data is independent of the NPC or room used to open it. Both entry points eventually create an `o_shop` instance, which delegates each menu's input and drawing to the selected option.

![One shop definition can open a full room or an overlay; both use o_shop and its buy, sell, talk and exit options](../images/systems/preview/shop-entry-points.svg)

GameMaker provides the room transitions, instances and structs. The catalog, stock, option constructors and return-marker convention are implemented by the tlDR Engine.

### The 4 Standard Shop Options

| Option Constructor | Purpose |
|---|---|
| **`new shop_option_buy(items, callback)`** | Catalog of items for sale, with dynamic dialogue reactions when purchasing, lacking funds, or when inventory is full. |
| **`new shop_option_sell([sell_options], [callback], [refuse_items])`** | Default categories: consumables, unequipped weapons, unequipped armor and storage. The callback supplies contextual dialogue. |
| **`new shop_option_talk(topics, callback)`** | A submenu of lore topics and conversations that develop the shopkeeper's personality. |
| **`new shop_option_exit(leave_text)`** | Closes the shop and returns the player to the overworld. |

---

## Tutorial: Your first shop in 5 steps

Let's build a custom vendor — the **Starlight Cafe** — in Glowing Caves, as a Dark World counterpart to the friendly baker from Chapter 24. The engine's built-in shops work with Dark Dollars and the Dark World inventories; the bakery remains a dialogue NPC in the Light World. Meet **Mira**, a lantern moth who runs the cave cafe. Her teal apron, gold antennae and warm shelves use the established cave palette. The Light World baker remains a different NPC. Sell the two snacks for 8 and 16 D$, and stock one Lumen Charm for 20 D$. The Starlight Sword remains an exploration reward, not an item sold here. These prices fit the small early battle rewards (Lumo, the patrol and Sonso carry 5, 5 and 12 D$ respectively before battle bonuses). Players who skip fights may need to earn more or sell spare items. This balance
assumes the chapter starts with **0 D$**, as configured in [Chapter 7](../your-game/how-the-game-starts.md#step-2-register-your-chapter).
Existing saves retain the balance they already had. The engine's optional Light
Candy from Chapter 15 has a much higher resale price (100 D$); if you kept that
practice chest, treat it as an optional bonus rather than a representative
battle reward.

---

### Step 0 — Import Mira and create your shop script { #step-0-create-your-shop-script }

![Mira's original full shop scene and small overworld sprite](../images/systems/preview/starlight-cafe-art.png)

[Download Mira and the Starlight Cafe sprites (.zip)](../downloads/starlight-cafe.zip){ .md-button .md-button--primary }

| File | Sprite asset | Frame size | Frames | Origin | FPS |
|---|---|---|---:|---|---:|
| [spr_starlight_vendor.png](../images/systems/spr_starlight_vendor.png) | `spr_starlight_vendor` | 24 × 40 | 1 | (12, 39) | 0 |
| [spr_starlight_shop_strip2.png](../images/systems/spr_starlight_shop_strip2.png) | `spr_starlight_shop` | 320 × 120 | 2 | (160, 120) | 0 |

Import the shop scene as two horizontal frames (640 × 120 total). Only Mira's mouth changes; the counter and backdrop remain fixed. Give the overworld sprite a manual rectangle mask left 6, right 17, top 31, bottom 38. The shop scene has no gameplay collision.

Create **Object → `o_starlight_shopkeep`**, Sprite `spr_starlight_shop`, Parent `o_shop_shopkeep`. Do not override Create: the parent sets `link_id = 0` and `talking = false`. Add only **Step**:

```gml
image_speed = 0;
if talking
    image_index = (image_index + 0.25) mod image_number;
else
    image_index = 0;
```

The upper half of the full shop screen is 320 × 120 game pixels; the GUI menus begin below it. The sprite's bottom-centre origin and shop position (160, 120) anchor its scene at (0, 0). This object is created by the engine when opening the store; never place it in the cave.

**Create the script:**

1. In the GameMaker **Asset Browser**, right-click `scripts` → **Create** → **Script**.
2. Name it **`rpg_shops`**. It uses the items from [Items and equipment](items-and-equipment.md), so make those first. Delete only the new script’s default template. Steps 1–3 are consecutive fragments of **one constructor**: paste them in order without closing the constructor early, then compile after Step 3.

---

### Step 1 — Define the shop struct (`shop()`)

In `rpg_shops`, define your shop struct:

```gml
function shop_starlight_cafe() : shop() constructor {
    // 1. Soundtrack and presentation
    bgm = mus_caves;
    bgm_gain = 0.55;
    shopkeeper = o_starlight_shopkeep;
    shopkeeper_x = 160;
    shopkeeper_y = 120;
    flavor_prefix = "{link(0, true, `o_shop_shopkeep`)}";
    
    // 2. Greeting flavor text when entering the shop
    flavor = "* Welcome to the Starlight Cafe! How can I help you today?";
    
    // 3. Items available for purchase
    var item1 = new item_star_candy();
    var item2 = new item_star_cake();
    var item3 = new item_a_lumen_charm();
    
    // Set stock limits (infinity by default)
    item3.shop_in_stock = 1; // One Lumen Charm available!
    
    var shop_catalog = [item1, item2, item3];
```

---

`shop_catalog` contains example structs describing the available items, not items the party already owns. Buying reconstructs a fresh item from its constructor.

Stock for a limited item is read from `shop_in_stock` the first time and then tracked in the active save's `SHOP_DATA` by **shop constructor name and item constructor name** (`shop_get_in_stock`, `shop_data_item_eval`). Leaving and returning does not reset it; save the game to persist stock between sessions. Two vendors using the same shop constructor share that stock, even if each calls `new shop_starlight_cafe()`.

### Step 2 — Configure contextual buy and sell dialogue

Shopkeepers react dynamically to the player's actions via `SHOP_TALK_CONTEXT` enum values:

```gml
    options = [
        // --- BUY MENU ---
        new shop_option_buy(shop_catalog, function(context) {
            switch context {
                case SHOP_TALK_CONTEXT.IDLE:
                    return "* What catches your eye?";
                case SHOP_TALK_CONTEXT.BOUGHT:
                    return "* Thank you! A wonderful choice.";
                case SHOP_TALK_CONTEXT.BOUGHT_STORAGE:
                    return "* Your pockets were full, so I sent it to your STORAGE.";
                case SHOP_TALK_CONTEXT.NOT_ENOUGH:
                    return "* Oh dear... you don't have enough Dark Dollars for that.";
                case SHOP_TALK_CONTEXT.NO_SPACE:
                    return "* You can't carry any more of that item!";
                case SHOP_TALK_CONTEXT.CANCELED:
                    return "* Changed your mind?";
            }
        }),
        
        // --- SELL MENU ---
        new shop_option_sell(, function(context) {
            switch context {
                case SHOP_TALK_CONTEXT.IDLE:
                    return "* Got something rare to trade in?";
                case SHOP_TALK_CONTEXT.SOLD:
                    return "* Pleasure doing business with you!";
                case SHOP_TALK_CONTEXT.NO_ITEMS:
                    return "* You don't have anything to sell.";
                case SHOP_TALK_CONTEXT.SELL_CONSUMABLE:
                    return "* Which snack would you like to sell?";
                case SHOP_TALK_CONTEXT.SELL_WEAPON:
                    return "* Which weapon would you like to sell?";
                case SHOP_TALK_CONTEXT.SELL_ARMOR:
                    return "* Which armor would you like to sell?";
                case SHOP_TALK_CONTEXT.REFUSE:
                    return "* I cannot buy that item.";
                case SHOP_TALK_CONTEXT.CANCELED:
                    return "* Keeping your gear? Smart.";
            }
        }),
```

---

The comma immediately after `shop_option_sell(` is intentional: it leaves the first parameter (the array of sell categories) at its default, so the function you supply occupies the second parameter, `_talk_gen`. Passing the callback as the first argument would replace the categories with a function. You can pass an explicit array instead if you need custom sale categories.

For a consumable, the engine checks the price and routes a successful purchase to the bag or storage. The returned context controls the vendor's response:

![The purchase decision branches on money and available consumable bag or storage space, then updates money and stock on success](../images/systems/preview/shop-buy-flow.svg)

For example, with 25 D$ and room in the armor inventory, buying the 20 D$ charm leaves 5 D$, adds one charm to the armor inventory and reduces the available stock to zero. Selling it unequipped for 7 D$ leaves 12 D$; the sale removes the item but does not replenish the store's catalog.

![Illustrative balance, equipment inventory and shop stock before buying the charm, after buying, and after selling it](../images/systems/preview/shop-transaction.svg)

!!! warning "Check equipment capacity before testing purchases"
    The diagram describes the consumable branch. In the engine revision used by this book, the separate non-consumable branch in `scripts/shop_options/shop_options.gml` can report `NO_SPACE` but still attempt `item_add()`, decrement stock and subtract money when its count check fails. Step 2B below shows the minimal correction to apply in your local game before testing.

### Step 2B — Make equipment purchases safe

The pinned engine revision has a missing block in its non-consumable purchase branch. Make this one local engine fix before proceeding, and commit it separately in your game project if possible. It affects every store using that shared purchase option, so test the original consumable path too.

Open **Scripts → `shop_options`** and locate `shop_option_buy`. Find the non-consumable branch immediately after the consumable bag/storage handling. Replace only that final `else` block (the one containing `item_add(_item)`, not `item_add(_item, ITEM_TYPE.CONSUMABLE)`) with:

```gml
else {
    if item_get_count(item_type) + 1 > item_get_maxcount(item_type) {
        talk_context = SHOP_TALK_CONTEXT.NO_SPACE;
    }
    else {
        var _item = {};
        with (_item) script_execute(__sc);
        item_add(_item);
        shop_data_item_eval(o_shop.shop_data, items[selection]);
        global.save.MONEY -= item_get_buy_price(items[selection]);
        audio_play(snd_locker);
    }
}
```

No-space now leaves the money and stock unchanged. Do not move or replace the surrounding confirmation, price check, or consumable branches. If an updated engine already guards all three transaction operations inside its success block, do not patch it twice. This is a correction in the student's engine copy, not a change to the upstream repository. Full behavior still needs a runtime test in GameMaker.

### Step 3 — Add conversational talk topics

The `shop_option_talk` constructor takes an array of `__shop_talk_option(title, dialogue_text)` structs:

```gml
        // --- TALK MENU ---
        new shop_option_talk([
            new __shop_talk_option("About this cafe", [
                "{link(0, true, `o_shop_shopkeep`)}* This cafe was built from fallen stardust long ago.",
                "* Travelers from all over the Dark World rest here."
            ]),
            new __shop_talk_option("The way home", [
                "{link(0, true, `o_shop_shopkeep`)}* The portal beyond Forgotten Gate?",
                "* It leads back to your world. The shortcut makes the return simpler."
            ]),
            new __shop_talk_option("Your friends", [
                "{link(0, true, `o_shop_shopkeep`)}* That adventurer Berto looks determined!",
                "* Make sure he gets plenty of snacks."
            ])
        ], function(context) {
            return "* What would you like to chat about?";
        }),
        
        // --- EXIT ---
        new shop_option_exit("{link(0, true, `o_shop_shopkeep`)}* Safe travels, Lightners! Come back soon.")
    ];
}
```

---

!!! tip "The complete constructor"
    [Open the complete shop GML](../examples/starlight-cafe.gml) if you prefer to compare your assembled Steps 1–3 with a single file. Copy just this constructor into `rpg_shops`, after creating the three catalog items. Leave other shop constructors intact. Save and build before placing the vendor.

### Step 4 — Build the overworld storefront (`shop_start`)

Now let's place a shopkeeper NPC or stall in your overworld room that opens the shop:

1. Create a new Object named `o_starlight_vendor`, with Parent `o_ow_npc` and Sprite `spr_starlight_vendor` (from Step 0). Do not modify the parent.
2. In **`room_dark_rest`**, place the vendor on **Instances** at **(200, 120)**. Turn off grid snapping or enter the coordinates directly. Do not move the save crystal at (160, 120), the pool or the shortcut door.
3. In its **Instance Creation Code**, write:

```gml
// Instance Creation Code of the shop NPC
return_marker = 3; // ID of the o_dev_marker_land where Kris spawns upon exiting

interaction_code = function() {
    // Launch full shop room
    shop_start(new shop_starlight_cafe(), room, return_marker);
};
```

Place an **`o_dev_marker_land`** in `room_dark_rest` on **Instances** at **(200, 150)**, below the vendor. Set its **`m_id = 3`** (match `return_marker` in the code). Keep markers 0 and 1 for cave travel, and keep the existing marker 2 at (160, 180) and the central bottom sanctuary passage from Chapter 21B. It is a landing location, not an NPC or an exit trigger.

![Glowing Caves shop plan with the existing room objects and the new vendor and marker 3.](../images/systems/preview/rest-shop-plan.svg)

![The full store moves to room_shop and uses the original room and marker ID to return; the overlay never changes rooms](../images/systems/preview/shop-return-marker.svg)

The full shop always opens the engine's `room_shop`. The exit option uses the stored return room and marker ID; it faces the leader down by default unless you pass a different `return_direction` to `shop_start()`.

---

### Overworld Vending Machines (`shop_ow_start`) — optional experiment { #overworld-vending-machines-shop_ow_start }

For quick purchases (like soda machines or bake sale stands) where the player shouldn't leave the current overworld room, use this optional experiment in a **test copy** of the existing game. It is not needed for the full cafe.

1. Open **`room_dark_rest`**. Select the **Instances** layer, find the existing engine object **`o_ex_ow_vending_machine`** and drag one instance to **(90, 130)**, scale **1 × 1**. Turn off grid snap or enter the coordinates directly. The machine's sprite is 30 × 44, with its origin at (15, 44); its base occupies x = 75–104, above the pool at (40, 160). Keep the save crystal, Mira, lighting, both normal warps, shortcut and their markers untouched.
2. Double-click the placed machine and open **Creation Code**. Replace only this instance's code, not the engine object's Create event.
3. Paste this code to reuse the cafe's Buy option but show a plain Exit with no portrait or Talk options. No new room or landing marker is needed.

```gml
// Instance Creation Code of a vending machine (o_ex_ow_vending_machine)
interaction_code = function() {
    var quick_shop = new shop_starlight_cafe();
    quick_shop.bgm = undefined;        // Don't interrupt room music
    quick_shop.shopkeeper = undefined; // No shopkeeper portrait
    quick_shop.flavor_prefix = "";    // No linked portrait on the overlay
    quick_shop.flavor = "* Choose a snack.";
    quick_shop.options = [
        quick_shop.options[0],        // reuse the cafe's BUY option
        new shop_option_exit("* Come back soon.")
    ];
    
    // Open the shop menu without changing rooms
    shop_ow_start(quick_shop);
};
```

This example deliberately uses the same catalog and stock as the cafe and removes the portrait-linked Talk and Exit dialogue. For independent stock, use your own shop constructor instead of `shop_starlight_cafe()`.

**Test:** on a disposable save, approach the machine from below and interact. The BUY and EXIT options appear over the cave, with no new room, no portrait and no music change. Buy a snack, check your money, then exit. The leader should be standing at the same position, able to move, with the original save point and paths unchanged. On EXIT the overlay destroys `o_shop`, rather than using a room warp. Delete only the temporary vending-machine instance (and discard its test save) after the exercise. Keep Mira's full shop in the game.

---

### Step 5 — Test and verify checklist

Run your game (`F5`). Use two disposable test sessions with **unopened shop
stock**, and keep your actual play-through separate. A genuinely unused slot
has neither an ordinary save nor a completion record. In each session, start
through our chapter's menu, then use Room Select to visit Glowing Caves
(`room_dark_rest`). Use Party Select to add Berto if necessary.

**A — Money and consumable capacity**

1. On a new file without any battle rewards, open the shop with **0 D$** and try
   buying Star Candy. Expect `NOT_ENOUGH`, no item added, and no balance change.
   This uses the starting-money override from Chapter 7.
2. Exit the shop. Use Item Select (++tab++ + ++i++) to grant one
   `item_lightcandy` in the overworld, then reopen the shop and sell it for
   100 D$. This funds the remaining **test** actions without adding debug
   money to the story. Note the balance before each purchase.
3. Exit again and fill the bag to 12 consumables using
   [Chapter 30's inventory test instructions](items-and-equipment.md#4c-prepare-and-test-a-full-inventory).
   Leave at least one storage slot free, reopen the cafe, and buy Star Candy
   for 8 D$. Confirm the `BOUGHT_STORAGE` message, 8 D$ deducted and one
   additional item in storage.
4. Exit, fill the rest of storage (24 slots in total with the default two
   pages), and reopen. Try to buy another Star Candy while still having at
   least 8 D$. Expect `NO_SPACE`, unchanged money and no additional item.
   Sell a Star Candy from the bag to verify that it removes the item and
   credits 3 D$. Quit without saving the debug inventory.

**B — Armor capacity and limited stock (test the failure first)**

1. Start another genuinely unused test session. As above, sell a test Light
   Candy to obtain at least 20 D$. Verify that the charm has **not** been
   purchased. Exit the shop and grant Amber Cards with Item Select until the
   unequipped armor inventory contains 48 items. Do not equip the test copies.
2. Reopen the cafe, record the money and try to buy Lumen Charm. Expect
   `NO_SPACE`: the inventory remains full, the balance is unchanged and
   the charm remains in stock. This tests the corrected non-consumable branch
   from Step 2B, **before** the one available charm can be bought.
3. Sell one Amber Card to free a slot. Record the new balance, then buy Lumen
   Charm. Check that one charm was added, exactly 20 D$ was deducted and its
   entry shows SOLD OUT. Exit and reopen the shop: it should remain sold out.
4. To test equipping and selling the charm, first sell another spare Amber
   Card if necessary to leave room for unequipping. Exit the shop, equip the
   charm and compare defense and magic with the stats of the slot's previous
   armor (an empty slot gives the full +2 DEF and +1 MAGIC bonus). Unequip the
   charm into a free inventory slot before selling it. A sale does not
   replenish its stock. Discard this test session afterward.

**C — Presentation and return path (either session)**

- [ ] Interacting with the shopkeeper transitions cleanly to the shop screen with the existing original `mus_caves` at a softer gain.
- [ ] Mira’s mouth moves only while the linked greeting, small-talk or conversation is typing. The backdrop fills the upper pane and the menu stays unobstructed.
- [ ] The **BUY** menu displays Star Candy (8 D$), Star Cake (16 D$) and Lumen Charm (20 D$). The sword does not appear in the catalog.
- [ ] The **SELL** menu lists the categories. The TALK menu displays the three topics and renders the formatted dialogue.
- [ ] Selecting **EXIT** returns the party to marker 3 at (200, 150) in Glowing Caves, not the cave entrance or the player marker.

When testing persistence, save the stock and balance only in a dedicated test
slot at the crystal, reload that slot and reopen the cafe. Finish the story
play-through with normal rewards and without debug items.

---

## Animated shopkeeper portraits (`o_shop_shopkeep`)

The base object `o_shop_shopkeep` is deliberately small: its Create event only sets `link_id = 0` and `talking = false`. The text typer turns `talking` on while linked text is typing, and **your** object decides what to draw with it. You already created Mira in Step 0. The following is the general recipe for replacing the artwork or making another original shopkeeper. The engine’s example uses the same parent.

1. Draw a shopkeeper sprite whose frames are the **mouth animation** (frame 0 = mouth closed).
2. Create an object, set its **Sprite** to it and its **Parent** to **`o_shop_shopkeep`**.
3. Add a **Step** event that animates only while talking:
   ```gml
   image_speed = 0; // Step drives the animation, not automatic sprite playback
   if talking
       image_index = (image_index + 0.25) mod image_number;
   else
       image_index = 0;
   ```
4. In your shop struct, assign the object and **link the text to it**, as the example shop does:
   ```gml
   shopkeeper    = o_my_custom_shopkeep;
   shopkeeper_x  = 160;
   shopkeeper_y  = 120;
   flavor_prefix = "{link(0, true, `o_shop_shopkeep`)}";
   ```

![The text link activates the shopkeeper’s talking flag; the child Step chooses animated frames or the closed-mouth frame](../images/systems/preview/shopkeeper-animation.svg)

The `flavor_prefix` link is used for the greeting and small-talk sidebar. For other dialogue, explicitly include the appropriate link tag if you want the portrait to animate. Without an appropriate link the text typer will not animate that portrait.

---

## Common problems

| Symptom | Cause |
|---|---|
| Exiting the shop puts Kris on the room's `o_dev_playermarker`, not at the counter | Missing `o_dev_marker_land` with matching `m_id` in the return room |
| Shop items show cost 0 | `buy_price` was omitted or set to 0 in the item struct definition |
| Shop crashes on talk option | Check that each topic is a `__shop_talk_option` with a string or array answer and that the menu has a dialogue callback |
| Vending machine changes rooms | Used `shop_start()` rather than `shop_ow_start()` |
| SELL crashes or does not list categories | The callback was provided as the first parameter rather than the second of `shop_option_sell` |
| Stock remains sold out after reopening | Intended: stock is stored by constructor names in the active save |
| Portrait cycles even when silent | Set `image_speed = 0` when manually controlling `image_index` |


!!! success "Checkpoint — Chapter 31"
    Buy and sell a test item, check the balance and stock, Talk and Exit; verify the vendor returns the party to its designated marker. If you tried the optional overlay, test it separately and remove the temporary instance. Use the complete play-through checklist below.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Final play-through — test the entire project

This checklist tests the full game through Chapter 31, including the sanctuary you built and upgraded in Chapters 21B–23. Use a genuinely unused test slot (neither a regular save nor a completion record), not Room Select, for this final acceptance test. A successful build is only the start of validation. Follow the normal route and record the actual GameMaker IDE/runtime version, whether each test passed, and the commit of your project. Do not mark a test passed merely because the corresponding chapter exists.

| Checkpoint | Action | Expected result |
|---|---|---|
| House (4–9, 22) | Start a new file, refuse then accept Grandma's errand, leave | Door is locked until accepted; fall scene plays once; new Dark World balance is 0 D$ |
| Meeting (10–14, 23) | Enter Meeting Cave, watch the scene | Berto joins once; no duplicate NPC; four walking directions |
| First battle (15, 25) | Use Check, Wave, Hum, SPARE; test FIGHT on a separate slot | Mood text, target hint, MERCY and Berto's own battle poses |
| Save (16–17) | Save at Glowing Caves; reload, lose a practice battle and CONTINUE | Correct cave and party; no demo select room |
| Cliff and corridor (18–19) | Climb both ways, pass patrol, enter and exit dodge lane | Legal climb markers, independent enemy flag, hazards stop |
| Gate (20) | Try locked shortcut, open switch, take both shortcut directions | Gate remains open; shortcut arrives at the destination's player marker: Glowing Caves (50, 100), Forgotten Gate (60, 100). Numbered warps still use landing-marker IDs |
| Atmosphere (21A) | Walk around the pool then leave its area | Static and moving light, reflection and restored ambience |
| Sanctuary (21B–23) | From Glowing Caves, enter the sanctuary, talk to Aster, trigger Berto’s scene and the altar; return via the eastern passage and the shortcut | Foreground and collisions work; both camera sequences restore control; Aster remembers; the scene does not repeat; normal route still works |
| Bakery (24) | Cross the portal, talk to baker, go home, speak to Grandma | Light World sprites, errand confirmed once, separate completion record; short return to the caves |
| Sonso (26–29) | Re-enter Mushroom Cave after resolving Lumo; test all moods | Single cat, all three arena sizes, stones, curved claws, clean consecutive rounds; two Ignores give 100% MERCY |
| Rewards (30) | Open the three chests; test full inventory separately | Items obtained once; full chest remains closed |
| Cafe (31) | Buy, sell, talk, exit; test full armor before buying the limited charm in a separate session | Portrait, accurate stock/balance and marker 3 |

Finishing Grandma’s errand does not remove any cave access: after returning home, use the front door to revisit Sonso, collect outstanding rewards and visit the shop or sanctuary. If you need money for the cafe, fight Lumo, its patrol and Sonso before buying, or sell spare items. Do not rely on the debug encounter picker to fund the real story.

Finally save at a crystal, quit, reload, revisit Grandma to confirm the shorter reply, then [export from the selected platform](../your-game/game-over-and-export.md#step-8-making-the-executable) and verify the executable with a clean test save. The source checker and MkDocs build cannot replace these runtime tests.

## Next

Play the complete game from an unused save slot and export an updated build using [Game over and exporting](../your-game/game-over-and-export.md#step-8-making-the-executable). You have already combined many skills in the sanctuary. Keep this working game as a reference while creating a new, original game of your own.
