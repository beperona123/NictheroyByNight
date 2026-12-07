# M22 · "Cut the chain"
Tracker: `Tracker_M22_CutGateChain` · QuestTrackers[22]
Prev: [M21_search_cabin](M21_search_cabin.md) · Next: [M23_M24_find_help_run](M23_M24_find_help_run.md)

**Como conclui:** `Btn_M22_CutGateChain.On Interact → Tracker_M22_CutGateChain.Complete`.

**Passos do jogador:** de volta ao portão, "Break Chain" (1 s) → o portão abre.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M21_CollectBoltCutter` On Interact → `Btn_M22_CutGateChain.Enable` | O botão só existe depois de pegar o alicate. |
| 2 | `Btn_M22_CutGateChain` — On Interact | **Completa M22** · se desliga · `CSD OpenGate.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[16] Chain Bolt Cutter**. |

**Como os itens somem:** o alicate sai do inventário. O portão abre via **CSD** (`CSD OpenGate`).
**Ao concluir:** `Tracker_M23_FindHelpPostBeach.Assign to All`.

