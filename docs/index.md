# The tlDR Engine Handbook

Welcome to a practical guide to building a game with the **[tlDR Engine](https://github.com/tweenko/tldr-engine)** — an independent, 1:1 DELTARUNE engine written in GameMaker. This book is not a feature list: it is a project-based course. Build a playable game first, expand it, then study the engine in depth. The reference is there when you need a field name.

Part of the **[LambdaGeo](https://lambdageo.github.io/ebooks/)** collection of open textbooks.

!!! warning "A work in progress, built with the help of AI"
    This book is being built with the help of **artificial intelligence**: AI assistants including Claude and ChatGPT help read the engine's source code, write the tutorials and develop original example assets, because a complete step-by-step tutorial for the tlDR Engine does not exist yet. The engine has its own [official documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0); this book is a slower, more detailed path for people who have never used GameMaker. I review the chapters and follow them in GameMaker, but the book is unfinished and may contain mistakes: when something matters, check the line of engine code it cites. Corrections are genuinely welcome. There is more about how it is written [below](#who-is-writing-this-and-why).

---

## 📋 About this book

| | |
|---|---|
| **Who it is for** | Anyone who wants to build a DELTARUNE-style game — including people who have never opened GameMaker. Where the book assumes GameMaker or GML knowledge, it says so |
| **Prerequisites** | GameMaker installed; no prior DELTARUNE-style battle experience assumed |
| **Structure** | 31 numbered chapters in 6 parts (Chapter 21 has two lessons), two appendices and 13 reference pages |
| **Status** | Work in progress — written as I learn, and still moving |
| **Engine version** | Source and example checks reviewed in December 2026 against [`0ae53448`](https://github.com/tweenko/tldr-engine/commit/0ae53448e0f09920233bf82e57302202f22726d4). The IDE version recorded in the project is `2026.1.0.27`. Static checks are not a substitute for running every chapter in GameMaker. |
| **Licence** | Text under CC BY 4.0. The engine itself is MIT, © tweenko |

If you have never played DELTARUNE or Undertale, the first chapter, **[What kind of game is this](getting-started/what-kind-of-game.md)**, explains the genre before any GameMaker.

!!! tip "Start by making a game"
    **Recommended learning path:** follow Parts 1 and 2 in order to build *Beyond the Door*. You begin with a room you can walk around in, then add artwork, dialogue, transitions, a companion, a battle, music, saving and an export. You do not need to study the later parts first.

    **Continue the same project:** Part 3 expands the caves and is part of the main route. Chapter 21 first lights Glowing Caves (21A), then builds the much larger sanctuary (21B). Parts 4–6 reuse those locations, add Aster and Berto’s camera scene, return the party to the Light World, and deepen combat and shops. No separate final workshop is needed.

    **Already know GameMaker?** Skim Part 1, then start at [The bedroom](your-game/the-bedroom.md). If you came to look up a particular mechanic, use the Reference or the chapters by topic.

    **Following the older edition?** The chapter order has changed, but all chapter URLs, asset names and downloads remain in place. Keep your current project and resume at the chapter that matches what you have built. The former Chapter 32 sanctuary is now Chapter 21B, with Aster in 22 and Berto’s camera scene in 23. The layouts, assets and room transitions are unchanged. Do not create duplicate objects or scripts.

---

## 🙋 Who is writing this, and why

I am not a game developer. I have never shipped a game, and until recently I had never opened GameMaker.

I wanted to make something in the world of DELTARUNE, so I went looking for a way in, found the tlDR Engine, and started taking notes as I worked out how it fits together. This book is those notes, cleaned up, for anyone who wants to do the same.

That matters for two reasons, and you should know both before you rely on anything here.

**The first is that I ask beginner questions.** Why does my accent not show up? Where exactly does this code go? Why does my trigger do nothing? Those are not interesting questions to someone who already knows the engine, which is precisely why they are rarely written down — and why every one of them cost me an afternoon. They are answered here.

**The second is that I cannot trust my instincts**, because I have none yet. So I check everything. Every claim in this book was traced back to a specific line of engine source, which is why you keep seeing references like `objects/o_enc/Step_0.gml:336`. When something surprised me, I went and read the code instead of guessing — and several times the guess would have been wrong.

The book is built with **Claude and ChatGPT**. These assistants read the engine's source code, trace each claim to the line that supports it, and draft the chapters and the example drawings. I decide what the book should cover, follow the steps in GameMaker, and bring back every step that did not work or did not make sense, and the chapter is rewritten until it does. Reading the code is the part an AI does well and a beginner cannot; trying the steps as someone who does not know GameMaker yet is the part I can do. Mistakes that survive are still possible, which is why every claim points to the code you can check.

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

Congratulations and thank you to **tweenko** and everyone who contributed to the [tlDR Engine](https://github.com/tweenko/tldr-engine). Its **[official documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0)** is the first place to look, and the engine's [Discord](https://discord.gg/x3t8JTyC2p) is where to ask. This book does not replace either: it is a more detailed walkthrough for people who do not know GameMaker yet, written by reading the engine's code with the help of AI assistants. It is only an attempt to lower the first step for the next person who arrives the way I did.

---

## The world you will build

![Complete route through the house, eight Dark World locations and the bakery, with the unlocked shortcut and sanctuary branch highlighted](images/overworld/preview/beyond-the-door-world.svg)

The map shows the finished course project, not the starting project. Chapters 4–17 build the house and the first four caves; Chapters 18–20 open the route through Crystal Cliff, Corridor of Lights and Forgotten Gate; Chapter 21B adds the sanctuary via Glowing Caves, and Chapters 22–23 bring it to life. Visit it before taking the portal in Chapter 24. The cafe is inside Glowing Caves, not another traversable room. For exact object positions, destination IDs and the distinction between a normal warp and a shortcut, see [the complete transition table](overworld/rooms-and-collision.md#beyond-the-door-transition-checklist).

**The story goal:** help Grandma get bread, find Berto in the caves, find the way home, collect the bread and speak to Grandma again. Discover the compass with Berto at the sanctuary before returning home. The sanctuary is a recommended story visit, not a condition required to unlock the bakery portal. Battles and treasures can be revisited.

## 🎯 Structure

### 📘 Part 1 — Getting Started

Get the engine running and learn the editor, events and console. The small movement experiment is optional; you can start the room once you have a successful first run.

* **[What kind of game is this](getting-started/what-kind-of-game.md)** — the two worlds, fights as conversations, MERCY and ACTs, and bullet colours as rules
* **[Installation](getting-started/installation.md)** — requirements, first run, and updating the engine
* **[GameMaker in twenty minutes](getting-started/gamemaker-basics.md)** — the editor, scripts and objects, events, Parent, Variable Definitions versus Instance Creation Code, structs, and the debug console

<span id="part-5-your-own-game"></span>

### 🎮 Part 2 — Build Your First Game

Build **Beyond the Door** one working feature at a time. Chapters 4 and 5 give you a furnished room and working dialogue; Chapter 6 is optional, and Chapter 7 replaces the demo startup. Leave the engine in place, create your own resources and use the Reference for deeper explanations. Download the example artwork, audio and Sonso code checkpoints in [one ZIP](downloads/all-example-files.zip) or the individual bundles in each chapter.

**What you need:** a working engine checkout from Part 1. Keep the same project, and reuse existing scripts (including `rpg_items`, `rpg_enc_enemies` and `rpg_enc_sets`) instead of replacing them. You can skip Fonts and Accents if you only use the default ASCII glyphs. The original artwork includes 46 distinct sprite assets (81 frames) in this part, counting the optional protagonist fall and landing sprites.

| Checkpoint | You should be able to… |
|---|---|
| Bedroom | Walk, read the furniture and see a one-time opening dialogue |
| Start of the game | Choose a fresh file and wake up alone |
| Leaving home | Travel both ways, meet Grandma, then fall into the Dark World |
| Berto and Lumo | Recruit Berto and win or spare Lumo in a working battle |
| Playable build | Save, continue after losing, and export the game |

After each successful checkpoint, save all assets, test from a fresh slot and commit your project. Keep at least one known-good version before proceeding. See [installation and Git](getting-started/installation.md) and [starting a new game](your-game/how-the-game-starts.md#starting-a-new-game-without-losing-saves).

* **[The bedroom](your-game/the-bedroom.md)** — the first room of the game, in the Light World: a bed, a desk that remembers, a door, an opening line, and waking up alone
* **[Drawing the bedroom](your-game/drawing-the-bedroom.md)** — drawing the bed, desk, door, wall and floor in GameMaker's sprite editor, and swapping them in for the coloured squares without changing any code
* **[Fonts and accents (optional)](getting-started/fonts-and-accents.md)** — why `á` renders as nothing, and the steps that fix it for your dialogue
* **[How the game starts](your-game/how-the-game-starts.md)** — what happens when you press Run, the chapter select, intro, save select and naming already in the engine, your own chapter and title card, and the version trap in `game_info`
* **[Leaving home](your-game/leaving-home.md)** — the bedroom door becomes a two-way exit to the living room, Grandma talks with a moving mouth and gives a key, and the front door remembers it
* **[The fall to the Dark World](your-game/the-fall.md)** — the front door opens onto nothing, the screen goes black, and the character drops into the first Dark World room, in Dark World clothes
* **[A new character: Berto's sprites](your-game/berto-sprites.md)** — sizes, origin, the feet-sized collision mask, the naming scheme, and an example Berto to import, checked in the first Dark World room
* **[Making Berto a party member](your-game/berto-party-member.md)** — the actor object, the `party_m` constructor, registering with `party_m_initialize`, a face portrait and a voice
* **[Berto joins the party](your-game/berto-joins.md)** — the arch opens onto a second cave, Berto initially joins when you talk to him, then follows the character through every door; Chapter 23 upgrades this meeting to an automatic cutscene
* **[Berto's battle sprites](your-game/berto-battle-sprites.md)** — the `battle_sprites` struct, an example set, and his menu icons
* **[Berto's stats, equipment and spell](your-game/berto-stats.md)** — description, power stats, a weapon, armour and a spell
* **[The first fight](your-game/the-first-fight.md)** — the cave mouth opens onto a mushroom cave, a shy enemy on the map starts a fight, Berto hums along in an ACT that needs him, and the enemy stays beaten
* **[A save point and music of your own](your-game/save-and-music.md)** — the tunnel opens onto a quiet cave with a save crystal that heals and saves, what the save file keeps and how loading it brings the party back, and songs of your own for the house, the caves and the fight
* **[Game over, and exporting the game](your-game/game-over-and-export.md)** — what the game over screen does and what CONTINUE loads, a save crystal before the fight, losing on purpose to test it, a line from Berto, a song and a small fix, then the console off, the game's name, version and icon, and a native Windows or Ubuntu build to give to friends

<span id="part-6-more-of-the-world-optional"></span>

### 🧭 Part 3 — Expand Your Game

Continue from the save crystal in Glowing Caves. The first three chapters open connected caves, with downloadable sprites and placement diagrams. Chapter 21A revisits the existing save room to add atmosphere instead of building another cave. Chapter 21B builds a visually distinct large hall, the sanctuary, that will also serve the next two chapters. Work through them in order. Test the complete expanded route before exporting it again.

* **[Climbing and traversal](overworld/climbing.md)** — open a second tunnel in Glowing Caves, and climb the Crystal Cliff
* **[Hazards, chases, and dodging](overworld/hazards-and-chases.md)** — a second mushroom patrols the Corridor of Lights, where falling crystals turn exploration into real-time dodging
* **[Shortcut doors and mechanisms](overworld/shortcuts-and-triggers.md)** — unlock the Forgotten Gate and open a two-way shortcut to the save crystal
* **[Lighting and atmosphere (21A)](overworld/lighting-and-atmosphere.md)** — upgrade Glowing Caves: static crystal lights, a mobile light, water reflections, footsteps and a repeatable atmosphere trigger
* **[A larger room: the sanctuary (21B)](overworld/your-first-room.md)** — build the 640 × 480 hall with tile layers and a foreground, connect it to Glowing Caves and reveal the star compass with lighting

<span id="part-2-the-overworld"></span>

### 📙 Part 4 — Mastering the Overworld

Now that you have a working game, deepen its overworld mechanics. Chapters 22 and 23 return to the living room, meeting cave and sanctuary. Chapter 24 completes the Part 3 cave route by bringing the party back to the Light World.

* **[NPCs and advanced dialogue](overworld/npcs-and-dialogue.md)** — return to Grandma for branching choices and then add Aster, the sanctuary guide who remembers earlier conversations
* **[Cutscenes and camera](overworld/cutscenes.md)** — the event queue, Berto’s cinematic recruitment and a second scene in the sanctuary that pans the camera to the shrine
* **[Light World and Dark World](overworld/light-and-dark-world.md)** — visit the sanctuary, return via the shortcut to Forgotten Gate, enter the portal, build the bakery, and see how sprites, menu and items change with the world

<span id="part-3-the-battle-system"></span>

### 📗 Part 5 — Mastering the Battle System

Study the implementation of the fight you already built by improving Lumo’s battle feedback. Then bring Sonso, a second enemy with distinct behaviours, into the existing mushroom cave, design his attacks and arena, and explore advanced patterns.

* **[How a fight works](battle-system/overview.md)** — revisit Lumo, improve his battle feedback and trace the real order of events
* **[Building a second enemy: Sonso](battle-system/your-first-enemy.md)** — seven steps from original downloadable cat sprites to moods and ACTs
* **[The enemy's attack](battle-system/the-enemys-attack.md)** — his own turn object, a bullet pattern per mood, polish, and putting him in a room
* **[The arena](battle-system/the-arena.md)** — making the box, the background and the enemy count part of the performance, with an optional two-cat encounter in the existing meeting cave
* **[Advanced patterns](battle-system/advanced-patterns.md)** — custom bullets, animated paths, support enemies, scaling difficulty, and recruits

<span id="part-4-items-and-shops"></span>

### 🎒 Part 6 — Items, Equipment and Shops

Add treasure to Mushroom Cave, Corridor of Lights and Forgotten Gate, and meet Mira at the Starlight Cafe in Glowing Caves. Learn how item constructors, inventory, equipment, shop stock and return markers fit together.

* **[Items and equipment](systems/items-and-equipment.md)** — consumables, weapons and treasure chests
* **[Shops and vendors](systems/shops-and-vendors.md)** — shop rooms, shopkeeper reactions, talk topics, and vending machines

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

!!! info "Verified against engine commit `0ae53448`"
    Line numbers drift as the engine changes. Paths and behaviour are far more stable than the numbers — if a reference does not line up, search for the surrounding code instead.

The game runs at **30 frames per second**, and every duration in this book is given in frames: 30 frames is one second.

---

## 📚 Credits and further reading

* **tlDR Engine** by **tweenko** — MIT licensed. [Repository](https://github.com/tweenko/tldr-engine) · [Documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0) · [Discord](https://discord.gg/x3t8JTyC2p)
* Libraries by [Juju Adams](https://www.jujuadams.com/) and [futuregamer25](https://futuregamer25.github.io/)
* The soul and box system is loosely based on the one created by **Callum** (jevilhumor)
* The engine's own `room_ex_*` rooms and `ex_`-prefixed scripts are the best documentation there is — this book points at them constantly
