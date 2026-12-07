# M36 · "Craft the Elixir at the Bar"
Tracker: `Tracker_M36_CraftElixirAtBar` · QuestTrackers[36]
Prev: [M35_gather_elixir_ingredients](M35_gather_elixir_ingredients.md) · Next: [M37_pour_elixir_on_vines](M37_pour_elixir_on_vines.md)

**Como conclui:** `Btn_M34_CollectFinishedElixir.On Interact → Tracker_M36_CraftElixirAtBar.Complete`.

**Passos do jogador:**
1. Ir até a estação de preparação no balcão do bar: `Btn_M34_BrewVineElixir` ("Brew Elixir").
2. **[V]** `Verse_M34_CraftingStationVineElixir` valida os itens (3 rosas, 1 pena, 1 essência vital), consome os itens e dispara `Trig_M34_ElixirBrewedSuccess`.
3. `CSD BrewElixir` toca a animação de preparo e, ao finalizar, habilita `Btn_M34_CollectFinishedElixir` ("Collect Elixir").
4. Ao interagir com `Btn_M34_CollectFinishedElixir`:
   - Conclui a quest `Tracker_M36_CraftElixirAtBar`.
   - Concede o item **[14] Elixir** (`Trig_M34_GrantElixirItem` / `CSD GetElixir`).
   - Habilita `Btn_M35_PourElixirOnVines` na porta de vinhas.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M34_BrewVineElixir` → **[V]** crafting station | Consome os 5 ingredientes · dispara `CSD BrewElixir`. |
| 2 | `Btn_M34_CollectFinishedElixir` — On Interact | **Completa M36** · se desliga · concede o elixir · habilita `Btn_M35_PourElixirOnVines`. |

**Como os itens somem/aparecem:** os ingredientes são consumidos no inventário. O elixir acabado aparece via animação de sequência cinematográfica (**CSD**).
**Ao concluir:** `Tracker_M37_PourElixirOnVines.Assign to All`.
