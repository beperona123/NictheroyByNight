# M52 · "Read Nocturne's grimoire on the altar"
Tracker: `Tracker_M52_ReadAltarGrimoire` · QuestTrackers[52]
Prev: [M51_free_your_dad](M51_free_your_dad.md) · Next: [M53_turn_crosses_face_five](M53_turn_crosses_face_five.md)

**Como conclui:** `Trig_M46_CompleteReadGrimoire.OnTriggered → Tracker_M52_ReadAltarGrimoire.Complete`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M46_ReadAltarGrimoire` ("Read Grimoire") | Abre **[V]** `Verse_M46_DocInspectorAltarGrimoire` (*The Five Gazes*: *"Five souls departed under the crimson moon… Turn the symbols of faith away from grace, to face the portraits…"*) e, ao mesmo tempo, **[V]** `cross ritual device` (`HandleGrimoireRead`) → `Trig_M46_CompleteReadGrimoire`. |

**Ao concluir:** `Tracker_M53_TurnFiveCrossesRitual.Assign to All`.
