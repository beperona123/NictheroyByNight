# M28 · "Go to the Security Terminal"
Tracker: `Tracker_M28_GoToSecurityTerminal` · QuestTrackers[28]
Prev: [M27_insert_fuses_in_fusebox](M27_insert_fuses_in_fusebox.md) · Next: [M29_log_into_security_terminal](M29_log_into_security_terminal.md)

**Como conclui:** `Btn_M28_M29_UseSecurityTerminal.On Interact → Tracker_M28_GoToSecurityTerminal.Complete`. Ir ao terminal é concluído ao **usar o terminal** no piso superior.

| # | Device | Papel |
|---|---|---|
| 1 | `Tracker_M27_InsertFuses` When Complete → `Btn_M28_M29_UseSecurityTerminal.Enable` (o botão começa **desligado**) | Garante que o terminal só funciona depois dos fusíveis. |
| 2 | `Btn_M28_M29_UseSecurityTerminal` ("Use Terminal") — On Interact | **Completa M28** · `Accolades_Sys_XPRewards.Award` · **[V]** `security terminal device` abre a UI de login. |

**Ao concluir:** `Tracker_M29_LogIntoSecurityTerminal.Assign to All`.
