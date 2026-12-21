# M51 · "Free your dad"
Tracker: `Tracker_M51_FreeYourDad` · QuestTrackers[51]
Prev: [M50_search_upper_floor](M50_search_upper_floor.md) · Next: [M52_read_nocturne_grimoire_on](M52_read_nocturne_grimoire_on.md)

**Como conclui:** `Trig_M45_CompleteRescueDelayed7s.OnTriggered → Tracker_M51_FreeYourDad.Complete` (**atraso de 7 s**).

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M45_BreakParentsChains` ("Break the Chains", 3 s, *Times 1*) — On Interact | Se desliga · `Trig_Sys_EnterCutsceneHideHUD` · `Trig_M49_UpdateCounterHUD` · **`Trig_M45_StartFinalRitualChase`** · `Trig_M45_CompleteRescueDelayed7s` · `Accolades_Sys_XPRewards.Award`. |
| 2 | `Trig_M49_UpdateCounterHUD` | Sem efeito no HUD: o slot 51 de `UpdateQuestCounterTrigger` está vazio e o tracker tem Target 1. |
| 3 | `Trig_M45_StartFinalRitualChase` | Os guardas se desligam (stand down) · **[V]** `Ending Villain Chase Manager` (`ritual_chase_manager.verse`) começa: `CSD FreeFather` (8,2 s, todos em stasis e invisíveis) → todos registrados e teleportados para o `Chkpt_M45_MACSecondFloorChase` → 4 s de fôlego → spawna o vilão (`NPCSpawner_M45_FinalRitualVillain`), música de perseguição, velocidade de fuga. |
| 4 | `Trig_M45_CompleteRescueDelayed7s` (7 s) | **Completa M51** · habilita `Btn_M46_ReadAltarGrimoire`. |

**Pego durante a perseguição final:** jumpscare → volta ao checkpoint do 2º andar após 3 s. Sem derrota final.
**Ao concluir:** `Tracker_M52_ReadAltarGrimoire.Assign to All` · `Chkpt_M45_MACSecondFloorChase.Enable`.
