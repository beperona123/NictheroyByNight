# M46 · "Find the key to the iron gate"
Tracker: `Tracker_M46_FindBoneKey` · QuestTrackers[46]
Prev: [M45_get_upstairs_gallery](M45_get_upstairs_gallery.md) · Next: [M47_unlock_iron_gate](M47_unlock_iron_gate.md)

**Como conclui:** `Trig_M42_CompleteFindBoneKeyDelayed.OnTriggered → Tracker_M46_FindBoneKey.Complete` (**atraso de 1 s**, mesmo esquema da M18/M19).

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M42_CollectBoneKey` ("Take Bone Key", ligado desde o início, *Times Can Trigger 1*) — On Interact | Se desliga · `PM_M42_HideBoneKey.Hide Props` · `Trig_M41_CompleteGalleryQuestOnKeyPickup` (**completa M45**) · `Trig_M42_CompleteFindBoneKeyDelayed` (**completa M46**) · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[23] Bone Key**. |

**Como os itens somem:** **Prop Manipulator** (`PM_M42_HideBoneKey`).
**Ao concluir:** `Tracker_M47_UnlockIronBoneGate.Assign to All`.
