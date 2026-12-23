# More about fonts

[Fonts and accents](../getting-started/fonts-and-accents.md) fixes the font your dialogue uses, `font_main_mono`. This appendix is for the moment you notice accents missing somewhere else: in an enemy's speech bubble during a battle, or in a menu. It also has two checking tools.

---

## Why the enemy bubble is different

**The enemy bubble branches off midway.** It goes through the same `o_text_typer`, but a *preset* swaps the font:

```text
enemy.dialogue → actor_dialogue_create()          scripts/misc/misc.gml:331
               → o_ui_actordialogue
                     preset = "{preset(enemy_text)}"    Create_0.gml:7
               → o_text_typer, handling that preset:
                     font = loc_font("enc")             Other_10.gml:99
               → fonts.json:  "font_enc" → "font_dotumche"
```

So it is entirely possible to fix the sign, walk into a battle, and watch the enemy still speak without accents. **Different assets.**

!!! info "There are other presets"
    The same mechanism applies to `{preset(god_text)}` and `{preset(light_world)}`, defined in `objects/o_text_typer/Other_10.gml:96`. If some text is still broken after everything else works, look for a `{preset(...)}` at the start of it.

---

## Test the enemy bubble

Signs and battle bubbles use **different fonts**, so one can be right while the other is broken:

1. Hold ++tab++ + ++e++ to open Encounter Select.
2. Pick any encounter whose enemy speaks with accented text.
3. Read the bubble above the enemy at the start of the round.

