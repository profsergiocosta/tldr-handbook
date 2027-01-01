# What kind of game is this

!!! info "Before you begin"
    No engine or GameMaker knowledge is required. You do not need to play an existing game first.

Before any GameMaker: this chapter is about the **game style** the engine builds. If you have never played DELTARUNE or Undertale, read it first. The genre makes assumptions that are invisible from the outside, and the engine's design looks arbitrary until you know what it is modelling. If you have played them, skim it: it names things the rest of the book uses.

You do not need to write anything here. A few field names appear in passing, such as `mercy` or `can_spare`; they are there so you recognise them later, and the objects behind each idea come in [How a fight works](../battle-system/overview.md).

---

## Two worlds

A DELTARUNE-style game moves between two worlds:

- the **Light World**, the ordinary town: school, home, a small menu (ITEM, STAT, CELL), characters in everyday clothes;
- the **Dark World**, the fantasy places: bigger menus, equipment, magic, and the battles this book spends most time on.

![Light and Dark World settings in two connected rooms of one game](../images/getting-started/preview/two-worlds.svg)

The engine treats them as a setting of each room, not as two games. One object in the room says which world it is, and the sprites, the menu and the equipment follow ([The bedroom](../your-game/the-bedroom.md#step-1-an-empty-light-world-room) introduces it; [Light World and Dark World](../overworld/light-and-dark-world.md) has the details).

---

## Every fight is a conversation

A tlDR battle is a hybrid of two things that do not normally mix: a **turn-based menu** and a **bullet hell** — a real-time dodging game.

The important difference from a traditional RPG is that **you are almost never required to kill anything**. Many fights offer two main ways to win:

- **Violent** — reduce the enemy's HP to zero (`Fight`).
- **Peaceful** — convince the enemy to stop fighting and spare it (`Act` + `Spare`).

The genre is designed so the peaceful route is *equally valid*, sometimes more interesting. That changes the player's question from "how do I win" to "how do I make this creature stop fighting me".

## The menu

Each party member gets a row of **five buttons** (`objects/o_enc/Create_0.gml:82`):

| Button | What it does |
|---|---|
| **FIGHT** | Real damage. Reduces `hp`. |
| **ACT** *or* **MAGIC** | One shared slot. It is **ACT** for a character who has the `item_s_act` spell, and **MAGIC** otherwise. |
| **ITEM** | Use an inventory item. |
| **SPARE** | Succeeds on a sparable enemy with `mercy >= 100`. Earlier attempts may increase MERCY. |
| **DEFEND** | The defending ally takes roughly 2/3 of the usual damage and the party gains TP. Grazing eligible bullets can shorten attacks. |

!!! warning "Only Kris has ACT"
    In the shipped party data, only Kris carries `item_s_act` (`scripts/party_init/party_init.gml:206`). Susie, Ralsei and Noelle show **MAGIC** in that slot instead. If you test a fight with Susie selected and cannot find the ACT button, that is why — not a bug.

    To give the other characters an enemy-specific action, use the sibling field `acts_special`, which has one entry per character name and appears inside their MAGIC menu. There is a worked example on the virovirokun in `scripts/enc_enemies/enc_enemies.gml:239`.

Except for DEFEND, which is applied immediately when selected, choices are resolved in a fixed order regardless of the order you picked them (`objects/o_enc/Create_0.gml:126`):

```text
act → item → power → spare → fight
```

## MERCY, the hidden bar

Every enemy has an internal **MERCY** value from 0 to 100. At 100, **SPARE** succeeds if the enemy can be spared.

Two things are easy to confuse:

- **`mercy`** (number, 0–100) — this is what **allows a successful SPARE**. The engine literally checks `_enemy.mercy >= 100` (`objects/o_enc/Create_0.gml:184`).
- **`can_spare`** (**boolean**, default `true`) — whether this enemy is sparable *in principle*. If `false`, the MERCY bar is drawn crossed out and failed attempts give no MERCY. The current SPARE success check tests the numeric MERCY value directly, so do not raise MERCY to 100 on an intentionally unspareable enemy.

!!! danger "`can_spare` must be a bool, not a function"
    The engine reads it in direct boolean context, every frame, while drawing the bar (`objects/o_enc/Draw_64.gml:229`) and again in `scripts/enc_actions/enc_actions.gml:369`. A method there crashes at runtime. If you want "only sparable when full", that is already the default — leave `can_spare = true`.

What makes a peaceful ending possible:

- Using the **right ACT** for that specific enemy, sometimes several in sequence.
- Leaving the enemy at **low HP** without killing it. With `low_hp_tired = true` (the default) and HP below `low_hp_tired_threshold` (default `1/2`), it can become **TIRED** — a separate state that pacifying spells look for, not an automatic increase in MERCY.
- Failing to spare: if `can_spare` is true, each failed attempt still adds `mercy_add_pity_percent` (default **20**).

## ACTs are where the character lives

An ACT is not a generic verb. It is written **for that creature**, and it is usually funny, strange, or revealing.

Think of it as an interactive mini-dialogue disguised as a menu: instead of *reading* about the enemy, the player *investigates* it by trying things until something works. That is the whole puzzle.

## The dodging phase does two jobs

Once everyone has chosen, the fight goes visual — the black box, the soul, the bullets. That phase is:

1. **Mechanical** — the enemy's turn. It attacks with a bullet pattern you have to dodge.
2. **Characterisation** — the *shape of the pattern* reflects the creature. A nervous enemy fires slowly and without aim. A furious one fires fast and dense. A playful one makes something silly and almost decorative.

The bullet pattern is not just a reflex test. It is the enemy talking.

## Bullet colours are rules, not physics

This is where tlDR differs most from what people assume.

**The soul never changes.** It is always red and always moves the same way: free in four directions, no gravity, no jump (`enum SOUL_COLOR { RED }`, `objects/o_enc_soul/Create_0.gml:23`). **There is no platforming mode.**

What has colour is the **bullet**, and the colour is a rule about **when that bullet hurts** (`objects/o_enc_bullet/Other_10.gml`):

| `BULLET_COLOR` | Hurts when | What it demands |
|---|---|---|
| **`SOLID`** (default) | always, on contact | dodge — get out of the way |
| **`BLUE`** | only if the soul is **moving** | **stand still** while it passes |
| **`ORANGE`** | only if the soul is **still** | **keep moving** |

![Contact outcomes for solid, blue and orange bullets, comparing a stationary and moving soul](../images/getting-started/preview/bullet-colour-rules.svg)

`BLUE` and `ORANGE` are mirror images. The player's mental model is "freeze" versus "never stop", and that gives you rhythm variety without inventing new mechanics.

Three non-obvious consequences:

- **`destroy` only applies to `SOLID`.** A blue or orange bullet passes through the soul and keeps existing after hitting.
- **Only `SOLID` bullets grant graze** (`objects/o_enc_soul_grazer/Step_0.gml:12`), so blue and orange give no TP and do not shorten the turn.
- Colours mix freely in one turn. Each bullet carries its own rule.

## The loop, in one sentence

> *"Choose an action → see the result → dodge the counterattack → repeat, until the enemy is ready to be spared (or out of HP)."*

![The battle loop from action selection through resolution and dodging, with victory and game over exits](../images/getting-started/preview/battle-loop.svg)

Conscious decision followed by real-time reflex. That is why the genre is sometimes called **turn-based bullet hell**: an RPG in your head, a shooter in your fingers.


---

## Time is counted in frames

The game runs at **30 frames per second**, and every duration in this book is given in frames: 30 frames is one second. This trips people up, because most GameMaker material assumes 60.


!!! success "Checkpoint — Chapter 1"
    Explain the difference between exploration and the menu/dodging phases of a battle, and how MERCY differs from HP. There is no project change to commit.

For a more detailed walkthrough of the commands, party actions, attack timing, dodging and two ways to win Lumo’s fight, see [How a fight works](../battle-system/overview.md#what-the-player-actually-does). You can read that conceptual section now or return to it during Chapter 15.

## Next

[Installation](installation.md): getting the engine open and running.
