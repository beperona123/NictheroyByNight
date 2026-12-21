# M48 · "Find the key to the iron gate"
Tracker: `Tracker_M48_FindBKey` · QuestTrackers[48]
Prev: [M47_get_upstairs_gallery](M47_get_upstairs_gallery.md) · Next: [M49_unlock_iron_gate](M49_unlock_iron_gate.md)

**Como conclui:** `Trig_M42_CompleteFindMACKeyDelayed.OnTriggered → Tracker_M48_FindBKey.Complete` (**atraso de 1 s**, mesmo esquema da M18/M19).

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M42_CollectMACKey` ("Take Bone Key", ligado desde o início, *Times Can Trigger 1*) — On Interact | Se desliga · `PM_M42_HideMACKey.Hide Props` · `Trig_M41_CompleteGalleryQuestOnKeyPickup` (**completa M47**) · `Trig_M42_CompleteFindMACKeyDelayed` (**completa M48**) · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[23] Bone Key**. |

**Como os itens somem:** **Prop Manipulator** (`PM_M42_HideMACKey`).
**Ao concluir:** `Tracker_M49_UnlockIronBGate.Assign to All`.
