# Fonts and accents

If your game is in English, you can skip this chapter. If it is in Portuguese, Spanish, French, German, Turkish or anything else with diacritics, read it before you write dialogue — the fix is easy, but the failure mode is silent and the wrong fix wastes an afternoon.

## The symptom

Write a line with an accent and run it:

```gml
text = "{col(y)}* Bem-vindo, você é o campeão da nação.{col(w)}{p}{e}"
```

On screen you get:

```text
* Bem-vindo, voc  o campeo da nao.
```

The accented characters vanish, and the letters carrying them go with them. No error, no warning, nothing in the Output window.

## The cause

The engine's fonts are **bitmap fonts**: every glyph is a slice of a prepared image (`fonts/font_main/font_main.png`), and the `.yy` file holds a table of which characters were drawn. That table covers ASCII only:

```json
"ranges":[
    {"lower":32,"upper":127,},
    {"lower":9647,"upper":9647,},
]
```

`á` is 225. `ç` is 231. `ã` is 227. All above 127, so they are simply **not in the atlas**. GameMaker has nothing to draw and draws nothing.

![The string still contains ê; the font lacks its glyph until the accent range is added and the atlas regenerated](../images/getting-started/preview/missing-glyph.svg)

!!! info "This is not a UTF-8 problem"
    Your `.gml` is fine, the encoding is fine, GameMaker read the right string. The gap is at draw time only. Changing file encodings will not help.

Fixing it means **regenerating each font with the accented characters included** — and for that, GameMaker needs the original typeface installed on your system, because the project ships no `.ttf` files at all.

## What you need

One font: **`8bitoperator JVE`** by Jayvee Enaguas (GrafxKid). It is a free pixel font and it covers the full Latin-1 accent set. Search for it by name and prefer the author's own page over font aggregator sites, which are re-uploads.

!!! warning "About the engine's other source fonts"
    The project references six source typefaces, and not all of them are obtainable. In particular, the one named `Monospaced JVE` in the `.yy` — the font behind **all dialogue** — is not distributed anywhere. **You do not need it.** Step 4 shows how to use `8bitoperator` in its place and step 5 restores the spacing. Do not spend time hunting for it.

---

## Step 1 — Branch

You are about to modify binary assets. One mistake dirties several files at once, and Git is the civilised way back.

```bash
git switch -c fonts
```

**Check:** `git status` is clean and `git branch --show-current` says `fonts`.

---

## Step 2 — Build a test room

Do not test in the middle of your game. A minimal room opens in two seconds and isolates the variable.

