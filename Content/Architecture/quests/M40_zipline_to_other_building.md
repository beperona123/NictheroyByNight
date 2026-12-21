# M40 · "Zipline to the Other Building"
Tracker: `Tracker_M40_DropThroughH` · QuestTrackers[40]
Prev: [M39_pour_elixir_on_vines](M39_pour_elixir_on_vines.md) · Next: [M41_find_way_unlock_door](M41_find_way_unlock_door.md)

**Como conclui:** `Zone_M36_DropThroughFloorHole.On Player Entering Zone → Tracker_M40_DropThroughH.Complete`.

**Passos do jogador:** passar pela porta liberada das vinhas, usar a tirolesa / descer até o prédio adjacente e passar pela zona de transição para o andar de baixo.

| # | Device | Papel |
|---|---|---|
| 1 | `Zone_M36_DropThroughFloorHole` (ligada desde o início, atrás da `Barrier_M35_VinesDoorBlock`) | **Completa M40** quando qualquer jogador entra. |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M41_UnlockPinpadDoor.Assign to All`.
