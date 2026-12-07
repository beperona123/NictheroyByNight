# M32 · "Place the Cursed Artifact"
Tracker: `Tracker_M32_PlaceCursedArtifact` · QuestTrackers[32]
Prev: [M31_pick_up_cursed_artifact](M31_pick_up_cursed_artifact.md) · Next: [M33_head_to_rooftop_terrace](M33_head_to_rooftop_terrace.md)

**Como conclui:** `CSD Artifact Ritual.OnStopped → Tracker_M32_PlaceCursedArtifact.Complete`.

**Passos do jogador:** no pedestal, "Place Artifact" (instantâneo) → cutscene do ritual → **a escada para o terraço / andar de cima é liberada**.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M31_PickUpCursedArtifact` When Complete → `Btn_M32_PlaceCursedArtifact.Enable` | Libera o pedestal. |
| 2 | `Btn_M32_PlaceCursedArtifact` — On Interact | Se desliga · `CSD Artifact Ritual.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[9] Cursed Artifact**. |
| 3 | `CSD Artifact Ritual` (`LS_ArtifactPlacedRitual`) — OnStopped | **Completa M32** · **`Barrier_M32_RitualStairsToUpperFloor.Disable`** (abre a escada) · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** o artefato sai do inventário. A colocação no pedestal é via **CSD**.
**Ao concluir:** `Tracker_M33_HeadToRooftopTerrace.Assign to All`.

Nota: a `Barrier_M32_RitualStairsToUpperFloor` é a **trava física de todo o terraço** (M33–M37). Os botões do puzzle do elixir começam ligados e só ficam inacessíveis por causa dela.
