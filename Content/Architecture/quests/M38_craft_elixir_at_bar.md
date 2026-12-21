# M38 · "Craft the Elixir at the Bar"
Tracker: `Tracker_M38_CraftElixirAtBar` · QuestTrackers[38]
Prev: [M37_acquire_vital_essence_safe](M37_acquire_vital_essence_safe.md) · Next: [M39_pour_elixir_on_vines](M39_pour_elixir_on_vines.md)

**Como conclui:** `Btn_M34_CollectFinishedElixir.On Interact → Tracker_M38_CraftElixirAtBar.Complete`.

**Passos do jogador:**
1. Ir até a estação de preparação no balcão do bar: `Btn_M34_BrewVineElixir` ("Brew Elixir").
2. **[V]** `Verse_M34_CraftingStationVineElixir` valida os itens (3 rosas, 1 pena, 1 essência vital), consome os itens e dispara `Trig_CraftedElixir`, que toca `CSD BrewElixir`.
3. Ao terminar, `CSD BrewElixir` habilita `Btn_M34_CollectFinishedElixir` ("Collect Elixir").
4. Ao interagir com `Btn_M34_CollectFinishedElixir`:
   - Conclui a quest `Tracker_M38_CraftElixirAtBar`.
   - Concede o item **[14] Elixir** (`Trig_M34_GrantElixirItem` / `CSD GetElixir`).
   - Habilita `Btn_M35_PourElixirOnVines` na porta de vinhas.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M34_BrewVineElixir` → **[V]** crafting station | Consome os 5 ingredientes · dispara `CSD BrewElixir`. |
| 2 | `Btn_M34_CollectFinishedElixir` — On Interact | **Completa M38** · se desliga · concede o elixir · habilita `Btn_M35_PourElixirOnVines`. |

**Como os itens somem/aparecem:** os ingredientes são consumidos no inventário. O elixir acabado aparece via animação de sequência cinematográfica (**CSD**).
**Ao concluir:** `Tracker_M39_PourElixirOnVines.Assign to All`.
