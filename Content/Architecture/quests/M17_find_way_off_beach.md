# M17 · "Find a way off this beach"
Tracker: `Tracker_M17_FindWayOffBeach` · QuestTrackers[17]
Prev: [M16_repair_boat](M16_repair_boat.md) · Next: [M18_search_beach_something_cut](M18_search_beach_something_cut.md)

**Como conclui:** `Btn_M17_InspectGateChain.On Interact → Tracker_M17_FindWayOffBeach.Complete`.

**Passos do jogador:** na praia, examinar a corrente do portão ("Inspect Chain", 1 s) → mensagem: *"A rusty chain locks the gate. With the right tool I could cut it…"* (10 s, para todos).

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M17_InspectGateChain` (**habilitado desde o início**) — On Interact | **Completa M17** · `HUDMsg_M17_GateChainLocked.Show` · `Análise6.Submit` · `Accolades_Sys_XPRewards.Award`. Repetível como dica. Só é desligado ao pegar o alicate (M21). |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M18_SearchBeachForCutter.Assign to All` · `Btn_M19_CollectCabinKey.Enable` · `Btn_M17_KnockDownStanchion.Enable`.

**Extra (fora de tracker):** `Btn_M17_KnockDownStanchion` ("Knock Down Stanchion", 1,5 s) desliga a `Barrier_M17_BeachStanchion` e toca a `CSD Stanchion`, liberando uma passagem.

