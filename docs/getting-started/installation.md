# Installation

## What you need

| Requirement | Notes |
|---|---|
| **GameMaker** | The upstream project was last saved with IDE `2026.1.0.27` (`IDEVersion` in `tldr-engine.yyp`, as of November 2026). Opening it in an older IDE may fail; a newer one will offer to upgrade the project format. Check that field if GameMaker complains. |
| **Git** | Not strictly required, but the engine ships as a Git repository and you will want the safety net. Fonts and rooms are binary-ish assets that are painful to undo by hand. |
| **A code editor** | Optional. GameMaker's built-in editor is fine; an external one is handy for the batch edits this book occasionally suggests. |

The engine code is MIT licensed. When distributing your own game, use art, music, fonts and other assets that you made or have permission to distribute; the engine code license does not automatically license third-party content.

## Getting the project

The engine's author asks you **not** to just download or clone the repository. Create a repository of your own and pull the engine into it, so that you can take future updates with a normal `git pull` (see [Updating the engine](#updating-the-engine) below).

![The upstream engine repository is fetched into a local working copy, and the local project is pushed to the student’s own GitHub repository](../images/getting-started/preview/repository-workflow.svg)

Both methods below give you the same layout. The local project is where you open the `.yyp` file and make changes; your own GitHub repository stores your progress. The upstream engine remains a separate source of updates.

### Using GitHub Desktop (Windows or macOS)

1. Install [GitHub Desktop](https://desktop.github.com/) if you do not have it.
2. Create an empty repository on the GitHub website, then clone it with GitHub Desktop.
3. Open that repository in a terminal (Command Prompt on Windows) and fetch the engine into it:

    ```bash
    git fetch https://github.com/tweenko/tldr-engine.git main
    git reset --hard FETCH_HEAD
    ```

    **Only run this reset in your new, empty repository.** It discards uncommitted changes.

    The official documentation writes the second command with a URL instead of `FETCH_HEAD`; `git reset` needs a commit, so `FETCH_HEAD` (the commit you just fetched) is what actually works.

4. Push the imported history to your own repository using **Push origin** in GitHub Desktop. If you have not created a remote repository yet, publish it first. Check the repository name before pushing; it should be your repository, not the engine’s.

### Using Git from a terminal (including Ubuntu)

Create a **new empty GitHub repository**, with no README or other initial files. Replace `YOUR-NAME` and `YOUR-GAME` with its actual owner and name:

```bash
git clone https://github.com/YOUR-NAME/YOUR-GAME.git
cd YOUR-GAME
git fetch https://github.com/tweenko/tldr-engine.git main
git reset --hard FETCH_HEAD
git branch -M main
git push -u origin main
```

Do not run the reset in an existing game with work you want to keep. This procedure imports the engine history into your own repository. If you want to reproduce the version used for this December 2026 review, the engine revision is [`0ae53448`](https://github.com/tweenko/tldr-engine/commit/0ae53448e0f09920233bf82e57302202f22726d4). The newest engine may have changes; record the revision you actually use with `git rev-parse HEAD` before making your own edits.

Open `tldr-engine.yyp` in GameMaker. Check that the selected Runtime is compatible with your IDE and platform; see [GameMaker's Ubuntu setup guide](https://gamemaker.io/en/help/articles/setting-up-for-ubuntu) for Linux-specific requirements.

!!! note "About the repository this book links to"
    Every engine link and line reference in this book points to the official engine, [`tweenko/tldr-engine`](https://github.com/tweenko/tldr-engine), and a weekly check runs them against its latest version. If a line number has drifted after an engine update, search the file for the name in the text: the code is usually a few lines away. The engine's own [documentation](https://docs.google.com/document/d/14SpnU32P-_HLdNS17gwaIe8Z2mO8AG1KUUGMe_hNdzM/edit?tab=t.0) and [Discord](https://discord.gg/x3t8JTyC2p) are the places to ask when this book is silent.

!!! tip "Work on a branch"
    Before you change anything, branch. You will be regenerating font assets and editing rooms, and both produce diffs that are hard to read and easy to get wrong.

    ```bash
    git switch -c my-game
    ```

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

## Updating the engine

Updating only works if you set the project up as described above. Commit your work first, then in a terminal opened in your repository:

```bash
git pull --no-rebase https://github.com/tweenko/tldr-engine.git main
```

If an editor opens asking for a commit message, fill it in and close it. Then open GitHub Desktop or use Git and your code editor, resolve any merge conflicts (an editor such as Visual Studio Code makes this easier), and push. Conflicts are most likely in files you edited inside `@Engine`, which is another reason to keep your content in your own scripts.

## Next

[GameMaker in twenty minutes](gamemaker-basics.md): the editor, events, rooms and the console, explained once, before the first chapter that uses them.
