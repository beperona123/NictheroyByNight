# global_cutscene_manager.verse
Classe: `global_cutscene_manager` · Instância: `Verse_Dev_GlobalCutsceneSkipManager`
Usado em: systems/cutscene_mode

## Faz
- Mantém o estado "em cutscene" (entra no `Trig_Sys_EnterCutsceneHideHUD`, sai no `Trig_Sys_ExitCutsceneShowHUD`). Em cutscene liga o `Input_Dev_SkipCutscene` (Custom 6, o Interact: tecla **E** no teclado).
- O skip chama `GoToEndAndStop` só na cutscene de `CinematicDevices` que está no meio da reprodução (tempo entre 0 e o fim). O fim dispara o `OnStopped` dela, então os bindings do fim (sair do modo cutscene, próxima sequência) rodam como se ela terminasse sozinha.
- `CinematicDevices` lista as 10 cutscenes que entram e saem do modo cutscene: `CSD Intro`, `CSD BrokenWall`, `CSD GarageDoorStuck`, `CSD GetKey`, `CSD CheckBoat`, `CSD RepairBoatAndLeave`, `CSD PreChase`, `CSDTeaserScare`, `CSD Fuse Insert`, `CSD FreeFather`.
- Com `AllowIntroSkip = false` (valor do mapa) o skip só funciona depois que a `CSD Intro` termina, então a intro não pode ser pulada. `AllowIntroSkip = true` libera o skip da intro para teste.
- `DiagAutoSkipCutscene` aperta o skip sozinho `DiagAutoSkipCutsceneDelay` segundos depois que o primeiro jogador entra.
- Ferramenta de dev, ver [dev_tools](../systems/dev_tools.md).
## Escuta
`Trig_Sys_EnterCutsceneHideHUD` · `Trig_Sys_ExitCutsceneShowHUD` · `CSD Intro` StoppedEvent · `Input_Dev_SkipCutscene`
