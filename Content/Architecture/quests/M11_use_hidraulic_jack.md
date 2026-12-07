# M11 · "Use hidraulic jack"
Tracker: `Tracker_M11_UseHydraulicJack` · QuestTrackers[11]
Prev: [M10_find_something_open_door](M10_find_something_open_door.md) · Next: [M12_grab_key](M12_grab_key.md)

**Como conclui:** `CSD FloorJack.OnStopped → Tracker_M11_UseHydraulicJack.Complete`.

**Passos do jogador:** no portão emperrado, "Use Hidraulic Jack" (2 s) → animação do macaco forçando o portão.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M10_FindHydraulicJack` When Complete → `Btn_M11_UseHydraulicJack.Enable` | Libera o botão. |
| 2 | `Btn_M11_UseHydraulicJack` — On Interact | Se desliga · toca **duas** CSDs juntas: `CSD FloorJack` e `CSD RemoveFloorJack` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[1] Car Jack**, que sai do inventário. |
| 3 | `CSD FloorJack` (`LS_FloorJack`) — OnStopped | **Completa M11** · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem/aparecem:** o macaco sai do inventário. A animação dele é das **CSDs** (`CSD FloorJack` + `CSD RemoveFloorJack`). Sem HideHUD (animação no mundo).
**Ao concluir:** `Tracker_M12_GrabBoatKey.Assign to All` · `Btn_M12_CollectBoatRustyKey.Enable`.

