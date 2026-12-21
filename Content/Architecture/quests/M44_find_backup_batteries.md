# M42 · "Find the backup batteries"
Tracker: `Tracker_M42_FindBackupBatteries` · QuestTrackers[42]
Prev: [M41_check_servers_unlock_door](M41_check_servers_unlock_door.md) · Next: [M43_sync_radio_transmitter](M43_sync_radio_transmitter.md)

**Como conclui:** contador atingindo **Target 2** (2 baterias de backup encontradas na sala de servidores). A coleta de cada bateria incrementa o tracker e dispara `Trig_M42_UpdateCounterHUD`.

**Passos do jogador:**
1. Explorar a sala de servidores para localizar as 2 baterias reservas necessárias para energizar o transmissor de rádio.
2. Coletar os itens nos spawners `Baterias` e `Baterias2`:
   - Incrementa o progresso do `Tracker_M42_FindBackupBatteries`.
   - Dispara `Trig_M42_UpdateCounterHUD` para atualizar o HUD dinâmico `X/2`.

| # | Device | Papel |
|---|---|---|
| 1 | `Baterias` — On Item Picked Up | Increment Progress (Bateria 1) · dispara `Trig_M42_UpdateCounterHUD`. |
| 2 | `Baterias2` — On Item Picked Up | Increment Progress (Bateria 2) · dispara `Trig_M42_UpdateCounterHUD`. |
| 3 | `Trig_M42_UpdateCounterHUD` | **[V]** `Verse_Sys_QuestHUDManager` `UpdateQuestCounterTrigger[42]`: atualiza contador `X/2` em tempo real no HUD. |

**Como os itens somem:** coletados diretamente do spawner (`Device_ItemSpawner_V3_C`).
**Ao concluir:** `Tracker_M43_SyncRadioTransmitter.Assign to All`.
