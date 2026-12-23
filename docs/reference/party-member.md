# Reference: party members (`party_m`)

A party member is a constructor that inherits from `party_m` (`scripts/party_init/party_init.gml`), registered with `party_m_initialize(name, constructor)` in `o_world`'s Game Start event. Part 5 builds one, Berto, starting at [Your first party member](../characters/first-party-member.md). Every field you do not set keeps the base value, and some base values are Susie's.

!!! danger "Old saves override your constructor"
    A save file stores the party. After changing a constructor, wipe the saves (++tab++ + ++d++) before testing ([why](../characters/stats-and-equipment.md)).

## Identity

| Field | Example | Meaning |
|---|---|---|
| `name` | `"Berto"` | Name shown to the player (a localisation key or plain text) |
| `action_letter` | `"B"` | Letter used in the battle interface |
| `obj` | `o_actor_berto` | The actor object, a child of `o_actor` |
| `s_name` | `"berto"` | The `{name}` in `spr_{name}_down`; overworld sprites are found by this name |
| `desc` | `"A cheerful newcomer…"` | Description line in the menu |
| `lv` | `1` | Level shown in the menu |

## Colours

| Field | Meaning |
|---|---|
| `color`, `darkcolor`, `iconcolor` | Used by the menu, the battle interface and light effects |

## Stats and equipment

| Field | Example | Meaning |
|---|---|---|
| `max_hp`, `hp` | `80`, `max_hp` | Health |
| `attack`, `defense`, `magic` | `10`, `2`, `1` | Base stats; equipment `stats` are added on top |
| `weapon` | `new item_w_berto_staff()` | **Required.** The base is `undefined`, and a fighter without a weapon crashes on his first attack ([details](../characters/first-party-member.md#step-2-the-data-struct)) |
| `armor1`, `armor2` | `new item_a_berto_charm()` | Two armour slots |
| `spells` | `[ new item_s_berto_zap() ]` | Spells in his MAGIC menu |
| `power_stats` | `[ new party_power_stat(…), … ]` | The three lines of the POWER page ([details](../characters/stats-and-equipment.md#step-1-description-and-power-stats)) |

## Battle look

| Field | Meaning |
|---|---|
| `battle_sprites` | Struct of battle poses: `idle`, `hurt`, `defeat`, `attack`, `attack_eff` and more ([Battle sprites and icons](../characters/battle-sprites.md)). The base holds Susie's |
| `s_battle_intro` | `0` plays `intro`, `1` (default) goes straight to `attack`, `2` uses `introb` |
| `s_icon` | 35 × 24 icon in the battle box; a sprite named `<icon>_hurt` is used when he is hurt |
| `s_icon_ow` | 25 × 20 icon in Party Select and the overworld menu |
| `s_icon_weapon` | 13 × 18 icon in the equipment menu |

## Functions that take the registration name

| Function | What it does |
|---|---|
| `party_member_add(name)` | adds him to `global.party_names` and creates his actor |
| `party_member_kick(name)` | removes him and destroys his actor |
| `party_contains(name, true)` | whether he is in the party |
| `party_getdata(name, "field")` / `party_setdata(name, "field", value)` | read or change a field |
| `party_heal(name, amount)` / `party_hurt(name, amount)` | change his HP |

More on these in [Joining the party](../characters/joining-the-party.md#the-functions).
