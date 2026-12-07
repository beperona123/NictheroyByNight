# M12 · "Grab the key"
Tracker: `Tracker_M12_GrabBoatKey` · QuestTrackers[12]
Prev: [M11_use_hidraulic_jack](M11_use_hidraulic_jack.md) · Next: [M13_investigate_boat](M13_investigate_boat.md)

**Como conclui:** `Btn_M12_CollectBoatRustyKey.On Interact → Tracker_M12_GrabBoatKey.Complete`.

**Passos do jogador:** "Pick Up Key" (0,3 s) → cutscene pegando a chave → ao fim, **3 cachorros aparecem**.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M11_UseHydraulicJack` When Complete → `Btn_M12_CollectBoatRustyKey.Enable` | Libera o botão. |
| 2 | `Btn_M12_CollectBoatRustyKey` — On Interact | **Completa M12** · se desliga · `Trig_Sys_EnterCutsceneHideHUD` · `CSD GetKey.Play` · `Audio_SFX_PickUpItem.Play` · `Accolades_Sys_XPRewards.Award` (×2). **[V]** CollectButton do item **[2] Rusty Key**. |
| 3 | `CSD GetKey` — OnStopped | `Trig_Sys_ExitCutsceneShowHUD` · `PM_M12_HideBoatRustyKey.Hide Props` · **`NPCSpawner_M12_AmbienceDog1`, `NPCSpawner_M12_AmbienceDog2`, `NPCSpawner_M12_AmbienceDog3` → Spawn** · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** **Prop Manipulator** (`PM_M12_HideBoatRustyKey`), disparado só no fim da CSD.
**Ao concluir:** `Tracker_M13_InvestigateBoat.Assign to All` · `Btn_M13_InvestigateBoat.Enable` · `Btn_M13_InspectBoardedGate.Enable`.

Nota: os cachorros são só ambientação (designer), sem relação com a quest. O comportamento vem do **[V]** `dog_behavior` (npc_behavior dos spawners): latem, correm até um ponto, ficam parados um tempo e depois fogem e somem (teleporte para baixo do chão).

