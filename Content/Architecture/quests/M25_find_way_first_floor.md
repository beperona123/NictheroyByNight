# M25 · "Find a way to the first floor"
Tracker: `Tracker_M25_CheckFusebox` · QuestTrackers[25]
Prev: [M23_M24_find_help_run](M23_M24_find_help_run.md) · Next: [M26_search_fuses](M26_search_fuses.md)

**Como conclui:** `Btn_M25_InspectFusebox.On Interact → Tracker_M25_CheckFusebox.Complete`.

**Passos do jogador:** dentro do prédio, examinar a caixa de fusíveis ("Check Fusebox", instantâneo) → mensagem *"Power can't go through without all fuses. I got to find them."*

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M24_RunFromVillain` When Complete → `Btn_M25_InspectFusebox.Enable` | Libera o botão. |
| 2 | `Btn_M25_InspectFusebox` — On Interact | **Completa M25** · se desliga · `HUDMsg_M25_MissingFuses.Show` · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M26_SearchForFuses.Assign to All` · `Btn_M26_CollectFuse1` e `Btn_M26_CollectFuse2` → Enable.

