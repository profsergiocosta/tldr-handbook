# GameMaker in twenty minutes

The rest of this book uses a handful of GameMaker words on almost every page: *event*,
*Instance Creation Code*, *Variable Definitions*, *Parent*, *constructor*. This chapter
explains each of them once, with the engine open in front of you, so that later chapters
can just say "put this in the Create event" and you know where that is.

You do not need to write any game code here. Open the project (`tldr-engine.yyp`) and
follow along.

---

## The five places you will keep returning to

If a panel is missing, it is under the **Windows** menu.

| # | What | Where it is | What you do there |
|---|---|---|---|
| 1 | **Asset Browser** | right-hand side | The tree of everything in the project: `Objects`, `Scripts`, `Sprites`, `Rooms`, `Sounds`. You open files by **double-clicking** them here, and create new ones by **right-clicking** a folder → **Create**. It has a search box at the top. |
| 2 | **The workspace** | the big middle area | Where the editors open. Each file opens in its own tab. |
| 3 | **Output** | a tab at the bottom | Compile errors and `show_debug_message()` land here. **When something does not work, look here first.** |
| 4 | **Run** (++f5++) | the ▶ button, top toolbar | Compiles and launches the game. The first build can take a few minutes. |
| 5 | **Save** (++ctrl+s++) | — | GameMaker does **not** autosave. |

