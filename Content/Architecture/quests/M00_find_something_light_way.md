# M00 · "Find something to Light the Way"
Tracker: `Tracker_M00_LightTheWay` · QuestTrackers[0]
Prev: [P0_pregame_intro](P0_pregame_intro.md) · Next: [M01_look_outside_clue_where](M01_look_outside_clue_where.md)

**Como conclui:** só via Verse. Nenhum device tem binding para *Increment/Complete* desse tracker. Quem conclui é o **[V]** `Verse_Sys_TorchManager` (`torch_manager.verse`).

**Passos do jogador**
1. Depois da intro, cada jogador procura uma tocha no chão (4 pickups: `Torch1`, `Torch5`, `Torch6`, `Torch7` + `Btn_M00_PickUpTorch1`, `Btn_M00_PickUpTorch2`, `Btn_M00_PickUpTorch3`, `Btn_M00_PickUpTorch4`).
2. Interage com o botão da tocha (0,5 s, *Times Can Trigger 1*).
3. Quando **todos os jogadores da sessão** tiverem pego uma tocha, a quest conclui.

**Cadeia de devices**
| # | Device | Papel |
|---|---|---|
| 1 | `Core_RoundSettings` — On Round Start → `Tracker_M00_LightTheWay.Assign to All` | Atribui a quest a todos (target padrão 1). |
| 2 | **[V]** `Verse_Sys_TorchManager` `OnBegin` | Espera 1 s (para o Assign já ter acontecido) e roda `UpdateTorchQuest()`: **target = nº de jogadores (mín. 1)**, value = quantos já coletaram. Recalcula em `PlayerAdded`/`PlayerRemoved` (com 0,5 s de atraso). |
| 3 | `Btn_M00_PickUpTorch1` (×4) — On Interact | **[V]** `torch_pickup_handler`: esconde o prop da tocha, desabilita o botão, liga a luz da tocha no jogador (`TorchLights` = `torch`…`torch4`), conta o pickup **uma vez por jogador** (`HasCountedTorchPickup`). Se o jogador já tem tocha, mostra `HUDMsg_M00_AlreadyHasTorch`. Bindings diretos: `Accolades_Sys_XPRewards.Award` + `Audio_SFX_PickUpItem.Play`. |
| 4 | **[V]** `UpdateTorchQuest()` | Se coletados < target: `SetValue` + `QuestHud.RefreshMainQuest(0)`, que atualiza o contador no HUD. Se coletados ≥ target: `PickupTorchTracker.Complete(primeiro jogador)` e desabilita todos os botões de tocha. Se um jogador sai e o target cai abaixo do valor, o script conclui explicitamente. |
| 5 | **[V]** `Verse_Sys_QuestHUDManager` | `QuestTrackers[0]` = Mission0, a quest atual no HUD. |

**Ao concluir (When Complete)**
- `Tracker_M01_LookOutsideClue.Assign to All` (próxima quest)
- `Zone_M01_BrokenWallTrigger.Enable`
- `Trig_M01_StartBrokenWallCutscene.Enable`

**Como os itens somem:** via **código** (**[V]** `torch_manager`). No pickup, `Pickable.Prop.Hide()` esconde o prop da tocha (`creative_prop`) e `Pickable.Button.Disable()` desliga o botão. Ao concluir a quest, `DisableAllTorchPickups()` desliga os botões que sobraram. Não usa Prop Manipulator nem CSD.

A partir daqui a tocha vira um sistema global (combustível, stun em inimigos, recarga). Ver [torch_manager](../scripts/torch_manager.md).

**Notas**
- 4 pickups para *Max Players 4*: intencional (designer).
- `pickupTorchCounterTrigger` está vazio, e **não precisa existir**. O código chama `.Trigger()` nele, mas o contador do HUD já é atualizado direto por `QuestHud.RefreshMainQuest(0)` na linha seguinte. O trigger é resquício do mecanismo antigo (`UpdateQuestCounterTrigger` do quest HUD). Sem ele, `.Trigger()` não faz nada.

