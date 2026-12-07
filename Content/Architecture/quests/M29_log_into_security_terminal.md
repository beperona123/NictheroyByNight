# M29 · "Log Into the Security Terminal"
Tracker: `Tracker_M29_LogIntoSecurityTerminal` · QuestTrackers[29]
Prev: [M28_go_to_security_terminal](M28_go_to_security_terminal.md) · Next: [M30_examine_painting_in_study](M30_examine_painting_in_study.md)

**Como conclui:** `CSD Building Security Footage.OnStopped → Tracker_M29_LogIntoSecurityTerminal.Complete`.

**Passos do jogador:** ler o **manuscrito do cadáver** ("Read Manuscript", habilitado desde o início), que dá a pista *"he typed his name… NOCTURNE"* e *"first 9, then 5, then 3"* → no terminal, usuário **Nocturne** e senha **953** → assistir à filmagem das câmeras.

| # | Device | Papel |
|---|---|---|
| 1 | `Btn_M29_ReadCorpseManuscript` → **[V]** `Verse_M29_DocInspectorCorpseManuscript` | Documento com a pista do login. |
| 2 | **[V]** `security terminal device` (`security_terminal_device.verse`) | UI "BLUDSEC SECURITY SYSTEM / RESTRICTED ACCESS" (senha mascarada, mensagem de erro por 3 s, via `modal_ui_coordinator`). Ao abrir, desliga o botão; se a pessoa erra ou fecha, religa. **No acerto:** desliga o botão de vez e `CSD Building Security Footage.Play(jogador)` (com overlay de câmera). |
| 3 | `CSD Building Security Footage` (`LS_CameraFootage`) — OnStopped | **Completa M29** · `Accolades_Sys_XPRewards.Award`. |

**Como os itens somem:** não há item.
**Ao concluir:** `Tracker_M30_ExamineStudyPainting.Assign to All` · `Btn_M30_ExamineStudyPainting.Enable`.

O terminal só liga depois da M27, então não dá para logar antes da M29.
