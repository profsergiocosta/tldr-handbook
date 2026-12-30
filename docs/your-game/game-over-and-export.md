# Game over, and exporting the game

!!! info "Before you begin"
    The crystal saves/loads successfully. Use a test slot because the next exercise deliberately loses a fight. Preserve a working build before editing game-over behavior.

At the end of the last chapter the game could save, and a player could close it and
come back. This chapter finishes the first version of the game in two halves.

The first half is **losing**. When the spores take everyone's HP, the engine already
shows a game over screen: the soul breaks, **GAME OVER** appears, and the player
chooses **CONTINUE** or **GIVE UP**. We look at what each one does, put a save crystal
just before the fight so that CONTINUE has somewhere sensible to go back to, lose on
purpose to test it, and make the screen a little more our own: a line from Berto, a
song, and one small fix.

The second half is **exporting**: turning the project into a game that runs on a
Windows or Ubuntu computer without GameMaker, with its own name, version and icon, and without
the debug console.

By the end, losing to Lumo sends the party back to the crystal in the mushroom cave,
Berto says something as the screen goes dark, and the game is a native package you can give
to someone else.

Most of this is old. The second save crystal is the one from
[A save point and music](save-and-music.md#step-2-the-save-crystal), and the game over
song goes in the way the songs of that chapter did. What is new is the engine's game
over object, **`o_gameover`**, and GameMaker's **Create Executable**.

---

## What we are building

| Piece | Object or setting | Explained in |
|---|---|---|
| The game over screen | the engine's `o_gameover`, already there | this chapter, *How game over works* |
| A save point before the fight | a second `o_save_crystal`, in `room_dark_glowcave` | [A save point and music, Steps 2 and 3](save-and-music.md#step-2-the-save-crystal) |
| Losing on purpose | a stronger spore in `o_turn_lumo`, for one test | [The first fight, Step 4](the-first-fight.md#step-4-lumos-attack) |
| Berto's line | the Create event of `o_gameover` | this chapter, Step 3 |
| A game over song | a **Sound** asset, `mus_gameover` | this chapter, Step 4, and [A save point and music, Step 5](save-and-music.md#step-5-bringing-in-your-songs) |
| No console for players | one line in the Create event of `o_world` | this chapter, Step 6 |
| Name, version and icon | the **Windows** page of the Game Options | this chapter, Step 7 |
| The game, outside GameMaker | **Create Executable** | this chapter, Step 8 |

### Example song

There is one new song, a short and quiet loop for the game over screen, made for this
book like the three in the last chapter:

| Song | For | Length | Listen | File |
|---|---|---|---|---|
| `mus_gameover` | the game over screen: slow, A minor, with an echo | 15 s | <audio controls preload="none" src="../../audio/mus_gameover.wav"></audio> | [`mus_gameover.wav`](../audio/mus_gameover.wav) |

[Download the game over song (.zip)](../downloads/game-over-and-export.zip){ .md-button }

As before, it is a placeholder to learn with. Any **WAV**, **OGG** or **MP3** of your
own works the same way.

---

## How game over works

![When everyone is down, CONTINUE restores the active save slot or chapter defaults; GIVE UP closes the game after the ending sequence.](../images/save/preview/game-over-recovery.svg)


The engine does all of this by itself; nothing in our game has to call it. This is what
happens, from the last hit to the choice.

1. **After every hit, the engine checks whether the party is down.** In a fight, a party
   member whose HP would drop to 0 or less is set to minus half their maximum HP and
   shows **down** (`scripts/party_hp/party_hp.gml:76-79`). Then
   `party_check_gameover()` looks at everyone: in a fight, when **nobody has more than
   0 HP**, it calls `enc_gameover()` (`scripts/party_hp/party_hp.gml:205-216`).
2. **`enc_gameover()` freezes the picture and changes room.** It takes a picture of the
   screen, creates `o_gameover` where the soul was and in the soul's colour, goes to
   the room `room_gameover`, stops every sound and plays `snd_hurt`
   (`scripts/enc_scripts/enc_scripts.gml:176-194`). `o_gameover` is **persistent**
   (`objects/o_gameover/o_gameover.yy:19`), so it is still there in the new room.
3. **The soul breaks.** The Step event counts frames (30 frames are one second): at
   30 the frozen picture goes and the soul is shown, at 50 it cracks with
   `snd_break1`, at 90 it shatters into six pieces with `snd_break2`, at 140 the words
   **GAME OVER** fade in, and at 200 the song `mus_defeat` starts, looping
   (`objects/o_gameover/Step_0.gml:4-36` and `:49-52`). The words are the sprite
   `spr_ui_gameover`, drawn twice as big at the top of the screen
   (`objects/o_gameover/Draw_64.gml:24`).
4. **A party member may say something.** If Susie or Ralsei is in the party, the Create
   event picks one of their lines (`objects/o_gameover/Create_0.gml:20-28`), and it is
   typed under the words (`objects/o_gameover/Step_0.gml:53-66`). The lines are in the
   engine's text file `datafiles/loc/game_over.json`. Our party is Kris and Berto, so
   nobody speaks yet; Step 3 gives Berto a line.
5. **The choice.** **CONTINUE** on the left and **GIVE UP** on the right
   (`objects/o_gameover/Create_0.gml:17`). ++left++ and ++right++ choose, and ++z++
   confirms (`objects/o_gameover/Step_0.gml:67-80`).
6. **CONTINUE.** The song stops, `snd_dtrans_lw` plays, the screen fades to white
   (`objects/o_gameover/Step_0.gml:81-95`, `objects/o_gameover/Draw_64.gml:44`), and
   then User Event 0 loads the save and goes to the room in it:
   `music_stop_all()`, `save_load(global.save_slot)` and
   `room_goto(save_get("room"))` (`objects/o_gameover/Other_10.gml:3-8`).
7. **GIVE UP.** The text *"THEN THE WORLD WAS COVERED IN DARKNESS."* is typed, the song
   `mus_darkness` plays once, and when it ends **the game closes** (`game_end()`,
   `objects/o_gameover/Step_0.gml:96-116`).

!!! tip "Skipping the animation"
    Pressing ++z++ five times while the soul breaks goes straight to CONTINUE, with no
    choice (`objects/o_gameover/Step_0.gml:38-46`).

### What CONTINUE brings back

CONTINUE loads **`global.save_slot`**: the slot of the last file the player **saved**
or **loaded** (`objects/o_ui_save/Step_0.gml:60` and `:88`,
`scripts/save/save.gml:156`). Everything in that file comes back as it was when it was
saved, as in the table of
[A save point and music](save-and-music.md#how-a-save-point-works): the room, the
memories, who is in the party and their HP. The party appears at the room's
`o_dev_playermarker`, as when loading from the save select
([A save point and music, Step 4](save-and-music.md#step-4-saving-and-coming-back)).

**And if the player never saved?** Then that slot has no file, and `save_load` loads
the **default** value of every save entry instead
(`scripts/save/save.gml:143-146`). Our chapter changed three of those defaults when the
player chose it: the room is `room_bedroom`
([How the game starts, Step 2](how-the-game-starts.md#step-2-register-your-chapter)),
the party is Kris alone, and the Dark Dollars balance is 0
([How the game starts, Step 2](how-the-game-starts.md#step-2-register-your-chapter)). So a player who loses
before saving starts the game again, in the bedroom, with every memory gone. (The name
typed at the start goes back to the engine's default, `"PLAYER"`,
`objects/o_world/Other_2.gml:63`, but nothing in our game shows it except the save
menu.)

That is why the next step puts a save crystal **before** Lumo. Right now the only
crystal is after the fight, so a player who loses to Lumo goes all the way back to the
bedroom.

---

## Step 1 — A save point before the fight

This is [A save point and music, Step 3](save-and-music.md#step-3-placing-it-with-a-name-and-a-line-of-text)
again, in another room. The crystal object `o_save_crystal` already exists.

1. Open **`room_dark_glowcave`** and place an **`o_save_crystal`** on **`Instances`** at
   **`(110, 150)`**: on the floor, below and to the right of where the party arrives,
   and out of the way between the cave mouth and Lumo.
2. In its **Variable Definitions**, set **`save_room_name`** to **`Mushroom Cave`**.
3. In its **Instance Creation Code**:

    ```gml
    // room_dark_glowcave, o_save_crystal: Instance Creation Code
    text = "* (The crystal hums. Something small is waiting ahead.){p}{c}* (Everyone feels rested.)"
    ```

Two save points one room apart is normal before a fight: the player saves, tries, and
if it goes wrong, tries again from right here.

**Test:** ++tab++ + ++r++ to `room_dark_glowcave`. The crystal floats below and to the right of
the cave mouth, and the save menu it opens says **Mushroom Cave**.

---

**Check the new save point.** The rest of the mushroom cave stays unchanged.

![Complete glowcave plan with both warps and landing markers, Lumo at (250,130), and the new save crystal at (110,150).](../images/dark-world/preview/glowcave-save-layout.svg)

## Step 2 — Losing on purpose

Lumo's spores have base damage 10 per hit ([The first fight, Step 4](the-first-fight.md#step-4-lumos-attack)),
so losing to it takes patience. For the test, make the spores much stronger, and put
them back afterwards.

Open **`o_turn_lumo`** and its **Step** event, from
[The first fight, Step 4](the-first-fight.md#step-4-lumos-attack). Change only the
number after `att:`, from `2` to `30`. The whole event then reads:

```gml
// o_turn_lumo, Step (from The first fight, Step 4)
event_inherited()          // counts `timer` and ends the turn at `timer_end`

if timer == 0
    exit                   // the box is not there yet

var every = (enemy_struct.scared ? 8 : 16)     // frames between two spores

if timer % every == 0 && timer < timer_end - 20 {
    instance_create(o_enc_bullet,
        o_enc_box.x + irandom_range(-32, 32),
        o_enc_box.y - 60,
        DEPTH_ENCOUNTER.BULLETS_OUTSIDE, {
            speed: 2, direction: 270, att: 30   // <-- changed, FOR TESTING ONLY: was att: 2
        })
}
```

A hit costs `5 × att` before defence ([How a fight works](../battle-system/overview.md#the-bullet)),
so now about 150 HP: one or two spores put a party member down.

**Test 1, losing after a save.**

1. Restart the game, choose the chapter, select an empty slot and start a new
   file. Play to the mushroom cave, or jump there with ++tab++ + ++r++ and add Berto
   with ++tab++ + ++p++.
2. Touch the new crystal and **Save** in a slot.
3. Walk into Lumo, choose any action, and let the spores hit you. Within a turn or two
   everyone is down and the soul breaks.
4. Watch the whole screen once: the soul cracks and shatters, **GAME OVER** fades in, the
   song starts. Press ++left++ and then ++z++ for **CONTINUE**.
5. The screen goes white, and the party, with Berto, is in the mushroom cave at the
   player marker, with full HP. Lumo is there again, because the file was saved before
   the fight.

**Test 2, giving up.** Lose again, and this time choose ++right++ and ++z++ for
**GIVE UP**. The text is typed, a short song plays, and the game closes.

**Test 3, losing before any save.** Start a new file in an unused slot, jump to the
mushroom cave and lose **without touching the crystal**. CONTINUE puts Kris alone in the
bedroom, as at the start of a new game. After falling into the Dark World again, check the pause menu before fighting: the balance should be 0 D$ (the Light World uses a separate money balance).

!!! warning "Choose the chapter before jumping with ++tab++ + ++r++"
    The new-file defaults (the bedroom, Kris alone, 0 D$) are set when the chapter is chosen in
    the chapter select. If you jump to a room with the console **before** choosing it,
    the defaults are still the engine's, and CONTINUE with no save sends you to the
    engine's test room, with Kris, Susie and Ralsei
    (`objects/o_world/Other_2.gml:64` and `:141-143`).

**Now put the spores back.** In the same Step event, change `att: 30` back to
**`att: 2`**, so the line reads as it did in The first fight:

```gml
            speed: 2, direction: 270, att: 2
```

---

## Step 3 — A word from Berto

When the party loses, Susie or Ralsei would say something. Berto can too. This changes
an object of the engine, `o_gameover`, so it is worth reading the tip at the end of the
step.

Open **`o_gameover`** (search for it in the Asset Browser; it is in `@Engine`) and its
**Create** event. Add the four lines marked `new`, under the two lines for Ralsei, and
leave everything else as it is. The whole event then reads:

```gml
// objects/o_gameover/Create_0.gml (o_gameover, Create)
state = 0
timer = 0

freezeframe = -1;
freezeframe_gui = -1;
freezeframe_tp = -1;

ui_alpha = 0
fader_alpha = 0
inst_dialogue = noone
dia_created = false
confirm_pressed = 0

selection = -1
soulx = 320
souly = 360 + 20
choice = [loc("game_over_continue"), loc("game_over_give_up")]

_dialogue = undefined
var dialogue_variants = []

if party_contains("susie")
    array_push(dialogue_variants, loc("game_over_dialogue_susie"))
if party_contains("ralsei")
    array_push(dialogue_variants, loc("game_over_dialogue_ralsei"))
if party_contains("berto")                                // <-- new
    array_push(dialogue_variants, [                       // <-- new
        "{voice(snd_text)}Hey...{br}get up!",            // <-- new
        "I'm not going{br}on alone...!" ])                // <-- new

if array_length(dialogue_variants) > 0
    _dialogue = array_shuffle(dialogue_variants)[0]

image_alpha = 0
```

How the new lines work:

- **`party_contains("berto")`** is true when Berto is in the party, so the line only
  appears after [Berto joins the party](berto-joins.md).
- **The list has one entry per box.** `["first", "second"]` is two boxes, one after the
  other, the same as Susie's and Ralsei's lines in `datafiles/loc/game_over.json`
  (lines 13-32). Between the entries the engine puts `{p}{c}`: wait for the player, then
  clear (`scripts/dialogue_system/dialogue_system.gml:18-26`).
- **`{br}`** breaks the line. The text is typed large, starting near the left edge of
  the screen (`objects/o_gameover/Step_0.gml:56`), so keep each line short: about fifteen
  letters, like the engine's.
- **`{voice(snd_text)}`** sets the typing sound for the rest of the text. `snd_text` is
  the voice Berto was given in
  [Making Berto a party member, Step 5](berto-party-member.md#step-5-a-face-and-a-voice);
  if you gave him his own blip, put its name here instead.
- **If more than one party member has a line**, one is picked at random
  (`array_shuffle`), so with Susie and Berto in the party, sometimes Susie speaks and
  sometimes Berto.

The engine keeps its own lines in `game_over.json` so that they can be translated
(`loc()`, [A save point and music, Step 3](save-and-music.md#step-3-placing-it-with-a-name-and-a-line-of-text)).
Writing Berto's text straight in the code is simpler for a game in one language.

**Test:** with `att: 30` back for a moment (Step 2), lose with Berto in the party. After
**GAME OVER** appears, Berto's two boxes are typed one after the other, and then the
choice appears. Put `att: 2` back.

!!! tip "Keep a list of what you change in the engine"
    `o_gameover` and `o_world` belong to the engine. If one day you copy your game into
    a newer version of the engine, those changes are not carried over by themselves.
    A short text file in your project listing each change (object, event, what and why)
    makes that an afternoon's work instead of a mystery.

---

## Step 4 — A song for game over

1. **Create → Sound**, name it **`mus_gameover`**, and load
   [`mus_gameover.wav`](../audio/mus_gameover.wav) or a song of your own, as in
   [A save point and music, Step 5](save-and-music.md#step-5-bringing-in-your-songs).
2. Open **`o_gameover`** and its **Step** event. Find the block for frame 200 (lines
   33-36) and change only the name of the song, from `mus_defeat` to **`mus_gameover`**.
   Leave the rest of the event as it is. The whole block then reads:

    ```gml
    // objects/o_gameover/Step_0.gml (o_gameover, Step), the block at lines 33-36
    	if timer == 200 {
    		music_play(mus_gameover, 0, true)   // <-- changed: was mus_defeat
    		state = 3
    	}
    ```

`music_play(song, slot, loop)` plays the song on slot 0, the room's slot, and `true`
makes it loop ([How the engine plays music](save-and-music.md#how-the-engine-plays-music)).
CONTINUE stops slot 0 (`objects/o_gameover/Step_0.gml:85-86`), and the room you
continue in starts its own song with its `o_dev_music`.

GIVE UP keeps the engine's `mus_darkness`. The game closes when that song ends
(`objects/o_gameover/Step_0.gml:113-115`), so a song you put there must **not** loop.

**Test:** lose once more (Step 2). The new song starts as **GAME OVER** appears, loops
while you choose, and stops when you choose CONTINUE.

---

## Step 5 — A small fix: choose before confirming

On the choice, nothing is selected at first (`selection = -1`,
`objects/o_gameover/Create_0.gml:14`). If the player presses ++z++ **before** pressing
++left++ or ++right++, the screen leaves the choice (`objects/o_gameover/Step_0.gml:76-79`)
but neither CONTINUE (`:81`) nor GIVE UP (`:96`) runs, because neither was chosen. The
game stays on that screen for ever, and the player has to close it.

The fix is to accept ++z++ only once something is chosen. In the same **Step** event of
**`o_gameover`**, find the block `if state == 4` (lines 67-80) and add
`&& selection != -1` to the line with `INPUT_VERB.SELECT`. Leave the rest of the event
as it is. The whole block then reads:

```gml
// objects/o_gameover/Step_0.gml (o_gameover, Step), the block at lines 67-80
if state == 4 {
	if ui_alpha < 1
	    ui_alpha += .05
	
	if InputPressed(INPUT_VERB.LEFT) 
        selection = 0
	else if InputPressed(INPUT_VERB.RIGHT) 
        selection = 1
	
	if InputPressed(INPUT_VERB.SELECT) && ui_alpha > .5 && selection != -1 {   // <-- changed
		timer = 0
		state = 5
	}
}
```

**Test:** lose, and when the choice appears press ++z++ straight away. Nothing happens.
Press ++left++: the soul moves next to CONTINUE, and ++z++ now works.

---

## Before exporting

Exporting makes a copy of the game that runs on its own. Three things in the project are
fine while you build, but not in a copy for other people:

- **The debug console** works in the exported game too. `o_world` turns it on for every
  build (`global.console_enabled = true`, `objects/o_world/Create_0.gml:31`) and creates
  it when the game starts (`objects/o_world/Other_2.gml:21-22`). A player holding
  ++tab++ could jump to any room or win any fight. Step 6.
- **The name, version and icon** of the exported game are still the engine's. Step 7.
- **Your test save files.** Exporting the game does not require deleting your progress. Test the exported build in an empty slot or a separate system profile. Depending on the target and configuration, it may read the same local save location as your development build. Do not bundle local test saves in a release.

Two keys stay in every build, and that is fine for players: ++f4++ switches between a
window and full screen, and ++f2++ restarts the game (`objects/o_world/Step_0.gml:6-12`).

---

## Step 6 — The console only while you build

GameMaker has a built-in constant, **`GM_build_type`**, that is `"run"` when the game is
started from GameMaker with **Run** and `"exe"` in an exported game. The engine uses it
already, in its input library (`scripts/InputDefineVerb/InputDefineVerb.gml:34`).

Open **`o_world`** and its **Create** event (as in
[Making Berto a party member, Step 3](berto-party-member.md#step-3-register-him), but the
**Create** event this time, not Game Start). Change only line 31, from `true` to the
test below, and leave the rest of the event as it is:

```gml
// objects/o_world/Create_0.gml (o_world, Create), line 31
global.console_enabled = (GM_build_type == "run")   // <-- changed: was true
```

Now the console works when you press **Run** in GameMaker, as before, and does not exist
in the exported game.

**Test:** press **Run**: ++tab++ + ++h++ still shows the console's help. The other half
of the test is in Step 8.

---

## Step 7 — Name, version and icon

The settings of the Windows game are in the **Game Options**, on the **Windows** page.
In the project they are kept in `options/windows/options_windows.yy`, and right now they
still describe the engine:

| Setting | Now (in `options_windows.yy`) | For our game |
|---|---|---|
| Display name | `Totally Lit DELTARUNE Engine` (line 14) | **`Beyond the Door`** |
| Version | `0.8.0.0` (line 34) | **`0.1.0.0`**, to match `GAME_VERSION` `v0.1.0` from [How the game starts, Step 5](how-the-game-starts.md#step-5-your-games-name-and-version) |
| Company | `YoYo Games Ltd` (line 7) | your name |
| Product | `Created with GameMaker` (line 23) | **`Beyond the Door`** |
| Description | `A GameMaker Game` (line 11) | one line about the game |
| Copyright | empty (line 8) | for example, `(c) 2027 your name` |
| Executable name | `${project_name}.exe` (line 16), the project's name | leave it, or type `BeyondTheDoor.exe` |
| Icon | the engine's, `options/windows/icons/icon.ico` (line 17) | an icon of your own |

1. Open the **Game Options** and choose **Windows**.
2. Fill in the fields in the right-hand column. The version has **four** numbers
   separated by dots; `GAME_VERSION` in the `game_info` script has three and a `v`.
   They are separate: `GAME_VERSION` is what the chapter select shows, and this one is
   what Windows shows in the file's properties. Change both when you make a new version.
3. For the icon, the field takes an **`.ico`** file. Many free image editors can save
   a picture as `.ico`; a 256 × 256 picture of the save crystal or Berto's face works
   well, and pixel art stays sharp if you enlarge it by a whole number (×8, ×16)
   before saving.
4. Leave **Interpolate colours between pixels** off (line 20), so the pixel art stays
   sharp, as in [Drawing the bedroom](drawing-the-bedroom.md).

!!! note "What I could and could not check here"
    The values in the middle column are in the engine's file, at the lines given. The
    names of the fields in the Game Options window are as I expect them from those
    values; I have not checked their exact labels in the GameMaker window.

---

## Step 8 — Making the executable

### Windows

1. In GameMaker's **Targets** (the platform settings at the top of the window), choose
   **Windows**. If GameMaker offers to download what Windows builds need, accept.
2. Choose **Build → Create Executable** (or the **Create Executable** button next to
   **Run**).
3. GameMaker asks where to save the game and in what form. Choose the **zip**: a single
   file that you unzip and run, with nothing to install. Give it a name like
   `BeyondTheDoor-0.1.0`.
4. Wait for the build to finish. The first one takes a while.

**Test it as a player would.**

5. Unzip the file into a new folder, **close GameMaker**, and double-click the `.exe`.
6. The window title says **Beyond the Door**, and the `.exe` has your icon.
7. Hold ++tab++ + ++h++: nothing happens. The console is gone (Step 6).
8. Play from the chapter select to the mushroom cave, save at the crystal, close the game,
   open it again and load the file. Lose to Lumo if you have the patience.
9. If you can, try it on another computer: copy the zip there, unzip and run it.

!!! warning "Windows may warn about an unknown program"
    A game you made is not signed by a company Windows knows, so on another computer
    Windows may show a warning before it runs, with a way to run it anyway. That is
    expected for any small home-made game. Tell the friends you give it to, so they are
    not surprised.

!!! note "What I could not check here"
    The names **Targets**, **Build → Create Executable** and the zip option are how
    GameMaker describes them in its manual and in recent versions; menus move between
    versions, so look for those words if yours are elsewhere. Exporting may also depend
    on your GameMaker licence: check that yours covers exporting for Windows.

---

### Ubuntu (Linux)

Use the **Ubuntu** target (for example, **GMS2 VM**) instead of Windows. Configure it using [GameMaker's Ubuntu setup guide](https://gamemaker.io/en/help/articles/setting-up-for-ubuntu). Check the Ubuntu game options, name and icon separately from Windows.

1. Choose **Build → Create Executable**. For a standalone x86-64 Linux release, select **AppImage** if offered. GameMaker's [Compiling documentation](https://manual.gamemaker.io/lts/en/Introduction/Compiling.htm) distinguishes the Ubuntu AppImage (standalone distribution) from the ZIP option (Steam Runtime distribution).
2. If you generated an AppImage, open a terminal in the output directory and run (replace the filename with your own):

    ```bash
    chmod +x ./BeyondTheDoor.AppImage
    ./BeyondTheDoor.AppImage
    ```

3. If you generated a ZIP instead, first inspect it:

    ```bash
    file BeyondTheDoor.zip
    unzip -l BeyondTheDoor.zip
    ```

    If it is an ordinary ZIP archive, extract it into a new folder and keep the included files together. Use `file` to identify the executable and run it from that folder if it is compatible with the installed runtime. A Steam Runtime package is not necessarily a standalone ZIP that you can simply double-click. If the archive cannot be opened or the game cannot run, build an AppImage if your platform supports it instead.

4. Close GameMaker and test chapter selection, a fresh save, loading that save, audio, the first fight, and the disabled debug console. Repeat on the intended Ubuntu system if possible.

I checked the export instructions against the GameMaker documentation; I have not built or launched this game's Ubuntu package.

---

## Why not a web version, yet

GameMaker can also export a game that runs in a web browser (the **HTML5** target).
This engine is not ready for it. When the game starts, `o_world` works out how big to
make the window from the size of the **whole screen**
(`objects/o_world/Other_2.gml:24-38`) and asks for a window of that size
(`scripts/borders/borders.gml:95-113`). On a 1920 × 1080 screen that is a 1280 × 960
window (`objects/o_world/Other_2.gml:29` and `scripts/borders/borders.gml:97`). In a
browser tab, which is smaller than the screen, that picture does not fit, and the bottom
of the game is cut off.

Making it fit means changing how the engine sizes its window when it runs in a browser.
That is a larger change than this chapter, so this part targets native Windows and Ubuntu builds.
I have not exported this game to HTML5 myself.

---

## Testing checklist

- [ ] The crystal in the mushroom cave says **Mushroom Cave** and saves.
- [ ] Losing after saving there: the soul breaks, **GAME OVER** appears, Berto speaks, the game over song plays.
- [ ] ++z++ before choosing does nothing; ++left++ and then ++z++ is CONTINUE.
- [ ] CONTINUE puts the party, with Berto and full HP, in the mushroom cave, with Lumo there.
- [ ] GIVE UP types its text, plays a short song and closes the game.
- [ ] Losing with no save sends Kris alone to the bedroom.
- [ ] Lumo's spores are back to **`att: 2`**.
- [ ] In **Run**, the console still works; in the exported game, it does not.
- [ ] The exported game says **Beyond the Door**, has the intended icon where supported, and runs with GameMaker closed on the target platform.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| Lumo's spores still hit very hard | `att: 30` is still in `o_turn_lumo`'s Step (Step 2) |
| You can never lose to Lumo | `att` is 2, as it should be: use `att: 30` only for the test (Step 2) |
| CONTINUE sends the party to the bedroom | No file was saved in the slot, so the new-file defaults were loaded (*What CONTINUE brings back*); save at a crystal first |
| CONTINUE sends you to an engine test room, with Susie and Ralsei | You jumped with ++tab++ + ++r++ before choosing the chapter, so the defaults are the engine's (Step 2) |
| CONTINUE puts the party in another room than the last crystal | The slot holds a file saved somewhere else; CONTINUE loads the last file saved **or loaded** |
| The game over screen stays on the choice and does nothing | Step 5 is missing, and ++z++ was pressed before choosing |
| Berto says nothing | Berto is not in the party, or the four lines are not in `o_gameover`'s **Create** event (Step 3) |
| The game stops when the game over screen opens | A typo in the four new lines, such as a missing comma between the two strings or a missing `]` (Step 3) |
| The engine's game over song still plays | `mus_defeat` is still in the frame-200 block of the Step event (Step 4) |
| GIVE UP never closes the game | The song at GIVE UP loops; the game closes only when it ends (Step 4) |
| The console still works in the exported game | Line 31 of `o_world`'s Create still says `true` (Step 6) |
| The window title still says *Totally Lit DELTARUNE Engine* | The display name was not changed in the Game Options for the target you built (Step 7) |
| The bottom of the game is cut off | You exported for a browser; see *Why not a web version, yet* |

I checked every step against the engine's source, and listened to the example song only
as a file, not inside a game. I have not built this chapter in GameMaker, and I have not
made an executable of this game myself. If something on screen does not match, treat it
as a bug in this chapter and please tell me.

---

## Left for later

- **A GAME OVER picture of your own.** The words are the sprite `spr_ui_gameover`,
  320 × 90, drawn twice as big (`objects/o_gameover/Draw_64.gml:24`); the engine finds
  it by the name in `datafiles/loc/game_over.json` (lines 2-4). Drawing over it, or
  making a new sprite and putting its name there, changes the picture.
- **Losing on the map.** In the optional part, hazards on the map can take HP too, and
  a party with nobody above 1 HP goes to the same screen
  ([Hazards, chases and dodging](../overworld/hazards-and-chases.md#overworld-game-over-dodge_gameover)).
- **The parts of the start still borrowed from the engine**: a logo of your own, your
  own chapter icon, marking the chapter as completed with `save_complete` (the first story ending is implemented in [Chapter 24](../overworld/light-and-dark-world.md#step-4b-finish-grandmas-errand)), and a second
  chapter ([How the game starts, Left for later](how-the-game-starts.md#left-for-later-chapters)).
- **A smaller download.** The exported game still carries the engine's example rooms,
  enemies and songs. Removing them from the project makes the zip smaller, but it is
  easy to remove something the engine still needs, so do it with a copy of the project.
- **Other computers.** GameMaker can also export for other platforms, including macOS. This chapter covers Windows and Ubuntu.


!!! success "Checkpoint — Chapter 17"
    Test defeat before and after saving. CONTINUE must load the expected room; restore Lumo's normal damage after deliberate loss tests. Export to your target, run outside the IDE, and check that the developer console is unavailable in that export. Keep the editable build and exported release separately.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The first playable version is ready. Continue to [Climbing and traversal](../overworld/climbing.md) to expand the caves along the main route. You will return to the Light World through Forgotten Gate in [Chapter 24](../overworld/light-and-dark-world.md). Keep the exported version and a Git checkpoint.
