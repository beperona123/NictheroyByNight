# M48 · "Search the upper floor"
Tracker: `Tracker_M48_OpenParentsCellDoor` · QuestTrackers[48]
Prev: [M47_unlock_iron_gate](M47_unlock_iron_gate.md) · Next: [M49_free_your_parents](M49_free_your_parents.md)

**Como conclui:** `Btn_M44_OpenParentsCellDoor.On Interact → Tracker_M48_OpenParentsCellDoor.Complete`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M44_OpenParentsCellDoor` ("Open Door", ligado desde o início, *Times 1*) | **Completa M48** · se desliga · `CSD OpenCellDoor.Play` · **habilita `Btn_M45_BreakParentsChains`** · `Accolades_Sys_XPRewards.Award`. |

**Ao concluir:** `Tracker_M49_FreeYourParents.Assign to All`.
