# guard_device.verse
Classe: `guard_device` · Instância: `Verse_M40_MACGuard1` · `Verse_M40_MACGuard2`
Usado em: M40–M45

## Faz
- Um guarda: `Spawner` (SpawnAt + TeleportTo, contra o bug de multi-andar), patrulha por `Waypoints` (AI Patrol Path) e `Routines`.
- Visão por `Vision` (perception trigger) com o olho ≥ 60 à frente da cápsula. Com o olho dentro da cápsula, o guarda fica cego.
- Ao capturar: toca `ScareSequence` e o guard_area reseta. Também usa VFX de teleporte.
- Usa `npc_safety.verse` (npc_fall_tracker) para recuperar o NPC que cai pelo piso.

## Valida??o de navega??o
Diagn?stico de rotas: DiagNavigationRoutes, DiagRoutePoints e DiagRouteRepeats, desligado por padr?o. Veja [valida??o](../systems/npc_navigation_validation.md).

Recupera??o preserva a persegui??o. Ap?s 2 s sem deslocamento em persegui??o, refaz a ordem; ap?s 6 s tenta waypoint distante dos jogadores. Pausas de patrulha continuam respeitadas.
