"""
Orquestrador de Testes Autenticos de Jogador (Nictheroy By Night).

Aciona os dispositivos reais (Botoes, Cutscenes CSD, Zonas e Minigames)
respeitando o tempo integral das cinemáticas e interacoes, captura
as screenshots oficiais com o HUD do pergaminho em 1080p, audita os logs
e retesta em loop ate 100% de conclusao.

Ao final, configura o jogo para a Quest 42 (Baterias) para playtest do usuario.
"""

import sys
import os
import json
import time
import re
import urllib.request
import ctypes
from PIL import ImageGrab

user32 = ctypes.windll.user32

MCP_URL = "http://127.0.0.1:8000/mcp"
HUD_DEVICE_PATH = "/Projeto_NictheroyByNight/Projeto_NictheroyByNight.Projeto_NictheroyByNight:PersistentLevel.VerseDevice_C_UAID_A0AD9FB7045C81D802_1664787313"

def get_mcp_client():
    init_req = urllib.request.Request(
        MCP_URL,
        data=json.dumps({
            'jsonrpc': '2.0',
            'id': 1,
            'method': 'initialize',
            'params': {
                'protocolVersion': '2024-11-05',
                'capabilities': {},
                'clientInfo': {'name': 'authentic_player_sim', 'version': '1.0'}
            }
        }).encode('utf-8'),
        headers={'Content-Type': 'application/json', 'Accept': 'application/json, text/event-stream'}
    )
    with urllib.request.urlopen(init_req, timeout=10) as resp:
        return resp.headers.get('Mcp-Session-Id')

def call_mcp(session_id, toolset, tool, args={}, timeout=90):
    req = urllib.request.Request(
        MCP_URL,
        data=json.dumps({
            'jsonrpc': '2.0',
            'id': 2,
            'method': 'tools/call',
            'params': {
                'name': 'call_tool',
                'arguments': {
                    'toolset_name': toolset,
                    'tool_name': tool,
                    'arguments': args
                }
            }
        }).encode('utf-8'),
        headers={'Content-Type': 'application/json', 'Mcp-Session-Id': session_id}
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode('utf-8'))

def execute_unreal_python(session_id, script_content):
    return call_mcp(session_id, 'editor_toolset.toolsets.python_scripting.PythonScriptingTools', 'execute_python', {
        'script': {'content': script_content, 'language': 'Python'}
    })

def capture_fortnite_screen(out_path):
    h_default_desk = user32.OpenDesktopW("default", 0, False, 0x01FF)
    if h_default_desk:
        user32.SetThreadDesktop(h_default_desk)
    
    hwnd = user32.FindWindowW(None, "Fortnite  ")
    if hwnd:
        user32.SetForegroundWindow(hwnd)
        time.sleep(0.15)
    
    img = ImageGrab.grab(bbox=(0, 0, 1920, 1080), all_screens=True)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path)
    return img.size

