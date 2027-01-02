# Berto's stats, equipment and spell

!!! info "Before you begin"
    Keep the registered `party_m_berto` and the complete battle_sprites helper from Chapter 13. Append item constructors to your own script rather than replacing existing resources.

Berto is in the party and has his own battle sprites. His numbers are the few you set in
[Making Berto a party member](berto-party-member.md#step-2-the-data-struct) (80 HP, attack 10, the borrowed
`item_w_wood_blade`), and everything else is still the base `party_m`'s: no armour and
one test spell. This chapter gives him a description, three "power" stats for the menu,
a weapon, armour and a spell of his own, testing after each.

You need the `party_m_berto` script from [Making Berto a party member](berto-party-member.md#step-2-the-data-struct)
and the `berto_battle_sprites()` helper from [Berto's battle sprites, Step 4](berto-battle-sprites.md#step-4-the-rest).
Keep that helper: the full set includes the MAGIC ready and casting poses. Put the new item constructors in
**another** script of your own, for example **`rpg_items`**, so that the party data and
the items stay separate.

!!! warning "Use a fresh test save while you iterate"
    Party data is part of the save: when a save file exists, the game **loads Berto's
    stats and equipment from it**, not from your constructor (`save_load` in
    `objects/o_world/Other_2.gml`, the same mechanism that could make him disappear in
    [Making Berto a party member](berto-party-member.md#step-3-register-him)). After you
    change his constructor, old saves keep the old values. Restart and choose an unused save slot before testing a change. Use [Erase or Wipe Save Files](how-the-game-starts.md#starting-a-new-game-without-losing-saves) only for saves you intend to delete.

---

## Step 1 — Description and power stats

Open your script **`rpg_party`** and, in `party_m_berto`, add the lines marked `new`,
under the stats. Noelle's, for comparison, are `desc = "party_noelle_desc"` and three
`power_stats` (`party_m_noelle` in `scripts/party_init/party_init.gml`). The whole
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

    lv   = 1    // <-- new
    desc = "A cheerful newcomer with a lot to prove."    // <-- new

    power_stats = [    // <-- new
        new party_power_stat("Bravery",    spr_ui_menu_icon_exclamation, 80),
        new party_power_stat("Clumsiness", spr_ui_menu_icon_snow, 12),
        new party_power_stat_images("party_stat_guts", spr_ui_menu_icon_fire, 2),
    ]

    // every fighter needs a weapon
    weapon = new item_w_wood_blade()

    // sprites: the name the engine uses to build every sprite name
    s_name = "berto"

    // battle
    s_battle_intro = 1
    battle_sprites = berto_battle_sprites()

    // icons
    s_icon    = spr_ui_berto_icon
    s_icon_ow = spr_ui_berto_head
}
```

- `lv` is the level shown in the menu. The engine's characters use
  `save_get("chapter")` for it; a number is fine.
- `desc` is the description line. As with `name`, a plain string works, because `loc()`
  returns unknown ids unchanged.
- `power_stats` are the three lines of the POWER page. The first two are
  `party_power_stat(name, icon, value)`: a label, an icon and a value. The third, in
  every base-game character, is `party_power_stat_images`, which draws the value as a
  number of repeated icons; `"party_stat_guts"` is the label key the engine already
  translates (*Guts*).
- The icons are sprites the engine ships: `spr_ui_menu_icon_exclamation`, `_snow`,
  `_fire`, `_demon`, `_lollipop`, `_fluff`, and `_none` for no icon.

**Test:** start in a fresh save slot, add Berto (++tab++ + ++p++), close Party Select, and open the
menu with ++c++ (or ++ctrl++). His page shows his level, description and the three
stats.

---

## Step 2 — A weapon

A weapon is a constructor that inherits `item_weapon()`. Make it in your `rpg_items`
script. This is its first use in the linear course: **Create → Script**, name it
**`rpg_items`**, and delete the code GameMaker writes in it. If the script already exists, append to it instead. Chapter 30 will reuse it for additional items.

```gml
// scripts/rpg_items/rpg_items.gml
function item_w_berto_staff() : item_weapon() constructor {
    name = ["Berto's Staff"]
    desc = ["A knobbly walking stick. Attack +3, Magic +2.", "--"]

    weapon_whitelist = ["berto"]    // who may equip it

    stats = {
        attack: 3,
        magic: 2,
    }
    effect = {
        text: "Magic UP",
        sprite: spr_ui_menu_icon_up
    }
    icon = spr_ui_menu_icon_sword

    buy_price = 100
    sell_price = 50
}
item_register(item_w_berto_staff)
```

Four things to notice:

- `weapon_whitelist` lists **registration names** (`"berto"`), not display names. Only
  those characters can equip it. Kris's `item_w_spookysword` uses `["kris"]` the same way
  (`scripts/items_weapons/items_weapons.gml`).
- `stats` are **added** to the character's own stats when equipped, which is why you
  write `attack: 3` and not the total.
- `item_register(...)` after the constructor tags the item for the engine. Every
  base-game item ends with it, so do the same.
- For the Light World, weapons also have an `lw_counterpart`. This chapter leaves it out;
  [Light World and Dark World](../overworld/light-and-dark-world.md#equipment-in-the-light-world) shows it.

Now equip it: in `party_m_berto`, change the `weapon` line, which held the placeholder
`item_w_wood_blade` from [Making Berto a party member](berto-party-member.md#step-2-the-data-struct).
The whole constructor then reads:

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

    lv   = 1
    desc = "A cheerful newcomer with a lot to prove."

    power_stats = [
        new party_power_stat("Bravery",    spr_ui_menu_icon_exclamation, 80),
        new party_power_stat("Clumsiness", spr_ui_menu_icon_snow, 12),
        new party_power_stat_images("party_stat_guts", spr_ui_menu_icon_fire, 2),
    ]

    // equipment
    weapon = new item_w_berto_staff()    // <-- changed: was item_w_wood_blade

    // sprites: the name the engine uses to build every sprite name
    s_name = "berto"

    // battle
    s_battle_intro = 1
    battle_sprites = berto_battle_sprites()

    // icons
    s_icon    = spr_ui_berto_icon
    s_icon_ow = spr_ui_berto_head
}
```

**Test:** restart the game, select a fresh save slot, add Berto and open the menu.
His Attack should be **13** (10 + 3) and Magic **3** (1 + 2). In the EQUIP page,
the staff is shown. These are the effective stats, not just the base values.

The [registration helper from Chapter 11](berto-party-member.md#step-3-register-him)
applies Berto's starting equipment before the default save snapshot is created.
`party_apply_equipment()` alone does not include him, because he is not yet in
the active party. If you are updating an older project, install that helper and
the save import callback first. Never apply his starting bonuses again when he joins
or when you load a save that already contains him.

---

## Step 3 — Armour

Armour is the same shape, inheriting `item_armor()`. The engine's simplest is
`item_a_ambercard` (`scripts/items_armors/items_armors.gml`):

```gml
function item_a_berto_charm() : item_armor() constructor {
    name = ["Berto's Charm"]
    desc = ["A lucky pebble on a string. Defense +2.", "--"]

    stats = {
        defense: 2
    }

    buy_price = 80
    sell_price = 40
}
item_register(item_a_berto_charm)
```

Armour has `armor_blacklist` (the opposite of the weapon whitelist: who may **not** wear
it). Leaving it empty means anyone can.

Equip it in `party_m_berto`, under the weapon. A character has two armour slots. The
whole constructor then reads:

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

    lv   = 1
    desc = "A cheerful newcomer with a lot to prove."

    power_stats = [
        new party_power_stat("Bravery",    spr_ui_menu_icon_exclamation, 80),
        new party_power_stat("Clumsiness", spr_ui_menu_icon_snow, 12),
        new party_power_stat_images("party_stat_guts", spr_ui_menu_icon_fire, 2),
    ]

    // equipment
    weapon = new item_w_berto_staff()
    armor1 = new item_a_berto_charm()    // <-- new
    armor2 = new item_a_ambercard()    // <-- new

    // sprites: the name the engine uses to build every sprite name
    s_name = "berto"

    // battle
    s_battle_intro = 1
    battle_sprites = berto_battle_sprites()

    // icons
    s_icon    = spr_ui_berto_icon
    s_icon_ow = spr_ui_berto_head
}
```

**Test:** restart into a fresh slot, add Berto and check his effective stats:

| Stat | Base | Equipment bonus | Expected |
|---|---:|---:|---:|
| Attack | 10 | +3 | 13 |
| Defense | 2 | +2 +1 | 5 |
| Magic | 1 | +2 | 3 |

Save and load the same slot once Berto is in the party. His stats should remain
unchanged, not increase again. If you remove an armour piece, its bonus should
disappear; equipping it again should restore only that bonus.

---

## Step 4 — A spell

![Berto’s base and equipment stats feed effective magic, which affects Zap. Selecting an enemy and paying TP runs the spell cutscene and then resumes the battle.](../images/berto/preview/equipment-spell-flow.svg)


Spells inherit `item_spell()`. A spell is mostly a **cutscene** that runs in battle. The
smallest working damage spell I could build from the engine's own, `item_s_iceshock`
and `item_s_testdmg`, looks like this:

```gml
function item_s_berto_zap() : item_spell() constructor {
    name = "Zap"
    desc = ["Deals small damage to one enemy.", "Small damage"]
    use_type = ITEM_USE.ENEMY      // the player picks an enemy
    tp_cost = 16                    // percent of the TP bar

    use = method(self, function(spell_user, target, caller = -1) {
        if !enc_enemy_is_fighting(target)
            exit

        cutscene_enc_wait(true)
        cutscene_dialogue(loc_string("item_spell_cast", party_getname(spell_user), string_upper(item_get_name(self))),, false)
        cutscene_sleep(20)
        cutscene_func(function(target, spell_user) {
            var dmg = 40 + party_getdata(spell_user, "magic") * 10
            enc_hurt_enemy(target, dmg, spell_user)
        }, [target, spell_user])
        cutscene_sleep(30)
        cutscene_func(instance_destroy, [o_ui_dialogue])
        cutscene_enc_wait(false)
    })
}
item_register(item_s_berto_zap)
```

How it works, line by line:

- `use_type = ITEM_USE.ENEMY` makes the battle ask which enemy to target. The target
  arrives as `target` (the enemy's slot).
- `use` receives the caster's registration name, `spell_user`.
- `cutscene_enc_wait(true)` ... `cutscene_enc_wait(false)` pause the battle's own
  flow while the spell plays, as in `item_s_iceshock`.
- `cutscene_dialogue(...)` shows "* Berto cast ZAP!" (`"item_spell_cast"` is an existing
  translated template).
- `enc_hurt_enemy(target, dmg, user)` deals the damage and handles the enemy's reaction.
  Here the damage grows with the caster's **magic**, which is why Step 2's `magic: 2`
  matters.
- `cutscene_func(instance_destroy, [o_ui_dialogue])` closes the dialogue box, as
  `item_s_iceshock` does.

!!! info "More effects"
    A real spell would also play a sound (`cutscene_audio_play`) and spawn an effect
    object (`cutscene_instance_create`), as `item_s_iceshock` does with `o_eff_iceshock`.
    This one has none, to keep the example short. The cutscene functions are in the
    [Cutscenes](../overworld/cutscenes.md) chapter.

Give it to Berto: in `party_m_berto`, add `spells` under the armour. The whole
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

    lv   = 1
    desc = "A cheerful newcomer with a lot to prove."

    power_stats = [
        new party_power_stat("Bravery",    spr_ui_menu_icon_exclamation, 80),
        new party_power_stat("Clumsiness", spr_ui_menu_icon_snow, 12),
        new party_power_stat_images("party_stat_guts", spr_ui_menu_icon_fire, 2),
    ]

    // equipment
    weapon = new item_w_berto_staff()
    armor1 = new item_a_berto_charm()
    armor2 = new item_a_ambercard()

    spells = [    // <-- new
        new item_s_berto_zap(),
    ]

    // sprites: the name the engine uses to build every sprite name
    s_name = "berto"

    // battle
    s_battle_intro = 1
    battle_sprites = berto_battle_sprites()

    // icons
    s_icon    = spr_ui_berto_icon
    s_icon_ow = spr_ui_berto_head
}
```

**Test:** start in a fresh save slot, use Room Select (++tab++ + ++r++) to visit `room_dark_meeting`, add Berto if needed, and start a fight (++tab++ + ++e++). Fill the TP bar
with ++tab++ + ++t++, open Berto's magic menu, cast **Zap** on an enemy, and watch the
damage. Berto should prepare and cast the spell using his own sprites, then return to
idle. If he becomes Susie, check the two spell entries in the battle-sprite helper
and test with fresh party data.

---

## Berto's sprite checklist

Use this as a compact import checklist after Chapters 10–14. The example's dimensions are frame sizes, not strip sizes. Keep exact asset names; strip suffixes belong to filenames. For individual sprite links, use [Chapter 10](berto-sprites.md), [Chapter 11](berto-party-member.md) and [Chapter 13](berto-battle-sprites.md#an-example-set-to-start-from).

| Sprite asset(s) | Frame size | Frames / FPS | Origin |
|---|---|---|---|
| `spr_berto_down`, `spr_berto_up`, `spr_berto_right` | 20 × 40 | 4 / 4 | (10, 39) |
| `spr_berto_left` | 20 × 40 | 4 / 4 | (9, 39) |
| `spr_face_berto` | 54 × 62 | 2 / 0 | (27, 31) |
| `spr_bberto_idle` | 24 × 40 | 2 / 6 | (10, 39) |
| `spr_bberto_hurt`, `spr_bberto_defeat` | 24 × 40 | 1 / 0 | (10, 39) |
| `spr_bberto_attackready` | 28 × 40 | 1 / 0 | (10, 39) |
| `spr_bberto_attack` | 36 × 40 | 3 / 10 | (10, 39) |
| `spr_bberto_attackeff` | 32 × 32 | 3 / 15 | (16, 16) |
| `spr_bberto_spellready`, `spr_bberto_actready`, `spr_bberto_itemready`, `spr_bberto_defend` | 36 × 40 | 1 / 0 | (10, 39) |
| `spr_bberto_spell` | 36 × 40 | 3 / 8 | (10, 39) |
| `spr_bberto_act`, `spr_bberto_actend`, `spr_bberto_item`, `spr_bberto_spare`, `spr_bberto_victory` | 36 × 40 | 2 / 6 | (10, 39) |
| `spr_ui_berto_icon`, `spr_ui_berto_icon_hurt` | 35 × 24 | 1 / 0 | (0, 0) |
| `spr_ui_berto_head` | 25 × 20 | 1 / 0 | (0, 0) |

The four walking sprites are found by name; the actor uses `spr_berto_down` as its collision mask (manual rectangle, left 3, right 17, top 31, bottom 38). Battle poses come from `berto_battle_sprites()`, not automatic asset-name lookup. Their feet origin is deliberately not the middle of the wide canvas: there is room for the staff. Portrait and menu sprites are presentation only, not actor collision masks. Later chapters supply [climbing poses](../overworld/climbing.md), [a surprise pose](../overworld/cutscenes.md), and [Light World walking strips](../overworld/light-and-dark-world.md#step-1-import-the-new-artwork).

## Common problems

| Symptom | Likely cause |
|---|---|
| Berto looks like Susie when using MAGIC | Keep `battle_sprites = berto_battle_sprites()` in the constructor and test with fresh party data |
| The stats do not change after editing | An old save is loading the old data; start in a fresh slot (the warning at the top). If a fresh slot still shows base stats, check the Chapter 11 registration helper and its three `item_apply` calls |
| The game fails at startup with an unknown constructor | The script holding `item_w_berto_staff`, `item_a_berto_charm` or `item_s_berto_zap` is missing or misspelled in `party_m_berto` |
| He cannot equip his own weapon | `weapon_whitelist` does not contain the exact registration name `"berto"` |
| Zap is greyed out | Not enough TP; fill it with ++tab++ + ++t++ |
| Zap does nothing | `use_type` is missing or `use` is not wrapped in `method(self, ...)` |
| The battle stays frozen after the spell | The final `cutscene_enc_wait(false)` is missing |

The last three rows come from reading the engine's own spells, not from breaking mine on
purpose. I read each step in the engine's code, but did not run a custom character
through all of it in GameMaker. If one does not behave as written, treat it as a bug
in this chapter.


!!! success "Checkpoint — Chapter 14"
    Use a fresh slot, add Berto and check the POWER/EQUIP pages; start a DARK-world encounter, fill TP for this temporary test, cast Zap and verify Berto's ready/casting poses and damage. Reopen a fresh test file to confirm defaults.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[The first fight](the-first-fight.md): the cave mouth opens, and Berto fights at the
character's side.
