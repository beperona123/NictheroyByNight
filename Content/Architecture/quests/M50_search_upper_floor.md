# M50 · "Search the upper floor"
Tracker: `Tracker_M50_OpenParentsCellDoor` · QuestTrackers[50]
Prev: [M49_unlock_iron_gate](M49_unlock_iron_gate.md) · Next: [M51_free_your_dad](M51_free_your_dad.md)

**Como conclui:** `Btn_M44_OpenParentsCellDoor.On Interact → Tracker_M50_OpenParentsCellDoor.Complete`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M44_OpenParentsCellDoor` ("Open Door", ligado desde o início, *Times 1*) | **Completa M50** · se desliga · `CSD OpenCellDoor.Play` · **habilita `Btn_M45_BreakParentsChains`** · `Accolades_Sys_XPRewards.Award`. |

**Ao concluir:** `Tracker_M51_FreeYourDad.Assign to All`.
