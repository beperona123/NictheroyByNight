# M21 · "Search the cabin"
Tracker: `Tracker_M21_SearchCabinForCutter` · QuestTrackers[21]
Prev: [M20_unlock_cabin](M20_unlock_cabin.md) · Next: [M22_cut_chain](M22_cut_chain.md)

**Como conclui:** `Btn_M21_CollectBoltCutter.On Interact → Tracker_M21_SearchCabinForCutter.Complete`.

**Passos do jogador:** dentro da cabana (escura, depois da M20), achar o alicate: "Grab Chain Bolt Cutter" (2 s).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M20_UnlockCabin` When Complete → `Btn_M21_CollectBoltCutter.Enable` | Libera o alicate. |
| 2 | `Btn_M21_CollectBoltCutter` — On Interact | **Completa M21** · se desliga · `PM_M21_HideBoltCutter.Hide Props` · **habilita `Btn_M22_CutGateChain`** · desliga `Btn_M17_InspectGateChain` (a dica da corrente) · `Análise5.Submit` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[16] Chain Bolt Cutter**. |

**Como os itens somem:** **Prop Manipulator** (`PM_M21_HideBoltCutter`).
**Ao concluir:** `Tracker_M22_CutGateChain.Assign to All`.

