# M20 · "Unlock the cabin"
Tracker: `Tracker_M20_UnlockCabin` · QuestTrackers[20]
Prev: [M19_find_cabin_key](M19_find_cabin_key.md) · Next: [M21_search_cabin](M21_search_cabin.md)

**Como conclui:** `Btn_M20_UnlockCabinDoor.On Interact → Tracker_M20_UnlockCabin.Complete`.

**Passos do jogador:** na porta da cabana, "Unlock Cabin Door" (1,5 s) → a porta abre e **as luzes da cabana apagam**.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M19_FindCabinKey` When Complete → `Btn_M20_UnlockCabinDoor.Enable` | Libera o botão. |
| 2 | `Btn_M20_UnlockCabinDoor` — On Interact | **Completa M20** · se desliga · `Lock_M20_CabinDoor` → **Unlock + Open** · `CSD CabinLightOff.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** UseButton do item **[17] Brass Key**. |

**Como os itens somem:** a chave sai do inventário.
**Ao concluir:** `Tracker_M21_SearchCabinForCutter.Assign to All` · `Btn_M21_CollectBoltCutter.Enable`.

