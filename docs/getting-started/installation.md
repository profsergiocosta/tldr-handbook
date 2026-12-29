# Installation

!!! info "Before you begin"
    Have a GitHub account, Git and a compatible GameMaker installation. If you already have a game repository, do not repeat the empty-repository import.

## What you need

| Requirement | Notes |
|---|---|
| **GameMaker** | The handbook is based on engine commit `0ae53448`; that project records IDE `2026.1.0.27` in `tldr-engine.yyp`. Opening it in an older IDE may fail; a newer one will offer to upgrade the project format. Check that field if GameMaker complains. |
| **Git** | Required for the recommended learning path. Fonts and rooms are binary-ish assets that are painful to undo by hand. |
| **A code editor** | Optional. GameMaker's built-in editor is fine; an external one is handy for the batch edits this book occasionally suggests. |

The engine code is MIT licensed. When distributing your own game, use art, music, fonts and other assets that you made or have permission to distribute; the engine code license does not automatically license third-party content.

## Getting the project

The engine's author asks you **not** to just download or clone the repository. Create a repository of your own and pull the engine into it, so that you can take future updates with a normal `git pull` (see [Updating the engine](#updating-the-engine) below).

![The upstream engine repository is fetched into a local working copy, and the local project is pushed to the student’s own GitHub repository](../images/getting-started/preview/repository-workflow.svg)

Both methods below give you the same layout. The local project is where you open the `.yyp` file and make changes; your own GitHub repository stores your progress. The upstream engine remains a separate source of updates.

### Using GitHub Desktop (Windows or macOS)

