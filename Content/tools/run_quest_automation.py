"""
Orquestrador de Testes Automatizados End-to-End de Quests (Nictheroy By Night).

Executa a validação de todas as missões (M00 a M53) diretamente no cliente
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
sys.stdout.reconfigure(encoding='utf-8')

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

def call_mcp(session_id, toolset, tool, args=None, timeout=30, mcp_url='http://127.0.0.1:8000/mcp', busy_wait=1800):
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
                    'arguments': args or {}
                }
            }
        }).encode('utf-8'),
        headers={'Content-Type': 'application/json', 'Mcp-Session-Id': session_id}
    )
    deadline = time.time() + busy_wait
    while True:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            res = json.loads(resp.read().decode('utf-8'))
        # Enquanto o editor roda uma tarefa lenta (validação do save, cook) a chamada volta "Not run" sem efeito
        content = res.get('result', {}).get('content', [{}])
        if not (content and str(content[0].get('text', '')).startswith('Not run')) or time.time() > deadline:
            return res
        time.sleep(5)

def capture_fortnite_screen(out_path):
    h_default_desk = user32.OpenDesktopW("default", 0, False, 0x01FF)
    if h_default_desk:
        user32.SetThreadDesktop(h_default_desk)
    
    hwnd = user32.FindWindowW(None, "Fortnite  ")
    if hwnd:
        # O Windows só entrega o foco a outro processo logo depois de uma tecla; um ALT solto basta
        user32.keybd_event(0x12, 0, 0, 0)
        user32.keybd_event(0x12, 0, 2, 0)
        user32.SetForegroundWindow(hwnd)
        time.sleep(0.15)
    
    img = ImageGrab.grab(bbox=(0, 0, 1920, 1080), all_screens=True)
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path)
    return img.size

QUEST_TITLES = [
    "M00_Find_something_to_Light_the_Way",
    "M01_Look_outside_for_a_clue_of_where_you",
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
    "M18_Search_the_beach_for_something_to_cut_the",
    "M19_Find_the_cabin_key",
    "M20_Unlock_the_cabin",
    "M21_Search_the_cabin",
    "M22_Cut_the_chain",
    "M23_Find_Help",
    "M24_Run",
    "M25_Find_a_way_to_the_first_floor_of",
    "M26_Search_For_Fuses",
    "M27_Insert_Fuses_in_the_Fusebox",
    "M28_Go_to_the_Security_Terminal",
    "M29_Log_Into_the_Security_Terminal",
    "M30_Examine_the_Painting_in_the_Study",
    "M31_Pick_Up_the_Cursed_Artifact",
    "M32_Place_the_Cursed_Artifact",
    "M33_Head_to_the_Rooftop_Terrace",
    "M34_Search_for_a_recipe_to_create_a_substance",
    "M35_Gather_roses_in_the_party_room",
    "M36_Pick_up_a_Phoenix_Feather_in_the_bird",
    "M37_Acquire_the_Vital_Essence_from_inside_the_Safe",
    "M38_Craft_the_Elixir_at_the_Bar",
    "M39_Pour_the_Elixir_on_the_Vines",
    "M40_Zipline_to_the_Other_Building",
    "M41_Find_a_way_to_unlock_the_door_to",
    "M42_Break_through_the_wall_and_go_down_to",
    "M43_Check_the_servers_to_unlock_the_door_and",
    "M44_Find_the_backup_batteries",
    "M45_Sync_the_radio_transmitter",
    "M46_Head_to_the_MAC",
    "M47_Get_Upstairs_to_the_Gallery",
    "M48_Find_the_key_to_the_iron_gate",
    "M49_Unlock_the_iron_gate",
    "M50_Search_the_upper_floor",
    "M51_Free_your_dad",
    "M52_Read_Nocturnes_grimoire_on_the_altar",
    "M53_Turn_the_crosses_to_face_the_five_souls"
]


HUD_DEVICE_PATH = '/Projeto_NictheroyByNight/Projeto_NictheroyByNight.Projeto_NictheroyByNight:PersistentLevel.VerseDevice_C_UAID_A0AD9FB7045C81D802_1664787313'


def set_hud_props(sess, props):
    # Propriedades @editable do Verse ficam no sub-objeto do device; o save é necessário para a sessão enxergar o valor
    ok = call_mcp(sess, 'EditorToolset.ObjectToolset', 'SetProperties', {
        'instance': {'refPath': HUD_DEVICE_PATH + '.quest_hud_device_0'},
        'values': json.dumps(props),
    })
    print(f"[QUEST_TEST] SetProperties {props}: {ok['result']['content'][0]['text'] if isinstance(ok, dict) and 'result' in ok else ok}")
    call_mcp(sess, 'EditorToolset.LevelToolset', 'SaveCurrentLevel', timeout=300)


def run_quest_test_suite(shots_dir=None, start_quest=0, end_quest=53, step_delay=2.5, intro_delay=45.0):
    if shots_dir is None:
        shots_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "_Local", "screenshots")
    os.makedirs(shots_dir, exist_ok=True)
    
    sess = get_mcp_client()
    print(f"[QUEST_TEST] Conectado ao MCP: Session={sess}")

    try:
        print(f"[QUEST_TEST] Configurando Verse_Sys_QuestHUDManager: Start={start_quest}, End={end_quest}, IntroDelay={intro_delay}s, StepDelay={step_delay}s...")
        set_hud_props(sess, {
            'DiagAutoSkip': False,
            'DiagAutoTestQuests': True,
            'DiagAutoTestDelay': float(intro_delay),
            'DiagAutoTestStepDelay': float(step_delay),
            'DiagAutoTestStartQuest': int(start_quest),
            'DiagAutoTestEndQuest': int(end_quest),
        })

        status = str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetSessionStatus'))
        if 'Connected' in status and 'Disconnected' not in status:
            print("[QUEST_TEST] Sessão ativa: enviando alterações ao servidor...")
            call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'PushChanges', timeout=300)
        else:
            print("[QUEST_TEST] Iniciando sessão play-in-client...")
            try:
                started = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StartSession', timeout=300)
                if 'Failed' in str(started):
                    raise RuntimeError(f"StartSession falhou: {started}")
            except OSError as ex:
                # StartSession pode bloquear além do timeout HTTP enquanto a sessão sobe; o polling abaixo decide
                print(f"[QUEST_TEST] StartSession ainda rodando ({ex}); acompanhando o status...")
            # O primeiro envio depois de mudar o level faz cook de conteúdo (UpdatingContent) e pode levar dezenas de minutos
            wait_start = time.time()
            last_print = 0
            while time.time() - wait_start < 3600:
                time.sleep(5)
                try:
                    status = str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetSessionStatus'))
                except OSError as ex:
                    status = str(ex)
                if 'Connected' in status and 'Disconnected' not in status:
                    break
                if time.time() - last_print > 60:
                    last_print = time.time()
                    print(f"[QUEST_TEST] [{int(time.time() - wait_start)}s] Sessão: {status[:120]}")
            else:
                raise RuntimeError(f"Sessão não conectou: {status}")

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

        # O PushChanges pode iniciar uma partida sozinho; ela é parada para o teste começar do zero
        for attempt in range(3):
            state = str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState'))
            if 'CanStart' not in state:
                print(f"[QUEST_TEST] Parando partida em andamento ({state[-80:]})...")
                call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StopGame')
                for _ in range(30):
                    time.sleep(1)
                    if 'CanStart' in str(call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetGameState')):
                        break
            print("[QUEST_TEST] Iniciando partida limpa...")
            start_res = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StartGame')
            print(f"[QUEST_TEST] StartGame: {start_res}")
            if 'Completed' in str(start_res):
                break
            time.sleep(5)
        else:
            raise RuntimeError("StartGame não iniciou a partida")

        cursor = drain_cursor
        start_time = time.time()
        completed_steps = set()
        runtime_errors = []
        hud_mismatches = []
        finished = False
        started = False
        run_timeout = intro_delay + (end_quest - start_quest + 1) * (step_delay + 8.0) + 180.0
        # O [TEST_RUNNER] [INIT] sai assim que o jogador entra; sem ele o teste não começou e não adianta esperar o resto
        start_deadline = 180.0

        print(f"[QUEST_TEST] Aguardando término das cinemáticas de intro (~{intro_delay}s)...")
        while time.time() - start_time < run_timeout:
            time.sleep(1.0)
            if not started and time.time() - start_time > start_deadline:
                print(f"[QUEST_TEST] [ABORT] Nenhum [TEST_RUNNER] em {int(start_deadline)}s: o teste não começou no servidor")
                break
            try:
                out = call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'GetVerseOutput', {'cursor': cursor, 'maxResults': 100})
                txt = json.loads(out['result']['content'][0]['text'])
                ret = txt.get('returnValue', {})
                cursor = ret.get('nextCursor', cursor)
                entries = ret.get('entries', [])
                
                for e in entries:
                    msg = e.get('message', '')
                    
                    if '[TEST_RUNNER]' in msg or '[QUEST_LOG]' in msg:
                        started = started or '[TEST_RUNNER]' in msg
                        elapsed = int(time.time() - start_time)
                        print(f"[{elapsed:03d}s] {msg}")
                    elif e.get('severity') == 'Error' or re.search(r'runtime error', msg, re.I):
                        # TeleportTo que falha e tenta outra altura sai como Warning e não conta
                        runtime_errors.append(msg)
                        print(f"[QUEST_TEST] [VERSE_ERROR] {msg[:300]}")

                    if '[TEST_RUNNER] [STEP_READY_CAPTURE]' in msg:
                        m_step = re.search(r'Quest=(\d+)', msg)
                        m_bat1 = '44_BATTERY_1' in msg
                        m_bat2 = '44_BATTERY_2' in msg
                        
                        if m_bat1:
                            shot_name = f"{QUEST_TITLES[44]}_1_of_2.png"
                            shot_path = os.path.join(shots_dir, shot_name)
                            sz = capture_fortnite_screen(shot_path)
                            print(f"  >>> [CAPTURE] M44 Bateria 1/2 salva: {shot_name} ({sz})")
                        elif m_bat2:
                            shot_name = f"{QUEST_TITLES[44]}_2_of_2.png"
                            shot_path = os.path.join(shots_dir, shot_name)
                            sz = capture_fortnite_screen(shot_path)
                            print(f"  >>> [CAPTURE] M44 Bateria 2/2 salva: {shot_name} ({sz})")
                        elif m_step:
                            step_idx = int(m_step.group(1))
                            title_slug = QUEST_TITLES[step_idx] if step_idx < len(QUEST_TITLES) else f"M{step_idx:02d}_Quest"
                            shot_name = f"{title_slug}.png"
                            shot_path = os.path.join(shots_dir, shot_name)
                            sz = capture_fortnite_screen(shot_path)
                            completed_steps.add(step_idx)
                            # O HUD tem que estar na quest do passo: prova que a conclusão anterior avançou a cadeia
                            m_cur = re.search(r'CurrentQuest=(-?\d+)', msg)
                            if m_cur and int(m_cur.group(1)) != step_idx:
                                hud_mismatches.append((step_idx, int(m_cur.group(1))))
                                print(f"  !!! [HUD] passo {step_idx} com HUD na quest {m_cur.group(1)}")
                            print(f"  >>> [CAPTURE] Passo {step_idx:02d} salvo: {shot_name} ({sz})")

                    if '[TEST_RUNNER] [FINISHED]' in msg:
                        finished = True
                        break
                    if '[TEST_RUNNER] [ABORT]' in msg:
                        break
                else:
                    continue
                break
            except Exception as ex:
                print(f"[QUEST_TEST] Erro de polling: {ex}")

        expected = set(range(start_quest, end_quest + 1))
        missing = sorted(expected - completed_steps)
        ok = finished and not missing and not runtime_errors and not hud_mismatches
        print(f"[QUEST_TEST] [RESULT] {'PASS' if ok else 'FAIL'} | passos {len(completed_steps)}/{len(expected)} | "
              f"FINISHED={finished} | faltando={missing} | HUD fora de ordem={hud_mismatches} | erros Verse={len(runtime_errors)}")
        return ok

    finally:
        print("[QUEST_TEST] [CLEANUP] Restaurando estado de produção: DiagAutoTestQuests=false, DiagAutoSkip=false...")
        try:
            set_hud_props(sess, {'DiagAutoTestQuests': False, 'DiagAutoSkip': False})
            call_mcp(sess, 'ValkyrieFortniteToolset.SessionToolset', 'StopSession')
        except Exception as ex:
            print(f"[QUEST_TEST] [CLEANUP] FALHA ao restaurar (verifique o mapa manualmente): {ex}")

if __name__ == '__main__':
    sys.exit(0 if run_quest_test_suite() else 1)