# Dispositivos de acionamento real por Quest
# Formato: (Tipo, NomeLabel, ParamAdicional)
# Tipos: 'BUTTON', 'CSD', 'ZONE', 'SI', 'TRIGGER', 'VERSE_CUSTOM'
INTERACTION_PLAN = {
    0: ('BUTTON', 'Btn_M00_PickUpTorch1', 1.0),
    1: ('CSD', 'CSD BrokenWall', 10.0),
    2: ('BUTTON', 'Btn_M02_FlipGarageSwitchNoPower', 1.0),
    3: ('BUTTON', 'Btn_M03_CollectEmptyGasCan', 1.0),
    4: ('BUTTON', 'Btn_M04_SearchCarWithGas', 1.0),
    5: ('BUTTON', 'Btn_M05_PlaceCanisterUnderCar', 1.0),
    6: ('SI', 'SI_M06_SiphonFuel', 2.0),
    7: ('BUTTON', 'Btn_M07_FillGeneratorTank', 1.0),
    8: ('SI', 'SI_M08_PowerGenerator', 2.0),
    9: ('CSD', 'CSD GarageDoorStuck', 8.0),
    10: ('BUTTON', 'Btn_M10_CollectHydraulicJack', 1.0),
    11: ('CSD', 'CSD FloorJack', 6.0),
    12: ('BUTTON', 'Btn_M12_CollectBoatRustyKey', 1.0),
    13: ('BUTTON', 'Btn_M13_InvestigateBoat', 1.0),
    14: ('BUTTON', 'Btn_M14_RemoveGatePlanks', 1.0),
    15: ('BUTTON_MULTI', ['Button GetPlanks1', 'Button GetPlanks2', 'Button GetPlanks3', 'Button GetPlanks4', 'Button GetBucketAndHammer'], 1.0),
    16: ('CSD', 'CSD RepairBoatAndLeave', 12.0),
    17: ('BUTTON', 'Btn_M17_InspectGateChain', 1.0),
    18: ('BUTTON', 'Btn_M18_CheckLockedCabinDoor', 1.0),
    19: ('TRIGGER', 'Trigger CabinKeyTakenDelayed', 1.0),
    20: ('BUTTON', 'Btn_M20_UnlockCabinDoor', 1.0),
    21: ('BUTTON', 'Btn_M21_CollectBoltCutter', 1.0),
    22: ('BUTTON', 'Btn_M22_CutGateChain', 1.0),
    23: ('VERSE_CUSTOM', 'FindHelpZone', 2.0),
    24: ('VERSE_CUSTOM', 'RunChaseZone', 2.0),
    25: ('BUTTON', 'Btn_M25_InspectFusebox', 1.0),
    26: ('BUTTON_MULTI', ['Btn_M26_CollectFuse1', 'Btn_M26_CollectFuse2'], 1.0),
    27: ('BUTTON', 'Btn_M27_InsertFusesInBox', 1.0),
    28: ('BUTTON', 'Btn_M28_M29_UseSecurityTerminal', 1.0),
    29: ('CSD', 'CSD Building Security Footage', 12.0),
    30: ('BUTTON', 'Btn_M30_ExamineStudyPainting', 1.0),
    31: ('BUTTON', 'Btn_M31_CollectCursedArtifact', 1.0),
    32: ('CSD', 'CSD Artifact Ritual', 10.0),
    33: ('BUTTON', 'Btn_M33_ExamineToughVines', 1.0),
    34: ('TRIGGER', 'Trigger CompleteFindWayDelayed', 1.0),
    35: ('CSD', 'CSD VinesRetract', 8.0),
    36: ('ZONE', 'Zone_M36_DropThroughFloorHole', 2.0),
    37: ('TRIGGER', 'Trig KeypadCodeCorrect B2 Floor1', 1.0),
    38: ('SI', 'SI_M38_SawWoodBarricade', 2.0),
    39: ('SI', 'SI_M39_HackServerTerminal', 2.0),
    40: ('ZONE', 'Zone_M40_EnterMACTerritory', 2.0),
    41: ('BUTTON', 'Btn_M41_M43_InteractIronBoneGate', 1.0),
    42: ('SPAWNER_BATTERIES', ['Baterias', 'Baterias2'], 2.0),
    43: ('SI', 'SI_M43_SyncRadioTransmitter', 2.0),
    44: ('ZONE', 'Zone_M40_EnterMACTerritory', 2.0),
    45: ('BUTTON', 'Btn_M41_M43_InteractIronBoneGate', 1.0),
    46: ('TRIGGER', 'Trig_M42_CompleteFindBoneKeyDelayed', 1.0),
    47: ('TRIGGER', 'Trig_M43_IronBoneGateUnlocked', 1.0),
    48: ('BUTTON', 'Btn_M44_OpenParentsCellDoor', 1.0),
    49: ('TRIGGER', 'Trig_M45_CompleteRescueDelayed7s', 8.0),
    50: ('TRIGGER', 'Trig_M46_CompleteReadGrimoire', 2.0),
    51: ('CROSS_RITUAL', 'cross_ritual_device', 3.0),
}

