# M47 · "Unlock the iron gate"
Tracker: `Tracker_M47_UnlockIronBoneGate` · QuestTrackers[47]
Prev: [M46_find_key_iron_gate](M46_find_key_iron_gate.md) · Next: [M48_search_upper_floor](M48_search_upper_floor.md)

**Como conclui:** `Trig_M43_IronBoneGateUnlocked.OnTriggered → Tracker_M47_UnlockIronBoneGate.Complete`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M41_M43_InteractIronBoneGate` → **[V]** `Verse_M43_CraftingStationBoneGateLock` | Exige o item **23** (Bone Key) ×1, **consome** a chave e desliga o botão no sucesso. Sem a chave: `HUDMsg_M41_IronBoneGateLocked`. |
| 2 | `Trig_M43_IronBoneGateUnlocked` (`successTrigger1`) | **Completa M47** · `CSD MACBoneGateOpen.Play` (o portão abre) · `Trig_M43_DisableBoneGateBarrierDelayed`, que 2 s depois faz `Barrier_M43_IronBoneGate.Disable`. |

**Como os itens somem:** a chave sai do inventário. O portão abre via **CSD** + barreira.
**Ao concluir:** `Tracker_M48_OpenParentsCellDoor.Assign to All`.
