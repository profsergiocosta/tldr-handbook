# Reference: the debug console

The console is not a text prompt. **Hold ++tab++**, then keep holding it and **hold a letter** until the bar under the command name fills (`scripts/console/console.gml`). [GameMaker in twenty minutes](../getting-started/gamemaker-basics.md#the-debug-console) walks through it step by step.

| Hold with ++tab++ | Command | What it does |
|---|---|---|
| ++h++ | Help | Shows every command on screen |
| ++r++ | Room Select | Jump to any room in the project |
| ++e++ | Encounter Select | Start any encounter immediately |
| ++p++ | Party Select | Choose who is in your party |
| ++i++ | Item Select | Give yourself any item |
| ++w++ | End an Encounter | Leave the current battle |
| ++t++ | Max out TP | Fill the TP bar |
| ++m++ | Toggle Mute BGM | Mute the music |
| ++l++ | Switch Language | Cycle the language |
| ++d++ | Wipe Save Files | **Erase all save data**; for disposable test saves only. To start again safely, use an [empty slot](../your-game/how-the-game-starts.md#starting-a-new-game-without-losing-saves). |
| ++n++ | Open Intro Sequence | Play the intro |

In the Room, Encounter, Item and Intro pickers, ++up++ / ++down++ move, ++left++ / ++right++ switch between the categories at the top, typing a letter starts a search, ++enter++ confirms and ++esc++ cancels (`objects/o_dev_selector/Step_0.gml:23-104` and `:157`). **Party Select** is a different screen: ++left++ / ++right++ move between the characters (`objects/o_dev_partyselect/Step_0.gml:3-6`), ++enter++ adds or removes one, and ++esc++ closes it.

## Things to know

- **Item Select can grant several copies without closing.** Hold ++shift++ while pressing ++enter++ on the selected item; each confirmation adds one copy. Release Shift and press ++esc++ when finished (`objects/o_dev_itemselect/Create_0.gml:4-14`). A consumable overflows into storage if the bag is full. Check the actual inventory, not just the console message: the picker may report an addition even if both destinations are full. Use this only in disposable tests.
- **Triggers do not fire while you hold ++tab++.** The console sets `global.console = true`, and the leader's `_checkmove()` fails while it is up ([Rooms and collision](../overworld/rooms-and-collision.md#3-the-player-must-be-in-control)).
- **Encounter Select only lists what is in its list.** A new encounter must be added to `item_list` in `o_dev_encselect`'s Create event ([Building Sonso](../battle-system/your-first-enemy.md#step-4-register-the-encounter-in-the-console-picker)).
- **Party Select lists every registered party member**, three at a time; a fifth character is reached with the right arrow ([Making Berto a party member](../your-game/berto-party-member.md#step-4-test-add-berto-to-the-party)).
- **Use a fresh save slot** after changing a party member, because a save keeps the old values ([Berto's stats, equipment and spell](../your-game/berto-stats.md)).
- **Open Intro Sequence** lists every object tagged `TLDR_Intro` ([How the game starts](../your-game/how-the-game-starts.md#step-4-a-title-card-of-your-own)).
- **The console is on in every build** unless you change it: `o_world` sets `global.console_enabled = true` (`objects/o_world/Create_0.gml:31`). [Game over, and exporting the game, Step 6](../your-game/game-over-and-export.md#step-6-the-console-only-while-you-build) keeps it for **Run** and turns it off in an exported game.
