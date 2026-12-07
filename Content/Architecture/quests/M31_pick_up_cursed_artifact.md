# M31 · "Pick Up the Cursed Artifact"
Tracker: `Tracker_M31_PickUpCursedArtifact` · QuestTrackers[31]
Prev: [M30_examine_painting_in_study](M30_examine_painting_in_study.md) · Next: [M32_place_cursed_artifact](M32_place_cursed_artifact.md)

**Como conclui:** `Btn_M31_CollectCursedArtifact.On Interact → Tracker_M31_PickUpCursedArtifact.Complete`.

**Passos do jogador:** depois da cutscene do quadro (M30), "Pick Up Artifact" (instantâneo) → cutscene pegando o artefato.

| # | Device | Papel |
|---|---|---|
| 1 | `CSD Building Paiting Puzzle` OnStopped → `Btn_M31_CollectCursedArtifact.Enable` | O botão só aparece depois da revelação do quadro. |
| 2 | `Btn_M31_CollectCursedArtifact` — On Interact | **Completa M31** · se desliga · `CSD PickUpArtifact.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[9] Cursed Artifact**. |

**Como os itens somem:** via **CSD** (`CSD PickUpArtifact`).
**Ao concluir:** `Tracker_M32_PlaceCursedArtifact.Assign to All` · `Btn_M32_PlaceCursedArtifact.Enable`.