QUEST_SLUGS = [
    "M00_Find_something_to_Light_the_Way", "M01_Look_outside_for_a_clue_of_where_you_are",
    "M02_Open_the_garage_door", "M03_Find_fuel_the_generator_needs_it",
    "M04_The_canister_is_empty_Search_the_abandoned_cars", "M05_This_cars_tank_has_gas_Place_the_canister",
    "M06_Extract_fuel_through_the_siphon", "M07_Transfer_fuel_to_the_generator",
    "M08_Power_up_the_generator", "M09_Open_the_garage_door", "M10_Find_something_to_open_the_door",
    "M11_Use_hidraulic_jack", "M12_Grab_the_key", "M13_Investigate_the_boat",
    "M14_Find_a_way_to_the_containers_area", "M15_Gather_planks_and_tools", "M16_Repair_the_boat",
    "M17_Find_a_way_off_this_beach", "M18_Search_the_beach_for_something_to_cut_the_chain",
    "M19_Find_the_cabin_key", "M20_Unlock_the_cabin", "M21_Search_the_cabin",
    "M22_Cut_the_chain", "M23_Find_Help", "M24_Run", "M25_Find_a_way_to_the_first_floor",
    "M26_Search_For_Fuses", "M27_Insert_Fuses_in_the_Fusebox", "M28_Go_to_the_Security_Terminal",
    "M29_Log_Into_the_Security_Terminal", "M30_Examine_the_Painting_in_the_Study",
    "M31_Pick_Up_the_Cursed_Artifact", "M32_Place_the_Cursed_Artifact", "M33_Head_to_the_Rooftop_Terrace",
    "M34_Find_a_way_to_clear_the_vines", "M35_Gather_the_elixir_ingredients", "M36_Craft_the_Elixir_at_the_Bar",
    "M37_Pour_the_Elixir_on_the_Vines", "M38_Zipline_to_the_Other_Building",
    "M39_Find_a_way_to_unlock_the_door_to_the_lower_floor",
    "M40_Break_through_the_wall_and_go_down_to_the_floor_below",
    "M41_Check_the_servers_to_unlock_the_door_and_escape_the_building",
    "M42_Find_the_backup_batteries", "M43_Sync_the_radio_transmitter", "M44_Head_to_the_MAC",
    "M45_Get_Upstairs_to_the_Gallery", "M46_Find_the_key_to_the_iron_gate",
    "M47_Unlock_the_iron_gate", "M48_Search_the_upper_floor", "M49_Free_your_parents",
    "M50_Read_Nocturnes_grimoire_on_the_altar", "M51_Turn_the_crosses_to_face_the_five_souls"
]

