# Sistema · Ferramentas de dev, dados da cena e checklist de publicação

## Dados offline (não gastam MCP)
- `python tools/show_devices.py "<label exato>" …`: card de um device com opções, bindings de entrada e saída, campos Verse e uso no inventário.
- `python tools/build_quest_graph.py`: gera `_Local/architecture/quest_chains.txt` (cadeias regressivas por quest) e `orphans.txt` (devices fora de qualquer cadeia). **Nunca leia esses arquivos inteiros**, use grep pelo label.
- `python tools/check_doc_labels.py [arquivos]`: lista nomes entre crases nos docs que não são label exato da cena.
- `python tools/check_doc_encoding.py [arquivos]`: falha se um `.md` tiver acentos perdidos (`??`, `U+FFFD`, `?` dentro de palavra). Roda offline, sem o dump da cena.
- Os dumps ficam em `_Local/architecture/`: `actors.json`, `bindings_in.json`, `options.json`, `verse_props_final.json` e `inventory_items.json`. **São corrigidos à mão a cada mudança.** As mudanças vão para o `changes_log.json`.

## Compilar e rodar com o UEFN aberto
- `tools/compile_verse.ps1`: chama `BuildAll` e `GetLastBuildDiagnostics` em `SolarisEditor.VerseSourceEditorSubsystem` pelo MCP (`tools/uefn_mcp.ps1`).
- `python tools/run_quest_automation.py` (a partir de `Content/`): suíte E2E, ver [quest_test_automation.md](quest_test_automation.md).
- `tools/capture_screen.ps1` e `tools/capture_fortnite_window.ps1`: captura de tela.
- Toolsets do MCP em uso: `SolarisEditor.VerseSourceEditorSubsystem`, `ValkyrieFortniteToolset.SessionToolset`, `EditorToolset.ObjectToolset` e `EditorToolset.LevelToolset`.

⚠ O `_Local/architecture/run_py.py` e os `p1` a `p7` chamam `PythonScriptingTools.execute_python`, que não existe mais no MCP do UEFN 44.10. Não dá para regenerar os dumps: corrija-os à mão. `run_authentic_player_loop.py` e `run_npc_navigation_tests.py` também usam o `DeviceToolset` removido.

## Ferramentas de dev dentro do jogo
- Skip de cutscene: `Verse_Dev_GlobalCutsceneSkipManager` + `Input_Dev_SkipCutscene`.
- `skipToQuestButton` / `questToSkipTo` / `diagAutoSkip` no `Verse_Sys_QuestHUDManager`.
- Teste Automatizado End-to-End via MCP: `DiagAutoTestQuests`, `DiagAutoTestDelay`, `DiagAutoTestStepDelay`, `DiagAutoTestStartQuest`, `DiagAutoTestEndQuest` no `Verse_Sys_QuestHUDManager` (testa todas as missões M00-M51, simula ações e coleta com logs `[TEST_RUNNER]` e `[QUEST_LOG]`). Detalhes completos em [quest_test_automation.md](quest_test_automation.md) e executor [tools/run_quest_automation.py](../../tools/run_quest_automation.py).
- O `LS_IntroTest` é uma sequência de teste sem uso e tem bindings órfãos.

## Antes de publicar
- [x] Garantir `DiagAutoTestQuests = false` e `DiagAutoSkip = false` no `Verse_Sys_QuestHUDManager`.
- [ ] Tirar o skip de cutscene, o `skipToQuestButton` e o `diagAutoSkip`.
- [ ] Religar o Social Joining, com tratamento de quem entra depois da intro (ver P0).
