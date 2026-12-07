# M39 · "Find a way to unlock the door to the lower floor"
Tracker: `Tracker_M39_UnlockPinpadDoor` · QuestTrackers[39]
Prev: [M38_zipline_to_other_building](M38_zipline_to_other_building.md) · Next: [M40_break_through_wall_go](M40_break_through_wall_go.md)

**Como conclui:** `Trig_M37_PinpadCodeCorrect.OnTriggered → Tracker_M39_UnlockPinpadDoor.Complete`.

**Passos do jogador:** ler o bilhete ("Read Note" → **[V]** `Verse_M37_DocInspectorSecurityMemo`, *Security Memorandum*: "Floor 1 Security Code: **4201**") → no teclado, "Access Pinpad" → digitar 4201.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M37_ReadSecurityMemo4201` → **[V]** document inspector | Pista do código. |
| 2 | `Btn_M37_InteractPinpad` → **[V]** `Pinpad Device B2 Floor1` (`pinpad_device.verse`) | UI de teclado via `modal_ui_coordinator`. `DirectPIN = 4201` → `TriggerSuccessDefault`. |
| 3 | `Trig_M37_PinpadCodeCorrect` — OnTriggered | **Completa M39** · `Lock_M37_Floor1PinpadDoor` → **Unlock + Open**. |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M40_SawThroughWoodWall.Assign to All`.

Só o PIN **4201** abre.
