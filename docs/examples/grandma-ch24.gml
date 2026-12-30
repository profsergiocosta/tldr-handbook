// room_living_room, o_living_grandma: Instance Creation Code
link_id = 1;

interaction_code = function() {
    // A — Start the conversation.
    cutscene_create();
    cutscene_player_canmove(false);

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
