# M43 · "Sync the radio transmitter"
Tracker: `Tracker_M43_SyncRadioTransmitter` · QuestTrackers[43]
Prev: [M42_find_backup_batteries](M42_find_backup_batteries.md) · Next: [M44_head_mac](M44_head_mac.md)

**Como conclui:** `SI_M43_SyncRadioTransmitter.OnInteractSuccessTransmitOnEvent → Tracker_M43_SyncRadioTransmitter.Complete`.

**Passos do jogador:**
1. Com as baterias em mãos, aproximar-se da mesa na sala de servidores (`Utility TableSet A C DiningTable`).
2. Interagir com `Btn_M43_SyncRadioTransmitter` ("Sync Radio Transmitter", instantâneo) para iniciar a interação habilidosa: minigame de Skilled Interaction `SI_M43_SyncRadioTransmitter` (padrão SI NORMAL / CIRCULAR, 1 acerto).
3. Ao obter sucesso no minigame:
   - Completa o `Tracker_M43_SyncRadioTransmitter`.
   - Dispara `Lock_M43_BuildingExitDoor2` → **Unlock + Open** (destranca e abre a porta definitiva de saída do Prédio B2 para as ruas em direção ao MAC).
   - Toca a transmissão de áudio no `Reprodutor de Áudio` (`nbn_radio_7`).
   - Desativa `Btn_M43_SyncRadioTransmitter` e `SI_M43_SyncRadioTransmitter`.
   - Habilita `Zone_M40_EnterMACTerritory`.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M43_SyncRadioTransmitter` — On Interact | Habilitado por `Tracker_M42_FindBackupBatteries.When Complete` · dispara `SI_M43_SyncRadioTransmitter.BeginInteractionForInstigator`. |
| 2 | `SI_M43_SyncRadioTransmitter` (padrão SI) | **Started/Fail/Interrupted** → desliga/religa o botão · **Success:** **completa M43**, desliga botão e SI, `Lock_M43_BuildingExitDoor2` → **Unlock + Open** (saída final do prédio), toca áudio no `Reprodutor de Áudio`. |
| 3 | `Lock_M43_BuildingExitDoor2` | Trava da porta de saída externa do Prédio B2. |

**Como os itens somem:** não há item de inventário envolvido.
**Ao concluir:** `Tracker_M44_HeadToMAC.Assign to All` · `Zone_M40_EnterMACTerritory.Enable`.
