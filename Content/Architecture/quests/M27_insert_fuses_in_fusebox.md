# M27 · "Insert Fuses in the Fusebox"
Tracker: `Tracker_M27_InsertFuses` · QuestTrackers[27]
Prev: [M26_search_fuses](M26_search_fuses.md) · Next: [M28_go_to_security_terminal](M28_go_to_security_terminal.md)

**Como conclui:** `Btn_M27_InsertFusesInBox.On Interact → Tracker_M27_InsertFuses.Complete`.

**Passos do jogador:** na caixa de fusíveis, "Insert Fuses" (instantâneo) → cutscene dos fusíveis entrando.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M26_SearchForFuses` When Complete → `Btn_M27_InsertFusesInBox.Enable` | Libera o botão. |
| 2 | `Btn_M27_InsertFusesInBox` — On Interact | **Completa M27** · se desliga · `Trig_Sys_EnterCutsceneHideHUD` · `CSD Fuse Insert.Play` · `PM_M27_ShowInsertedFuseA` e `InsertedFuse5` → **Show Props** (fusíveis aparecem na caixa) · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[8] Fuse** (sai a pilha inteira). |
| 3 | `CSD Fuse Insert` — OnStopped | `Trig_Sys_ExitCutsceneShowHUD` · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem/aparecem:** os fusíveis saem do inventário e aparecem na caixa via **Prop Manipulator** (Show Props).
**Ao concluir:** `Tracker_M28_GoToSecurityTerminal.Assign to All`.
