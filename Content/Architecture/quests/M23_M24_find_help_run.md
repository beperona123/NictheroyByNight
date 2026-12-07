# M23 + M24 · "Find Help" → "Run!!!" (perseguição pós-praia)
Tracker: `Tracker_M23_FindHelpPostBeach` (sic) + `Tracker_M24_RunFromVillain` · QuestTrackers[23..24]
Prev: [M22_cut_chain](M22_cut_chain.md) · Next: [M25_find_way_first_floor](M25_find_way_first_floor.md)

Toda a M23 e a M24 são conduzidas pelo **[V]** `Villain Post Beach Chase Manager` (`vampire_chase_manager.verse`). Não existe nenhum binding de device nesses dois trackers.

**Passos do jogador:** passar pelo portão e subir a rampa → entrar na `Zone_M23_StartVillainChase` → cutscene → o vampiro aparece e persegue → **todos** os jogadores precisam chegar à `Zone_M24_EndVillainChase` → cutscene final → todos na entrada do prédio.

| Fase | O que acontece (Verse) |
|---|---|
| **OnBegin** | Guarda a posição do `NPCSpawner_M23_PostBeachVillain` e estaciona o spawner longe, desligado. Cacheia os checkpoints `Chkpt_M23_PostBeachChaseStart` (início) e `Chkpt_M24_BuildingB2Entrance` (sucesso). Toca o áudio ambiente. |
| **Entrou na Start Zone** (qualquer jogador) | Desliga a zona · registra **todos** no checkpoint de início · teleporta todos para lá e põe em stasis · `Trig_Sys_EnterCutsceneHideHUD` · `CSD PreChase.Play`. |
| **Durante a PreChase** (8 s) | 2 s antes do fim: spawna o vilão (SpawnAt + TeleportTo, contra o bug de multi-andar) · troca o áudio ambiente pelo da perseguição · `SpeedManager.SetChaseActive(true)` (velocidade de fuga). |
| **Início da fuga** | **Completa M23** para todos · `Tracker_M24_RunFromVillain.AssignToAll` + atualiza o HUD · libera a stasis · `Trig_Sys_ExitCutsceneShowHUD` · começa o loop da perseguição (vilão a ×2,3 de velocidade, recálculo de rota a cada 0,5 s, watchdog de travado e de queda). |
| **Pego** (vilão a < 180 uu) | **Game over:** para a música e a velocidade de fuga · some com o vilão · `modal_ui_coordinator.BeginScareForAll` · `CSD_Sys_VillainJumpscare` (3 s) + grito · teleporta todos de volta ao checkpoint de início · **religa a Start Zone**, e entrar nela de novo reinicia a PreChase. |
| **Chegou na End Zone** | Só conclui quando **todos os jogadores conectados** estiverem dentro (cada um que entra fica marcado). |
| **Vitória** | Some com o vilão · volta o áudio ambiente e a velocidade normal · `Trig_Sys_EnterCutsceneHideHUD` · registra e teleporta todos para o `Chkpt_M24_BuildingB2Entrance` em stasis · `CSD EndChase` (6 s) · libera · `Trig_Sys_ExitCutsceneShowHUD` · **completa M24** para todos. |
| **Jogador entra no meio** | Recebe o Mission24 (`Assign`). |

Devices de saída das CSDs: `CSD PreChase.OnStopped → ShowHUDTrigger` · `CSD EndChase.OnStopped → FireBarrier.Enable` (fecha a volta).

**Como os itens somem:** não há item. O vilão some via Verse (`DespawnAll` + estacionar o spawner).
**Ao concluir a M24:** `Tracker_M25_CheckFusebox.Assign to All` · `Btn_M25_InspectFusebox.Enable`.

**Garantias (2026-11-03):**
- A `Zone_M23_StartVillainChase` começa **desligada** (`Core_RoundSettings` On Round Start → Disable) e só liga quando a **M22 conclui** (`Tracker_M22_CutGateChain` When Complete → Enable). O Verse só religa a zona depois de um game over.
- Não existe derrota final (designer): ser pego volta todos ao início da perseguição, com tentativas infinitas.

