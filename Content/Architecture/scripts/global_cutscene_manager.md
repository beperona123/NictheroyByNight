# global_cutscene_manager.verse
Classe: `global_cutscene_manager` · Instância: `Verse_Dev_GlobalCutsceneSkipManager`
Usado em: systems/cutscene_mode

## Faz
- Mantém o estado "em cutscene" (entra no `Trig_Sys_EnterCutsceneHideHUD`, sai no `Trig_Sys_ExitCutsceneShowHUD`).
- Skip de cutscene por `Input_Dev_SkipCutscene`. **Ferramenta de dev, não vai para o jogo final.** A intro não pode ser pulada (`allowIntroSkip = false`).
- `CinematicDevices` contém só a `CSD Intro`. Por isso o skip chama `CSD Intro.GoToEndAndStop()` + `CSD TurnToNight.Play()`, e isso pode re-disparar os eventos do fim da intro durante o teste.
## Escuta
`Trig_Sys_EnterCutsceneHideHUD` · `Trig_Sys_ExitCutsceneShowHUD` · `CSD Intro` StoppedEvent · `Input_Dev_SkipCutscene`
