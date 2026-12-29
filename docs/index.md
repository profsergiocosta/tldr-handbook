# The tlDR Engine Handbook

Welcome to a practical guide to building a game with the **[tlDR Engine](https://github.com/tweenko/tldr-engine)** — an independent, 1:1 DELTARUNE engine written in GameMaker. This book is not a feature list: it is a set of walkthroughs that each end with something **running on your screen**, followed by a reference you can come back to when you forget a field name.

Part of the **[LambdaGeo](https://lambdageo.github.io/ebooks/)** collection of open textbooks.

!!! warning "A work in progress, built with the help of AI"
    This book is being built with the help of **artificial intelligence**: Claude, an AI assistant made by Anthropic, reads the engine's source code and helps write the tutorials, because a complete step-by-step tutorial for the tlDR Engine does not exist yet. The engine has its own [official documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0); this book is a slower, more detailed path for people who have never used GameMaker. I review the chapters and follow them in GameMaker, but the book is unfinished and may contain mistakes: when something matters, check the line of engine code it cites. Corrections are genuinely welcome. There is more about how it is written [below](#who-is-writing-this-and-why).

---

## 📋 About this book

| | |
|---|---|
| **Who it is for** | Anyone who wants to build a DELTARUNE-style game — including people who have never opened GameMaker. Where the book assumes GameMaker or GML knowledge, it says so |
| **Prerequisites** | GameMaker installed; no prior DELTARUNE-style battle experience assumed |
| **Structure** | 32 chapters in 6 parts, two appendices and 13 reference pages |
| **Status** | Work in progress — written as I learn, and still moving |
| **Engine version** | Source and example checks reviewed in December 2026 against [`0ae53448`](https://github.com/tweenko/tldr-engine/commit/0ae53448e0f09920233bf82e57302202f22726d4). The IDE version recorded in the project is `2026.1.0.27`. Static checks are not a substitute for running every chapter in GameMaker. |
| **Licence** | Text under CC BY 4.0. The engine itself is MIT, © tweenko |

If you have never played DELTARUNE or Undertale, the first chapter, **[What kind of game is this](getting-started/what-kind-of-game.md)**, explains the genre before any GameMaker.

!!! tip "Two ways to read this book"
    **To build a game:** read Part 1, then follow [Part 5](#part-5-your-own-game) from its first chapter to its last. It builds one game in the order the player meets it, including a character of your own, Berto, at the point he joins the story, and links back to Parts 2 to 4 wherever a piece is explained there.

    **To learn by topic:** read Parts 1 to 4 in order. Each part ends with something running on your screen. For a character of your own, read the four Berto chapters of Part 5: his sprites, making him a party member, his battle sprites, and his stats. Part 6 and the Reference are for when you need them.

---

## 🙋 Who is writing this, and why

I am not a game developer. I have never shipped a game, and until recently I had never opened GameMaker.

I wanted to make something in the world of DELTARUNE, so I went looking for a way in, found the tlDR Engine, and started taking notes as I worked out how it fits together. This book is those notes, cleaned up, for anyone who wants to do the same.

That matters for two reasons, and you should know both before you rely on anything here.

**The first is that I ask beginner questions.** Why does my accent not show up? Where exactly does this code go? Why does my trigger do nothing? Those are not interesting questions to someone who already knows the engine, which is precisely why they are rarely written down — and why every one of them cost me an afternoon. They are answered here.

**The second is that I cannot trust my instincts**, because I have none yet. So I check everything. Every claim in this book was traced back to a specific line of engine source, which is why you keep seeing references like `objects/o_enc/Step_0.gml:336`. When something surprised me, I went and read the code instead of guessing — and several times the guess would have been wrong.

The book is built with **Claude**, an AI assistant made by Anthropic. Claude reads the engine's source code, traces each claim to the line that supports it, and drafts the chapters and the example drawings. I decide what the book should cover, follow the steps in GameMaker, and bring back every step that did not work or did not make sense, and the chapter is rewritten until it does. Reading the code is the part an AI does well and a beginner cannot; trying the steps as someone who does not know GameMaker yet is the part I can do. Mistakes that survive are still possible, which is why every claim points to the code you can check.

!!! warning "This book is under construction"
    Chapters are written as I learn, in the order I needed them. Some parts are thorough because I got stuck there for days; others are thin because I have not needed them yet. Things will move, get rewritten, and occasionally be wrong.

    If you find an error, or a step that did not work when you followed it, please [open an issue](https://github.com/profsergiocosta/tldr-handbook/issues) — a correction from someone who actually hit the problem is worth more than anything I could write from the outside. Contributions of whole chapters are very welcome too.

---

## 🙏 Thanks to the tlDR Engine

None of this would be worth writing about if the engine were not so carefully built. Coming from software engineering rather than game development, what struck me most was how much of the design is genuinely *good architecture*, not just working code:

* **Enemies and encounters are structs with sensible defaults.** You inherit from `enemy()` or `enc_set()` and override only what you care about. A working enemy is fifteen lines.
* **The object hierarchy does real work.** Your attack inherits from `o_turn` and gets its timing for free; `o_enc_box` inherits from `o_enc_box_solid`, which is why dropping an extra wall into the arena simply works, with no extra system.
* **Hooks are inert until you use them.** Every `ev_*` field sits at `-1` doing nothing until you assign a function. No callbacks to register, no interfaces to implement.
* **Localization is a layer, not a sprinkle.** Text and font choices resolve through `loc()` and a JSON map, so a whole game can change language without touching a line of GML.
* **Examples are separated from the engine.** Everything demonstrative is prefixed `ex_`, leaving your own scripts clean and engine updates easy to pull.
* **There is real tooling.** The in-game console — hold ++tab++ plus a letter to pick an encounter, jump to a room or change the party — turns a twenty-minute test cycle into a five-second one. Someone thought hard about the experience of *building* with this, not just playing it.

Congratulations and thank you to **tweenko** and everyone who contributed to the [tlDR Engine](https://github.com/tweenko/tldr-engine). Its **[official documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0)** is the first place to look, and the engine's [Discord](https://discord.gg/x3t8JTyC2p) is where to ask. This book does not replace either: it is a more detailed walkthrough for people who do not know GameMaker yet, written by reading the engine's code with the help of Claude. It is only an attempt to lower the first step for the next person who arrives the way I did.

---

## 🎯 Structure

### 📘 Part 1 — Getting Started

What this kind of game is, getting the project running, and the GameMaker you need before the first room.

* **[What kind of game is this](getting-started/what-kind-of-game.md)** — the two worlds, fights as conversations, MERCY and ACTs, and bullet colours as rules
* **[Installation](getting-started/installation.md)** — requirements, first run, and updating the engine
* **[GameMaker in twenty minutes](getting-started/gamemaker-basics.md)** — the editor, scripts and objects, events, Parent, Variable Definitions versus Instance Creation Code, structs, and the debug console
* **[Fonts and accents](getting-started/fonts-and-accents.md)** — why `á` renders as nothing, and the steps that fix it for your dialogue

### 📙 Part 2 — The Overworld

The rooms the player walks through and the things they talk to.

* **[Your first room](overworld/your-first-room.md)** — layers, walls, painting tiles, a sign, an NPC with memory, a glowing prophecy mural, triggers and a doorway
* **[NPCs and dialogue](overworld/npcs-and-dialogue.md)** — how interaction works, the dialogue markup you need first, and props of your own
* **[Cutscenes and camera](overworld/cutscenes.md)** — the event queue, moving characters, a first scripted scene, and camera choreography
* **[Light World and Dark World](overworld/light-and-dark-world.md)** — what makes a room a Light World room, what changes there, `_light` sprites, and items that change with the world

### 📗 Part 3 — The Battle System

The heart of the engine, built up to a complete, playable enemy.

* **[How a fight works](battle-system/overview.md)** — the objects behind a battle and the real order of events
* **[Your first enemy](battle-system/your-first-enemy.md)** — seven steps from an empty file to a cat with moods and ACTs
* **[The enemy's attack](battle-system/the-enemys-attack.md)** — his own turn object, a bullet pattern per mood, polish, and putting him in a room
* **[The arena](battle-system/the-arena.md)** — making the box, the background and the enemy count part of the performance
* **[Advanced patterns](battle-system/advanced-patterns.md)** — custom bullets, animated paths, support enemies, scaling difficulty, and recruits

### 🎒 Part 4 — Items and Shops

* **[Items and equipment](systems/items-and-equipment.md)** — consumables, weapons and treasure chests
* **[Shops and vendors](systems/shops-and-vendors.md)** — shop rooms, shopkeeper reactions, talk topics, and vending machines

### 🎮 Part 5 — Your Own Game

Replacing the engine's demo with a game that is yours from the moment it starts. This part builds **one game, step by step**, in the order the player meets it. Each chapter says what to do now and links back to the earlier chapter that explains it, so nothing is explained twice. The game starts with Kris in a bedroom; a character of your own, Berto, is built right after the fall to the Dark World, just before he joins the party.

Every example drawing and song in the book, from Berto to the save crystal, is also in one file, one folder per chapter: [`all-example-files.zip`](downloads/all-example-files.zip).

**Before you start Part 5:** you can follow it directly after Part 1. Create the resources when the steps tell you to; if you studied Parts 2–4, reuse your existing `rpg_items`, `rpg_enc_enemies` and `rpg_enc_sets` scripts rather than replacing their contents. Keep a Git checkpoint after each successful build. Part 5's downloadable artwork includes **46 distinct sprite assets (81 frames)**, including the optional protagonist fall/landing strips and Berto's portraits, icons and battle poses; through the first fight it includes 44 assets and 76 frames. The numbers count real-size PNGs once, not previews, reused assets or the engine's built-in sprites.

Useful checkpoints: [start a new file](your-game/how-the-game-starts.md#starting-a-new-game-without-losing-saves), [check sprite origins](your-game/berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask), [test the two-door cave](your-game/the-first-fight.md#step-1-the-third-cave-and-the-way-in), [use ACTs](your-game/the-first-fight.md#step-7-the-acts-and-one-with-berto), [save and load](your-game/save-and-music.md#step-4-saving-and-coming-back), [export](your-game/game-over-and-export.md#step-8-making-the-executable).

* **[How the game starts](your-game/how-the-game-starts.md)** — what happens when you press Run, the chapter select, intro, save select and naming already in the engine, your own chapter and title card, and the version trap in `game_info`
* **[The bedroom](your-game/the-bedroom.md)** — the first room of the game, in the Light World: a bed, a desk that remembers, a door, an opening line, and waking up alone
* **[Drawing the bedroom](your-game/drawing-the-bedroom.md)** — drawing the bed, desk, door, wall and floor in GameMaker's sprite editor, and swapping them in for the coloured squares without changing any code
* **[Leaving home](your-game/leaving-home.md)** — the bedroom door becomes a two-way exit to the living room, Grandma talks with a moving mouth and gives a key, and the front door remembers it
* **[The fall to the Dark World](your-game/the-fall.md)** — the front door opens onto nothing, the screen goes black, and the character drops into the first Dark World room, in Dark World clothes
* **[A new character: Berto's sprites](your-game/berto-sprites.md)** — sizes, origin, the feet-sized collision mask, the naming scheme, and an example Berto to import, checked in the first Dark World room
* **[Making Berto a party member](your-game/berto-party-member.md)** — the actor object, the `party_m` constructor, registering with `party_m_initialize`, a face portrait and a voice
* **[Berto joins the party](your-game/berto-joins.md)** — the arch opens onto a second cave, Berto stands there until you talk to him, joins with a tune, and follows the character through every door
* **[Berto's battle sprites](your-game/berto-battle-sprites.md)** — the `battle_sprites` struct, an example set, and his menu icons
* **[Berto's stats, equipment and spell](your-game/berto-stats.md)** — description, power stats, a weapon, armour and a spell
* **[The first fight](your-game/the-first-fight.md)** — the cave mouth opens onto a mushroom cave, a shy enemy on the map starts a fight, Berto hums along in an ACT that needs him, and the enemy stays beaten
* **[A save point and music of your own](your-game/save-and-music.md)** — the tunnel opens onto a quiet cave with a save crystal that heals and saves, what the save file keeps and how loading it brings the party back, and songs of your own for the house, the caves and the fight
* **[Game over, and exporting the game](your-game/game-over-and-export.md)** — what the game over screen does and what CONTINUE loads, a save crystal before the fight, losing on purpose to test it, a line from Berto, a song and a small fix, then the console off, the game's name, version and icon, and a native Windows or Ubuntu build to give to friends

### 🧭 Part 6 — More of the World (optional)

Continue **Beyond the Door** from the save crystal built in Part 5. Each chapter opens a new connected cave with downloadable sprites, a scaled Room Editor plan and exact placement tables. Work through them in order; the existing rooms and party are reused.

* **[Climbing and traversal](overworld/climbing.md)** — open a second tunnel in Glowing Caves, and climb the Crystal Cliff
* **[Hazards, chases, and dodging](overworld/hazards-and-chases.md)** — a second mushroom patrols the Corridor of Lights, where falling crystals turn exploration into real-time dodging
* **[Shortcut doors and mechanisms](overworld/shortcuts-and-triggers.md)** — unlock the Forgotten Gate and open a two-way shortcut to the save crystal
* **[Lighting and atmosphere](overworld/lighting-and-atmosphere.md)** — the Luminous Sanctuary: torches, a mobile light, water reflections, footsteps and an altar

### 📎 Appendices

* **[More about fonts](appendix/fonts.md)** — the battle bubble and menu fonts, and two checking tools
* **[A quick course in pixel art](appendix/pixel-art.md)** — sizes, a small palette, outline and shading, walking and battle sprites, tiles that repeat, simple animation, and free tools

### 📕 Reference

Tables to come back to: **[Rooms and collision](overworld/rooms-and-collision.md)**, **[Tiles and tilesets](overworld/tiles-and-tilesets.md)**, **[the console](reference/console.md)**, **[dialogue markup](reference/dialogue-markup.md)**, **[cutscene functions](reference/cutscene-functions.md)**, **[`enemy()`](reference/enemy-struct.md)**, **[`enc_set()`](reference/enc-set.md)**, **[turn object](reference/turn-object.md)**, **[`item()`](reference/item-struct.md)**, **[`shop()`](reference/shop-struct.md)**, **[party members](reference/party-member.md)**, **[`chapter_option`](reference/chapter-option.md)** and **[User Events in the engine](reference/user-events.md)**.

---

## 💡 The one habit worth building

GML structs accept any field you assign to them. Writing `maxhp` when the engine reads `max_hp` produces **no error at all** — the field is simply created, sits there, and is never read. Half of all "why doesn't this work" in this engine is a misspelled struct field.

So: **copy from a working example rather than typing from memory**, and when something silently does nothing, suspect the field name first.

!!! tip "Your fastest feedback loop"
    The debug console ([how it works](getting-started/gamemaker-basics.md#the-debug-console)) starts any battle with ++tab++ + ++e++ and jumps to any room with ++tab++ + ++r++. You will use them more than any other tool in this book: never build a room just to test a fight.

---

## 📐 Conventions

Code blocks name the file they belong to on the first line:

```gml
// scripts/rpg_enc_enemies/rpg_enc_enemies.gml
function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
}
```

References to engine source look like `objects/o_enc/Step_0.gml:336` — path, then line. Everything here was checked against the source rather than remembered, and those references are there so you can check too.

!!! info "Verified against engine commit `73280a31`"
    Line numbers drift as the engine changes. Paths and behaviour are far more stable than the numbers — if a reference does not line up, search for the surrounding code instead.

The game runs at **30 frames per second**, and every duration in this book is given in frames: 30 frames is one second.

---

## 📚 Credits and further reading

* **tlDR Engine** by **tweenko** — MIT licensed. [Repository](https://github.com/tweenko/tldr-engine) · [Documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0) · [Discord](https://discord.gg/x3t8JTyC2p)
* Libraries by [Juju Adams](https://www.jujuadams.com/) and [futuregamer25](https://futuregamer25.github.io/)
* The soul and box system is loosely based on the one created by **Callum** (jevilhumor)
* The engine's own `room_ex_*` rooms and `ex_`-prefixed scripts are the best documentation there is — this book points at them constantly
