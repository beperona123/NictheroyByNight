# AGENTS.md

> **Regra de Planejamento (GitHub Issues):** Toda mudança de planejamento (aqui ou no planejamento geral) deve atualizar a issue de planejamento (mãe) e suas subissues no GitHub Issues (`beperona123/NictheroyByNight`).

---

# Diretrizes do Projeto: UEFN, Controle de Versão e Gestão de Assets

Este documento estabelece regras obrigatórias para qualquer agente de IA ou desenvolvedor operando neste projeto Unreal Editor for Fortnite (UEFN).

---

## Regra 1: Isolamento de Assets Temporários, Backups e Revisões
* **NUNCA** crie, extraia ou mova arquivos `.uasset` temporários, cópias de segurança ou revisões antigas para dentro do diretório `Content/` (ex: `Content/RevTmp_DELETE/`, `Content/_Backup/`).
* **Motivo:** O UEFN e o validador de commit (`AssetValidator_AssetReferenceRestrictions`) tratam **qualquer** arquivo dentro de `Content/` como um asset oficial do jogo. Colocar arquivos temporários ou de outras revisões dentro de `Content/` gera referências relativas quebradas (missing packages) que bloqueiam o commit de todo o projeto.
* **Procedimento Correto:**
  * Backups manuais, dumps de revisões antigas (ex: `r4316`) ou arquivos de comparação devem ser salvos **fora de `Content/`**, na pasta raiz do projeto (ex: `_backups/`, `_temp/`) ou no diretório de scratch do agente.
  * Mantenha sempre `.urcignore` e `.loreignore` atualizados com regras para pastas temporárias (`**/RevTmp*/**`, `**/*_DELETE/**`, `**/_Backup/**`, etc.).

---

## Regra 2: Proteção contra Sobrecarga do Lore/URC (Evitar Travamento e Modais em Loop)
* **NUNCA** execute varreduras recursivas no sistema de arquivos (`os.walk`, `Get-ChildItem -Recurse`) chamando funções de Source Control arquivo por arquivo (ex: `unreal.SourceControl.query_file_state()`).
* **NUNCA** consulte o status de arquivos nas pastas `__ExternalActors__` ou `__ExternalObjects__`.
  * **Motivo:** O mapa utiliza World Partition / One File Per Actor (OFPA), contendo mais de **7.000 atores individuais**. Consultar o Source Control em massa enfileira milhares de requisições gRPC remotas no backend do Lore. A cada lote processado, o UEFN exibe um toast/modal de *"Updating files..."* a cada 2-3 segundos, roubando o foco e congelando a interface do editor.
* **Procedimento Correto:**
  * Para listar assets que foram modificados e precisam ser salvos, use a API rápida em memória RAM:
    ```python
    import unreal
    dirty_packages = unreal.EditorLoadingAndSavingUtils.get_dirty_content_packages()
    ```
  * Se precisar consultar o estado de versionamento de um asset, consulte **estritamente o caminho exato** daquele asset específico (ex: `Cinematics/LS_EndGame.uasset`), sem varrer o diretório pai.

---

## Regra 3: Validação Pré-Commit e Interação Segura com o Editor
* Antes de orientar ou tentar um commit, valide os assets modificados utilizando a ferramenta oficial do MCP:
  * Toolset: `EditorToolset.AssetToolset`
  * Ferramenta: `ValidateAssets` com a lista dos assets específicos modificados.
* **NUNCA** invoque funções da API Python que abram diálogos modais bloqueantes no Slate sem flags de automação (ex: use sempre `unreal.SourceControl.revert_file(path, silent=True)` com `silent=True`), pois chamadas com `silent=False` travam o thread principal do jogo e o servidor MCP enquanto esperam um clique do usuário.
* Para deletar assets do projeto, use `EditorToolset.AssetToolset.Delete` via MCP ou faça pelo Content Browser do UEFN.

---

## Regra 4: Deleção Segura e Sincronização com o Lore/URC (Evitar Erros de 'file not found' / 'rehashing commit')
* **NUNCA** delete um arquivo ou pasta `.uasset` diretamente pelo terminal/PowerShell/sistema de arquivos (`Remove-Item`, `rm -rf`) se o arquivo tiver sido adicionado, criado ou modificado no UEFN/Lore.
* **Motivo:** O Lore (Unreal Revision Control) mantém um índice de alterações pendentes/staged. Se um arquivo for apagado do disco pelas costas do Lore, ao tentar realizar o Check In, o Lore tentará ler o arquivo no disco para recalcular seu hash antes de fechar o merge (`rehashing commit`) e quebrará o commit com erro fatal:
  `file not found: Content/... at commit.rs:2597:10 at merge.rs:4588 - rehashing commit`
