# The tlDR Engine Handbook

A practical guide to building a DELTARUNE-style game with the
[tlDR Engine](https://github.com/tweenko/tldr-engine).

Part of the **[LambdaGeo](https://lambdageo.github.io/ebooks/)** collection of
open textbooks.

Not a feature list — a set of walkthroughs that each end with something running
on screen, plus a reference for when you forget a field name.

> **This book is under construction, and built with the help of AI.** Claude, an AI
> assistant made by Anthropic, reads the engine's source code and helps write the
> tutorials, because a complete step-by-step tutorial for the tlDR Engine does not
> exist yet. The engine's [official documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0) comes first; this book is a
> more detailed path for people who have never used GameMaker. It is reviewed by the
> author and may contain mistakes: check the engine code each claim cites.

## Who is writing this, and why

I am not a game developer. I have never shipped a game, and until recently I had
never opened GameMaker.

I wanted to make something in the world of DELTARUNE, so I went looking for a way
in, found the tlDR Engine, and started taking notes as I worked out how it fits
together. This book is those notes, cleaned up, for anyone who wants to do the same.

That matters for two reasons:

**I ask beginner questions.** Why does my accent not show up? Where exactly does
this code go? Why does my trigger do nothing? Those are not interesting
questions to someone who already knows the engine, which is precisely why they
are rarely written down — and why each one cost me an afternoon. They are
answered here.

**I cannot trust my instincts, because I have none yet.** So I check everything.
Every claim was traced back to a specific line of engine source, which is why the
text is full of references like `objects/o_enc/Step_0.gml:336`. When something
surprised me I went and read the code instead of guessing, and several times the
guess would have been wrong.

The book is built with **Claude**, an AI assistant made by Anthropic. Claude reads
the engine's source code, traces each claim to the line that supports it, and drafts
the chapters and the example drawings. I decide what the book should cover, follow
the steps in GameMaker, and bring back every step that did not work or did not make
sense, and the chapter is rewritten until it does. Mistakes that survive are still
possible, which is why every claim points to the code you can check.

Chapters are written as I learn, in the order I needed them. Some are thorough
because I got stuck there for days; others are thin because I have not needed
them yet. Things will move, get rewritten, and occasionally be wrong.

I am sharing it anyway, because the path in was harder than it needed to be and
it seems worth leaving a trail.

## Thanks to the tlDR Engine

None of this would be worth writing about if the engine were not so carefully
built. Coming from software engineering rather than game development, what struck
me most was how much of the design is genuinely *good architecture*:

- **Enemies and encounters are structs with sensible defaults** — inherit and
  override only what you care about. A working enemy is fifteen lines.
- **The object hierarchy does real work.** Your attack inherits from `o_turn` and
  gets its timing for free; `o_enc_box` inherits from `o_enc_box_solid`, which is
  why dropping an extra wall into the arena simply works.
- **Hooks are inert until used.** Every `ev_*` field sits at `-1` doing nothing
  until you assign a function.
- **Localization is a layer, not a sprinkle** — text and fonts resolve through
  `loc()` and a JSON map.
- **Examples are separated from the engine** with an `ex_` prefix, keeping your
  own scripts clean and engine updates easy to pull.
- **There is real tooling.** The in-game console turns a twenty-minute test cycle
  into a five-second one. Someone thought hard about the experience of *building*
  with this, not just playing it.

Congratulations and thank you to **tweenko** and everyone who contributed to the
[tlDR Engine](https://github.com/tweenko/tldr-engine). Its
[official documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0) is the first place to look. This book does not
replace it: it is a more detailed walkthrough for people who do not know GameMaker
yet, written by reading the engine's code with the help of Claude. It is only an
attempt to lower the first step for the next person who arrives the way I did.

## Reading it locally

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

mkdocs serve      # http://127.0.0.1:8000
mkdocs build      # static site in ./site
```

Pushing to `main` publishes to GitHub Pages automatically
(`.github/workflows/deploy.yml` runs `mkdocs gh-deploy`).

## Contents

32 chapters in 6 parts, two appendices and 13 reference pages.

| Part | |
|---|---|
| **1 Getting Started** | what kind of game this is; installing the project; GameMaker in twenty minutes; fonts and accents |
| **2 The Overworld** | your first room; NPCs and dialogue; cutscenes and camera; Light World and Dark World |
| **3 The Battle System** | how a fight works; your first enemy and its attack; the arena; advanced patterns |
| **4 Items and Shops** | items and equipment; shops and vendors |
| **5 Your Own Game** | one game built step by step: how it starts, the bedroom, leaving home, the fall to the Dark World, a character of your own (Berto) who joins the party, the first fight, a save point and music, game over and exporting |
| **6 More of the World** (optional) | climbing, hazards and dodging, shortcuts, lighting |
| **Appendices** | more about fonts; a quick course in pixel art |
| **Reference** | rooms, tiles, the console, dialogue markup, cutscene functions, `enemy()`, `enc_set()`, the turn object, `item()`, `shop()`, party members, `chapter_option`, User Events |

## About the engine references

**Verified against tlDR Engine commit `73280a31`.** Line numbers drift as the engine
changes; file paths and behaviour are far more stable than the numbers. If a
reference does not line up, search for the surrounding code instead — and please
open an issue.

`tools/check_engine_refs.py` checks this automatically: it resolves every
`path:line` reference and every engine identifier used in the code samples
against a local engine checkout.

```bash
git clone https://github.com/tweenko/tldr-engine ../tldr-engine
python3 tools/check_engine_refs.py --engine ../tldr-engine
```

## Contributing

Contributions are genuinely welcome, from anyone at any level. Especially:

- **corrections** — a step that did not work when you followed it is the most
  valuable thing you can report, and worth more than anything I could write from
  the outside
- engine references that have gone stale
- behaviour that differs from what is described
- whole chapters on things I have not reached yet

If you know the engine well, I would rather be corrected than be polite about it.

## Licence

The handbook text is CC BY 4.0. The tlDR Engine itself is MIT, © tweenko.
