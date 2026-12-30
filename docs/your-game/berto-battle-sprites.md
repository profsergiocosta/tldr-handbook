# Berto's battle sprites and icons

!!! info "Before you begin"
    Berto can join and follow in DARK rooms. Use the battle-sprite and icon ZIP, keeping the original names and frame counts. Test with an engine encounter if Lumo does not exist yet.

Berto has joined the party, and the next cave holds the first fight. Right now he would
fight **as Susie**: you registered him in
[Making Berto a party member](berto-party-member.md), and everything you did not set in
`party_m_berto` came from the base `party_m`, which holds Susie's battle sprites. This
chapter gives him a complete set of his own battle poses and menu icons, so using MAGIC,
ACT, ITEM, SPARE or DEFEND no longer switches him to an inherited character.

It is the biggest art job in this part, so it is done **one piece at a time**: first you
see him fight with the borrowed sprites, then you replace them in the order the battle
needs them, testing after each.

---

## How the engine finds a battle sprite

![Three entry types: sprite alone loops; sprite with true plays once and freezes; sprite with idle and speed plays once then switches to idle.](../images/berto/preview/battle-animation-entry-types.svg)


Overworld sprites are found **by name** (`spr_berto_down`). Battle sprites are not:
they are listed, directly as assets, in a struct called `battle_sprites` inside the
party member. Here is Noelle's, trimmed (`scripts/party_init/party_init.gml`, in
`party_m_noelle`):

```gml
battle_sprites = {
    idle:       spr_bnoelle_idle,
    hurt:       spr_bnoelle_hurt,
    attack:     [spr_bnoelle_attack, true],
    actend:     [spr_bnoelle_actend, "idle", 1],
    // ...
}
```

Each entry is one of three shapes:

| Shape | Meaning |
|---|---|
| `spr_x` | Just play this sprite (it loops). |
| `[spr_x, true]` | Play once and **freeze on the last frame**. |
| `[spr_x, "idle", 1]` | Play once, then **switch to another entry** (here `idle`) at the given speed. |

This is decided when the animation ends (`objects/o_actor/Other_7.gml`).

The keys, and when the battle asks for each:

| Key | When it is used |
|---|---|
| `idle` | Standing in battle. Also used to measure his height for centring (`party_getbattleheight`). |
| `hurt` | When he takes a hit. |
| `defeat` | When his HP is zero or below. |
| `attack` | During the attack (the FIGHT timing bar), and in the battle intro. |
| `attackready` | Once FIGHT has been chosen for him, while he waits for the attack to start. |
| `attack_eff` | The slash effect shown on the enemy when the attack lands. |
| `actready`, `act`, `actend` | ACT chosen for him, performing the act, returning to idle. |
| `spellready`, `spell` | A spell chosen, casting. |
| `itemready`, `itemuse` | An item chosen, using it. |
| `defend` | The Defend button. |
| `spare` | Sparing an enemy. |
| `victory` | When the fight is won. |
| `intro`, `introb` | The battle intro, depending on `s_battle_intro` (below). |

### What happens if an entry is missing

**An inherited entry is not a missing entry.** The base `party_m` already supplies
Susie's sprites, including `spellready` and `spell`. Setting only idle and attack
leaves the others pointing to Susie. Replace the whole struct in Step 3, then wire in
the dedicated poses in Step 4.

For most genuinely missing keys, the engine does not crash: when the battle asks for
a sprite the party member does not have, the actor **keeps whatever it was showing**
(`enc_party_set_battle_sprite`, `scripts/enc_scripts/enc_scripts.gml`). So a character
without an `act` sprite simply does not change pose when you ACT.

Three keys are different, because the engine reads them directly: **`idle`**,
**`hurt`** and **`defeat`**. Treat those, plus **`attack`** and **`attack_eff`**, as
required. I have not run a battle with them deliberately missing, so this is read from
the code, not tested.

!!! danger "Every sprite you name must exist"
    The struct refers to sprites as assets, not as text. If you write
    `spr_bberto_idle` and that sprite does not exist in the Asset Browser, the game does
    not show a placeholder: it fails. Create the sprite first, then add it to the
    struct.

### What `s_battle_intro` does

`s_battle_intro` in the constructor chooses how the battle begins
(`objects/o_enc_anim/Alarm_1.gml` and `Alarm_2.gml`):

