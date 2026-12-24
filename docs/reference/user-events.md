# Reference: User Events in the engine

A **User Event** is an event that GameMaker never runs by itself. It runs only when some
code calls `event_user(n)` on that instance, and then it runs at once, before the next
line of that code. Each object has sixteen of them, **User Event 0** to **User Event 15**,
saved on disk as `Other_10.gml` to `Other_25.gml`.

The number means nothing to GameMaker. Each object decides what its own User Event 0
or 2 is for, and whoever calls `event_user(n)` has to know. So "User Event 0" is
*interact* on a sign and *the turn is being set up* on a turn object. This page lists,
object by object, what each User Event means in the tlDR Engine, and who calls it.

How events work in general (Create, Step, Draw, Alarms) is in
[GameMaker in twenty minutes](../getting-started/gamemaker-basics.md#events).

---

## How to add one

In the object editor: **Add Event → Other → User Events → User Event 0** (or the number
you need). If the object has a **Parent** that already has that User Event, GameMaker
offers to call the parent's code first: accept, and it writes `event_inherited()` as the
first line. Without that line, your User Event **replaces** the parent's
([Parent and `event_inherited()`](../getting-started/gamemaker-basics.md#parent-and-event_inherited)).

!!! tip "Most of the time you do not write one"
    For the things you press ++z++ on and the triggers you walk into, the engine's User
    Event already calls a function stored in a variable (`interaction_code`,
    `trigger_code`). You set that function in the instance's **Instance Creation Code**
    and leave the User Event alone. The book does it that way in every chapter. You only
    write User Events yourself for **intros** and **turn objects**.

---

## Things you press ++z++ on

When the player presses the select key (++z++ or ++enter++), the leader looks a few
pixels ahead, from 2 to 14 pixels in the direction it faces, for instances of
`o_ow_interactable` or `o_actor_interactable` (or their children), and runs
**User Event 0** on each one it finds, if the player can move at that moment
(`objects/o_actor/Step_0.gml:98-107`). So for all of these, **User Event 0 = interact**.

| Object | Its User Event 0 does | Where |
|---|---|---|
| `o_ow_interactable` | runs `interaction_code` with `interaction_args`. Both start empty (`objects/o_ow_interactable/Create_0.gml:3-4`) | `objects/o_ow_interactable/Other_10.gml:1` |
| `o_ow_npc` | has no User Event 0 of its own, so it runs its parent's, `o_ow_interactable`: your `interaction_code` | (inherited) |
| `o_ow_sign` | `dialogue_start(text)`. It **replaces** the parent's, so on a sign only `text` counts, not `interaction_code` | `objects/o_ow_sign/Other_10.gml:1` |
| `o_ow_save` | shows its `text`, if any, and plays the heal sound. When that text box is gone, its End Step heals the party and opens the save menu | `objects/o_ow_save/Other_10.gml:1-6`, `objects/o_ow_save/Step_2.gml:3-11` |
| `o_ow_chest` | opens the chest: gives its item, or says it is empty, and remembers that it was opened | `objects/o_ow_chest/Other_10.gml:1-28` |
| `o_actor_interactable` | runs `interaction_code` with `interaction_args`, for an *actor* you can talk to (one that walks, like a party member) | `objects/o_actor_interactable/Other_10.gml:1-2` |

Where the book uses it: the bed, the desk and Grandma
([The bedroom](../your-game/the-bedroom.md), [Leaving home](../your-game/leaving-home.md)),
Berto in the cave ([Berto joins the party](../your-game/berto-joins.md)), the save
crystal ([A save point and music](../your-game/save-and-music.md)), and the NPCs of
[NPCs and dialogue](../overworld/npcs-and-dialogue.md).

---

## Triggers: walking into an area

`o_trigger` checks every frame whether the leader is inside it
(`objects/o_trigger/Step_0.gml:1-11`).

| Object | User Event | Means | Called |
|---|---|---|---|
| `o_trigger` | **0** | **the leader walked in**: sets `triggered` and runs `trigger_code` (`objects/o_trigger/Other_10.gml:1-5`) | once, the first frame the leader overlaps it (`objects/o_trigger/Step_0.gml:2-5`). With `controlled_activation`, which is `true` by default, only while the player can move (`objects/o_trigger/Create_0.gml:3`) |
| `o_trigger` | **1** | **the leader walked out**: runs `trigger_exit_code` (`objects/o_trigger/Other_11.gml:1-4`) | the frame the leader is no longer inside (`objects/o_trigger/Step_0.gml:10-11`) |
| `o_trigger_warp` | **0** | first the parent's (`event_inherited()`), then the door: plays `enter_sound`, fades to black, freezes the leader and sets **Alarm 0** to 8 frames (`objects/o_trigger_warp/Other_10.gml:2-13`). Alarm 0 changes the room and puts the party on the marker (`objects/o_trigger_warp/Alarm_0.gml:1-20`) | as for `o_trigger` |

While the leader stays inside, `trigger_step_code` runs every frame
(`objects/o_trigger/Step_0.gml:7-8`). The three functions start empty
(`objects/o_trigger/Create_0.gml:6-8`), and you set them in Instance Creation Code, as
in [The bedroom, Step 6](../your-game/the-bedroom.md#step-6-the-opening-text) and
[The fall, Step 4](../your-game/the-fall.md#step-4-the-landing).

---

## Intros

| Object | User Event | Means | Called |
|---|---|---|---|
| `o_intro` (and every intro, its children) | **0** | **play the intro**. In `o_intro` it is empty: each intro writes its own, and it must end with `room_goto(target_room)` (`objects/o_intro/Other_10.gml:1-2`) | by `__intro_init()`, which first sets `target_room` to the save select (`objects/o_intro/Create_0.gml:3-10`). When the player picks a chapter, the chapter's `exec` creates the intro and calls `__intro_init()` (`scripts/chapter_select/chapter_select.gml:61-73`) |
| `o_intro_none` | **0** | goes straight on: its whole User Event 0 is one `room_goto` | `objects/o_intro_none/Other_10.gml:1` |

Your own: `o_intro_door` in
[How the game starts, Step 4](../your-game/how-the-game-starts.md#step-4-a-title-card-of-your-own).

---

## Battles: the turn object

A turn object (a child of `o_turn`) gets three User Events from the battle controller,
`o_enc`, always in this order:

| User Event | Means | Called by `o_enc` |
|---|---|---|
| **0** | **set up the turn**: in `o_turn`, it counts how many turn objects of the same kind there are (`objects/o_turn/Other_10.gml:1-17`). Yours sets `timer_end` here | when the enemies' part of the round begins, as their speech bubbles appear, before the box (`objects/o_enc/Step_0.gml:277-283`) |
| **2** | **the box and the soul exist**: in `o_turn`, it picks a `pattern` (`objects/o_turn/Other_12.gml:1-17`) | right after creating the box and the soul (`objects/o_enc/Step_0.gml:336-348`) |
| **1** | **the turn starts**: in `o_turn`, it sets `turn_started` (`objects/o_turn/Other_11.gml:1-2`). The place to create bullets that should all appear at once | on the first frame the box has finished appearing (`objects/o_enc/Step_0.gml:362-371`) |

All the details, with the timer and the patterns, are in
[the turn object reference](turn-object.md). Your own: `o_turn_lumo` in
[The first fight, Step 4](../your-game/the-first-fight.md#step-4-lumos-attack).

### Bullets

| Object | User Event | Means | Called |
|---|---|---|---|
| `o_enc_bullet` | **0** | **it hit the soul**: checks the colour rules, gives the soul its invincibility time and damages the party (`objects/o_enc_bullet/Other_10.gml:1-17`) | by the soul, when it touches a bullet (`objects/o_enc_soul/Step_0.gml:45-47`) |
| `o_enc_bullet` | **1** | **draw it**: tints it by colour and draws it (`objects/o_enc_bullet/Other_11.gml:1-7`) | by its own Draw event, inside the box or outside it (`objects/o_enc_bullet/Draw_0.gml:13` and `:21`) |

A bullet of your own can replace User Event 1 to draw itself differently, and keep
User Event 0 as it is.

---

## Actors and enemies on the map

| Object | User Event | Means | Called |
|---|---|---|---|
| `o_actor` | **0** | runs `interaction_code` (`objects/o_actor/Other_10.gml:1`), which starts empty (`objects/o_actor/Create_0.gml:47-48`) | when the actor is an interactable the leader faces, as above |
| `o_actor` | **1** | sets up the record of positions that a follower walks along (`objects/o_actor/Other_11.gml:1-11`) | when the party is moved to a marker, as through a door (`party_leader_warp`, `scripts/party_scripts/party_scripts.gml:85`), and when a follower is created (`:100`) |
| `o_actor` | **2** | loads a party member's sprites (walking, ball, landed, slide) from their data (`objects/o_actor/Other_12.gml:1-17`) | by `actor_create` (`scripts/actors_scr/actors_scr.gml:11`) and by `party_member_create` (`scripts/party_scripts/party_scripts.gml:101`) |
| `o_actor_e` | **3** | finds its chase zone, for an enemy that chases (`objects/o_actor_e/Other_13.gml:1-8`) | one frame after it is created: its Create sets Alarm 0 to 1 (`objects/o_actor_e/Create_0.gml:36`), and Alarm 0 calls it (`objects/o_actor_e/Alarm_0.gml:2`) |

User Event 2 of `o_actor` is where the ball, landing and sliding sprites of
[A new character](../your-game/berto-sprites.md) are read: the engine runs it for every
party member, so you never call it.

---

## Engine only

These exist and you may see them in the engine's code, but nothing in this book asks you
to call or change them.

| Object | User Event | Means | Called |
|---|---|---|---|
| `o_world` | **0** | loads the fonts for the current language (`objects/o_world/Other_10.gml:1-17`) | in Game Start (`objects/o_world/Other_2.gml:147`) and when the language changes (`scripts/loc/loc.gml:138`) |
| `o_dev_musiccontrol` | **0** | starts the song a slot should be playing, if it is a different song (`objects/o_dev_musiccontrol/Other_10.gml:1-8`) | by `music_update()` (`scripts/music/music.gml:1-3`) |
| `o_enc` | **1** | resets the battle menu for a new round (`objects/o_enc/Other_11.gml:1-31`) | after the enemies' attack, before the next round (`objects/o_enc/Step_0.gml:414`), and at the win (`:448`) |
| `o_actor_mover` | **0** | works out the next part of a scripted walk (`objects/o_actor_mover/Other_10.gml:1-9`) | by `actor_move` (`scripts/actors_scr/actors_scr.gml:188`), which `cutscene_actor_move` uses |
| `o_gameover` | **0** | **CONTINUE**: stops the music, loads the save slot and goes to the room saved in it (`objects/o_gameover/Other_10.gml:3-8`) | when CONTINUE has faded to white (`objects/o_gameover/Step_0.gml:93-94`), or when ++z++ is pressed five times while the soul breaks (`:42-43`). [Game over, and exporting the game](../your-game/game-over-and-export.md#how-game-over-works) follows it |

---

## Calling a User Event yourself

`event_user(n)` runs User Event `n` of the instance that is running the code, right
away. To run it on another instance, wrap it in `with`, as the leader does with the
things it faces (`objects/o_actor/Step_0.gml:105-107`):

```gml
with some_instance {
    event_user(0)
}
```

In this book you never need to: the engine calls every User Event on this page for you.
