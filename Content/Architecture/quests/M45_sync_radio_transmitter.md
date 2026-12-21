# M45 · "Sync the radio transmitter"
Tracker: `Tracker_M45_SyncRadioTransmitter` · QuestTrackers[45]
Prev: [M44_find_backup_batteries](M44_find_backup_batteries.md) · Next: [M46_head_mac](M46_head_mac.md)

**Como conclui:** `SI_M43_SyncRadioTransmitter.OnInteractSuccessTransmitOnEvent → Tracker_M45_SyncRadioTransmitter.Complete`.

**Passos do jogador:**
1. Com as baterias em mãos, aproximar-se da mesa na sala de servidores (`Utility TableSet A C DiningTable`).
2. Interagir com `Btn_M43_SyncRadioTransmitter` ("Sync Radio Transmitter", instantâneo) para iniciar a interação habilidosa: minigame de Skilled Interaction `SI_M43_SyncRadioTransmitter` (padrão SI NORMAL / CIRCULAR, 1 acerto).
3. Ao obter sucesso no minigame:
   - Completa o `Tracker_M45_SyncRadioTransmitter`.
   - Dispara `Lock_M43_BuildingExitDoor2` → **Unlock + Open** (destranca e abre a porta definitiva de saída do Prédio B2 para as ruas em direção ao MAC).
   - Toca a transmissão de áudio no `Reprodutor de Áudio` (`nbn_radio_7`).
   - Desativa `Btn_M43_SyncRadioTransmitter` e `SI_M43_SyncRadioTransmitter`.
   - Habilita `Zone_M40_EnterMACTerritory`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M43_SyncRadioTransmitter` — On Interact | Habilitado por `Tracker_M44_FindBackupBatteries.When Complete` · dispara `SI_M43_SyncRadioTransmitter.BeginInteractionForInstigator`. |
| 2 | `SI_M43_SyncRadioTransmitter` (padrão SI) | **Started/Fail/Interrupted** → desliga/religa o botão · **Success:** **completa M45**, desliga botão e SI, `Lock_M43_BuildingExitDoor2` → **Unlock + Open** (saída final do prédio), toca áudio no `Reprodutor de Áudio`. |
| 3 | `Lock_M43_BuildingExitDoor2` | Trava da porta de saída externa do Prédio B2. |

**Como os itens somem:** não há item de inventário envolvido.
**Ao concluir:** `Tracker_M46_HeadToMAC.Assign to All` · `Zone_M40_EnterMACTerritory.Enable`.
