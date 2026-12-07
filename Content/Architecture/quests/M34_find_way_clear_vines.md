# M34 · "Find a way to clear the vines"
Tracker: `Tracker_M34_FindWayToClearVines` · QuestTrackers[34]
Prev: [M33_head_to_rooftop_terrace](M33_head_to_rooftop_terrace.md) · Next: [M35_gather_elixir_ingredients](M35_gather_elixir_ingredients.md)

**Como conclui:** `Trig_M34_RecipeReadEnableBrew.OnTriggered → Tracker_M34_FindWayToClearVines.Complete`.
O trigger é disparado ao fechar a leitura do livro de receita do elixir no documento.

**Passos do jogador:**
1. Ler o livro de receita no balcão do terraço: "Read Recipe" → **[V]** `Verse_M34_DocInspectorElixirRecipe` (*Nocturne's Garden Elixir*: 3 rosas vermelhas do lounge, 1 pena de fênix, 1 frasco de essência vital, preparar no bar).
2. Ao **fechar** o documento, `Trig_M34_RecipeReadEnableBrew` (`inspectionEndedTriggers`) é acionado:
   - Completa o `Tracker_M34_FindWayToClearVines`.
   - Habilita `Btn_M34_BrewVineElixir` no bar.
   - Atribui a próxima quest: `Tracker_M35_GatherElixirIngredients`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M34_ReadElixirRecipe` → **[V]** `Verse_M34_DocInspectorElixirRecipe` | Abre o documento da receita de Nocturne. |
| 2 | `Trig_M34_RecipeReadEnableBrew` (disparado ao fechar o documento) | **Completa M34** · habilita `Btn_M34_BrewVineElixir`. |

**Ao concluir:** `Tracker_M35_GatherElixirIngredients.Assign to All`.
