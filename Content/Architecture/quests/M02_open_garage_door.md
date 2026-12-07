# M02 · "Open the garage door"
Tracker: `Tracker_M02_TryGarageSwitch` · QuestTrackers[2]
Prev: [M01_look_outside_clue_where](M01_look_outside_clue_where.md) · Next: [M03_find_fuel_generator_needs](M03_find_fuel_generator_needs.md)

**Como conclui:** `Btn_M02_FlipGarageSwitchNoPower.On Interact → Tracker_M02_TryGarageSwitch.Complete`.

**Passos do jogador:** voltar à garagem e acionar o interruptor ("Flip Switch 🚪", 1 s). A porta **não abre**, porque falta energia, e isso leva à M3.

| # | Device | Papel |
|---|---|---|
| 1 | `CSD BrokenWall` OnStopped → `Btn_M02_FlipGarageSwitchNoPower.Enable` | O botão começa desligado e é liberado no fim da M1. |
| 2 | `Btn_M02_FlipGarageSwitchNoPower` — On Interact | **Completa M2** · se desliga (one-shot) · `Audio_SFX_SwitchOrButton.Play` · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M03_FindGeneratorFuel.Assign to All` · `Btn_M03_CollectEmptyGasCan.Enable`.

