# M49 · "Unlock the iron gate"
Tracker: `Tracker_M49_UnlockIronBGate` · QuestTrackers[49]
Prev: [M48_find_key_iron_gate](M48_find_key_iron_gate.md) · Next: [M50_search_upper_floor](M50_search_upper_floor.md)

**Como conclui:** `Trig_M43_IronBGateUnlocked.OnTriggered → Tracker_M49_UnlockIronBGate.Complete`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M41_M43_InteractIronBGate` → **[V]** `Verse_M43_CraftingStationBGateLock` | Exige o item **23** (Bone Key) ×1, **consome** a chave e desliga o botão no sucesso. Sem a chave: `HUDMsg_M41_IronBoneGateLocked`. |
| 2 | `Trig_M43_IronBGateUnlocked` (`successTrigger1`) | **Completa M49** · `CSD MACBGateOpen.Play` (o portão abre) · `Trig_M43_DisableBGateBarrierDelayed`, que 2 s depois faz `Barrier_M43_IronBGate.Disable`. |

**Como os itens somem:** a chave sai do inventário. O portão abre via **CSD** + barreira.
**Ao concluir:** `Tracker_M50_OpenParentsCellDoor.Assign to All`.
