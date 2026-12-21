# M53 · "Turn the crosses to face the five souls"
Tracker: `Tracker_M53_TurnFiveCrossesRitual` · QuestTrackers[53]
Prev: [M52_read_nocturne_grimoire_on](M52_read_nocturne_grimoire_on.md) · Next: —

**Como conclui:** **[V]** `cross ritual device` faz `Tracker_M53_TurnFiveCrossesRitual.SetValue(certas)` a cada giro. Target **5**. `Trig_M53_UpdateCounterHUD` atualiza o X/5 no HUD.

**Passos do jogador:** com o vilão perseguindo, girar as 5 cruzes (`Btn_M47_TurnCross1`, `Btn_M47_TurnCross2`, `Btn_M47_TurnCross3`, `Btn_M47_TurnCross4`, `Btn_M47_TurnCross5`, 45° por clique, 2 s de giro) até cada uma apontar para seu retrato. Posições esperadas: **5, 3, 7, 4, 1**.

| # | Device | Papel |
|---|---|---|
| 1 | **[V]** `cross ritual device` — a cada giro | Conta as cruzes certas → `SetValue` + `Trig_M53_UpdateCounterHUD`. |
| 2 | Com 5/5 certas | Toca `Audio_SFX_CrossClick` · desliga os 5 botões · `CSD RitualComplete.Play` · `Trig_M47_CrossRitualSolved`. |
| 3 | `Trig_M47_CrossRitualSolved` | `Trig_Sys_EnterCutsceneHideHUD` · `Trig_M47_StopFinalRitualChase`. |
| 4 | **[V]** `Ending Villain Chase Manager` (stop) | Some com o vilão · `CSD RitualComplete` (`LS_EndGame`, 38,8 s) · teleporta todos para o `Chkpt_M47_FinalAreaEndGame` · `LS_EndGame` mostra/esconde `HUD Message Device To be Continued` por Gameplay Events · a partida **não** termina (sem End Game); jogadores ficam na área final. |

**Notas**
- A `CSD RitualComplete` é tocada só pelo `Ending Villain Chase Manager`.
- ⚠ Não testado em jogo: se `tracker.Reset` desfaz um tracker já completo (reset dos guardas).
- `Btn_M41_M43_InteractIronBGate` faz o papel de inspecionar o portão.
