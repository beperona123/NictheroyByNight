# M05 · "This car's tank has gas. Place the canister bellow it."
Tracker: `Tracker_M05_PlaceCanisterUnderCar` · QuestTrackers[5]
Prev: [M04_canister_is_empty_search](M04_canister_is_empty_search.md) · Next: [M06_extract_fuel_through_siphon](M06_extract_fuel_through_siphon.md)

**Como conclui:** `Btn_M05_PlaceCanisterUnderCar.On Interact → Tracker_M05_PlaceCanisterUnderCar.Complete`.

**Passos do jogador:** no carro certo, "Place Fuel Canister ✋" (2 s) → o galão aparece embaixo do carro.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M04_SearchCarsForGas` When Complete → `Btn_M05_PlaceCanisterUnderCar.Enable` | Libera o botão. |
| 2 | `Btn_M05_PlaceCanisterUnderCar` — On Interact | **Completa M5** · se desliga · `UseGasCanToFillTrigger.Trigger` · `PM_M05_GasCanUnderCar.Show Props` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `UseGasCanToFillTrigger` | **[V]** `Verse_Sys_InventoryManager`: UseTrigger do item **[0] Gas Canister**, que tira o galão do inventário. |
| 4 | `PM_M05_GasCanUnderCar` (Prop Manipulator, *Affect All in Zone OFF*) | Mostra o galão embaixo do carro. Na M6 ele é escondido de novo (`SI_M06_SiphonFuel` sucesso → Hide Props). |

**Como os itens somem/aparecem:** **Prop Manipulator** (`PM_M05_GasCanUnderCar`).
**Ao concluir:** `Tracker_M06_SiphonFuelFromCar.Assign to All` · `Btn_M06_StartSiphonFuel.Enable`.

Nota: o `UseGasCanToFillTrigger` é disparado pelo botão e carrega o jogador que apertou. O inventory manager **ignora trigger sem instigador** (`if (Agent := AgentOpt?)`), então ligar esses triggers por binding de botão funciona, mas um `.Trigger()` sem agente em Verse não funcionaria.