| What happens | Meaning |
|---|---|
| Sign **and** bubble correct | ✅ `font_main_mono` and `font_dotumche` are both fine |
| Sign correct, bubble broken | `font_dotumche` still needs fixing — see below |
| Bubble correct, sign broken | `font_main_mono` still needs fixing — see [Fonts and accents](../getting-started/fonts-and-accents.md#step-4-find-out-which-font-your-text-uses-then-fix-it) |
| Enemy name in the list broken | `font_main` still needs fixing — see below |

## Check the fonts in the files

You can check without launching the game. From the project root:

```bash
python3 - <<'EOF'
import re, glob, os
for f in sorted(glob.glob('fonts/*/*.yy')):
    if f.endswith('.old.yy'): continue                       # skip IDE backups
    if os.path.basename(f)[:-3] != os.path.basename(os.path.dirname(f)): continue
    s = open(f).read()
    name = re.search(r'"%Name":"([^"]*)"', s).group(1)
    ttf  = re.search(r'"fontName":"([^"]*)"', s).group(1)
    lh   = re.search(r'"lineHeight":(\d+)', s).group(1)
    rng  = re.findall(r'\{"lower":(\d+),"upper":(\d+),\}', s)
    ac   = re.search(r'"225":\{"character":225,"h":\d+,"offset":\d+,"shift":\d+,"w":(\d+)', s)
    st   = "no a-acute" if not ac else ("a-acute EMPTY" if ac.group(1) == '0' else "a-acute OK")
    print(f'{name:22} {ttf:26} lineHeight={lh:<3} {st:14} ranges={rng}')
EOF
```

How to read the row for the font you fixed:

| Column | Value | Meaning |
|---|---|---|
| state | `a-acute OK` | ✅ the glyph made it into the atlas |
| state | `no a-acute` | the range was never widened, or you did not save |
| state | `a-acute EMPTY` | range is right, but the typeface has no such glyph |
| `lineHeight` | `16` | ✅ came from the pixel font |
| `lineHeight` | much larger (e.g. `22`) | the IDE used a substitute — restart it and redo step 4 of [Fonts and accents](../getting-started/fonts-and-accents.md#step-4-find-out-which-font-your-text-uses-then-fix-it) |
| `fontName` | anything | **proves nothing.** The `.yy` always stores the name you asked for, even when the IDE could not find it |

!!! tip "Independent proof that the range was the whole problem"
    In that same output, look at the fonts ending in **`_ja`** (the Japanese ones). They ship with range `32–65439` and report `a-acute OK` in a freshly cloned project, with no work from you. Same engine, same system — accents always worked in those.

---

## The other two text fonts

Steps 4 and 5 of [Fonts and accents](../getting-started/fonts-and-accents.md) fixed signs and cutscenes. Two assets remain, and you will notice their absence in specific places:

| Asset | You notice when… | Source typeface | What to do |
|---|---|---|---|
| `font_main_mono` | a sign or cutscene eats accents | unobtainable | ✅ done in steps 4–5 |
| **`font_dotumche`** | **an enemy speaks without accents in battle** | DotumChe Pixel | not obtainable — see below |
| `font_main` | an enemy name or a menu eats accents | 8bitoperator JVE | you already have the typeface |

### `font_main` — the easy one

Its source typeface is the one you installed. Repeat step 4 of that chapter **without changing the Font field** (it already says `8bitoperator JVE`) and **without doing its step 5** — this font is proportional on purpose.

### `font_dotumche` — the enemy bubble

`DotumChe Pixel` is not obtainable either. Two ways out:

**A. Point the key at a font you already fixed.** One line in `datafiles/loc/fonts.json`:

```json
"font_enc": {
    "en": "font_main",
    "ja": "font_dotumche_ja"
}
```

Ten seconds, and the bubble uses the same font as the menus.

**B. Regenerate the asset from `8bitoperator JVE`.** Open `font_dotumche`, change the **Font** field, add range 192–255, force regeneration. More work, but it keeps the assets separate — useful if you later want a distinct look per context.

### The rest

`font_lwmenu` (Light World menu), `font_prophecy` (overworld prophecy) and `font_8bit` only matter if your game uses those screens. The procedure never changes: install the source typeface → widen the range → force regeneration.

!!! tip "Fix on demand"
    Do not try to fix all six at once. Play, find text that is broken, work out which asset draws it (the table in step 4 of Fonts and accents), fix that one, keep playing.

---

## Tool: does this font have the glyphs I need?

Worth checking before adopting any new typeface. This reads the installed `.ttf`'s `cmap` and tests the accented characters one by one:

```bash
python3 - <<'EOF' "8bitoperator"
import struct, sys, subprocess
target = "áàâãçéêíóôõúüÁÀÂÃÇÉÊÍÓÔÕÚÜºª"
name = sys.argv[1] if len(sys.argv) > 1 else "8bitoperator"
out = subprocess.run(['fc-list'], capture_output=True, text=True).stdout
path = next((l.split(':')[0] for l in out.splitlines() if name.lower() in l.lower()), None)
if not path:
    print("font not installed:", name); raise SystemExit

d = open(path, 'rb').read()
tabs = {}
for i in range(struct.unpack('>H', d[4:6])[0]):
    o = 12 + 16*i
    tabs[d[o:o+4].decode('latin1')] = struct.unpack('>II', d[o+8:o+16])
off = tabs['cmap'][0]
chars = set()
for i in range(struct.unpack('>H', d[off+2:off+4])[0]):
    _, _, so = struct.unpack('>HHI', d[off+4+8*i:off+12+8*i])
    t = off + so
    fmt = struct.unpack('>H', d[t:t+2])[0]
    if fmt == 4:
        segX2 = struct.unpack('>H', d[t+6:t+8])[0]; seg = segX2//2
        ends   = struct.unpack('>%dH' % seg, d[t+14:t+14+segX2])
        starts = struct.unpack('>%dH' % seg, d[t+16+segX2:t+16+2*segX2])
        for s, e in zip(starts, ends):
            if e != 0xFFFF: chars.update(range(s, e+1))
    elif fmt == 6:
        first, cnt = struct.unpack('>HH', d[t+6:t+10]); chars.update(range(first, first+cnt))
    elif fmt == 0:
        chars.update(c for c in range(256) if d[t+6+c])

missing = [c for c in target if ord(c) not in chars]
print(path)
print("glyphs in font:", len(chars))
print("MISSING:", ''.join(missing) if missing else "(none) — safe to use")
EOF
```

Pass a different name to test another: `... EOF "crypt of tomorrow"`.

