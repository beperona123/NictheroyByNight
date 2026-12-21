# M43 · "Check the servers to unlock the door and escape the building"
Tracker: `Tracker_M45_HackServersToEscape` · QuestTrackers[43]
Prev: [M42_break_through_wall_go](M42_break_through_wall_go.md) · Next: [M44_find_backup_batteries](M44_find_backup_batteries.md)

**Como conclui:** `SI_M39_HackServerTerminal.OnInteractSuccess → Tracker_M45_HackServersToEscape.Complete`.

**Passos do jogador:** no andar dos servidores, "Check the Servers" → minigame (a **referência do padrão de SI**: 1 acerto, perfeito = sucesso instantâneo).

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M42_SThroughWoodWall` When Complete → habilita `Btn_M39_HackServerTerminal` e `SI_M39_HackServerTerminal` | Só liga quando a M42 conclui. |
| 2 | `SI_M39_HackServerTerminal` (padrão SI) | **Success:** **completa M43** · `Lock_M39_BuildingExitDoor` → **Unlock + Open** (destranca a primeira porta da sala de servidores). |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M44_FindBackupBatteries.Assign to All`.
