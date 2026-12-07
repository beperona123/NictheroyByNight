# M07 · "Transfer fuel to the generator"
Tracker: `Tracker_M07_FillGeneratorTank` · QuestTrackers[7]
Prev: [M06_extract_fuel_through_siphon](M06_extract_fuel_through_siphon.md) · Next: [M08_power_up_generator](M08_power_up_generator.md)

**Como conclui:** `Btn_M07_FillGeneratorTank.On Interact → Tracker_M07_FillGeneratorTank.Complete`, na hora (não espera a cutscene).

**Passos do jogador:** no gerador, "Fill Tank ⛽" (3,5 s) → cutscene curta do abastecimento.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M06_SiphonFuelFromCar` When Complete → `Btn_M07_FillGeneratorTank.Enable` | Libera o botão. |
| 2 | `Btn_M07_FillGeneratorTank` — On Interact | **Completa M7** · se desliga · `Trig_M07_ConsumeFullGasCan.Trigger` · `CSD FillGenerator.Play` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `Trig_M07_ConsumeFullGasCan` | **[V]** `Verse_Sys_InventoryManager`: UseTrigger do item **[0] Gas Canister**, que tira o galão do inventário. |
| 4 | `CSD FillGenerator` (`LS_FuelingGenarator`) — OnStopped | `Btn_M08_TurnGeneratorOn.Enable` (prepara a M8) · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem/aparecem:** o galão sai do inventário. A animação do abastecimento é da **CSD** `CSD FillGenerator`.
**Ao concluir:** `Tracker_M08_PowerUpGenerator.Assign to All`.

Nota: a `CSD FillGenerator` **não** esconde o HUD de propósito. É uma animação no mundo, vista com o jogador livre (designer).

