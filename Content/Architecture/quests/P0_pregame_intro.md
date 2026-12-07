# Pré-jogo · Início da rodada e intro
Tracker: — · —
Prev: — · Next: [M00_find_something_light_way](M00_find_something_light_way.md)

**Raiz de tudo.** A Island Settings (`Core_IslandSettings`) tem *Max Players 4*, *Teams COOPERATIVE*, *Total Rounds 1*, *Spawn Location SPAWN PADS* e *Force Start at Max Players ON (3s)*.

| # | Device | O que faz |
|---|---|---|
| 1 | `Core_RoundSettings` — **On Round Start** | Reseta o estado inicial do mapa: `Tracker_M00_LightTheWay.Assign to All`, `Trig_Sys_EnterCutsceneHideHUD.Trigger` (esconde o HUD), desliga luzes da garagem/teaser, desativa `Barrier_M24_PostChaseFireBlock`, `Beacon GarageWindow`, `Zone_M23_StartVillainChase`, `Chkpt_M16_BeachArrival`, `Barrier_M40_MACDownstairsBlock`, para os áudios `Audio_BGM_AmbienceMusic` e `Audio_AMB_MuffledSea`. |
| 2 | **[V]** `intro sequence controller device` (`intro_sequence_controller_device.verse`) | Em `RoundBeginEvent`, o 1º jogador é registrado no `Intro Player Reference Test2` (`Register Player` + `Activate`), aguarda buffer cosmético, vira o "ator": stasis + **`Hide()`** (a intro é filmada onde ele está e ele não pode aparecer na câmera) + teleporte para a origem + `CSD Intro.Play()`. Os outros (e **quem entrar enquanto a cutscene roda**) viram espectadores: stasis + `Hide()`. Os 4 spawn pads são teleportados para os 4 `TargetProps`. `HUD Message Device Intro Location` exibe `WB_Location` e `HUD Message Device Intro Partners` exibe `WB_Partners` (5 s timed duration). |
| 3 | `CSD Intro` (`LS_Intro`) — **OnStopped** | `Trig_Sys_ExitCutsceneShowHUD` (mostra o HUD) · `CSD VampireWalkingBackground.Play` (loop de fundo até a M16) · `Core_RoundSettings` → **Disable Matchmaking** · `CSD TurnToNight.Play` · `Timer Device FirstQuest.Start` · `Accolades_Sys_XPRewards.Award` · toca `Audio_BGM_AmbienceMusic` e `Audio_AMB_MuffledSea`. |
| 4 | **[V]** `intro sequence controller device` → `OnCinematicEnded` | Libera todo mundo da stasis, `Show()`, teleporta o jogador *i* para o `Player <i> Spawn Pad` (`SpawnPad_P0_Player1` … `SpawnPad_P0_Player4`). |
| 5 | **[V]** `Verse_Dev_GlobalCutsceneSkipManager` | Registra `CSD Intro` como intro (`allowIntroSkip = false`, ou seja, a intro **não** pode ser pulada). Usa `Trig_Sys_EnterCutsceneHideHUD`/`Trig_Sys_ExitCutsceneShowHUD` como entrada/saída de cutscene e `Input_Dev_SkipCutscene` como input de skip. |

**Regra de entrada pretendida (designer):** o join in progress só vale **enquanto a cutscene de intro roda**. Quando ela acaba, ninguém mais entra.

**Configuração atual de entrada** (o Round Settings não sobrescreve nada, porque todos os overrides estão OFF; então vale a Island Settings):
| Opção (Island Settings) | Valor | O que faz (descrição do próprio device) |
|---|---|---|
| MMS Backfill | ENABLED | O matchmaking (MMS) tenta preencher vagas vazias com jogadores procurando partida. É isso que `Disable Matchmaking` desliga no fim da intro. |
| Social Joining | **DISABLED** (temporário) | Um jogador novo pode entrar numa sessão **em andamento** ao entrar pelo amigo ou por convite. Não afeta partidas privadas. **Não existe função para desligar isso em tempo de jogo**, só a configuração estática. |
| Join in Progress Behavior | **SPAWN IMMEDIATELY** | Quem entra com a sessão em andamento ganha personagem na hora. O intro controller põe a pessoa em stasis/hidden até a intro acabar. |
| Island Matchmaking Privacy | PARTY CHOICE | — |

**Limite da plataforma (digest do Verse):** o `round_settings_device` só expõe `EnableMatchmaking`/`DisableMatchmaking`/`ToggleMatchmaking`, que *"desliga a capacidade de jogadores entrarem na ilha por matchmaking"*. Não há API para desligar o Social Joining em tempo de jogo nem para expulsar jogadores. Com o Social Joining ligado (decisão do designer, para amigos poderem se chamar), um amigo **consegue** entrar depois da intro. Esse caso precisa ser tratado em Verse.

**Decisão atual (2026-11-03):** Social Joining **desligado**. Só entra quem vem pelo lobby ou pela party antes ou durante a intro. Depois da intro, o `Disable Matchmaking` fecha o MMS.

📌 **Para depois**
- Religar o Social Joining e tratar quem entrar depois da intro como espectador (via Verse).
- Testar se quem entra durante a intro vê a cutscene de onde ela está (*Always Relevant ON*). O plano B é uma cópia da intro em Instigator Only, tocada só para quem entrou.
- `Timer Device FirstQuest` (10 min, iniciado no fim da intro) habilita `Beacon GarageWindow` como dica se o jogador demorar. Ele é parado quando alguém entra na `Zone_M01_BrokenWallTrigger`.


