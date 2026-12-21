# M41 · "Check the servers to unlock the door and escape the building"
Tracker: `Tracker_M41_HackServersToEscape` · QuestTrackers[41]
Prev: [M40_break_through_wall_go](M40_break_through_wall_go.md) · Next: [M42_find_backup_batteries](M42_find_backup_batteries.md)

**Como conclui:** `SI_M39_HackServerTerminal.OnInteractSuccess → Tracker_M41_HackServersToEscape.Complete`.

**Passos do jogador:** no andar dos servidores, "Check the Servers" → minigame (a **referência do padrão de SI**: 1 acerto, perfeito = sucesso instantâneo).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M40_SawThroughWoodWall` When Complete → habilita `Btn_M39_HackServerTerminal` e `SI_M39_HackServerTerminal` | Só liga quando a M40 conclui. |
| 2 | `SI_M39_HackServerTerminal` (padrão SI) | **Success:** **completa M41** · `Lock_M39_BuildingExitDoor` → **Unlock + Open** (destranca a primeira porta da sala de servidores). |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M42_FindBackupBatteries.Assign to All`.
