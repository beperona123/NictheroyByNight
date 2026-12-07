# M19 · "Find the cabin key"
Tracker: `Tracker_M19_FindCabinKey` · QuestTrackers[19]
Prev: [M18_search_beach_something_cut](M18_search_beach_something_cut.md) · Next: [M20_unlock_cabin](M20_unlock_cabin.md)

**Como conclui:** `Trig_M19_CompleteFindKeyDelayed.OnTriggered → Tracker_M19_FindCabinKey.Complete` (trigger com **atraso de 1 s**).

**Passos do jogador:** achar a chave ("Grab Key 🗝️", 0,5 s) → mensagem *"This might be the key for the cabin"*.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M17_FindWayOffBeach` When Complete → `Btn_M19_CollectCabinKey.Enable` | Libera a chave. |
| 2 | `Btn_M19_CollectCabinKey` — On Interact | Se desliga · `PM_M19_HideCabinKey.Hide Props` · **completa M18** · `Trig_M19_CompleteFindKeyDelayed.Trigger` · `HUDMsg_M19_CabinKeyFound.Show` · `Audio_SFX_PickUpItem.Play` · `Accolades_Sys_XPRewards.Award`. **[V]** CollectButton do item **[17] Brass Key (cabin)**. |
| 3 | `Trig_M19_CompleteFindKeyDelayed` (atraso 1 s) | **Completa M19**. O atraso existe porque, se a chave for pega antes de examinar a porta, o mesmo clique conclui a M18 e a M19 já precisa estar atribuída quando o Complete chegar. |

**Como os itens somem:** **Prop Manipulator** (`PM_M19_HideCabinKey`).
**Ao concluir:** `Tracker_M20_UnlockCabin.Assign to All` · `Btn_M20_UnlockCabinDoor.Enable` · `Btn_M18_CheckLockedCabinDoor.Disable`.

