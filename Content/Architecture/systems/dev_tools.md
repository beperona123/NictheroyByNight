# Sistema · Ferramentas de dev, dados da cena e checklist de publicação

## Verificação dos docs
- `python tools/check_doc_encoding.py [arquivos]`: falha se um `.md` tiver acentos perdidos (`??`, `U+FFFD`, `?` dentro de palavra). Roda offline.
- `python tools/check_doc_labels.py --live [arquivos]`: com o UEFN aberto, lista os nomes entre crases nos docs que não são label exato de ator no level aberto. Nomes de função, toolset e arquivo também aparecem na lista; confira só os que parecem labels.

## Dados locais da cena (fora do repositório)
`show_devices.py`, `build_quest_graph.py` e o `check_doc_labels.py` sem `--live` leem os dumps de `_Local/architecture/` (`actors.json`, `bindings_in.json`, `options.json`, `verse_props_final.json`, `inventory_items.json`), que não estão no repositório. Eles são um retrato da cena e ficam desatualizados quando o level muda; a fonte da verdade é o level aberto no UEFN.

## Compilar e rodar com o UEFN aberto
O MCP do UEFN responde em `http://127.0.0.1:8000/mcp` enquanto o editor está aberto.
- `tools/compile_verse.ps1`: chama `BuildAll` e `GetLastBuildDiagnostics` em `SolarisEditor.VerseSourceEditorSubsystem` pelo MCP (`tools/uefn_mcp.ps1`). Com o editor ocupado, repete o `BuildAll` a cada 10 s por até 30 min.
- `python tools/run_quest_automation.py` (a partir de `Content/`): suíte E2E, ver [quest_test_automation.md](quest_test_automation.md).
- `python tools/run_npc_navigation_tests.py --config <json>`: provas de rota dos NPCs, ver [npc_navigation_validation.md](npc_navigation_validation.md).
- `tools/capture_screen.ps1` e `tools/capture_fortnite_window.ps1`: captura de tela.
- Toolsets do MCP em uso: `SolarisEditor.VerseSourceEditorSubsystem`, `ValkyrieFortniteToolset.SessionToolset`, `EditorToolset.ObjectToolset`, `EditorToolset.LevelToolset` e `editor_toolset.toolsets.python_scripting.PythonScriptingTools`.
- As propriedades `@editable` de um device Verse ficam no sub-objeto `Script` do ator. A sessão só enxerga valores salvos no level (`SaveCurrentLevel`) e enviados (`StartSession` ou `PushChanges`).

## Ferramentas de dev dentro do jogo
- Skip de cutscene: `Verse_Dev_GlobalCutsceneSkipManager` + `Input_Dev_SkipCutscene` (tecla **E** durante uma cutscene). Ver [global_cutscene_manager](../scripts/global_cutscene_manager.md).
- `skipToQuestButton` / `questToSkipTo` / `diagAutoSkip` no `Verse_Sys_QuestHUDManager`.
- Teste Automatizado End-to-End via MCP: `DiagAutoTestQuests`, `DiagAutoTestDelay`, `DiagAutoTestStepDelay`, `DiagAutoTestStartQuest`, `DiagAutoTestEndQuest` no `Verse_Sys_QuestHUDManager` (percorre as missões M00 a M53 teleportando o jogador e concluindo cada tracker, com logs `[TEST_RUNNER]` e `[QUEST_LOG]`). Detalhes completos em [quest_test_automation.md](quest_test_automation.md) e executor [tools/run_quest_automation.py](../../tools/run_quest_automation.py).
- O `LS_IntroTest` é uma sequência de teste sem uso e tem bindings órfãos.

## Estado para publicação
- `DiagAutoTestQuests` e `DiagAutoSkip` ficam `false` no `Verse_Sys_QuestHUDManager`. O executor E2E devolve os dois para `false` e salva o level ao terminar, mesmo quando falha.
- O skip de cutscene, o `skipToQuestButton` e o `diagAutoSkip` continuam no mapa. A lista do que falta antes de publicar fica nas issues do GitHub.
