# radio_puzzle_manager.verse
Classe: `radio_puzzle_manager` · Instância: `radio puzzle manager`
Usado em: quests/S_radio

## Faz
Máquina de estados (`radio_state`). Cada interação no `InteractionButton` (rádio) roda o handler do estado atual:

| Estado | Interação | Precisa | Resultado |
|---|---|---|---|
| Unchecked | Check Radio | — | completa `Trackers[0]` = `Tracker_S01_CheckWarehouseRadio` → NeedsPlayButton |
| NeedsPlayButton | Install Button | botão de play no inventário | instala → ButtonInstalled |
| ButtonInstalled | Press Play | — | "precisa de fita", completa `Trackers[1]` = `Tracker_S02_FindRadioPlayButton` → WaitingForTape |
| WaitingForTape | Insert Tape | fita | insere → TapeInserted |
| TapeInserted | Play Tape | — | áudio corrompido, completa `Trackers[2]` = `Tracker_S03_FindCassetteTape` → NeedsRewind |
| NeedsRewind | Rewind Tape | caneta | completa `Trackers[3]` = `Tracker_S04_FindPenToRewindTape` → ReadyToPlay |
| ReadyToPlay | Play Tape | — | toca a fita, completa `Trackers[4]` = `Tracker_S05_PlayCassetteTape1` → Completed |

Instalar e inserir **não** completam tracker: a próxima side quest só aparece quando o jogador interage de novo.
## Refs
`InventoryManager` → `Verse_Sys_InventoryManager` · `TapeAudioEntries` · `TurnRadioLedOnCinematic` · áudios opcionais (TurnOn, InstallButton, InsertTape, RejectTape, Rewind, On, PressButton, Corrupt).