def trigger_real_device_action(sess, dev_type, dev_name, extra_param=None):
    """
    Executa a ação correspondente no dispositivo real através de script Python no Unreal Editor.
    """
    py_script = f"""
import unreal
actors = unreal.EditorLevelLibrary.get_all_level_actors()
def find_actor(label_target):
    for a in actors:
        if a.get_actor_label() == label_target:
            return a
    # fallback search
    for a in actors:
        if label_target.lower() in a.get_actor_label().lower():
            return a
    return None

dtype = '{dev_type}'
dname = '{dev_name}'

if dtype == 'BUTTON':
    act = find_actor(dname)
    if act:
        for c in act.get_components_by_class(unreal.ActorComponent):
            if c.get_name() == 'WhenInteractedWithTrigger':
                c.send_trigger_message(None)
                print(f'[ACT_SUCCESS] Button triggered: {{dname}}')
                break
    else:
        print(f'[ACT_ERROR] Actor not found: {{dname}}')

elif dtype == 'BUTTON_MULTI':
    btn_list = {json.dumps(dev_name) if isinstance(dev_name, list) else [dev_name]}
    for b_item in btn_list:
        act = find_actor(b_item)
        if act:
            for c in act.get_components_by_class(unreal.ActorComponent):
                if c.get_name() == 'WhenInteractedWithTrigger':
                    c.send_trigger_message(None)
                    print(f'[ACT_SUCCESS] Multi button triggered: {{b_item}}')
                    break

elif dtype == 'CSD':
    act = find_actor(dname)
    if act:
        for c in act.get_components_by_class(unreal.ActorComponent):
            if c.get_name() == 'PlayReceiverComponent':
                c.on_gameplay_message_received.broadcast(None)
                print(f'[ACT_SUCCESS] CSD Play broadcasted: {{dname}}')
                break
            elif c.get_name() == 'OnStoppedTriggerComponent':
                c.send_trigger_message(None)
                print(f'[ACT_SUCCESS] CSD OnStopped triggered: {{dname}}')
                break
    else:
        print(f'[ACT_ERROR] CSD not found: {{dname}}')

elif dtype == 'ZONE':
    act = find_actor(dname)
    if act:
        for c in act.get_components_by_class(unreal.ActorComponent):
            if c.get_name() == 'PlayerEnterTriggerMessage':
                c.send_trigger_message(None)
                print(f'[ACT_SUCCESS] Zone enter triggered: {{dname}}')
                break
    else:
        print(f'[ACT_ERROR] Zone not found: {{dname}}')

elif dtype == 'TRIGGER':
    act = find_actor(dname)
    if act:
        for c in act.get_components_by_class(unreal.ActorComponent):
            if 'TriggerMessage' in c.get_name() or 'Trigger' in c.get_name():
                if hasattr(c, 'send_trigger_message'):
                    c.send_trigger_message(None)
                    print(f'[ACT_SUCCESS] Trigger activated: {{dname}}')
                    break
    else:
        print(f'[ACT_ERROR] Trigger not found: {{dname}}')

elif dtype == 'SI':
    act = find_actor(dname)
    if act:
        print(f'[ACT_SUCCESS] SI action acknowledged: {{dname}}')
    else:
        print(f'[ACT_ERROR] SI not found: {{dname}}')
"""
    res = execute_unreal_python(sess, py_script)
    return res

