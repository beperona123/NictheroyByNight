<div align="center">

![Nictheroy By Night](docs/media/banner.jpg)

**Co-op first-person survival horror: vampires took over the world and you woke up captured in Niterói.**

[Português](README.md) | **English**

![UEFN](https://img.shields.io/badge/UEFN-Fortnite-fe171d?style=flat-square&logo=fortnite&logoColor=fe171d&labelColor=0b0506)
![Verse](https://img.shields.io/badge/Verse-language-fe171d?style=flat-square&labelColor=0b0506)
![Tools](https://img.shields.io/badge/tools-Python%20%2B%20PowerShell-fe171d?style=flat-square&logo=python&logoColor=fe171d&labelColor=0b0506)
![Genre](https://img.shields.io/badge/genre-survival%20horror-c6bbbf?style=flat-square&labelColor=0b0506)
![Players](https://img.shields.io/badge/co--op-1%20to%204%20players-c6bbbf?style=flat-square&labelColor=0b0506)
![Quests](https://img.shields.io/badge/quests-52%20%2B%205%20side%20quests-c6bbbf?style=flat-square&labelColor=0b0506)

[**Play on Fortnite**](https://www.fortnite.com/@playtimehorror/2241-1219-7937) · [Architecture](#architecture-and-technical-decisions) · [Documentation](#documentation) · [E2E tests](Content/Architecture/systems/quest_test_automation.md)

</div>

## Table of contents

- [About the game](#about-the-game)
- [Demo](#demo)
- [Main systems](#main-systems)
- [How to play](#how-to-play)
- [Architecture and technical decisions](#architecture-and-technical-decisions)
- [Explore the code](#explore-the-code)
- [Documentation](#documentation)
- [Team and credits](#team-and-credits)

## About the game

**Nictheroy By Night** is a first-person survival horror game for 1 to 4 players in co-op, built in **UEFN** (Unreal Editor for Fortnite) with **Verse**. Vampires have taken over the world and you have been captured, with no idea why, in Niterói, Rio de Janeiro. To escape, you solve the mystery across **52 main quests and 5 side quests**: lighting torches in a warehouse, powering up a generator, repairing a boat, running from a pursuer, searching a building with a security terminal, a ritual and an elixir, and heading to the MAC for the final act.

The game was built while I was part of **Playtime Games**, a studio that makes games for Fortnite, focused on brand experiences, in partnership with the **Nictheroy By Night** group, whose *Vampire: The Masquerade* RPG campaign is set in Niterói.

**Status:** published on Fortnite with island code `2241-1219-7937`. This repository holds the Verse code, the architecture documentation and the test tooling; UEFN assets are not versioned (see [Explore the code](#explore-the-code)).

## Demo

![Gameplay: the MAC building in Niterói lit in red and a figure in a white coat entering the scene](docs/media/gameplay-mac.gif)

*The MAC building in Niterói lit in red and a figure in a white coat entering the scene.*

| Garage and quest HUD | Warehouse neon sign |
| :---: | :---: |
| ![Garage lit in red with the current quest HUD and the inventory and flashlight shortcuts](docs/media/01-garagem-hud.jpg) | ![Nictheroy By Night neon sign on the warehouse facade](docs/media/02-placa-neon.jpg) |
| **Beach, boat and cabin** | **Iron gate and objective counter** |
| ![Beach at night with a boat and a cabin in the background](docs/media/03-praia-barco.jpg) | ![Iron gate with the active objective and the 0/1 counter on the HUD](docs/media/04-portao-objetivo.jpg) |

*Captures from the official island trailer.*

## Main systems

- **Quests and HUD:** 52 main quests (M00 to M51) and 5 side quests, in `QuestTrackers` order. The HUD advances when the current tracker completes, and six quests have an X/Y counter (planks and tools, fuses, elixir ingredients, batteries, freeing the parents and ritual crosses) (`quests_hud_device`).
- **Per-player modal UI:** one modal UI at a time for each player (terminal, document, pinpad, safe, crafting, shop); while it or a cutscene is active, the inventory, the quest HUD and the torch bar are hidden and inputs are locked (`modal_ui_coordinator`).
- **Team inventory:** 25 configurable slots shared by the team, with snapshot and restore for checkpoints (`inventory_manager_device`).
- **Torch:** one per player, with fuel, a stun for enemies inside the light and special torches (holy, incendiary, containment) sold in the shop (`torch_manager`).
- **Puzzles:** numeric keypad (`pinpad_device`), dial safe (`safe_dial_lock_device`), security terminal with login and virtual keyboard (`security_terminal_device`), document reading (`document_inspector_Device`), elixir crafting station (`crafting_station_device`), cross ritual (`cross_ritual_device`), radio side quests (`radio_puzzle_manager`) and timing minigames with Skilled Interaction.
- **Guard AI and chases:** guards with perception-trigger vision, patrol and a capture that resets the area (`guard_device`, `guard_area_device`, `guard_game_manager`); two chases, one after the beach and one at the end (`vampire_chase_manager`, `ritual_chase_manager`); recovery for NPCs that fall through the floor (`npc_safety`).
- **Cutscenes and scares:** global cutscene mode, cinematic messages and scares (`global_cutscene_manager`, `cinematic_message_manager`, `scare_cinematic_manager`, `intro_sequence_controller_device`).
- **Audio and shop:** 54 audio players, with the ambience and chase music switched by the chase and guard managers (`ambience_audio_manager`), and a shop with scares, permanent speed and special torches (`vbucks_shop`).
- **E2E tests:** a suite that walks through all 52 quests, simulates progression, reads Verse telemetry and captures the Fortnite client screen at 1080p (`Content/tools/run_quest_automation.py`).

## How to play

In Fortnite, go to **Search** and look for island code **`2241-1219-7937`**, or open the [island page](https://www.fortnite.com/@playtimehorror/2241-1219-7937). You can play alone or with up to 4 people; the inventory and quest progress belong to the team.

The HUD shows the main shortcuts:

| Action | Input |
| --- | --- |
| Open the inventory | `I` |
| Toggle the flashlight | `F` |

## Architecture and technical decisions

The game code lives in `Content/`, together with the documentation and the tools:

| Path | Contents |
| --- | --- |
| `Content/*.verse` | 34 Verse files (about 12.4k lines), with 27 classes that inherit from `creative_device` |
| `Content/Architecture/` | One document for each quest, script and system; [`INDEX.md`](Content/Architecture/INDEX.md) is the entry point |
| `Content/tools/` | Python and PowerShell tools: UEFN MCP client, E2E suite, NPC navigation tests, screen capture and documentation utilities |
| `docs/media/` | Banner, captures and the pipeline that generates them (`_build/`) |

How the main systems talk to each other:

```mermaid
flowchart TB
    PUZ["Puzzles and crafting<br/>pinpad, safe, terminal,<br/>documents, elixir, radio"]
    IA["AI and chases<br/>guard_area_device, guard_device,<br/>vampire_chase_manager and<br/>ritual_chase_manager"]
    E2E["E2E suite<br/>run_quest_automation.py"]

    subgraph NUCLEO["Core player state and UI"]
        direction LR
        MODAL["modal_ui_coordinator<br/>1 modal UI per player"]
        INV["inventory_manager_device<br/>team inventory"]
        TORCH["torch_manager<br/>torch, fuel, stun"]
        HUD["quests_hud_device<br/>QuestTrackers M00 to M51"]
    end

    PUZ -->|"open modal UI"| MODAL
    PUZ -->|"consume items"| INV
    IA -->|"snapshot and restore"| INV
    IA -->|"CancelStun"| TORCH
    IA -->|"RestoreMainQuest,<br/>completes M23 and M24"| HUD
    E2E -->|"MCP: DiagAutoTestQuests"| HUD
    HUD -.->|"TEST_RUNNER logs"| E2E
    MODAL -->|"hides and restores"| HUD
    MODAL -->|"hides and restores"| INV
    MODAL -->|"hides and restores"| TORCH
    TORCH -->|"RefreshMainQuest"| HUD
```

### Technical decisions and lessons learned

- **Per-player multiplayer safety.** What belongs to a player lives in `[player]` maps, not in global variables: `ActiveModal` (`modal_ui_coordinator`), `ActiveSessions` (`document_inspector_Device`), `PlayerUIs` and `PlayerSelectedSlot` (`inventory_manager_device`) and `HiddenPlayers` (`guard_game_manager`). What belongs to the team, such as the inventory and quest progress, is shared on purpose, and dynamic goals follow whoever is in the match: M00 requires one torch per player, recalculated on `PlayerAdded` and `PlayerRemoved`.
- **Modal and cutscene coordination.** Only one modal UI per player, controlled by a single coordinator. Cutscene mode is a pair of triggers (enter and exit) that the quest HUD, the inventory and the coordinator listen to, and a scare force-closes everything. A multiplayer lesson: an *Instigator Only* cutscene played in a loop shows up for one player only; to let everyone see it, the fix is *Everyone* with `Play()`.
- **Verse concurrency.** Waiting for respawns, cutscene ends and chase timers uses `<suspends>` functions, `spawn` and `race` (177, 100 and 27 occurrences in the code).
- **E2E test automation.** The suite teleports the player to each quest objective, completes the tracker, reads the `[QUEST_LOG]` and `[TEST_RUNNER]` events from Verse and captures the client screen. A production rule protects the map: `DiagAutoTestQuests` and `DiagAutoSkip` must go back to `false`, and the orchestrator does that in a `finally` block. Details in [`quest_test_automation.md`](Content/Architecture/systems/quest_test_automation.md) (in Portuguese).
- **NPC AI that recovers.** A guard only sees players who are not hiding; after 2 s without moving during a chase it reissues the order, and after 6 s it tries a waypoint far from the players. In the post-beach chase attempts are unlimited, and a capture sends the player back to the starting point. Route diagnostics are off by default.
- **Living documentation.** Every script has a document, and `check_doc_labels.py` checks that names in backticks match real map labels. Inserting a quest in the middle renumbers the whole sequence after it, and that rule is written in [`INDEX.md`](Content/Architecture/INDEX.md).
- **Platform limits on record.** I wrote down what did not work: the *Charge and Release* Skilled Interaction type does not fill on a controller (the default stayed on *Normal*), and a scare never shares an actor with another cutscene.

## Explore the code

The UEFN binary assets (`.uasset` and `.umap`) are **not** in this repository. The map uses World Partition with *One File Per Actor*, with more than 7,000 individual actors, and the full project is about 5 GB. All of it is managed by Unreal Revision Control (Lore) inside UEFN, not by Git. What is versioned here is what can be read and reviewed without opening the editor: the Verse code, the architecture documentation and the tools.

That is why this repository does not open in UEFN by itself. To understand the project, start at [`Content/Architecture/INDEX.md`](Content/Architecture/INDEX.md), which connects each quest to the script and the actor that runs it. To see the result, play through the [island code](#how-to-play). The test and capture tools in `Content/tools/` need UEFN open with the MCP server running, and the documentation tools use a local dump of the map (`Content/_Local/`, outside Git).

## Documentation

The documents are in `Content/Architecture/`, in Portuguese.

| Document | Description |
| --- | --- |
| [INDEX.md](Content/Architecture/INDEX.md) | Entry point: every quest, the Verse scripts and the global systems. |
| [quest_test_automation.md](Content/Architecture/systems/quest_test_automation.md) | E2E test suite over MCP and Verse, with visual HUD validation (M00 to M51). |
| [checkpoints_guards.md](Content/Architecture/systems/checkpoints_guards.md) | Checkpoint rule, MAC guards, chases and NPC safety. |
| [cutscene_mode.md](Content/Architecture/systems/cutscene_mode.md) | Cutscene mode and cutscene visibility in multiplayer. |
| [skilled_interaction.md](Content/Architecture/systems/skilled_interaction.md) | Minigame pattern and the difficulty table. |
| [media/_build/README.md](docs/media/_build/README.md) | How the banner, captures and GIF in this README are generated (in Portuguese). |

## Team and credits

The game was built by a team. This section records my role and the organizations involved.

| Who | Contribution |
| --- | --- |
| **Bernardo Gara Perona** ([@beperona123](https://github.com/beperona123)) | Programming (Verse, main role), level design and part of the script. |
| **Playtime Games** | The studio where the game was developed. |
| **[Nictheroy By Night](https://nictheroybynight.com.br/) group** | Project partner, with the *Vampire: The Masquerade* RPG campaign set in Niterói. |

*Vampire: The Masquerade* is a trademark of its respective owners. This project is not an official product.

<!-- TODO(Bernardo): add the "License" section once the LICENSE file is defined (subissue #4). -->
