"""
Orquestrador de Testes Automatizados End-to-End de Quests (Nictheroy By Night).

Executa a validação de todas as missões (M00 a M51) diretamente no cliente
nativo do Fortnite (1920x1080), monitorando os eventos do Verse via MCP e
capturando o HUD da quest no canto superior esquerdo para cada etapa.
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

def get_mcp_client(mcp_url='http://127.0.0.1:8000/mcp'):
    init_req = urllib.request.Request(
        mcp_url,
        data=json.dumps({
            'jsonrpc': '2.0',
            'id': 1,
            'method': 'initialize',
            'params': {
                'protocolVersion': '2024-11-05',
                'capabilities': {},
                'clientInfo': {'name': 'quest_automation', 'version': '1.0'}
            }
        }).encode('utf-8'),
        headers={'Content-Type': 'application/json', 'Accept': 'application/json, text/event-stream'}
    )
    with urllib.request.urlopen(init_req, timeout=10) as resp:
        return resp.headers.get('Mcp-Session-Id')

def call_mcp(session_id, toolset, tool, args={}, timeout=30, mcp_url='http://127.0.0.1:8000/mcp'):
    req = urllib.request.Request(
        mcp_url,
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

QUEST_TITLES = [
    "M00_Find_something_to_Light_the_Way",
    "M01_Look_outside_for_a_clue_of_where_you_are",
    "M02_Open_the_garage_door",
    "M03_Find_fuel_the_generator_needs_it",
    "M04_The_canister_is_empty_Search_the_abandoned_cars",
    "M05_This_cars_tank_has_gas_Place_the_canister",
    "M06_Extract_fuel_through_the_siphon",
    "M07_Transfer_fuel_to_the_generator",
    "M08_Power_up_the_generator",
    "M09_Open_the_garage_door",
    "M10_Find_something_to_open_the_door",
    "M11_Use_hidraulic_jack",
    "M12_Grab_the_key",
    "M13_Investigate_the_boat",
    "M14_Find_a_way_to_the_containers_area",
    "M15_Gather_planks_and_tools",
    "M16_Repair_the_boat",
    "M17_Find_a_way_off_this_beach",
    "M18_Search_the_beach_for_something_to_cut_chain",
    "M19_Find_the_cabin_key",
    "M20_Unlock_the_cabin",
    "M21_Search_the_cabin",
    "M22_Cut_the_chain",
    "M23_Find_Help",
    "M24_Run",
    "M25_Find_a_way_to_the_first_floor",
    "M26_Search_For_Fuses",
    "M27_Insert_Fuses_in_the_Fusebox",
    "M28_Go_to_the_Security_Terminal",
    "M29_Log_Into_the_Security_Terminal",
    "M30_Examine_the_Painting_in_the_Study",
    "M31_Pick_Up_the_Cursed_Artifact",
    "M32_Place_the_Cursed_Artifact",
    "M33_Head_to_the_Rooftop_Terrace",
    "M34_Find_a_way_to_clear_the_vines",
    "M35_Gather_the_elixir_ingredients",
    "M36_Craft_the_Elixir_at_the_Bar",
    "M37_Pour_the_Elixir_on_the_Vines",
    "M38_Zipline_to_the_Other_Building",
    "M39_Find_a_way_to_unlock_the_door_lower_floor",
    "M40_Break_through_the_wall_go_down",
    "M41_Check_the_servers_to_unlock_door",
    "M42_Find_the_backup_batteries",
    "M43_Sync_the_radio_transmitter",
    "M44_Head_to_the_MAC",
    "M45_Get_Upstairs_to_the_Gallery",
    "M46_Find_the_key_to_the_iron_gate",
    "M47_Unlock_the_iron_gate",
    "M48_Search_the_upper_floor",
    "M49_Free_your_parents",
    "M50_Read_Nocturnes_grimoire_on_altar",
    "M51_Turn_the_crosses_to_face_five_souls"
]

HUD_DEVICE_PATH = '/Projeto_NictheroyByNight/Projeto_NictheroyByNight.Projeto_NictheroyByNight:PersistentLevel.VerseDevice_C_UAID_A0AD9FB7045C81D802_1664787313'

def run_quest_test_suite(shots_dir=None, start_quest=0, end_quest=51, step_delay=2.5, intro_delay=45.0):
    if shots_dir is None:
        shots_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "_Local", "screenshots")
    os.makedirs(shots_dir, exist_ok=True)
    
    sess = get_mcp_client()
    print(f"[QUEST_TEST] Conectado ao MCP: Session={sess}")

    try:
        print(f"[QUEST_TEST] Configurando Verse_Sys_QuestHUDManager: Start={start_quest}, End={end_quest}, IntroDelay={intro_delay}s, StepDelay={step_delay}s...")
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoSkip',
            'value': 'false'
        })
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoTestQuests',
            'value': 'true'
        })
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoTestDelay',
            'value': str(intro_delay)
        })
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoTestStepDelay',
            'value': str(step_delay)
        })
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoTestStartQuest',
            'value': str(start_quest)
        })
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoTestEndQuest',
            'value': str(end_quest)
        })

        print("[QUEST_TEST] Salvando pacotes sujos...")
        call_mcp(sess, 'editor_toolset.toolsets.python_scripting.PythonScriptingTools', 'execute_python', {
            'script': {'content': 'import unreal\nunreal.EditorLoadingAndSavingUtils.save_dirty_packages(True, True)', 'language': 'Python'}
        })

        # Drena o buffer de log existente para garantir leitura apenas de novos eventos
        print("[QUEST_TEST] Drenando logs antigos do Verse...")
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
        print(f"[QUEST_TEST] Cursor posicionado no fim atual: {drain_cursor}")

        # Reinicia a partida
        state = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState')
        if 'Running' in str(state):
            print("[QUEST_TEST] Parando partida em andamento...")
            call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StopGame')
            for _ in range(15):
                time.sleep(1)
                st = str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState'))
                if 'CanStart' in st:
                    break

        print("[QUEST_TEST] Iniciando partida limpa...")
        start_res = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StartGame')
        print(f"[QUEST_TEST] StartGame: {start_res}")

        cursor = drain_cursor
        start_time = time.time()
        completed_steps = set()

        print(f"[QUEST_TEST] Aguardando término das cinemáticas de intro (~{intro_delay}s)...")
        while time.time() - start_time < 420:
            time.sleep(1.0)
            try:
                out = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetVerseOutput', {'cursor': cursor, 'maxResults': 100})
                txt = json.loads(out['result']['content'][0]['text'])
                ret = txt.get('returnValue', {})
                cursor = ret.get('nextCursor', cursor)
                entries = ret.get('entries', [])
                
                for e in entries:
                    msg = e.get('message', '')
                    
                    if '[TEST_RUNNER]' in msg or '[QUEST_LOG]' in msg:
                        elapsed = int(time.time() - start_time)
                        print(f"[{elapsed:03d}s] {msg}")

                    if '[TEST_RUNNER] [STEP_READY_CAPTURE]' in msg:
                        m_step = re.search(r'Quest=(\d+)', msg)
                        m_bat1 = '42_BATTERY_1' in msg
                        m_bat2 = '42_BATTERY_2' in msg
                        
                        if m_bat1:
                            shot_name = "M42_Find_the_backup_batteries_1_of_2.png"
                            shot_path = os.path.join(shots_dir, shot_name)
                            sz = capture_fortnite_screen(shot_path)
                            print(f"  >>> [CAPTURE] M42 Bateria 1/2 salva: {shot_name} ({sz})")
                        elif m_bat2:
                            shot_name = "M42_Find_the_backup_batteries_2_of_2.png"
                            shot_path = os.path.join(shots_dir, shot_name)
                            sz = capture_fortnite_screen(shot_path)
                            print(f"  >>> [CAPTURE] M42 Bateria 2/2 salva: {shot_name} ({sz})")
                        elif m_step:
                            step_idx = int(m_step.group(1))
                            title_slug = QUEST_TITLES[step_idx] if step_idx < len(QUEST_TITLES) else f"M{step_idx:02d}_Quest"
                            shot_name = f"{title_slug}.png"
                            shot_path = os.path.join(shots_dir, shot_name)
                            sz = capture_fortnite_screen(shot_path)
                            completed_steps.add(step_idx)
                            print(f"  >>> [CAPTURE] Passo {step_idx:02d} salvo: {shot_name} ({sz})")

                    if '[TEST_RUNNER] [FINISHED]' in msg:
                        print(f"[QUEST_TEST] Sucesso! Total de passos validados: {len(completed_steps)}")
                        break
                else:
                    continue
                break
            except Exception as ex:
                print(f"[QUEST_TEST] Erro de polling: {ex}")

    finally:
        print("[QUEST_TEST] [CLEANUP] Restaurando estado de produção: DiagAutoTestQuests=false, DiagAutoSkip=false...")
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoTestQuests',
            'value': 'false'
        })
        call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'SetDeviceProperty', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyName': 'DiagAutoSkip',
            'value': 'false'
        })
        call_mcp(sess, 'editor_toolset.toolsets.python_scripting.PythonScriptingTools', 'execute_python', {
            'script': {'content': 'import unreal\nunreal.EditorLoadingAndSavingUtils.save_dirty_packages(True, True)', 'language': 'Python'}
        })
        verified = call_mcp(sess, 'ValkyrieFortniteToolset.DeviceToolset', 'GetDeviceProperties', {
            'device': {'refPath': HUD_DEVICE_PATH},
            'propertyNames': ['DiagAutoTestQuests', 'DiagAutoSkip']
        })
        print(f"[QUEST_TEST] Estado verificado após limpeza: {verified}")

if __name__ == '__main__':
    run_quest_test_suite()