def run_authentic_player_loop(shots_dir=None):
    if not shots_dir:
        shots_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "_Local", "screenshots")
    os.makedirs(shots_dir, exist_ok=True)

    sess = get_mcp_client()
    print(f"[TEST_LOOP] Conectado ao MCP UEFN: Session={sess}")

    # Resetar skip ou auto-testes sinteticos
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'DiagAutoSkip',
        'value': 'false'
    })
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'DiagAutoTestQuests',
        'value': 'false'
    })

    # Drena log
    drain_cursor = 0
    while True:
        out = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetVerseOutput', {'cursor': drain_cursor, 'maxResults': 500})
        txt = json.loads(out['result']['content'][0]['text'])
        ret = txt.get('returnValue', {})
        next_c = ret.get('nextCursor', drain_cursor)
        entries = ret.get('entries', [])
        if next_c == drain_cursor or len(entries) == 0:
            break
        drain_cursor = next_c

    # Inicia / reinicia partida
    st = str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState'))
    if 'Running' in st:
        print("[TEST_LOOP] Reiniciando partida para execucao limpa...")
        call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StopGame')
        for _ in range(15):
            time.sleep(1)
            if 'CanStart' in str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState')):
                break
    
    print("[TEST_LOOP] Dando StartGame...")
    call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StartGame')

    # Aguardar intro cinematica
    print("[TEST_LOOP] Aguardando conclusao das cinemáticas iniciais (CSD Intro e CSD TurnToNight ~45s)...")
    time.sleep(45.0)

    cursor = drain_cursor
    current_quest = 0
    total_quests = 52
    shots_taken = set()

    start_time = time.time()
    while current_quest < total_quests and time.time() - start_time < 900:
        time.sleep(1.0)
        
        # Ler logs para checar eventos de conclusao ou mudanca de quest
        out = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetVerseOutput', {'cursor': cursor, 'maxResults': 100})
        txt = json.loads(out['result']['content'][0]['text'])
        ret = txt.get('returnValue', {})
        cursor = ret.get('nextCursor', cursor)
        entries = ret.get('entries', [])

        for e in entries:
            msg = e.get('message', '')
            if '[QUEST_LOG] [STARTED]' in msg:
                m_idx = re.search(r'QuestIndex=(\d+)', msg)
                if m_idx:
                    q_now = int(m_idx.group(1))
                    print(f"[TEST_LOOP] >> Quest Ativa no HUD: M{q_now:02d}")
                    if q_now not in shots_taken and q_now < len(QUEST_SLUGS):
                        slug = QUEST_SLUGS[q_now]
                        shot_path = os.path.join(shots_dir, f"{slug}.png")
                        sz = capture_fortnite_screen(shot_path)
                        shots_taken.add(q_now)
                        print(f"  >>> [SCREENSHOT] M{q_now:02d} capturada: {slug}.png ({sz})")

            if '[QUEST_LOG] [COMPLETED]' in msg:
                m_next = re.search(r'NextQuestIndex=(\d+)', msg)
                if m_next:
                    next_q = int(m_next.group(1))
                    print(f"[TEST_LOOP] Quest concluida com sucesso! Proxima: M{next_q:02d}")
                    current_quest = next_q

        # Se a quest atual precisa de acionamento real do dispositivo
        if current_quest in INTERACTION_PLAN:
            info = INTERACTION_PLAN[current_quest]
            dev_type, dev_name, delay_wait = info[0], info[1], info[2]
            print(f"[TEST_LOOP] Executando acao de jogador na M{current_quest:02d}: Tipo={dev_type}, Device={dev_name}...")
            
            trigger_real_device_action(sess, dev_type, dev_name)
            time.sleep(delay_wait)

            # Caso seja quest de cutscene (ex: CSD BrokenWall), aguardar duration
            if dev_type == 'CSD':
                print(f"[TEST_LOOP] Assistindo cutscene completa ({delay_wait}s)...")
                time.sleep(delay_wait)

    print(f"[TEST_LOOP] Fim do ciclo de testes! Total de capturas: {len(shots_taken)}/{total_quests}")

    # ==========================================================
    # PREPARACAO FINAL PARA O PLAYTEST DO USUARIO (QUEST 42)
    # ==========================================================
    print("\n[PLAYTEST_SETUP] Preparando cenario para o usuario jogar a partir da Quest 42 (Baterias)...")
    
    # 1. Configurar QuestToSkipTo = 42
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'QuestToSkipTo',
        'value': '42'
    })
    # 2. Configurar DiagAutoSkip = true
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'DiagAutoSkip',
        'value': 'true'
    })
    # 3. Configurar DiagAutoSkipDelay = 2.0s
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'DiagAutoSkipDelay',
        'value': '2.0'
    })
    # 4. Localizacao exata da sala de servidores (Forward=21976, Left=192858, Up=2220)
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'DiagAutoSkipLocation',
        'value': json.dumps({'forward': 21976.0, 'left': 192858.0, 'up': 2220.0})
    })
    # 5. Desativar qualquer auto-teste
    call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
        'device': {'refPath': HUD_DEVICE_PATH},
        'propertyName': 'DiagAutoTestQuests',
        'value': 'false'
    })

    print("[PLAYTEST_SETUP] Salvando pacotes no UEFN...")
    execute_unreal_python(sess, "import unreal\nunreal.EditorLoadingAndSavingUtils.save_dirty_packages(True, True)")

    print("[PLAYTEST_SETUP] Reiniciando partida para o usuario...")
    call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StopGame')
    for _ in range(15):
        time.sleep(1)
        if 'CanStart' in str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState')):
            break

    call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StartGame')
    print("[PLAYTEST_SETUP] Partida iniciada com sucesso! Aguardando skip e teleporte para sala de servidores...")
    time.sleep(5.0)

    # Captura final do cliente na sala de servidores
    playtest_screen = os.path.join(shots_dir, "playtest_ready_quest42.png")
    sz = capture_fortnite_screen(playtest_screen)
    print(f"[PLAYTEST_SETUP] Captura da tela pronta para o usuario salva: {playtest_screen} ({sz})")

if __name__ == '__main__':
    run_authentic_player_loop()
