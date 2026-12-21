# Sistema · Validação de navegação dos NPCs
Scripts: [guard_device](../scripts/guard_device.md) · [vampire_chase_manager](../scripts/vampire_chase_manager.md) · [ritual_chase_manager](../scripts/ritual_chase_manager.md) · [bibliotecas](../scripts/_libraries_and_legacy.md)
Quests: M23–M24, M46–M53.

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
- O executor `tools/run_npc_navigation_tests.py` recebe `--config` apontando para um JSON privado com `output`, `expected` (nomes nos logs), `devices` (paths dos controladores), `hud` (path do HUD), `settings` e `cleanup`. `--timeout` limita a rodada.
- `settings` é gravado no sub-objeto `Script` de cada device (`EditorToolset.ObjectToolset`), conferido por leitura e salvo no level; depois o executor envia o conteúdo para a sessão (`PushChanges` ou `StartSession`) e inicia a partida.
- O executor separa logs por cursor, arquiva `entries.json` e `report.json`, para a partida, desliga os modos de teste e salva o level ao terminar.

## Aceite
- Dez travessias por sentido das rotas críticas e quinze minutos por cenário sem quedas, travamento persistente ou teleporte de emergência.
- Complementar rotas estáticas com perseguição de jogador em movimento, stun, captura, game over, respawn, fim da fase e multiplayer.
- A suíte de quests valida HUD e progressão; não comprova que NPCs conseguem percorrer os caminhos.
- Recuperação emergencial em teste físico é defeito de rota, mesmo que a perseguição continue.
- DiagNavigationRoutes, DiagAutoTestQuests e DiagAutoSkip devem estar false na entrega.

⚠ Teste estático de rota não comprova perseguição de alvo móvel nem valida todo o mapa.

⚠ O executor `tools/run_npc_navigation_tests.py` usa os toolsets atuais do MCP, mas ainda não foi rodado contra o editor.

## Apoio físico no MAC
- O componente NPC_CentralFloorSupport de `MAC` fornece apoio somente na abertura central sob `Commerce Rug F A`. O tapete decorativo conserva sua colisão original.
- Usa a malha local SM_NPC_MACCentralFloorSupport, derivada de um cilindro do projeto, com um casco convexo. Fica oculto no jogo, com BlockAll e influência na navegação; não cria um device.
- Centro XYZ (12612.35206, -200700.51094, 2957), escala mundial (50, 50, 0.5). O topo coincide com o piso em aproximadamente Z 2963.
- A varredura simples de cápsula Pawn (raio 42 cm, meia-altura 88 cm) encontra o apoio com centro da cápsula em aproximadamente Z 3050,93 nos pontos centrais.
- A conectividade exige prova em jogo; colisão física isolada não a comprova.
