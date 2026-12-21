# M39 · "Pour the Elixir on the Vines"
Tracker: `Tracker_M39_PourElixirOnVines` · QuestTrackers[39]
Prev: [M38_craft_elixir_at_bar](M38_craft_elixir_at_bar.md) · Next: [M40_zipline_to_other_building](M40_zipline_to_other_building.md)

**Como conclui:** `CSD VinesRetract.OnStopped → Tracker_M39_PourElixirOnVines.Complete`.

**Passos do jogador:** nas vinhas, "Pour Elixir on Vines" (0,5 s) → as vinhas recuam e a porta fica livre.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M34_CollectFinishedElixir` On Interact → `Btn_M35_PourElixirOnVines.Enable` | Liberado ao pegar o elixir pronto. |
| 2 | `Btn_M35_PourElixirOnVines` — On Interact | Se desliga · `Trig_M35_ConsumeElixirItem` (**[V]** usa o item **[14] Elixir**) · `CSD VinesRetract.Play` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `CSD VinesRetract` (`LS_VinesRetract`) — OnStopped | **Completa M39** · **`Barrier_M35_VinesDoorBlock.Disable`** (libera a porta) · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** o elixir sai do inventário. As vinhas recuam via **CSD**.
**Ao concluir:** `Tracker_M40_DropThroughH.Assign to All`.
