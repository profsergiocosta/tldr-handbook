# GameMaker in twenty minutes

!!! info "Before you begin"
    Open the project from Chapter 2. The engine demo must already run. Use the optional event lab only for practice.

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
| 3 | **Output** | a tab at the bottom | Build and runtime output, including `show_debug_message()`. For compiler errors also open **Compile Errors**; start with the first error, since later errors can be consequences. |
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
have twenty instances in a room, each with its own text. A sprite defines an appearance, while the object defines the behavior; an object can also have no sprite.

![The sign sprite supplies the object’s appearance, and two instances of that object have separate positions and text](../images/gamemaker/preview/objects-and-instances.svg)

### Events

An object does nothing until one of its events runs. Each event is a separate piece of
code, and GameMaker decides **when** it runs: once at birth, every frame, at the start
of a room, and so on. You never call Create or Step yourself.

These are the events this book uses. In the object editor, **Add Event** creates one and
opens its code in a new tab; the file name on disk is in brackets, and that is the name
the book gives when it points at the engine's code.

| Event | Add Event menu | Runs | Used for |
|---|---|---|---|
| **Create** (`Create_0.gml`) | Create | once, when the instance is born | setting its variables |
| **Begin Step** (`Step_1.gml`) | Step → Begin Step | every frame, before every Step | getting ready before anything moves |
| **Step** (`Step_0.gml`) | Step → Step | every frame | movement, timers, anything continuous |
| **End Step** (`Step_2.gml`) | Step → End Step | every frame, after every Step | following something that already moved |
| **Draw** (`Draw_0.gml`) | Draw → Draw | every frame, to draw it in the room | custom drawing |
| **Draw GUI** (`Draw_64.gml`) | Draw → Draw GUI | every frame, on the interface layer, over the room | menus and on-screen text |
| **Destroy** (`Destroy_0.gml`) | Destroy | once, when it is destroyed | cleaning up what it created |
| **Clean Up** (`CleanUp_0.gml`) | Clean Up | once, when it is removed for any reason, also when the room ends | freeing memory |
| **Alarm 0, 1, 2…** (`Alarm_0.gml`, `Alarm_1.gml`…) | Alarm | once, when its countdown reaches zero (below) | doing something a few frames later |
| **Room Start** (`Other_4.gml`) | Other → Room Start | when a room begins | placing things once every instance exists |
| **Game Start** (`Other_2.gml`) | Other → Game Start | once, when the game starts | the engine's global setup, in `o_world` |
| **Animation End** (`Other_7.gml`) | Other → Animation End | when its sprite has played its last frame | switching to the next picture |
| **User Event 0, 1, 2…** (`Other_10.gml`, `Other_11.gml`…) | Other → User Events | only when code calls `event_user(n)` (below) | the engine's own hooks: "interact", "the turn starts" |

#### The game loop

Unlike a command-line program, a game does not normally run from the first line of
your code to the last and then exit. GameMaker owns the **game loop**: it repeatedly
updates the active instances and renders the result. Your event code is called at
the appropriate phase. You do not write a `while` loop to keep the game running.

![The GameMaker game loop: Begin Step, alarms, Step, automatic motion and collisions, End Step, Draw, Draw GUI, then repeat](../images/gamemaker/preview/game-loop.svg)

The tlDR Engine targets **30 steps per second**. At that rate, a step lasts roughly
33 milliseconds. Each active instance with a Step event runs it once per update.
Draw events render visible instances; the diagram leaves out optional event phases
such as time sources and the additional Draw events.

**Order matters.** All Begin Step events run before the main Step events, and End
Step follows them. If you need an object to follow another object's newly updated
position, use End Step rather than relying on which instance gets its Step first.
GameMaker does not guarantee the execution order of instances within the same
Step event. Alarms count down after Begin Step and before Step.

