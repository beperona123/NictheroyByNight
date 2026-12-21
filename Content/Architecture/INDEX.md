# Arquitetura · Nictheroy By Night (INDEX)
Ponto de entrada único. Leia este arquivo, ache a quest, o script ou o sistema, e abra **só** o arquivo dele.
Legenda: **[V]** script Verse · ⚠ risco ou dúvida. Os nomes entre crases são o **label exato** no Outliner do UEFN.

## Fluxo macro
Pré-jogo (intro) → **Garagem/galpão** M00–M16 (tochas, gerador, barco) → **Praia** M17–M22 (corrente, cabana) → **Perseguição** M23–M24 → **Prédio B2** M25–M45 (fusíveis, terminal, ritual, rosas, pena, essência e elixir, teclado, servidores, baterias e rádio) → **MAC** M46–M53 (guardas, cela, perseguição final, cruzes, End Game). Side quests do rádio (S1–S5) rodam em paralelo desde o início.

## Quests (ordem = `QuestTrackers` do `Verse_Sys_QuestHUDManager`)
O ID é a posição em `QuestTrackers[]`. **Ao inserir uma quest no meio, toda a sequência seguinte é renumerada**: os arquivos, os títulos e os links Prev/Next. Exceção de label: o tracker da M23 se chama `Tracker_M23_FindHelpPostBeach`.

