# M06 · "Extract fuel through the siphon"
Tracker: `Tracker_M06_SiphonFuelFromCar` · QuestTrackers[6]
Prev: [M05_car_tank_has_gas](M05_car_tank_has_gas.md) · Next: [M07_transfer_fuel_generator](M07_transfer_fuel_generator.md)

**Como conclui:** `SI_M06_SiphonFuel.OnInteractSuccess → Tracker_M06_SiphonFuelFromCar.Complete`.

**Passos do jogador:** no galão embaixo do carro, "Extract Fuel ✋" (2 s) → minigame de timing "⛽ Siphon Fuel ⛽" (Skilled Interaction: 4 acertos, zona boa 50 / perfeita 20, encolhe 13 a cada acerto, limite de 60 s).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M05_PlaceCanisterUnderCar` When Complete → `Btn_M06_StartSiphonFuel.Enable` | Libera o botão. |
| 2 | `Btn_M06_StartSiphonFuel` — On Interact | `SI_M06_SiphonFuel.BeginInteractionForInstigator` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `SI_M06_SiphonFuel` (padrão de [skilled_interaction](../systems/skilled_interaction.md)) | **Started** → desliga o botão · **Fail/Interrupted** → religa o botão · **Success** → **completa M6**, desliga botão e SI, `Trig_M06_CollectFullGasCan.Trigger`, `PM_M05_GasCanUnderCar.Hide Props`. |
| 4 | `Trig_M06_CollectFullGasCan` | **[V]** `Verse_Sys_InventoryManager`: CollectTrigger do item **[0] Gas Canister** (o galão volta cheio para o inventário) · `Audio_SFX_PickUpItem.Play`. |

**Como os itens somem:** **Prop Manipulator** (`PM_M05_GasCanUnderCar` esconde o galão de baixo do carro).
**Ao concluir:** `Tracker_M07_FillGeneratorTank.Assign to All` · `Btn_M07_FillGeneratorTank.Enable`.