1. **Create → Room**, name it `RoomTest`.
2. Drag in three objects (what each one does is explained in [Your first room](../overworld/your-first-room.md#step-1-the-two-essential-objects); for now, just place them):
    - **`o_dev_world`** — the game controller. Nothing works without it.
    - **`o_dev_playermarker`** — where the player spawns.
    - **`o_ow_sign`** — the sign you will read.
3. Select the sign and put this in its **Instance Creation Code**:

    ```gml
    text = "{col(y)}* Bem-vindo, você é o campeão da nação.{col(w)}{p}{e}"
    ```

    That sentence carries four accented letters from different families: `ê` (circumflex, 234), `é` (acute, 233), `ã` (tilde, 227) and `ç` (cedilla, 231). If all four survive, the rest will too.

4. Run. If `RoomTest` is not the first room, hold ++tab++ + ++r++ (Room Select) and pick it.
5. Read the sign, and **write down what you saw**. That is your "before".

---

## Step 3 — Install the typeface

=== "Linux (Mint, Ubuntu…)"

    ```bash
    mkdir -p ~/.local/share/fonts
    cp ~/Downloads/8bitoperator_jve.ttf ~/.local/share/fonts/
    fc-cache -f
    ```

    Or double-click the `.ttf` in the file manager and press **Install**.

=== "Windows"

    Double-click the `.ttf` and press **Install**.

=== "macOS"

    Double-click the `.ttf` and press **Install Font**.

### Confirm the system sees it

On Linux, use the fontconfig command below. On Windows or macOS, inspect the installed font in the system’s font manager instead.

```bash
fc-list : family | grep -i "8bitoperator"
```

It must print `8bitoperator JVE`. **That exact name matters** — it is what you will select inside GameMaker.

### Confirm it actually has the accents

On Linux:

```bash
fc-list ":lang=pt" family | grep -i "8bitoperator"
```

If the name appears, the font covers the language. A more thorough checker is in [More about fonts](../appendix/fonts.md#tool-does-this-font-have-the-glyphs-i-need).

### Restart GameMaker

!!! danger "This step is not optional"
    The IDE builds its list of system fonts **at startup**. If it was already open when you installed, it still cannot see the font — and it will not tell you. It quietly generates the bitmap from a substitute typeface, and your pixel art becomes a smooth, larger font.

---

## Step 4 — Find out which font your text uses, then fix it

### There are three text fonts, not one

This is the step that costs the most time. The engine does not draw all text with the same font — it picks by context, and **fixing the wrong asset changes nothing on screen**:

| The text | Font used | Asset |
|---|---|---|
| Signs, overworld dialogue, cutscenes, ACT text | `loc_font("text")` | **`font_main_mono`** |
| **Enemy speech bubble, during battle** | `loc_font("enc")` | **`font_dotumche`** |
| Menus, console, enemy names, HP/TP, game over | `loc_font("main")` | **`font_main`** |

Which key maps to which asset lives in `datafiles/loc/fonts.json`.

![Signs and dialogue, enemy speech, and menus resolve through different localization keys to three font assets](../images/getting-started/preview/text-font-mapping.svg)

**Your test sign** takes this path:

```text
o_ow_sign → dialogue_start()            objects/o_ow_sign/Other_10.gml:1
          → o_ui_dialogue
          → text_typer_create()         objects/o_ui_dialogue/Other_10.gml:15
          → o_text_typer
                font = loc_font("text")     objects/o_text_typer/Create_0.gml:5
          → fonts.json:  "font_text" → "font_main_mono"
```

The enemy's speech bubble in a battle and the menus use the other two assets, so fixing the sign does not fix them. This chapter fixes the one your dialogue needs, `font_main_mono`; [More about fonts](../appendix/fonts.md) fixes the other two when you get there.

### Fix it

1. Open **`font_main_mono`** in the Asset Browser.
2. In the **Font** field, replace `Monospaced JVE` with **`8bitoperator JVE`**.
3. Under **Character Range**, click **Add** and enter *lower* = **192**, *upper* = **255**. That covers `À`–`ÿ`, including the usual Portuguese accents and many Spanish, French and German characters. For characters outside Latin-1 (for example French œ), add their Unicode code points separately. Use 160 instead of 192 if you also want `º ª « » ¿`.
4. **Force regeneration.** GameMaker only redraws the bitmap when something changes — nudge **Size** from `12` to `13` and back to `12`.
5. **Ctrl+S.**

**Check** the font preview right there in the editor:

| Preview shows | Meaning |
|---|---|
| Pixel art, with `À Á Â Ã Ç É` among the glyphs | ✅ done, go to step 5 |
| Pixel art, but the accents are blank gaps | the selected typeface lacks those glyphs — revisit step 3 |
| Smooth, larger letters with no pixels | the IDE did not find the font — close it, reopen, redo this step |

Run `RoomTest`. The sign should now read **`Bem-vindo, você é o campeão da nação.`** — but with letter spacing that looks different from the rest of the game. Step 5 fixes that.

---

## Step 5 — Restore the original spacing

tlDR dialogue is **monospaced**: every character advances exactly 8 pixels. That is what gives the text its typewriter rhythm.

`8bitoperator` is proportional — `.` advances 3px, `i` advances 7, `W` advances 8. Regenerating from it in step 4 gave the dialogue that variable spacing. This step puts the fixed advance back.

![Proportional text spaces the next glyph at different distances; setting each glyph advance to eight pixels creates regular spacing without stretching the glyphs](../images/getting-started/preview/glyph-advance.svg)

It is safe because no glyph in the font is drawn wider than 8px, so nothing can bleed into the next character.

1. **Close the project** in GameMaker. The IDE rewrites the `.yy` when it saves, so it must not have the file open.
2. From the project root:

    ```bash
    python3 - <<'EOF'
    import re
    p = 'fonts/font_main_mono/font_main_mono.yy'
    s = open(p).read()
    def fix(m):
        return f'{m.group(1)}"shift":{16 if int(m.group(2)) > 9000 else 8},'
    s2, n = re.subn(r'("(\d+)":\{"character":\d+,"h":\d+,"offset":\d+,)"shift":\d+,', fix, s)
    open(p, 'w').write(s2)
    print("glyphs set to a fixed advance of 8:", n)
    EOF
    ```

3. Reopen the project.

!!! warning "This is always the last step"
    If you go back into the font editor and touch Size, Range or Font again, the IDE regenerates the `.yy` from scratch and the spacing reverts. That is not a bug — just run the script again. Get the font right in the IDE first, run the script last.

---

## Step 6 — Test

| Stage | Expected result |
|---|---|
| Before anything | `* Bem-vindo, voc  o campeo da nao.` |
| After step 4 | `* Bem-vindo, você é o campeão da nação.` with tight, uneven spacing |
| After step 5 | `* Bem-vindo, você é o campeão da nação.` with the engine's regular rhythm |

Compare the last one against any other text in the game — a menu, a sign in `room_ex_church` — to confirm the letter rhythm matches.

Battle bubbles and menus are drawn with the other two fonts, so they can still lose their accents. When you notice it, [More about fonts](../appendix/fonts.md) has the test and the fix for each.

---

## When things go wrong

| Symptom | Cause |
|---|---|
| Accents vanish, no error | the font's range is 32–127 — step 4 |
| Fixed a font and the sign did not change | wrong asset; dialogue is `font_main_mono` — step 4 |
| The font lost its pixels and got bigger | the IDE could not find the typeface and substituted one — restart it (step 3) |
| Installed the font, the IDE does not list it | it reads the list only at startup — restart |
| Changed the range and nothing happened | the bitmap was not regenerated — nudge Size, then save |
| Accents render as blank space | the typeface has no such glyph — see [More about fonts](../appendix/fonts.md#the-other-two-text-fonts) |
| Dialogue spacing became uneven | step 5 is missing |
| Ran the script, then the spacing reverted | the IDE regenerated afterwards; run the script again, last |
| Menus or the battle bubble still lose accents | they are different assets — see [More about fonts](../appendix/fonts.md#the-other-two-text-fonts) |
| Everything is broken | see below |

### Undoing everything

```bash
git checkout -- fonts/
git clean -f fonts/
```

The first line puts back every font file Git knows, including the `.old.png` and `.old.yy` backups that the engine itself ships (they are part of the repository, so do not delete them by hand). The second removes only files Git does not know, such as new backups GameMaker made while regenerating. Then **close and reopen the project** so the IDE rereads the bitmaps from disk.

---

## Quick reference

```text
Accent range:        192–255       (or 160–255 to include º ª « » ¿)
á=225  ã=227  ç=231  é=233  í=237  ó=243  õ=245  ú=250

The THREE text fonts:
  signs / cutscenes / ACT text   loc_font("text")  -> font_main_mono
  enemy bubble (in battle)       loc_font("enc")   -> font_dotumche
  menus / names / HP / TP        loc_font("main")  -> font_main
Font map:            datafiles/loc/fonts.json

Order that works:
  install ttf -> restart IDE -> change Font -> widen range
  -> force regen (Size 12->13->12) -> save -> close project -> advance script

Undo:                git checkout -- fonts/
```

## Next

[Your first room](../overworld/your-first-room.md), the first chapter of Part 2. To build a game straight away, go to [How the game starts](../your-game/how-the-game-starts.md) instead.