* **Procedimento Correto para Remover Assets ou Pastas:**
  1. **Se o asset foi adicionado/modificado e deve ser descartado (Revert):**
     * Reverta silenciosamente via API SourceControl do Unreal:
       ```python
       unreal.SourceControl.revert_file(path, silent=True)
       ```
     * Ou utilize a CLI do Lore:
       ```powershell
       & "C:\Program Files\Epic Games\Fortnite\FortniteGame\Binaries\Win64\lore.exe" --repository "<repo_path>" reset --purge "<rel_path>"
       ```
  2. **Se o asset já tiver sido apagado do disco pelo sistema operacional:**
     * **SEMPRE** execute a reconciliação e o stage da exclusão no Lore via CLI antes de tentar o check-in na interface:
       ```powershell
       & "C:\Program Files\Epic Games\Fortnite\FortniteGame\Binaries\Win64\lore.exe" --repository "<repo_path>" stage --scan "<rel_path>"
       & "C:\Program Files\Epic Games\Fortnite\FortniteGame\Binaries\Win64\lore.exe" --repository "<repo_path>" commit "Remove <rel_path>"
       & "C:\Program Files\Epic Games\Fortnite\FortniteGame\Binaries\Win64\lore.exe" --repository "<repo_path>" push
       ```
  3. **No Editor:**
     * Use a ferramenta MCP `EditorToolset.AssetToolset.Delete` ou clique com botão direito no Content Browser do UEFN -> Revision Control -> Revert / Delete.

---

## Regra 5: Suíte de Testes Automatizados de Quests (E2E) e Manutenção Obrigatória
* O projeto conta com uma suíte de validação automatizada de ponta a ponta (E2E) que simula a progressão das missões (**M00** a **M51**), monitora a telemetria do Verse e captura a tela oficial do cliente Fortnite (`FortniteClient-Win64-Shipping.exe`) em 1080p.
* **Uso Obrigatório por Agentes:** Qualquer agente de IA (Antigravity, Codex, Claude Code) que altere quests, triggers de contadores, cutscenes ou lógica de progressão **pode e deve executar a suíte** (`python tools/run_quest_automation.py` a partir da pasta `Content/`) para validar o fluxo do jogo.
* **Manutenção Obrigatória:**
  * Sempre que novas quests forem criadas, renomeadas ou movidas:
    1. Atualizar coordenadas 3D de teleporte em `GetQuestTestLocation(Step)` em `Content/quests_hud_device.verse`.
    2. Atualizar o índice final `DiagAutoTestEndQuest`.
    3. Incluir rotinas de sub-contadores em `ExecuteQuestTestStep` caso a nova quest tenha contadores parciais.
    4. Adicionar o slug da nova missão em `QUEST_TITLES` em `Content/tools/run_quest_automation.py`.
    5. Manter atualizada a documentação em `Content/Architecture/systems/quest_test_automation.md` e `Content/Architecture/INDEX.md`.
* **Garantia de Estado Limpo em Produção:**
  * **NUNCA** deixe o mapa configurado com testes habilitados ao submeter commits ou concluir tarefas. As propriedades `DiagAutoTestQuests` e `DiagAutoSkip` no ator `Verse_Sys_QuestHUDManager` **DEVEM SEMPRE estar com valor `false`**.
* **Documentação Detalhada:** Consulte `Content/Architecture/systems/quest_test_automation.md`.

---

## Documentação Viva (PT-BR)

A documentação técnica fica em `Content/Architecture/` (ponto de entrada: [`INDEX.md`](Content/Architecture/INDEX.md)), em português. Exceções intencionais: `README.en.md` e `LICENSE`.

| Área alterada | Documentação a atualizar |
|---|---|
| Quest, tracker ou binding | `Content/Architecture/quests/<ID>_*.md` e a linha do `INDEX.md` |
| `Content/*.verse` | `Content/Architecture/scripts/<arquivo>.md` |
| Sistemas globais e `Content/tools/` | `Content/Architecture/systems/<nome>.md` |
| Suíte E2E | `Content/Architecture/systems/quest_test_automation.md` |

- Atualize os documentos mapeados no mesmo PR da mudança.
- Se notar divergência entre doc e código, corrija a doc junto.
- Descreva só o estado atual: sem histórico, sem planos futuros. Planejamento vai nas issues.
- Agrupe por domínio. Não crie um `.md` por entidade.
- Valide com `python Content/tools/check_doc_labels.py <arquivos>` e `python Content/tools/check_doc_encoding.py <arquivos>`.