See the [GameMaker manual: Event Order](https://manual.gamemaker.io/lts/en/The_Asset_Editors/Object_Properties/Event_Order.htm)
for the full sequence.

#### A small experiment: move an instance

This experiment is optional; skip to the room chapter if you prefer to learn events
while building. To try it without changing the demo:

1. Create a **Room** named `room_event_lab` (320 × 240). Leave `room_init` first in Room Order.
2. On Instances place `o_dev_world` at (0, 0) and `o_dev_playermarker` at (100, 140).
3. Create a plain Object named `o_lesson_mover` with Sprite `spr_default_alt_3`, no parent.
   Place it on Instances at (20, 100).
4. Add the following two events to the object. Run and use Room Select (++tab++ + ++r++) to go to
   `room_event_lab`. Release ++tab++ before pressing the arrow. This example uses GameMaker's built-in input
function to explain its event model; the tlDR actors use the engine's own input and
movement system.

**Create** (once per new instance):

```gml
move_speed = 2;
```

**Step** (once per update):

```gml
if keyboard_check(vk_right) {
    x += move_speed;
}
```

Hold the right arrow. If the instance starts at x = 20, the first update moves it
to 22, the second to 24, and the third to 26. Release the key and those updates stop
changing x, but the Step event keeps running.

![Four snapshots of an instance moving two pixels per Step, with a calculation of 60 pixels per second at 30 steps per second](../images/gamemaker/preview/step-movement.svg)

At the target rate of 30 steps per second, 2 pixels per step means 60 pixels per
second. At 60 steps per second, the very same code moves 120 pixels per second.
This is why the tutorial expresses many engine timings in steps. Sprite animation
Fps is a separate setting; it does not change how often Step runs. Use this
temporary object only to learn the event model, not to replace the party actor. When finished,
close the running game and delete the experiment room and object; neither is used by the game.

#### What happens when a room starts?

For each new room-placed instance, GameMaker initializes its object variables,
runs **Create**, and then executes that instance's **Instance Creation Code**.
It then moves on to the next instance in the room's creation order. After the
new instances are ready, Game Start runs if this is the first room of the game,
then Room Creation Code, and finally **Room Start**.

![Room entry: instance A is initialized, then instance B; Game Start only on the first room, followed by Room Creation Code and Room Start](../images/gamemaker/preview/room-event-order.svg)

This explains why Create should initialize the instance's own values, while
Room Start is a better place for code that needs the other room instances.
A persistent instance is not recreated when it travels to a new room, but it
still receives Room Start. Restarting the game begins a new game run.

Think of the events in three groups:

- **Lifecycle events:** Create, Game Start, Room Start, Destroy and Clean Up.
  They run at particular points in the lifetime of a game, room or instance.
- **Recurring events:** Begin Step, Step, End Step and Draw phases run as
  GameMaker updates and renders the game.
- **Triggered events:** an Alarm runs when its countdown reaches zero, Animation
  End when the animation finishes, and a User Event when your code calls it.

#### Alarms

An alarm is a countdown in frames. `alarm[0] = 30` starts alarm 0 at 30; GameMaker
takes one off per step after Begin Step and before the main Step, and when it reaches zero it runs that instance's
**Alarm 0** event, once. A value of `-1` means the alarm is off. Each instance has
twelve, `alarm[0]` to `alarm[11]`.

The engine uses them for short delays. The door warp is one: when the party walks in, it
starts the fade and sets `alarm[0] = 8` (`objects/o_trigger_warp/Other_10.gml:10-12`),
and eight frames later its Alarm 0 changes the room
(`objects/o_trigger_warp/Alarm_0.gml:1`). An enemy on the map waits one frame the same
way before looking for its chase zone (`objects/o_actor_e/Create_0.gml:36`,
`objects/o_actor_e/Alarm_0.gml:2`).

In your own code you will rarely need one: for "wait, then do", the cutscene functions
are easier to read (`cutscene_sleep`, in
[Cutscenes and camera](../overworld/cutscenes.md)).

#### User Events

A User Event runs only when some code calls `event_user(n)` on that instance, and then
it runs at once. There are sixteen, **User Event 0** to **User Event 15**
(`Other_10.gml` to `Other_25.gml`). GameMaker gives the number no meaning: each object
decides what its User Events are for. The engine uses them as its hooks:

- **On things you press ++z++ on** (signs, NPCs, the save point), **User Event 0** means
  *interact*. The leader calls it when the player presses the select key in front of
  one (`objects/o_actor/Step_0.gml:98-107`).
- **On triggers**, **User Event 0** means *the leader walked in* and **User Event 1**
  *walked out* (`objects/o_trigger/Step_0.gml:1-11`).
- **On intros**, **User Event 0** plays the intro (`objects/o_intro/Create_0.gml:3-10`).
- **On turn objects** in battle, **0** sets the turn up, **2** comes when the box exists
  and **1** when the attack starts (`objects/o_enc/Step_0.gml:281`, `:346` and `:369`).

You add one with **Add Event → Other → User Events → User Event 0**. For the first two
kinds you rarely do: the engine's User Event calls a function that you set in the
instance's Instance Creation Code (`interaction_code`, `trigger_code`). The full list,
object by object, with who calls each one, is in
**[User Events in the engine](../reference/user-events.md)**.

#### No collision events

GameMaker also has **Collision** events, but none of the engine's objects uses one.
The engine checks for contact in Step instead, with `place_meeting`: a trigger looks for
the leader that way (`objects/o_trigger/Step_0.gml:1`), and so does the soul for
bullets (`objects/o_enc_soul/Step_0.gml:45`). Follow the same pattern and you will not
need them either.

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

![A child with no Create inherits it, while a child overriding Create must call event_inherited to run the parent code as well](../images/gamemaker/preview/inherited-events.svg)

GameMaker usually offers to write it for you when you add an inherited event; accept.
Forgetting it is one of the most common reasons something "does nothing" in this engine.

!!! danger "The event you open may be the parent's"
    Once a Parent is set, the child's event list also shows the events it inherits.
    Clicking one of those opens **the parent's** code. Check the title of the code tab: it
    must say `o_your_object : Create`, not `o_turn : Create`. Typing in the parent's tab
    changes the engine for every object that uses it.

---

## A small working vocabulary

![A sprite supplies appearance, an object supplies behaviour, and a room contains placed instances; events invoke scripts](../images/overworld/preview/gamemaker-vocabulary.svg)

GameMaker is the editor and runtime. The tlDR Engine is the reusable GML project providing the RPG rules. *Beyond the Door* is your own project: the rooms, characters, dialogue and encounters you create with those rules.

| Term | Think of it as | Example |
|---|---|---|
| Sprite | Image or animation frames | Bedroom furniture |
| Object | Blueprint with variables and events | Interactable bed |
| Instance | One placed copy of that blueprint | This bed at this coordinate |
| Room | Level containing layers and instances | The bedroom |
| Event | When code runs | Create once, Step every frame |
| Script | Reusable GML functions | A party-member constructor |

## Rooms, layers and instances

A **room** is a level or a screen. Double-click one in the Asset Browser to open the
**Room Editor**. Three things in it matter from the start:

- **Layers.** A room is a stack of layers, listed in the layer panel. Each has a type:
  **Instances** (objects), **Tiles** (painted with a tileset), **Assets** (sprites placed
  as decoration) and **Background** (a colour or a picture). Add one with the buttons
  under the layer list. Each layer has a **depth**: in GameMaker, a **larger depth is
  further back**. GameMaker sets it from the layer's place in the list (higher in the
  list is nearer), so you usually only drag the layers into order. The characters set
  their own depth as they move, so they are not tied to their layer.
  [Rooms and collision](../overworld/rooms-and-collision.md#layer-layout) has the order
  the engine's own rooms use.
- **Placing instances.** Select an Instances layer, then drag an object from the Asset
  Browser into the room. Drag its corner handles to stretch it.
- **The Inspector.** Select an instance and its properties appear: position, scale, and
  two buttons that this book uses constantly, described next.

### Variable Definitions and Instance Creation Code

Both let you give one instance its own values. They are not the same thing:

| | Variable Definitions | Instance Creation Code |
|---|---|---|
| What it is | a list of named fields the **object** declares, shown as a form | a small code window for **this instance only** |
| Where | the Inspector, *Variables* | in the room: double-click the placed instance, then *Creation Code* |
| You type | a value per field (`WORLD_TYPE.LIGHT`, `room_bedroom`) | GML (`text = "* Hello."`) |
| When it runs | before the instance's Create event | right after the instance's Create event |
| Used for | settings the engine expects: a warp's target room, the world of a room | text, and functions such as `interaction_code` and `trigger_code` |

When a chapter says "open its Variable Definitions", open **Variables** on the placed instance in the Room Editor; the object editor’s Variable Definitions declares the fields for all its instances. For a String field, enter the text itself; for an Expression field, enter GML such as `new item_lightcandy()` or `WORLD_TYPE.LIGHT`, without adding quotation marks. When it says "open
its Instance Creation Code", you write code.

Instance Creation Code belongs to **one placed instance**, not to the object, so you will
not find it in the object editor. Open the room, select the layer the instance is on,
and double-click the instance (or select it and use the Inspector): the window that
opens has a **Creation Code** button. Two copies of the same object in a room each have
their own.

!!! tip "Testing a room"
    The game starts in the engine's test zone. To go to any room, use the console's Room
    Select (++tab++ + ++r++, below). To make the game start in your own room, see
    [the quick way](../your-game/how-the-game-starts.md#step-1-the-quick-way-start-in-your-own-room).

---

## Sprite origins and strips

The origin is the local coordinate inside a sprite that GameMaker places at the instance's `(x, y)`. For an actor, it is the ground anchor at the feet. Choose **Bottom Centre**, then check the numeric coordinates: Berto's 20 × 40 walk frames use `(10, 39)` (left: `(9, 39)`). Wider battle frames still use `(10, 39)`, not the centre of the staff's extra space. Use **Top Left** for room art and **Middle Centre** for centred effects or portraits when the chapter specifies it.

A file named `spr_berto_down_strip4.png` contains four equal-width frames side by side. Create the sprite asset **`spr_berto_down`**, without the suffix; import the strip, verify that four frames appear, and check Fps, origin and collision mask. See [Berto's walk](../your-game/berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask) for the exact settings.

---

## Structs and constructors

Enemies, encounters, items and party members are not objects. They are **structs**: a bag
of named fields. Every one starts like this:

```gml
// scripts/rpg_enc_enemies/rpg_enc_enemies.gml
function rpg_enemy_sonso() : enemy() constructor {
    name = "Sonso"
    max_hp = 400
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
    A bare name such as `spr_lumo_idle` is intended to refer to an **asset name**. Create the asset first and check its exact name. A missing name may fail during compilation or be treated as an undefined variable at runtime.

    A **struct field** with a wrong name never errors. Writing `maxhp` when the engine
    reads `max_hp` simply creates a new field that nothing reads. So when something
    silently does nothing, suspect the spelling of a field first, and copy from a working
    example rather than typing from memory.

---

## When a blank script seems to break compilation

If creating a script (even an empty one) triggers many errors in engine files, do not rewrite those files to silence the messages. Save your work, look at the **first** compiler error and the Output panel, and check that newly referenced objects, scripts and sprites exist with exactly the names in the example. The compiler can report cascading errors far from the original problem.

Check the IDE and selected Runtime against [Installation](installation.md), use **Build → Clean** ([GameMaker manual](https://manual.gamemaker.io/lts/en/IDE_Navigation/Menus/The_Build_Menu.htm)), then build again. If needed, close and reopen the project and try compiling a known-good Git revision in a separate copy. An empty script alone does not establish the cause; compare before and after, and create the resources required by the next step before referring to them in code.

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
| ++d++ | Wipe **all** save files (destructive) |
| ++h++ | Show every command |

Inside a picker, ++up++ / ++down++ move, ++enter++ confirms and ++esc++ cancels, and
typing a letter searches the list. Party Select is the exception: there ++left++ /
++right++ move. The full list is in the [console reference](../reference/console.md).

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


!!! success "Checkpoint — Chapter 3"
    Identify a Sprite, Object, instance and Script in the Asset Browser; open a Create and Step event, locate Compile Errors, and open Room Select. Remove the temporary lab if you made it. Keep `room_init` first.

    Once this passes, [save a progress checkpoint](installation.md#saving-your-progress).

## Next

[The bedroom](../your-game/the-bedroom.md) is your first playable room. You will configure fonts only after you have a dialogue to test.
