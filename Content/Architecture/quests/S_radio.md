# S1–S5 · Side quests do rádio do galpão
SideQuestTrackers[0..4]: `Tracker_S01_CheckWarehouseRadio` … `Tracker_S05_PlayCassetteTape1` · Script: [radio_puzzle_manager](../scripts/radio_puzzle_manager.md)
Ativas desde o início, em paralelo às principais.

Linha paralela, opcional, na garagem/galpão. Toda conduzida pelo **[V]** `radio puzzle manager` (`radio_puzzle_manager.verse`): **um único botão** (`Btn_Radio_InteractCassettePlayer`, ligado desde o início) cujo texto muda conforme o estado do rádio. O inventário é compartilhado. Cada passo mostra falas no `HUDMsg_Radio_Dialogue` e toca áudios.

| Estado do rádio (texto do botão) | O jogador precisa | Ao interagir |
|---|---|---|
| **Unchecked** ("Check Cassette Player") | — | LED acende (`TurnRadioLedOnCinematic`), *"...Still has power. No point pretending that button isn't important."* → **completa S1** |
| **NeedsPlayButton** ("Install Play Button") | item **[4] Spare Button** | instala e consome o item, *"There we go. Let's see if this old thing works!"* |
| **ButtonInstalled** ("Press Play") | — | *"Now I just need something worth listening to. A tape would be nice."* → **completa S2** |
| **WaitingForTape** ("Insert Tape") | item **[15] Tape #1** | insere e consome o item, *"Moment of truth. Let's hear this tape."* |
| **TapeInserted** ("Play Tape") | — | som de fita estragada, *"It's already at the end. Need to wind it back somehow."* → **completa S3** |
| **NeedsRewind** ("Rewind Tape") | item **[5] Blue Pen** | rebobina e consome o item, *"This pen should do it."* → **completa S4** |
| **ReadyToPlay** ("Play Tape") | — | toca a fita (`TapeAudioEntries[0]`) → **completa S5** → Completed: o rádio fica desligado para sempre |

Regra (designer, 2026-11-03): **a próxima quest só aparece quando o jogador interage com o rádio de novo e descobre o que falta.** Instalar o botão e inserir a fita não concluem quest; quem conclui é a tentativa seguinte. Sem o item, o rádio dá a fala de "falta algo" e o botão volta a funcionar.

| Tracker | Assign | Ao concluir libera |
|---|---|---|
| `Tracker_S01_CheckWarehouseRadio` "Check the Warehouse Radio" | **no início do jogo** | `Btn_Radio_PullCarToolbox` (caixa debaixo do carro) · `Btn_Radio_OpenShelfToolboxDecoy` (caixa da prateleira, isca) · assign S2 |
| `Tracker_S02_FindRadioPlayButton` "Find a Play Button To Fix The Radio" | S1 | `Btn_Radio_CollectCassetteTape1` (a fita) · assign S3 |
| `Tracker_S03_FindCassetteTape` "Find a Tape To Play in the Radio" | S2 | `Btn_Radio_CollectBluePen` · assign S4 |
| `Tracker_S04_FindPenToRewindTape` "Find Something To Rewind the Tape" | S3 | assign S5 |
| `Tracker_S05_PlayCassetteTape1` "Play The Tape #1" | **S4** (corrigido 2026-11-03) | — (o HUD de side quests some de vez) |

**Botão de play (caixa debaixo do carro):** `Btn_Radio_PullCarToolbox` → `CSD MoveToolbox2`, que no fim faz `PM_Radio_PlayButtonProp.Show Props` (o botão começa **escondido**, *Start Hidden ON*, já posicionado onde a caixa termina) e habilita `Btn_Radio_OpenCarToolbox` → `CSD OpenToolbox2`, que no fim habilita **`Btn_Radio_CollectPlayButton`**. A caixa da prateleira (`CSD OpenToolbox1` → `Btn_Radio_InspectShelfToolboxDecoy`) só dá *"Nothing worth it here!"*.

**Coletas:** `Btn_Radio_CollectPlayButton` (item 4, `PM_Radio_PlayButtonProp`) · `Btn_Radio_CollectCassetteTape1` (item 15, `PM_Radio_HideCassetteTape1`) · `Btn_Radio_CollectBluePen` (item 5, `PM_Radio_HideBluePen`). Todos one-shot.
**Como os itens somem:** **Prop Manipulator** nos três. As caixas de ferramentas mexem via **CSD** (`CSD OpenToolbox1`, `CSD MoveToolbox2`).

O botão de play, o Prop Manipulator e o botão de pegar ficam no ponto final da caixa no `LS_MoveToolbox2` (-9386, -3691, z≈5).