| ID | Ato | HUD | Arquivo |
|---|---|---|---|
| P0 | Pré-jogo | Início da rodada e intro | [P0_pregame_intro](quests/P0_pregame_intro.md) |
| M00 | Garagem / galpão | "Find something to Light the Way" | [M00_find_something_light_way](quests/M00_find_something_light_way.md) |
| M01 | Garagem / galpão | "Look outside for a clue of where you are" | [M01_look_outside_clue_where](quests/M01_look_outside_clue_where.md) |
| M02 | Garagem / galpão | "Open the garage door" | [M02_open_garage_door](quests/M02_open_garage_door.md) |
| M03 | Garagem / galpão | "Find fuel — the generator needs it" | [M03_find_fuel_generator_needs](quests/M03_find_fuel_generator_needs.md) |
| M04 | Garagem / galpão | "The canister is empty. Search the abandoned cars for gasoline" | [M04_canister_is_empty_search](quests/M04_canister_is_empty_search.md) |
| M05 | Garagem / galpão | "This car's tank has gas. Place the canister bellow it." | [M05_car_tank_has_gas](quests/M05_car_tank_has_gas.md) |
| M06 | Garagem / galpão | "Extract fuel through the siphon" | [M06_extract_fuel_through_siphon](quests/M06_extract_fuel_through_siphon.md) |
| M07 | Garagem / galpão | "Transfer fuel to the generator" | [M07_transfer_fuel_generator](quests/M07_transfer_fuel_generator.md) |
| M08 | Garagem / galpão | "Power up the generator" | [M08_power_up_generator](quests/M08_power_up_generator.md) |
| M09 | Garagem / galpão | "Open the garage door" | [M09_open_garage_door](quests/M09_open_garage_door.md) |
| M10 | Garagem / galpão | "Find something to open the door" | [M10_find_something_open_door](quests/M10_find_something_open_door.md) |
| M11 | Garagem / galpão | "Use hidraulic jack" | [M11_use_hidraulic_jack](quests/M11_use_hidraulic_jack.md) |
| M12 | Garagem / galpão | "Grab the key" | [M12_grab_key](quests/M12_grab_key.md) |
| M13 | Garagem / galpão | "Investigate the boat" | [M13_investigate_boat](quests/M13_investigate_boat.md) |
| M14 | Garagem / galpão | "Find a way to the containers area" | [M14_find_way_containers_area](quests/M14_find_way_containers_area.md) |
| M15 | Garagem / galpão | "Gather planks and tools" | [M15_gather_planks_tools](quests/M15_gather_planks_tools.md) |
| M16 | Garagem / galpão | "Repair the boat" | [M16_repair_boat](quests/M16_repair_boat.md) |
| M17 | Praia | "Find a way off this beach" | [M17_find_way_off_beach](quests/M17_find_way_off_beach.md) |
| M18 | Praia | "Search the beach for something to cut the chain" | [M18_search_beach_something_cut](quests/M18_search_beach_something_cut.md) |
| M19 | Praia | "Find the cabin key" | [M19_find_cabin_key](quests/M19_find_cabin_key.md) |
| M20 | Praia | "Unlock the cabin" | [M20_unlock_cabin](quests/M20_unlock_cabin.md) |
| M21 | Praia | "Search the cabin" | [M21_search_cabin](quests/M21_search_cabin.md) |
| M22 | Praia | "Cut the chain" | [M22_cut_chain](quests/M22_cut_chain.md) |
| M23 | Perseguição pós-praia | "Find Help" | [M23_M24_find_help_run](quests/M23_M24_find_help_run.md) |
| M24 | Perseguição pós-praia | "Run!!!" | (mesmo arquivo) |
| M25 | Prédio (B2) | "Find a way to the first floor of the hotel" | [M25_find_way_first_floor](quests/M25_find_way_first_floor.md) |
| M26 | Prédio (B2) | "Search For Fuses" | [M26_search_fuses](quests/M26_search_fuses.md) |
| M27 | Prédio (B2) | "Insert Fuses in the Fusebox" | [M27_insert_fuses_in_fusebox](quests/M27_insert_fuses_in_fusebox.md) |
| M28 | Prédio (B2) | "Go to the Security Terminal" | [M28_go_to_security_terminal](quests/M28_go_to_security_terminal.md) |
| M29 | Prédio (B2) | "Log Into the Security Terminal" | [M29_log_into_security_terminal](quests/M29_log_into_security_terminal.md) |
| M30 | Prédio (B2) | "Examine the Painting in the Study" | [M30_examine_painting_in_study](quests/M30_examine_painting_in_study.md) |
| M31 | Prédio (B2) | "Pick Up the Cursed Artifact" | [M31_pick_up_cursed_artifact](quests/M31_pick_up_cursed_artifact.md) |
| M32 | Prédio (B2) | "Place the Cursed Artifact" | [M32_place_cursed_artifact](quests/M32_place_cursed_artifact.md) |
| M33 | Prédio (B2) | "Head to the Rooftop Terrace" | [M33_head_to_rooftop_terrace](quests/M33_head_to_rooftop_terrace.md) |
| M34 | Prédio (B2) | "Search for a recipe to create a substance that can appease the vines" | [M34_search_recipe_create_substance](quests/M34_search_recipe_create_substance.md) |
| M35 | Prédio (B2) | "Gather roses in the party room" | [M35_gather_roses_party_room](quests/M35_gather_roses_party_room.md) |
| M36 | Prédio (B2) | "Pick up a Phoenix Feather in the bird cage" | [M36_pick_up_phoenix_feather](quests/M36_pick_up_phoenix_feather.md) |
| M37 | Prédio (B2) | "Acquire the Vital Essence from inside the Safe" | [M37_acquire_vital_essence_safe](quests/M37_acquire_vital_essence_safe.md) |
| M38 | Prédio (B2) | "Craft the Elixir at the Bar" | [M38_craft_elixir_at_bar](quests/M38_craft_elixir_at_bar.md) |
| M39 | Prédio (B2) | "Pour the Elixir on the Vines" | [M39_pour_elixir_on_vines](quests/M39_pour_elixir_on_vines.md) |
| M40 | Prédio (B2) | "Zipline to the Other Building" | [M40_zipline_to_other_building](quests/M40_zipline_to_other_building.md) |
| M41 | Prédio (B2) | "Find a way to unlock the door to the lower floor" | [M41_find_way_unlock_door](quests/M41_find_way_unlock_door.md) |
| M42 | Prédio (B2) | "Break through the wall and go down to the floor below" | [M42_break_through_wall_go](quests/M42_break_through_wall_go.md) |
| M43 | Prédio (B2) | "Check the servers to unlock the door and escape the building" | [M43_check_servers_unlock_door](quests/M43_check_servers_unlock_door.md) |
| M44 | Prédio (B2) | "Find the backup batteries" | [M44_find_backup_batteries](quests/M44_find_backup_batteries.md) |
| M45 | Prédio (B2) | "Sync the radio transmitter" | [M45_sync_radio_transmitter](quests/M45_sync_radio_transmitter.md) |
| M46 | MAC (ato final) | "Head to the MAC" | [M46_head_mac](quests/M46_head_mac.md) |
| M47 | MAC (ato final) | "Get Upstairs to the Gallery" | [M47_get_upstairs_gallery](quests/M47_get_upstairs_gallery.md) / [navegacao](systems/npc_navigation_validation.md) |
| M48 | MAC (ato final) | "Find the key to the iron gate" | [M48_find_key_iron_gate](quests/M48_find_key_iron_gate.md) |
| M49 | MAC (ato final) | "Unlock the iron gate" | [M49_unlock_iron_gate](quests/M49_unlock_iron_gate.md) |
| M50 | MAC (ato final) | "Search the upper floor" | [M50_search_upper_floor](quests/M50_search_upper_floor.md) |
| M51 | MAC (ato final) | "Free your dad" | [M51_free_your_dad](quests/M51_free_your_dad.md) |
| M52 | MAC (ato final) | "Read Nocturne's grimoire on the altar" | [M52_read_nocturne_grimoire_on](quests/M52_read_nocturne_grimoire_on.md) |
| M53 | MAC (ato final) | "Turn the crosses to face the five souls" | [M53_turn_crosses_face_five](quests/M53_turn_crosses_face_five.md) |
| S1–S5 | Side quests | Side quests do rádio do galpão | [S_radio](quests/S_radio.md) |

