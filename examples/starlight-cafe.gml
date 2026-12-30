function shop_starlight_cafe() : shop() constructor {
    // 1. Soundtrack and presentation
    bgm = mus_ex_hip_shop;
    bgm_gain = 0.95;
    
    // 2. Greeting flavor text when entering the shop
    flavor = "* Welcome to the Starlight Cafe! How can I help you today?";
    
    // 3. Items available for purchase
    var item1 = new item_star_candy();
    var item2 = new item_star_cake();
    var item3 = new item_w_starlight_sword();
    
    // Set stock limits (infinity by default)
    item3.shop_in_stock = 1; // Only 1 sword available in stock!
    
    var shop_catalog = [item1, item2, item3];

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

        // --- TALK MENU ---
        new shop_option_talk([
            new __shop_talk_option("About this cafe", [
                "* This cafe was built from fallen stardust long ago.",
                "* Travelers from all over the Dark World rest here."
            ]),
            new __shop_talk_option("The way home", [
                "* The portal beyond Forgotten Gate?",
                "* It leads back to your world. The shortcut makes the return simpler."
            ]),
            new __shop_talk_option("Your friends", [
                "* That adventurer Berto looks determined!",
                "* Make sure he gets plenty of snacks."
            ])
        ], function(context) {
            return "* What would you like to chat about?";
        }),
        
        // --- EXIT ---
        new shop_option_exit("* Safe travels, Lightners! Come back soon.")
    ];
}