| Value | Behaviour |
|---|---|
| `0` | Plays your `intro` sprite as the full intro. |
| `1` | No intro sprite; he goes straight to the `attack` pose. This is the base default. |
| `2` | Uses your `introb` sprite during the intro, then `attack`. |

Leave it at `1`. That way you need neither `intro` nor `introb`.

---

## An example set to start from

[A new character](berto-sprites.md#an-example-berto) has an example Berto for the
overworld. Here is the same Berto for the steps below: the six core sprites for Steps 2 and 3, enlarged six times. The remaining poses are in
[Step 4](#step-4-the-rest). Each row is one sprite:

![The example Berto's battle sprites, one per row: idle (two frames), hurt, defeat
(sitting on the floor), attackready (staff raised), attack (three frames of a swing)
and the attack effect (a star burst in three frames)](../images/berto/preview/battle_x6.png)

The attack, then back to idle:

![The example Berto swinging his staff and going back to standing](../images/berto/preview/attack_x8.gif)

The six core strips contain 11 frames. Use the overworld `spr_berto_right` standing pose as a reference for Berto’s proportions, palette and direction. The battle poses add the staff and expressions:

- **idle:** his staff (the weapon he gets in [Berto's stats, equipment and spell](berto-stats.md)) standing in front of him. Frame 1 is frame 0 with the upper body
  one pixel lower, so he seems to breathe.
- **attackready** and **attack:** the same body, with the staff in a different place
  in each frame (raised, swinging forward, down in front). The two swinging frames use
  the stride legs of the walk.
- **hurt:** the upper body pushed back two pixels, eyes shut and mouth open.
- **defeat:** the same head and outfit, drawn lower, sitting with the legs forward.
- **attack_eff:** three star shapes that grow and fade.

The real-size strips:

| Sprite | File | Size | Frames | Fps | Origin |
|---|---|---|---|---|---|
| `spr_bberto_idle` | [strip](../images/berto/spr_bberto_idle_strip2.png) | 24 × 40 | 2 | 6 | 10, 39 |
| `spr_bberto_hurt` | [strip](../images/berto/spr_bberto_hurt_strip1.png) | 24 × 40 | 1 | 0 | 10, 39 |
| `spr_bberto_defeat` | [strip](../images/berto/spr_bberto_defeat_strip1.png) | 24 × 40 | 1 | 0 | 10, 39 |
| `spr_bberto_attackready` | [strip](../images/berto/spr_bberto_attackready_strip1.png) | 28 × 40 | 1 | 0 | 10, 39 |
| `spr_bberto_attack` | [strip](../images/berto/spr_bberto_attack_strip3.png) | 36 × 40 | 3 | 10 | 10, 39 |
| `spr_bberto_attackeff` | [strip](../images/berto/spr_bberto_attackeff_strip3.png) | 32 × 32 | 3 | 15 | 16, 16 |

[Download the complete battle set and three icons (.zip)](../downloads/berto-battle.zip){ .md-button }

They follow the two rules of Step 2: every character sprite is **40 pixels tall** with
the origin at **10, 39**, so the poses share a ground anchor, and the effect
has its origin in the centre. They are 40 tall and not 46 like Noelle's because the
height only has to be the same for one character. Import them the same way as the
overworld strips; fewer frames than the engine's own (Noelle's idle has 5) is fine,
the animation just loops sooner.

---

## Step 1 — See him fight as Susie

Before drawing, confirm the pipeline works. Run the game and get Berto into the party:
talk to him in `room_dark_meeting`, as in [Berto joins the party](berto-joins.md), or
use Room Select to enter that DARK room and add him with ++tab++ + ++p++
(right arrow four times, ++enter++). Then start a fight with
++tab++ + ++e++ (Encounter Select) and pick any encounter of the engine's.

Berto fights, with Susie's sprites and Susie's placeholder icon. (If the game crashes the first time he attacks, with `weapon_element` in the error, he has no weapon: see the danger box in [Making Berto a party member](berto-party-member.md#step-2-the-data-struct), Step 2.) Use ++tab++ + ++w++ to
leave the fight. If this step fails, fix it before drawing anything.

---

## Step 2 — Replace `idle`, `hurt` and `defeat`

These three come first because the engine reads them directly.

### What to draw

Look at what the engine's own characters use, so yours are consistent:

| Sprite | Size (Noelle) | Frames | Fps | Origin |
|---|---|---|---|---|
| `spr_bnoelle_idle` | 26 × 46 | 5 | 6 | 14, 46 |
| `spr_bnoelle_hurt` | 32 × 46 | 1 | 0 | 15, 46 |
| `spr_bnoelle_defeat` | 23 × 46 | 1 | 0 | 11, 46 |

Two rules to copy:

- **The origin is at the feet**, as in the overworld (the ground anchor under the body, not necessarily at the centre of the whole canvas). Keep it in the **same place for all of a character's
  battle sprites**: if `idle` has the origin at `(14, 46)` and `attack` at `(30, 20)`,
  Berto jumps every time the sprite changes. A pixel of difference, like Noelle's
  `hurt`, is fine.
- Different poses may be **different widths** (Noelle's idle is 26 wide, her act is
  51 wide), but the **height stays the same** (46) so the feet stay on the ground.

Animated sprites use the Fps of the engine's own: about 6 for idle. `hurt` and
`defeat` are a single frame, so Fps does not matter for them.

### Wire them in

1. Create **`spr_bberto_idle`**, **`spr_bberto_hurt`** and **`spr_bberto_defeat`**, with
   the origin at the feet.
2. Open your script **`rpg_party`** and, in `party_m_berto`, add four lines below
   `s_name`, the ones marked `new`. The whole constructor then reads:

    ```gml
    // scripts/rpg_party/rpg_party.gml: party_m_berto
    function party_m_berto(_initialized_name) : party_m(_initialized_name) constructor {
        name = "Berto"
        action_letter = "B"
        obj = o_actor_berto

        // colours (used by the menu, the battle UI and the light effects)
        color     = #7EC85A
        darkcolor = #25431E
        iconcolor = #A4D86C

        // stats
        max_hp  = 80
        hp      = max_hp
        attack  = 10
        defense = 2
        magic   = 1

        // every fighter needs a weapon
        weapon = new item_w_wood_blade()

        // sprites: the name the engine uses to build every sprite name
        s_name = "berto"

        // battle
        s_battle_intro = 1    // <-- new
        battle_sprites.idle   = spr_bberto_idle    // <-- new
        battle_sprites.hurt   = spr_bberto_hurt    // <-- new
        battle_sprites.defeat = spr_bberto_defeat    // <-- new
    }
    ```

    This only works because each party member gets its **own** copy of the base
    `battle_sprites` struct. You are replacing three entries in Berto's copy; the other
    entries are still Susie's, and Susie is not affected.

3. Run, add Berto, start a fight. In the fight, Berto stands as himself. Take a hit on
   purpose (let an enemy attack) to see `hurt`, and let his HP reach zero to see `defeat`.

!!! warning "A mixed set will look off"
    While the other entries are still Susie's, he changes from his sprite to hers when
    he attacks, and the origins will not line up. That is expected. The next steps
    remove it.

---

## Step 3 — The attack

Now the fight itself: **`attackready`** (FIGHT highlighted), **`attack`** (the action)
and **`attack_eff`** (the slash on the enemy).

| Sprite | Size (Noelle) | Frames | Fps | Origin |
|---|---|---|---|---|
| `spr_bnoelle_attackready` | 23 × 46 | 1 | 0 | 11, 46 |
| `spr_bnoelle_attack` | 37 × 46 | 5 | 10 | 14, 46 |
| `spr_bnoelle_attackeff` | 44 × 45 | 4 | 15 | 22, 22 |

`attack_eff` is the exception to the feet rule: it is an **effect**, so its origin is its
**centre** (22, 22 on a 44 × 45 sprite), because it is drawn on top of the enemy.

In `party_m_berto`, replace the three individual battle-sprite assignments from Step 2
with a **complete struct** using the six imported sprites. Until Step 4, reuse our
existing poses for the other actions. This ensures that Berto remains Berto even if
you select MAGIC, ITEM, DEFEND or SPARE before drawing their dedicated poses. The whole
constructor then reads:

```gml
// scripts/rpg_party/rpg_party.gml: party_m_berto
function party_m_berto(_initialized_name) : party_m(_initialized_name) constructor {
    name = "Berto"
    action_letter = "B"
    obj = o_actor_berto

    // colours (used by the menu, the battle UI and the light effects)
    color     = #7EC85A
    darkcolor = #25431E
    iconcolor = #A4D86C

    // stats
    max_hp  = 80
    hp      = max_hp
    attack  = 10
    defense = 2
    magic   = 1

    // every fighter needs a weapon
    weapon = new item_w_wood_blade()

    // sprites: the name the engine uses to build every sprite name
    s_name = "berto"

    // battle
    s_battle_intro = 1
    battle_sprites = {
        act:         [spr_bberto_idle, true],
        actready:    spr_bberto_idle,
        actend:      [spr_bberto_idle, "idle", 1],
        attack:      [spr_bberto_attack, true],
        attackready: spr_bberto_attackready,
        defeat:      spr_bberto_defeat,
        defend:      spr_bberto_attackready,
        hurt:        spr_bberto_hurt,
        idle:        spr_bberto_idle,
        intro:       spr_bberto_idle,
        introb:      spr_bberto_idle,
        itemuse:     [spr_bberto_idle, "idle", 1],
        itemready:   spr_bberto_idle,
        spell:       [spr_bberto_attack, "idle", 1],
        spellready:  spr_bberto_attackready,
        victory:     spr_bberto_idle,
        spare:       [spr_bberto_idle, "idle", 1],
        attack_eff:  spr_bberto_attackeff,
    }
}
```

`attack` is `[sprite, true]`: it plays once and **freezes on its last frame**, which is
how the engine holds the pose at the end of the swing.

Test: in a fight, choose FIGHT for Berto (he takes his ready pose) and attack.

---

## Step 4 — The rest

The fallback poses in Step 3 make the battle safe to test, but a character should
show what action they are doing. Here are Berto's dedicated poses for magic, ACT,
items, defending, sparing and victory.

![Berto's remaining battle poses: left column from top to bottom, magic ready, magic cast, ACT ready, ACT and ACT end; right column, item ready, item use, defend, spare and victory](../images/berto/preview/actions_x6.png)

![Berto preparing and casting magic, then returning to idle](../images/berto/preview/spell_x8.gif)

### Import the remaining sprites

Every character frame in this set is **36 × 40**, with origin **10, 39** (the
same ground reference as the original battle poses). Choose **Bottom Centre**
and then adjust X and Y manually; the centre of a 36-pixel canvas is not the
character's anchor because it has extra room for the staff on the right.

| Sprite asset | File | Frame size | Frames | Fps | Purpose |
|---|---|---|---|---|---|
| `spr_bberto_spellready` | [strip](../images/berto/spr_bberto_spellready_strip1.png) | 36 × 40 | 1 | 0 | Magic selected; prepare the staff. |
| `spr_bberto_spell` | [strip](../images/berto/spr_bberto_spell_strip3.png) | 36 × 40 | 3 | 8 | Charge, cast and recover. |
| `spr_bberto_actready` | [strip](../images/berto/spr_bberto_actready_strip1.png) | 36 × 40 | 1 | 0 | Prepare to interact. |
| `spr_bberto_act` | [strip](../images/berto/spr_bberto_act_strip2.png) | 36 × 40 | 2 | 6 | Make an expressive gesture. |
| `spr_bberto_actend` | [strip](../images/berto/spr_bberto_actend_strip2.png) | 36 × 40 | 2 | 6 | Return to the standing pose. |
| `spr_bberto_itemready` | [strip](../images/berto/spr_bberto_itemready_strip1.png) | 36 × 40 | 1 | 0 | Prepare an item. |
| `spr_bberto_item` | [strip](../images/berto/spr_bberto_item_strip2.png) | 36 × 40 | 2 | 6 | Use an item. The bottle is a visual shorthand. |
| `spr_bberto_defend` | [strip](../images/berto/spr_bberto_defend_strip1.png) | 36 × 40 | 1 | 0 | Brace the staff across the body. |
| `spr_bberto_spare` | [strip](../images/berto/spr_bberto_spare_strip2.png) | 36 × 40 | 2 | 6 | Peaceful gesture, then return. |
| `spr_bberto_victory` | [strip](../images/berto/spr_bberto_victory_strip2.png) | 36 × 40 | 2 | 6 | Celebrate a win. |

They are included in the [complete ZIP](#an-example-set-to-start-from). Import each
strip into its own sprite asset. The `_stripN` suffix belongs to the filename only,
not to the GameMaker asset name in the first column.

### Give Berto a complete battle-sprite struct

Create this helper function in your existing `rpg_party` script, **outside** the
`party_m_berto` constructor. It returns a new struct each time the constructor calls
it. No sprite in this struct belongs to Susie or another party member.

```gml
function berto_battle_sprites() {
    return {
        act:         [spr_bberto_act, true],
        actready:    spr_bberto_actready,
        actend:      [spr_bberto_actend, "idle", 1],
        attack:      [spr_bberto_attack, true],
        attackready: spr_bberto_attackready,
        defeat:      spr_bberto_defeat,
        defend:      spr_bberto_defend,
        hurt:        spr_bberto_hurt,
        idle:        spr_bberto_idle,
        intro:       spr_bberto_idle,
        introb:      spr_bberto_idle,
        itemuse:     [spr_bberto_item, "idle", 1],
        itemready:   spr_bberto_itemready,
        spell:       [spr_bberto_spell, "idle", 1],
        spellready:  spr_bberto_spellready,
        victory:     [spr_bberto_victory, true],
        spare:       [spr_bberto_spare, "idle", 1],
        attack_eff:  spr_bberto_attackeff,
    }
}
```

Inside `party_m_berto`, replace the **whole** battle-sprite struct from Step 3
(or the individual assignments from an older version of this chapter) with these
two lines:

```gml
s_battle_intro = 1
battle_sprites = berto_battle_sprites()
```

The two intro entries deliberately reuse Berto's idle because `s_battle_intro = 1`
uses the attack pose for the intro. `spellready` is chosen when the spell is queued
(`scripts/enc_buttons/enc_buttons.gml:235`); `spell` is chosen when it is cast
(`scripts/enc_actions/enc_actions.gml:194`). The array form returns to idle after
the casting animation finishes, through `objects/o_actor/Other_7.gml`.

!!! tip "If Berto turns into Susie when using MAGIC"
    A previous version of this chapter replaced only six battle-sprite entries.
    Use the complete struct above. If you have not imported the new poses yet, the
    quick fix inside the constructor is:

    ```gml
    battle_sprites.spellready = spr_bberto_attackready
    battle_sprites.spell = [spr_bberto_attack, "idle", 1]
    ```

    This fixes MAGIC using the existing art. The complete fallback in Step 3 also
    covers all the other actions.

!!! warning "Test with freshly initialised party data"
    The engine saves party data in `PARTY_DATA`. Back up any save you want to keep,
    then start a fresh test game after changing the constructor. Old development
    saves may still carry the inherited sprite references.

**Test:** start a disposable test session, add Berto and enter a DARK room.
Before opening Encounter Select, supply one healing item: hold ++tab++ and ++i++
until **Item Select** opens, release the keys, find `item_lightcandy`, and
confirm with ++enter++. Check ITEMS in the pause menu. No chest has been built
yet, so this gives you a consumable for the test without modifying the story.
Add another only if you need to repeat the ITEM animation. Do not save these
debug items into your story file.

Start a battle. Test idle, FIGHT, ITEM, DEFEND, SPARE, taking damage and winning a battle. Berto should keep his own appearance for every action. Finish the test without saving its rewards.

**Leave two action tests for later.** In Chapter 14 you will replace the inherited test spell with Zap. Opening MAGIC only opens the spell list; Berto's ready pose appears after you confirm a usable spell and its target. Follow the [Zap test](berto-stats.md#step-4-a-spell) there to verify both the ready and casting sprites. In Chapter 15, [Hum](the-first-fight.md#step-7-the-acts-and-one-with-berto) uses Berto in a cooperative ACT, so you can check those sprites then. For now, verify that their sprite fields in this chapter point to Berto's assets.

---

## Step 5 — Icons

Three small sprites represent him in the menus. Berto currently uses the engine's
placeholders (`spr_ui_default_icon` and `spr_ui_default_head`).

| Field | Where it appears | Size (all base-game ones) | Origin |
|---|---|---|---|
| `s_icon` | The battle box, and the party menu | 35 × 24 | 0, 0 |
| `s_icon_ow` | Party Select and the overworld menu | 25 × 20 | 0, 0 |
| `s_icon_weapon` | The equipment menu | 13 × 18 | 0, 5 |

For icons, the origin is the **top-left**, the opposite of the character sprites.

Create `spr_ui_berto_icon` (35 × 24), `spr_ui_berto_head` (25 × 20) and
`spr_ui_berto_icon_hurt` (35 × 24). Here are example ones, enlarged eight times. The two
battle-box icons use a coloured outline on black; the hurt one has the eyes squeezed shut and a drop of sweat. The overworld head is
in his normal colours on a transparent background:

![Three icons: Berto's outlined head on black, the hurt expression, and his small
full-colour overworld head](../images/berto/preview/icons_x8.png)

The files, one frame each:
[`spr_ui_berto_icon.png`](../images/berto/spr_ui_berto_icon.png),
[`spr_ui_berto_icon_hurt.png`](../images/berto/spr_ui_berto_icon_hurt.png) and
[`spr_ui_berto_head.png`](../images/berto/spr_ui_berto_head.png). Leave the origin at
**Top Left** (0, 0), GameMaker's default. They are also in the
[zip of the battle strips](#an-example-set-to-start-from), which now has all nineteen files (sixteen battle strips and three icons).

Then add the two lines marked `new` at the end of
`party_m_berto`. The whole constructor then reads:

```gml
// scripts/rpg_party/rpg_party.gml: party_m_berto
function party_m_berto(_initialized_name) : party_m(_initialized_name) constructor {
    name = "Berto"
    action_letter = "B"
    obj = o_actor_berto

    // colours (used by the menu, the battle UI and the light effects)
    color     = #7EC85A
    darkcolor = #25431E
    iconcolor = #A4D86C

    // stats
    max_hp  = 80
    hp      = max_hp
    attack  = 10
    defense = 2
    magic   = 1

    // every fighter needs a weapon
    weapon = new item_w_wood_blade()

    // sprites: the name the engine uses to build every sprite name
    s_name = "berto"

    // battle
    s_battle_intro = 1
    battle_sprites = berto_battle_sprites()

    // icons
    s_icon    = spr_ui_berto_icon    // <-- new
    s_icon_ow = spr_ui_berto_head    // <-- new
}
```

Notice the third sprite: when a party member is hurt, the battle box swaps the icon
for the one **named after it plus `_hurt`** (`party_get_icon_hurt`,
`scripts/party_get/party_get.gml`). Noelle has `spr_ui_noelle_icon` and
`spr_ui_noelle_icon_hurt`. You never write the hurt one into the constructor; the
engine builds its name, so it must be spelled exactly `<icon name>_hurt`. I have not
tested what happens when it is missing, so create it.

For `s_icon_weapon`, the engine ships a few weapon icons (`spr_ui_menu_weapon_sword`,
`_axe`, `_ring`). Pick the one that matches his weapon until you draw your own.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| The game fails when a fight starts | A sprite named in `battle_sprites` does not exist, or is misspelled |
| Berto jumps sideways or up when the pose changes | The origins of his battle sprites do not match |
| He floats above or sinks into the ground | The battle sprite's origin is not at the feet |
| He shows Susie's pose for an action, especially MAGIC | Use the complete struct in Step 3 or the Step 4 helper; check that a saved party struct is not overriding it |
| He prepares MAGIC correctly but changes character when casting | The `spellready` entry was replaced but `spell` still points to the inherited sprite |
| The slash effect appears off-centre | `attack_eff`'s origin is not its centre |
| The battle box shows a grey placeholder icon | `s_icon` is not set, or the sprite is missing |

I have read each of these steps in the engine's code, but have not run a custom
character through a full fight in GameMaker. If a step does not behave as written,
treat it as a bug in this chapter.


!!! success "Checkpoint — Chapter 13"
    Add Berto, enter a DARK room, give yourself a test consumable with Item Select, then start a console test encounter and inspect idle, hurt, attack, defend, item, spare and victory poses where applicable. The speaker/party icons must match Berto. Finish the test fight without saving its rewards. Test MAGIC with Zap in Chapter 14 and the cooperative ACT in Chapter 15.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Berto's stats, equipment and spell](berto-stats.md) gives Berto his **own stats, weapon, armour and a spell**, instead of
the values he inherited from the base party member. Then comes the first fight.
