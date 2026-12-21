# M13 · "Investigate the boat"
Tracker: `Tracker_M13_InvestigateBoat` · QuestTrackers[13]
Prev: [M12_grab_key](M12_grab_key.md) · Next: [M14_find_way_containers_area](M14_find_way_containers_area.md)

**Como conclui:** `Btn_M13_InvestigateBoat.On Interact → Tracker_M13_InvestigateBoat.Complete`.

**Passos do jogador:** no barco, "Check Boat" (instantâneo) → cutscene do barco. Em paralelo, o portão de tábuas ("Check Gate") já pode ser examinado e mostra uma dica.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M12_GrabBoatKey` When Complete | Habilita `Btn_M13_InvestigateBoat` e `Btn_M13_InspectBoardedGate`. |
| 2 | `Btn_M13_InvestigateBoat` — On Interact | **Completa M13** · se desliga · `Trig_Sys_EnterCutsceneHideHUD` · `CSD CheckBoat.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[2] Rusty Key**, que sai do inventário. |
| 3 | `CSD CheckBoat` — OnStopped | `Trig_Sys_ExitCutsceneShowHUD` · `Accolades_Sys_XPRewards.Award`. |
| 4 | `Btn_M13_InspectBoardedGate` ("Check Gate") — On Interact | `HUDMsg_M13_BoardedGateLocked.Show` (dica, pode repetir) · `Accolades_Sys_XPRewards.Award`. É desligado ao pegar o pé de cabra (M14). |

**Como os itens somem:** a chave sai do inventário. Não há prop.
**Ao concluir:** `Tracker_M14_OpenBoardedFence.Assign to All` · `Btn_M14_CollectCrowbar.Enable`.

Nota: a Rusty Key é a **chave do barco**, então ela é consumida ao examinar o barco (designer).

