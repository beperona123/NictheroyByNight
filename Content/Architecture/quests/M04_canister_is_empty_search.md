# M04 · "The canister is empty. Search the abandoned cars for gasoline"
Tracker: `Tracker_M04_SearchCarsForGas` · QuestTrackers[4]
Prev: [M03_find_fuel_generator_needs](M03_find_fuel_generator_needs.md) · Next: [M05_car_tank_has_gas](M05_car_tank_has_gas.md)

**Como conclui:** `Btn_M04_SearchCarWithGas.On Interact → Tracker_M04_SearchCarsForGas.Complete`.

**Passos do jogador:** revistar os carros abandonados ("Search Fuel ⛽", 2 s cada). Quatro carros são iscas e mostram uma mensagem no HUD. Um é o certo (`Btn_M04_SearchCarWithGas`).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M03_FindGeneratorFuel` When Complete | Habilita os 5 botões. |
| 2 | `Btn_M04_SearchEmptyCar1`, `Btn_M04_SearchEmptyCar2`, `Btn_M04_SearchEmptyCar3`, `Btn_M04_SearchEmptyCar4` — On Interact | `HUDMsg_M04_EmptyCar1`, `HUDMsg_M04_EmptyCar2`, `HUDMsg_M04_EmptyCar3` (Show; o carro 4 reusa a mensagem 3) (mensagem de "não tem nada aqui") · `Accolades_Sys_XPRewards.Award`. Podem ser repetidos. |
| 3 | `Btn_M04_SearchCarWithGas` — On Interact | **Completa M4** · desliga a si mesmo e os 4 SearchingGas · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item (só botões desligados).
**Ao concluir:** `Tracker_M05_PlaceCanisterUnderCar.Assign to All` · `Btn_M05_PlaceCanisterUnderCar.Enable`.

Nota: o `Btn_M04_SearchCarWithGas` não checa o galão, mas o **inventário é compartilhado pelo time** (`CollectItem`/`UseItem` não recebem jogador), então qualquer jogador pode concluir.

