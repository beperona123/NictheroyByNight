# Sistema · Validação de navegação dos NPCs
Scripts: [guard_device](../scripts/guard_device.md) · [vampire_chase_manager](../scripts/vampire_chase_manager.md) · [ritual_chase_manager](../scripts/ritual_chase_manager.md) · [bibliotecas](../scripts/_libraries_and_legacy.md)
Quests: M23–M24, M44–M51.

## Regras de movimento
- Guardas mantêm patrulha e pausas programadas. Em perseguição, a recuperação não força desistência; as regras normais de distância e visão continuam válidas.
- Vilões seguem um alvo móvel durante a fase ativa. Ordens terminadas têm intervalo mínimo de 0,5 s antes de nova tentativa para o mesmo alvo.
- Ordens de gerações anteriores são canceladas. Stun, captura, cinemática e encerramento não são travamentos.
- O detector de movimento confinado complementa o de imobilidade: seis segundos em uma região de 200 cm pedem recuperação. Nos guardas só conta quando existe intenção de movimento.

## Teste de rotas no cliente
- Os três controladores expõem DiagNavigationRoutes, DiagRoutePoints e DiagRouteRepeats. Todos começam com diagnóstico desligado.
- DiagRoutePoints usa posições XYZ do centro da cápsula em pé. Não usar pontos de piso nem entradas zero acidentais. Conferir valores lidos de volta após configurar.
- Em diagnóstico, guardas ativam após 17 s; vilões após 15 s. Não há perseguição, captura ou recuperação durante a prova de rota.
- RunNpcRouteTest teleporta somente para preparar o primeiro ponto. Os demais trechos são percorridos correndo, sem caminho parcial. Cada trecho tem timeout de 12 a 60 s.
- Logs NPC_TEST registram posição inicial, alvo, posição final, duração e falhas. Só conta como sucesso chegar a até 150 cm do alvo e receber Reached; ausência de resultado reprova.
- O executor tools/run_npc_navigation_tests.py recebe --config apontando para um JSON privado com output, expected (nomes nos logs), devices (paths dos controladores) e hud (path do HUD). --timeout limita a rodada.
- O executor separa logs por cursor, arquiva entries.json e report.json, para a partida e desliga os modos de teste ao terminar. Salvar os pacotes e reenviar o estado limpo antes da entrega.

## Aceite
- Dez travessias por sentido das rotas críticas e quinze minutos por cenário sem quedas, travamento persistente ou teleporte de emergência.
- Complementar rotas estáticas com perseguição de jogador em movimento, stun, captura, game over, respawn, fim da fase e multiplayer.
- A suíte de quests valida HUD e progressão; não comprova que NPCs conseguem percorrer os caminhos.
- Recuperação emergencial em teste físico é defeito de rota, mesmo que a perseguição continue.
- DiagNavigationRoutes, DiagAutoTestQuests e DiagAutoSkip devem estar false na entrega.

⚠ Teste estático de rota não comprova perseguição de alvo móvel nem valida todo o mapa.
⚠ `tools/run_npc_navigation_tests.py` ainda chama `ValkyrieFortniteToolset.DeviceToolset`, que não existe no MCP do UEFN 44.10. Migrar para `EditorToolset.ObjectToolset` e `SessionToolset` (como o `run_quest_automation.py`) antes de usar.

## Apoio fisico no MAC
- O componente NPC_CentralFloorSupport de `MAC` fornece apoio somente na abertura central sob `Commerce Rug F A`. O tapete decorativo conserva sua colisao original.
- Usa a malha local SM_NPC_MACCentralFloorSupport, derivada de um cilindro do projeto, com um casco convexo. Fica oculto no jogo, com BlockAll e influencia na navegacao; nao cria um device.
- Centro XYZ (12612.35206, -200700.51094, 2957), escala mundial (50, 50, 0.5). O topo coincide com o piso em aproximadamente Z 2963.
- A varredura simples de capsula Pawn (raio 42 cm, meia-altura 88 cm) encontra o apoio com centro da capsula em aproximadamente Z 3050,93 nos pontos centrais.
- Configuracao em _Local/architecture/npc_navigation_overrides.json. A conectividade exige prova em jogo; colisao fisica isolada nao a comprova.
