# M30 · "Examine the Painting in the Study"
Tracker: `Tracker_M30_ExamineStudyPainting` · QuestTrackers[30]
Prev: [M29_log_into_security_terminal](M29_log_into_security_terminal.md) · Next: [M31_pick_up_cursed_artifact](M31_pick_up_cursed_artifact.md)

**Como conclui:** `Btn_M30_ExamineStudyPainting.On Interact → Tracker_M30_ExamineStudyPainting.Complete`.

**Passos do jogador:** no escritório, "Examine Painting" (instantâneo) → cutscene do quadro → o artefato amaldiçoado fica disponível.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M29_LogIntoSecurityTerminal` When Complete → `Btn_M30_ExamineStudyPainting.Enable` | Libera o botão. |
| 2 | `Btn_M30_ExamineStudyPainting` — On Interact | **Completa M30** · se desliga · `CSD Building Paiting Puzzle.Play` · `Accolades_Sys_XPRewards.Award`. |
| 3 | `CSD Building Paiting Puzzle` — OnStopped | **Habilita `Btn_M31_CollectCursedArtifact`** (prepara a M31) · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item. A revelação do quadro é via **CSD**.
**Ao concluir:** `Tracker_M31_PickUpCursedArtifact.Assign to All`.

