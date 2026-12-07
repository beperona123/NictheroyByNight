# Sistema · NPCs, perseguições, checkpoints e guardas
Scripts: [guard_game_manager](../scripts/guard_game_manager.md) · [guard_area_device](../scripts/guard_area_device.md) · [guard_device](../scripts/guard_device.md) · [vampire_chase_manager](../scripts/vampire_chase_manager.md) · [ritual_chase_manager](../scripts/ritual_chase_manager.md)
Quests: M23–M24, M44–M51

## Regra de checkpoint (designer)
Um checkpoint reseta **tudo**: inventário, itens e botões, barreiras, CSDs, crafting e quests. Hoje a v1 está no `guard_area_device`. 📌 Planejado: um device de checkpoint genérico, independente dos guardas.
- Botões que um reset religa precisam de *Times Can Trigger 0*.
- Pads registrados pelos scripts: início e fim de cada perseguição, entrada do MAC, 2º andar e área final.

## Perseguições
- **Pós-praia (M23–M24):** `Villain Post Beach Chase Manager`. Tentativas infinitas, e todos precisam chegar à zona final.
- **Final (M49–M51):** `Ending Villain Chase Manager`. Começa ao libertar o pai, para quando as cruzes resolvem, toca a cutscene final e ativa o **End Game**.

## Guardas do MAC (M45–M49)
`Verse_M40_MACGuardAreaController` + `guard game manager` + `Verse_M40_MACGuard1` / `Verse_M40_MACGuard2` (o label tem espaço duplo).
- **Ativa** quando alguém entra na `Zone_M40_EnterMACTerritory` (M44): tira a foto do inventário (`CaptureSnapshot`) e spawna os 2 guardas.
- **Se um guarda pega alguém**, `ResetArea` volta tudo ao início da M45:
  - restaura o inventário da foto;
  - religa `Btn_M42_CollectBoneKey`, `Btn_M41_M43_InteractIronBoneGate` e `Btn_M44_OpenParentsCellDoor` (*Times Can Trigger 0*);
  - desliga `Btn_M45_BreakParentsChains` (*Times Can Trigger 0*);
  - mostra de novo o `PM_M42_HideBoneKey`;
  - rebobina `CSD MACBoneGateOpen` e `CSD OpenCellDoor`;
  - religa `Barrier_M43_IronBoneGate`;
  - reseta `Verse_M43_CraftingStationBoneGateLock` (`ResetCraft`);
  - **quests:** `Tracker_M45_GetUpstairsToGallery` … `Tracker_M49_FreeYourParents` recebem Reset + Remove para cada jogador, depois `Tracker_M45_GetUpstairsToGallery`.AssignToAll e `Verse_Sys_QuestHUDManager`.RestoreMainQuest(45);
  - teleporta para o `Chkpt_M40_MACEntrance`.
- **Stand down:** no `Trig_M45_StartFinalRitualChase`, quando o pai é libertado (M49).
- ⚠ Não testado em jogo: se `tracker.Reset` desfaz um tracker já completo.

## Segurança de NPC
- `npc_safety.verse` detecta queda pelo piso e recupera o NPC.
- SpawnAt + TeleportTo contornam o bug de spawn em multi-andar.
- Os props do MAC usam nav modifier (`is_navigation_modifier`).

## Ambientação
- Cachorros da M12: `dog_behavior`, só visual.
- `CSD VampireWalkingBackground` toca em loop do fim da `CSD Intro` até o fim da `CSD RepairBoatAndLeave`.
- Pedestres `CD_Pedestrian1` … `CD_Pedestrian5`.
