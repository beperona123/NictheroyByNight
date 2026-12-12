<div align="center">

![Nictheroy By Night](docs/media/banner.jpg)

**First-person co-op survival horror: vampires have taken over the world and you wake up captured in Niterói.**

[Português](README.md) | **English**

![UEFN](https://img.shields.io/badge/UEFN-Fortnite-fe171d?style=flat-square&logo=fortnite&logoColor=fe171d&labelColor=0b0506)
![Verse](https://img.shields.io/badge/Verse-language-fe171d?style=flat-square&labelColor=0b0506)
![PC](https://img.shields.io/badge/platform-PC-fe171d?style=flat-square&labelColor=0b0506)
![Console](https://img.shields.io/badge/platform-console-fe171d?style=flat-square&labelColor=0b0506)
![Mobile](https://img.shields.io/badge/platform-mobile-fe171d?style=flat-square&labelColor=0b0506)
![Genre](https://img.shields.io/badge/genre-survival%20horror-c6bbbf?style=flat-square&labelColor=0b0506)
![Players](https://img.shields.io/badge/co--op-1%20to%204%20players-c6bbbf?style=flat-square&labelColor=0b0506)

[**Play on Fortnite**](https://www.fortnite.com/@playtimehorror/2241-1219-7937) · [Architecture](#architecture) · [Technical decisions](#technical-decisions) · [Documentation](#documentation)

</div>

## Table of contents

- [About the game](#about-the-game)
- [Gallery](#gallery)
- [Main systems](#main-systems)
- [How to play](#how-to-play)
- [Architecture](#architecture)
- [Technical decisions](#technical-decisions)
- [Exploring the code](#exploring-the-code)
- [Documentation](#documentation)
- [License](#license)

## About the game

**Nictheroy By Night** is a first-person survival horror game for 1 to 4 co-op players, built in **UEFN** (Unreal Editor for Fortnite) with **Verse** and published on Fortnite with island code `2241-1219-7937`. Vampires have taken over the world and you have been captured, with no idea why, in Niterói, Rio de Janeiro. To escape, you have to unravel the city's mysteries: light torches in a warehouse, restart a generator, fix a boat, run from a pursuer, search a building and make your way to the MAC for the final act.

The game was developed by a team, while I was part of **Playtime Games**, a studio that makes games for Fortnite, focused on brand experiences, in partnership with the [**Nictheroy By Night**](https://nictheroybynight.com.br/) group, whose *Vampire: The Masquerade* RPG campaign is set in Niterói. My role was mainly programming, plus level design and part of the screenwriting.

## Gallery

<div align="center">

<img src="docs/media/gameplay-mac.gif" width="100%" alt="Trailer clip">

<img src="docs/media/01-rua-niteroi.jpg" width="49%" alt="Street in Niterói"> <img src="docs/media/02-morcego.jpg" width="49%" alt="Vampire bat">
<img src="docs/media/03-placa-neon.jpg" width="49%" alt="Nictheroy By Night sign"> <img src="docs/media/04-praia-barco.jpg" width="49%" alt="Beach and boat">

</div>

## Main systems

- **Quests:** the game is split into quests shown on a dedicated HUD, and side quests appear on the same HUD.
- **Per-player interfaces:** puzzles, terminals and documents open on their own screens, one at a time for each player, and the rest of the HUD hides while they are open.
- **Interactive items:** objects in the map that open an interface and cannot be picked up.
  - Number pad
  - Safe
  - Security terminal
  - Documents
  - Elixir crafting station
  - Radio
  - Cross ritual
  - Timing minigames
- **Shared inventory:** the whole team uses the same inventory, which returns to its saved state when players restart from a checkpoint.
- **Torch:** each player has a torch with fuel that stuns enemies caught in its light, and the shop sells special torches.
- **Enemies:** guards patrol and capture anyone they find, and vampires chase the team at two points in the story.
- **Cutscenes and scares:** cinematic scenes and scares hide the HUD while they play.
- **Audio:** the ambient music changes when a chase begins.

## How to play

On Fortnite, go to **Search** and look for island code **`2241-1219-7937`**, or open the [island page](https://www.fortnite.com/@playtimehorror/2241-1219-7937). The game is available on PC, console and mobile, solo or with up to 4 players, and uses the usual Fortnite controls on each platform.

You can walk, run from monsters, interact with puzzles, open the inventory and use its items.

## Architecture

The project was built in UEFN, so it follows its base structure: the elements of the game are devices placed in the map and configured in the editor, and Verse scripts control how they behave.

### Game loop

The game revolves around a cycle that repeats with every mission: cutscenes and character lines show what is going on, a new mission shows up and the team goes after what it asks for, whether that is collecting an item, moving on to another area or interacting with something. Along the way there are puzzles and, in some stretches, enemies to run from. When the mission is complete, the story moves on and the cycle starts again.

<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/media/gameloop-en-dark.svg">
  <img src="docs/media/gameloop-en-light.svg" alt="Game loop: understand the context, get the mission, chase the goal, solve puzzles, escape the enemies and complete the mission. If enemies catch the team, it returns to the checkpoint and tries again." width="100%">
</picture>

</div>

If enemies catch the team, the game returns to the last checkpoint. When it is the MAC guards, the checkpoint gives back the inventory, the puzzles and the mission as they were when the area began. In the vampire chases, the team restarts from the beginning of the chase, as many times as it takes.

### How the systems talk to each other

```mermaid
flowchart TB
    ITEMS["Interactive items"]
    ENEMIES["Enemies"]
    CHK["Checkpoint"]
    TESTS["Automated tests"]
    UI["Player interfaces"]
    INV["Team inventory"]
    TORCH["Torch"]
    HUD["Quest HUD"]

    ITEMS -->|"open screens"| UI
    ITEMS -->|"consume items"| INV
    ENEMIES -->|"catch the team"| CHK
    CHK -->|"gives back the saved items"| INV
    CHK -->|"resumes the quest"| HUD
    TESTS -->|"complete quests"| HUD
    UI -->|"hide during screens"| HUD
    UI -->|"hide during screens"| INV
    UI -->|"hide during screens"| TORCH
```

## Technical decisions

- **Quests configured in the editor:** the script reads a list of trackers and a list of texts filled in from the UEFN details panel, so adding a new quest is just adding one item to each list, with no code changes.
- **Per-player multiplayer:** what belongs to a player, like the open screen and the selected item, is stored per player, while the inventory and quest progress belong to the team.
- **Cutscene mode through signals:** cutscenes notify the rest of the game with a pair of signals, enter and exit, and the interface coordinator hides and restores whatever is needed.
- **Checkpoint that undoes the area:** when the team enters the guards' area, the game takes a snapshot of the inventory; if someone is caught, it gives that snapshot back, re-enables the buttons, rewinds the cutscenes and reassigns the mission.
- **Self-recovering enemies:** guards and chasers notice when they are stuck and try another path.
- **Cutscenes in multiplayer:** a cutscene set up only for whoever triggered it shows for a single player, so the ones everyone must see play for everyone.
- **Minigames that work on controller:** the hold-and-release minigame does not fill on controller, so the minigames use the press-at-the-right-moment type.

## Exploring the code

This repository only holds what can be read and reviewed: the Verse code, the documentation and a few helper scripts. It does **not** include maps, 3D models or other UEFN assets, so it cannot be opened in the editor to run the game from here. The goal is to show how the code and the systems work.

To understand the project, start with [`Content/Architecture/INDEX.md`](Content/Architecture/INDEX.md), which links each quest to the script that runs it. To see the game working, play it through the [island code](#how-to-play), on any platform where Fortnite is available.

### Legacy modules

Two files stay in the project only for UEFN compatibility and take no part in the game: `flashlight_manager_device.verse` (the game uses a torch, not a flashlight, but the interface coordinator still references the type) and `inspection_manager.verse` (items are collected directly, with no inspection screen). They were kept so nothing that runs in production changes.

## Documentation

During development I used AI agents connected to UEFN through MCP (Model Context Protocol). That produced a few helper scripts and documentation explaining, for each quest, script and system, which devices take part and what each script does with them. The documents live in `Content/Architecture/`, in Portuguese.

| Document | Description |
| --- | --- |
| [INDEX.md](Content/Architecture/INDEX.md) | Entry point: every quest, Verse script and global system. |
| [quest_test_automation.md](Content/Architecture/systems/quest_test_automation.md) | Automated end-to-end quest test, to make sure the game can be completed from start to finish. |
| [checkpoints_guards.md](Content/Architecture/systems/checkpoints_guards.md) | Checkpoints, guards, chases and NPC safety. |
| [cutscene_mode.md](Content/Architecture/systems/cutscene_mode.md) | Cutscene mode and cutscene visibility in multiplayer. |
| [skilled_interaction.md](Content/Architecture/systems/skilled_interaction.md) | Minigame standard and the difficulty table. |

The automated test goes through the quests in order: it takes the player to each objective, completes the quest, checks the HUD and the state of the world, and captures the game screen at every step. This way, any change to the quest flow can be checked from the beginning to the end of the game.

## License

The code and documentation in this repository are under the [PolyForm Noncommercial 1.0.0](LICENSE): you can read, study and reuse them for noncommercial purposes, keeping the copyright notice. The game, the *Nictheroy By Night* name and logo, the images and the map assets are not covered by this license.

---

<div align="center">

Thanks for stopping by. If you want to try the game, search for **`2241-1219-7937`** on Fortnite.

*Vampire: The Masquerade* is a trademark of its respective owners. This project is not an official product.

</div>