In the Asset Browser you will also see two groups the engine's authors made,
**`@Engine`** and **`zzz Examples`**. They are groups in the IDE, not folders on disk.
`@Engine` is the engine itself: you may edit it, but every change makes
[updating the engine](installation.md#updating-the-engine) harder, so keep such edits
small. `zzz Examples` holds the test rooms and recreated DELTARUNE areas, which are the
best documentation there is.

---

## Two kinds of file: scripts and objects

The engine keeps game data in two different shapes, and knowing which is which saves a
lot of confusion:

- A **script** is a plain text file of GML code (GML is GameMaker's language). It holds
  **functions**. Enemies, encounters, items and party members are all written in scripts.
- An **object** is a blueprint for things that appear in the game: the player, a sign, a
  bullet. It has a **sprite** (its picture) and a set of **events**, each one a separate
  piece of code that runs at a different moment.

A thing placed in a room from an object is an **instance**. One object, `o_ow_sign`, can
have twenty instances in a room, each with its own text.

### Events

These are the events this book uses. In the object editor, **Add Event** creates one and
opens its code in a new tab; the file name on disk is in brackets.

| Event | Runs | Used for |
|---|---|---|
| **Create** (`Create_0.gml`) | once, when the instance is born | setting its variables |
| **Step** (`Step_0.gml`) | every frame | movement, timers, anything continuous |
| **End Step** (`Step_2.gml`) | every frame, after every Step | following something that already moved |
| **Draw** (`Draw_0.gml`) | every frame, to draw it in the room | custom drawing |
| **Draw GUI** (`Draw_64.gml`) | every frame, on the interface layer | menus and on-screen text |
| **Destroy** (`Destroy_0.gml`) | once, when it is destroyed | cleaning up |
| **Room Start** (`Other_4.gml`) | when a room begins | placing things once every instance exists |
| **Game Start** (`Other_2.gml`) | once, when the game starts | the engine's global setup, in `o_world` |
| **User Event 0, 1, 2…** (`Other_10.gml`, `Other_11.gml`…) | only when code calls `event_user(n)` | the engine's own hooks: "interact", "the turn starts" |

The game runs at 30 frames per second, so a Step event runs 30 times a second.

### Parent and `event_inherited()`

An object can have a **Parent** (a field in the object editor, under Sprite). The child
gets everything the parent does: its variables and all of its events. This is how the
engine lets you make a sign by writing almost nothing: your object's parent is
`o_ow_sign`, and the sign's behaviour comes with it.

When you add an event that the parent also has, yours **replaces** the parent's. To keep
the parent's code and add to it, put this as the first line:

```gml
event_inherited()
```

GameMaker usually offers to write it for you when you add an inherited event; accept.
Forgetting it is one of the most common reasons something "does nothing" in this engine.

!!! danger "The event you open may be the parent's"
    Once a Parent is set, the child's event list also shows the events it inherits.
    Clicking one of those opens **the parent's** code. Check the title of the code tab: it
    must say `o_your_object : Create`, not `o_turn : Create`. Typing in the parent's tab
    changes the engine for every object that uses it.

---

## Rooms, layers and instances

A **room** is a level or a screen. Double-click one in the Asset Browser to open the
**Room Editor**. Three things in it matter from the start:

- **Layers.** A room is a stack of layers, listed in the layer panel. Each has a type:
  **Instances** (objects), **Tiles** (painted with a tileset), **Assets** (sprites placed
  as decoration) and **Background** (a colour or a picture). Add one with the buttons
  under the layer list. Each layer has a **depth**: in GameMaker, a **larger depth is
  further back**. [Rooms and collision](../overworld/rooms-and-collision.md#layer-layout)
  has the order the engine's own rooms use.
- **Placing instances.** Select an Instances layer, then drag an object from the Asset
  Browser into the room. Drag its corner handles to stretch it.
- **The Inspector.** Select an instance and its properties appear: position, scale, and
  two buttons that this book uses constantly, described next.

### Variable Definitions and Instance Creation Code

Both let you give one instance its own values. They are not the same thing:

| | Variable Definitions | Instance Creation Code |
|---|---|---|
| What it is | a list of named fields the **object** declares, shown as a form | a small code window for **this instance only** |
| Where | the Inspector, *Variables* | the Inspector, *Creation Code* |
| You type | a value per field (`WORLD_TYPE.LIGHT`, `room_bedroom`) | GML (`text = "* Hello."`) |
| When it runs | before the instance's Create event | right after the instance's Create event |
| Used for | settings the engine expects: a warp's target room, the world of a room | text, and functions such as `interaction_code` and `trigger_code` |

When a chapter says "open its Variable Definitions", you fill a form. When it says "open
its Instance Creation Code", you write code.

!!! tip "Testing a room"
    The game starts in the engine's test zone. To go to any room, use the console's Room
    Select (++tab++ + ++r++, below). To make the game start in your own room, see
    [the quick way](../your-game/how-the-game-starts.md#step-1-the-quick-way-start-in-your-own-room).

---

## Structs and constructors

Enemies, encounters, items and party members are not objects. They are **structs**: a bag
of named fields. Every one starts like this:

```gml
// scripts/rpg_enc_enemies/rpg_enc_enemies.gml
function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
    max_hp = 60
}
```

Three things are happening, and they are worth naming because you will write this shape
many times:

- **`function rpg_enemy_sonso()`** declares a function. The name is yours to choose; it is
  how you refer to this enemy elsewhere.
- **`: enemy()`** means *inherit from `enemy()`*. Sonso starts as a copy of the base
  enemy, so you only write what differs. It is the struct version of an object's Parent.
- **`constructor`** marks it as a blueprint. You do not call it directly: you write
  `new rpg_enemy_sonso()`, and GML builds a fresh struct from it.

Every line inside the braces sets one field on that struct.

!!! warning "The rule that avoids 90% of the pain"
    A bare name such as `spr_ex_e_tasque` is an **asset name**, checked when the game
    compiles: if no asset has that exact name, the project does not compile, and you find
    the typo at once.

    A **struct field** with a wrong name never errors. Writing `maxhp` when the engine
    reads `max_hp` simply creates a new field that nothing reads. So when something
    silently does nothing, suspect the spelling of a field first, and copy from a working
    example rather than typing from memory.

---

## The debug console

The engine has a debug console, and it is **not** a text prompt: you never type a command
name into it. It works by holding keys:

1. Run the game and click its window once, so it has focus.
2. **Hold ++tab++.** A small black box appears in the top-left corner reading `tab+`.
3. **Keep holding ++tab++ and also hold a letter key.** The box shows the command's name,
   with a bar filling underneath.
4. **When the bar fills** (about a third of a second), the command runs.

The ones you will use most:

| Hold with ++tab++ | What it does |
|---|---|
| ++r++ | Room Select: jump to any room |
| ++e++ | Encounter Select: start any battle at once |
| ++p++ | Party Select: choose who is in the party |
| ++w++ | End the current battle |
| ++d++ | Wipe the save files |
| ++h++ | Show every command |

Inside any picker, ++up++ / ++down++ move, ++enter++ confirms and ++esc++ cancels. The
full list is in the [console reference](../reference/console.md).

!!! warning "The console blocks the game while it is open"
    Holding ++tab++ sets `global.console = true`, and much of the engine, triggers
    especially, refuses to act while it is up. If something stops working while you test,
    let go of ++tab++ first.

---

## Check yourself

Before going on, you should be able to:

- [ ] find `o_ow_sign` with the Asset Browser's search box and open its **Create** event;
- [ ] open `room_ex_church` and select an instance on its Instances layer;
- [ ] say whether `text = "* Hi."` belongs in Variable Definitions or in Instance Creation Code;
- [ ] hold ++tab++ + ++h++ in the running game and see the command list.

## Next

If your game will have accents (Portuguese, Spanish, French…), do
[Fonts and accents](fonts-and-accents.md) next. Otherwise go straight to
[Your first room](../overworld/your-first-room.md).
