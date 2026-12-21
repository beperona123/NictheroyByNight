# M34 · "Search for a recipe to create a substance that can appease the vines"
Tracker: `Tracker_M34_FindWayToClearVines` · QuestTrackers[34]
Prev: [M33_head_to_rooftop_terrace](M33_head_to_rooftop_terrace.md) · Next: [M35_gather_roses_party_room](M35_gather_roses_party_room.md)

**Como conclui:** `Trig_M34_RecipeReadEnableBrew.OnTriggered → Tracker_M34_FindWayToClearVines.Complete`.
O trigger dispara quando o jogador fecha o livro de receita.

**Passos do jogador:**
1. Ler o livro de receita no balcão do terraço (`Button ReadRecipe`, habilitado ao concluir a M33): **[V]** `Verse_M34_DocInspectorElixirRecipe` (*Nocturne's Garden Elixir*: 3 rosas vermelhas, 1 pena de fênix, 1 frasco de essência vital, preparar no bar).
2. Ao **fechar** o documento, `Trig_M34_RecipeReadEnableBrew` (`inspectionEndedTriggers`) completa a quest e habilita `Btn_M34_BrewVineElixir` no bar.

| # | Device | Papel |
|---|---|---|
| 1 | `Button ReadRecipe` → **[V]** `Verse_M34_DocInspectorElixirRecipe` | Abre o documento da receita. |
| 2 | `Trig_M34_RecipeReadEnableBrew` (ao fechar o documento) | **Completa M34** · habilita `Btn_M34_BrewVineElixir`. |

**Ao concluir:** `Tracker_M35_GatherRoses.Assign to All` · habilita `Btn_M34_CollectRedRose1`, `Btn_M34_CollectRedRose2`, `Btn_M34_CollectRedRose3` · habilita `Trig_M34_SafeDialUnlocked`.
**Scripts:** [document_inspector_Device](../scripts/document_inspector_Device.md).
