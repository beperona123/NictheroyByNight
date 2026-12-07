# M18 · "Search the beach for something to cut the chain"
Tracker: `Tracker_M18_SearchBeachForCutter` · QuestTrackers[18]
Prev: [M17_find_way_off_beach](M17_find_way_off_beach.md) · Next: [M19_find_cabin_key](M19_find_cabin_key.md)

**Como conclui:** **dois caminhos**, o que vier primeiro:
- `Btn_M18_CheckLockedCabinDoor` ("Check Door", habilitado desde o início) → mensagem *"It's locked... The key must be somewhere around here."* (8 s), ou
- `Btn_M19_CollectCabinKey` (pegar a chave da cabana).

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M18_CheckLockedCabinDoor` — On Interact | **Completa M18** · `HUDMsg_M18_CabinDoorLocked.Show` · `Accolades_Sys_XPRewards.Award`. Desligado quando a M19 conclui. |
| 2 | `Btn_M19_CollectCabinKey` — On Interact (habilitado pela M17) | **Completa M18** · ver M19. |

**Ao concluir:** `Tracker_M19_FindCabinKey.Assign to All`.