## Scripts Verse (1 arquivo por `.verse` com instância)
| Arquivo | Classe | Instância(s) no Outliner |
|---|---|---|
| [intro_sequence_controller_device](scripts/intro_sequence_controller_device.md) | `intro_sequence_controller_device` | `intro sequence controller device` |
| [global_cutscene_manager](scripts/global_cutscene_manager.md) | `global_cutscene_manager` | `Verse_Dev_GlobalCutsceneSkipManager` |
| [quests_hud_device](scripts/quests_hud_device.md) | `quest_hud_device` | `Verse_Sys_QuestHUDManager` |
| [modal_ui_coordinator](scripts/modal_ui_coordinator.md) | `modal_ui_coordinator` | `modal_ui_coordinator` |
| [inventory_manager_device](scripts/inventory_manager_device.md) | `inventory_manager_device` | `Verse_Sys_InventoryManager` |
| [torch_manager](scripts/torch_manager.md) | `torch_manager_device` | `Verse_Sys_TorchManager` |
| [crafting_station_device](scripts/crafting_station_device.md) | `crafting_station_device` | `Verse_M34_CraftingStationVineElixir` · `Verse_M43_CraftingStationBGateLock` |
| [document_inspector_Device](scripts/document_inspector_Device.md) | `document_inspector_device` | `Verse_M29_DocInspectorCorpseManuscript` · `Verse_M34_DocInspectorElixirRecipe` · `Verse_M37_DocInspectorSecurityMemo` · `Verse_M46_DocInspectorAltarGrimoire` |
| [pinpad_device](scripts/pinpad_device.md) | `pinpad_device` | `Pinpad Device B2 Floor1` |
| [safe_dial_lock_device](scripts/safe_dial_lock_device.md) | `safe_dial_lock_device` | `safe dial lock Nocturne` |
| [security_terminal_device](scripts/security_terminal_device.md) | `security_terminal_device` (login e navegação do teclado virtual) | `security terminal device` |
| [cross_ritual_device](scripts/cross_ritual_device.md) | `cross_ritual_device` | `cross ritual device` |
| [radio_puzzle_manager](scripts/radio_puzzle_manager.md) | `radio_puzzle_manager` | `radio puzzle manager` |
| [ambience_audio_manager](scripts/ambience_audio_manager.md) | `ambience_audio_manager` | `Verse_Sys_AmbienceAudioManager` |
| [scare_cinematic_manager](scripts/scare_cinematic_manager.md) | `scare_cinematic_manager` | `scare cinematic manager` |
| [cinematic_message_manager](scripts/cinematic_message_manager.md) | `cinematic_message_manager` | `Verse_Sys_CinematicMessageManager` |
| [player_speed_manager_device](scripts/player_speed_manager_device.md) | `player_speed_manager_device` | `Player Speed Manager` |
| [vbucks_shop](scripts/vbucks_shop.md) | `MyTransactionsDevice` | `VBucksShop Device` |
| [guard_game_manager](scripts/guard_game_manager.md) | `guard_game_manager` | `guard game manager` |
| [guard_area_device](scripts/guard_area_device.md) | `guard_area_device` | `Verse_M40_MACGuardAreaController` |
| [guard_device](scripts/guard_device.md) | `guard_device` | `Verse_M40_MACGuard1` · `Verse_M40_MACGuard2` |
| [vampire_chase_manager](scripts/vampire_chase_manager.md) | `vampire_chase_manager` | `Villain Post Beach Chase Manager` |
| [ritual_chase_manager](scripts/ritual_chase_manager.md) | `ritual_chase_manager` | `Ending Villain Chase Manager` |
| [_libraries_and_legacy](scripts/_libraries_and_legacy.md) | — | bibliotecas, behaviors, legado (flashlight, inspection) |

Navegação dos vilões: controle de ordens e cancelamento descritos nos dois scripts de perseguição.

## Sistemas globais
| Arquivo | Conteúdo |
|---|---|
| [round_join_camera](systems/round_join_camera.md) | Island/Round Settings, câmera em 1ª pessoa, HUD nativo, noite |
| [cutscene_mode](systems/cutscene_mode.md) | Padrão Hide/ShowHUDTrigger, visibilidade de CSD em multiplayer |
| [checkpoints_guards](systems/checkpoints_guards.md) | Regra de checkpoint, reset dos guardas do MAC, perseguições, segurança de NPC |
| [skilled_interaction](systems/skilled_interaction.md) | Padrão de SI (controle), tabela de dificuldade |
| [audio](systems/audio.md) | Músicas de ambiente/perseguição, sons |
| [shop_accolades_analytics](systems/shop_accolades_analytics.md) | Loja, medalhas, analytics |
| [dev_tools](systems/dev_tools.md) | Ferramentas offline, dumps, checklist de publicação |
| [quest_test_automation](systems/quest_test_automation.md) | Suíte de teste automatizado end-to-end via MCP/Verse, simulação de jogador e validação visual de HUD (M00–M53) |

## Convenções de quest
- Próxima quest: `When Complete → <próximo tracker>.Assign to All`.
- Uma quest que conclui por "um de dois caminhos" usa trigger com atraso de 0,5–1 s (M18/M19, M47/M48).
- Um botão que pode ser apertado antes da hora começa desligado e é ligado pela quest certa.
- Sumiço de item: o padrão é Prop Manipulator. Ainda existem CSD e Verse (`Prop.Hide`, nas tochas). Registre em cada quest.