1. Install [GitHub Desktop](https://desktop.github.com/) if necessary and create a **new empty repository** on GitHub, without a README or initial commit.
2. Clone your empty repository with GitHub Desktop. Open its terminal (Command Prompt is fine on Windows).
3. Run the commands below from the repository root. Stop if this is not a new empty repository.

    ```bash
    git remote add upstream https://github.com/tweenko/tldr-engine.git
    git fetch upstream main
    git switch -c my-game 0ae53448e0f09920233bf82e57302202f22726d4
    git push -u origin my-game
    ```

4. Return to GitHub Desktop, select `my-game`, and check that the project files now appear. Push future commits to **your** repository, not the engine owner's repository.

### Using Git from a terminal (including Ubuntu)

Create a **new empty GitHub repository** (no README, licence or initial commit). Replace
`YOUR-NAME` and `YOUR-GAME` with its actual owner and name:

```bash
git clone https://github.com/YOUR-NAME/YOUR-GAME.git
cd YOUR-GAME
git remote add upstream https://github.com/tweenko/tldr-engine.git
git fetch upstream main
git switch -c my-game 0ae53448e0f09920233bf82e57302202f22726d4
git push -u origin my-game
```

This imports the reviewed engine revision and its history without resetting or
force-pushing any branch. `origin` is where you save your game; `upstream` is where
future engine updates come from. **Do not repeat this import in a game that already
contains your work.** If the repository has an initial commit, stop and create the empty
repository described above instead of discarding that commit.

### Verify the version before opening GameMaker

The examples and line references were reviewed against
[`0ae53448`](https://github.com/tweenko/tldr-engine/commit/0ae53448e0f09920233bf82e57302202f22726d4).
Using the pinned revision is recommended for a first linear reading. You can use a
newer engine at your own discretion, but the examples may require adaptation.

From the repository root:

```bash
git remote -v
git branch --show-current
git rev-parse HEAD
git status --short
```

Check that the repository is yours, the branch is `my-game`, HEAD starts with
`0ae53448`, and the working copy is clean. If the commit was not found after fetching,
check your upstream URL and fetch again; do not replace the hash with the latest
revision silently.

Open **`tldr-engine.yyp`**, not a single GML file, from this directory in GameMaker.
Select an installed Runtime compatible with the IDE; record the selected **IDE version,
Runtime version, target platform and VM/YYC target** alongside the commit. The project
records IDE `2026.1.0.27`; the exact Runtime is not pinned by that field. On Ubuntu follow
[GameMaker's Ubuntu setup guide](https://gamemaker.io/en/help/articles/setting-up-for-ubuntu)
for the target's prerequisites. Do not update the engine merely to resolve a missing
platform SDK.

!!! warning "Already following the book?"
    Keep the existing game repository. Record its current revision and back it up;
    never use a reset, force push or another import to match the printed hash.
    Use a separate empty repository if you want to test the pinned engine from scratch.

!!! note "About source references"
    Engine path and line references use the pinned revision above. The weekly automated
    check also detects drift in the latest upstream. Static reference checks do not
    establish that an IDE/Runtime combination or all of the rooms have been play-tested.

## First run

Press **Run** (++f5++). You should land in the engine's demo content. The first build can take a few minutes; later runs are much faster.

Now check the debug console. Click the game window, **hold ++tab++** and, still holding it, **hold ++h++** until the bar under the command name fills. If a list of commands appears on screen, the engine is installed correctly. How the console works is explained in [GameMaker in twenty minutes](gamemaker-basics.md#the-debug-console), and every command is in the [console reference](../reference/console.md).

## The lay of the land

You do not need to know all of this yet, but it helps to know where things live.

```text
objects/
  o_actor…        the player and party members
  o_actor_e…      enemies, in the overworld and in battle
  o_enc…          everything about a battle in progress
  o_turn…         attack patterns — one object per attack
  o_ow_…          overworld props: NPCs, signs, chests
  o_dev_…         editor helpers you place in rooms
scripts/
  enc_enemies/    the enemy() base struct
  enc_sets/       the enc_set() base struct
  enc_scripts/    battle functions (damage, mercy, starting a fight)
  custom/         engine-wide helpers, including a custom instance_create
  loc/            localization
rooms/
  room_ex_…       example rooms — read these, they are the real documentation
datafiles/loc/    translation and font-mapping JSON
```

!!! note "Where your own content goes"
    The engine keeps its examples in `ex_`-prefixed scripts and expects you to write your own game content in dedicated scripts (you will create these while building your first game in Part 2):

    - `scripts/rpg_enc_enemies/rpg_enc_enemies.gml` — your enemies
    - `scripts/rpg_enc_sets/rpg_enc_sets.gml` — your encounters

    Keeping your code out of the `ex_` files makes it much easier to pull engine updates later.

## Naming convention

The engine suggests this scheme for your own assets:

```text
{asset type}_{project prefix}_{category}*_{identifier}_{state}*_{substate}*     (* = optional)
spr_g_rune_togore_down_happy_light
```

Asset-type prefixes: none for scripts, `o_` objects, `spr_` sprites, `room_` rooms, `shd_` shaders. The engine's own examples use the project prefix `ex_`; pick another for your game so your assets never collide with the examples. *State* and *substate* let code find a variant by appending to a sprite name.

## Saving your progress

At the end of each practical chapter, save all changed assets in GameMaker and run
the chapter's checkpoint. Close the game window; then review the project changes
in GitHub Desktop or from the repository root:

```bash
git status --short
git diff --stat
git add -A
git diff --cached --stat
git commit -m "Checkpoint: working bedroom"
git push
```

The example message is for Chapter 4; use the actual feature you tested for other
checkpoints. Before committing, make sure the staged list contains only your intended
project resources, not passwords, local save files or exported executables. If an
unexpected path was staged, unstage that path with `git restore --staged PATH` and
investigate it without deleting the file.

A checkpoint is a known-good revision of **your game**, not a downloadable complete
GameMaker project. If a later chapter fails, inspect the previous commit in a separate
copy/branch; do not erase your working changes. You can keep local checkpoints even
when GitHub is temporarily unavailable.

## Updating the engine

For a first read, finish the working game before updating. If you decide to update,
commit your project and ensure the working tree is clean. With the `upstream` remote
from the import step, try the update on a separate branch:

```bash
git switch my-game
git switch -c try-engine-update
git fetch upstream main
git merge upstream/main
```

Use `git merge --abort` if the merge is in progress and you cannot resolve conflicts.
If it succeeds, compile and replay the previous checkpoints on the update branch.
Only then integrate the tested branch into `my-game`. If the build fails, switch back
to `my-game` and keep the original working revision. When your project uses a different
branch name, substitute it for `my-game`. Never push to the upstream engine repository.

!!! success "Checkpoint — Chapter 2"
    Record the engine commit, IDE and Runtime; run the demo and open the debug help (++tab++ + ++h++). Close the game and keep your baseline commit. Do not proceed if the unmodified engine fails to build.

    Once this passes, [save a progress checkpoint](installation.md#saving-your-progress).

## Next

[GameMaker in twenty minutes](gamemaker-basics.md): the editor, events, rooms and the console, explained once, before the first chapter that uses them.
