"""Run configured NPC route probes, archive current-run evidence, restore test flags.

config.settings (DiagRoutePoints with capsule centers, DiagNavigationRoutes...) is applied to each
device's Verse Script sub-object, read back, saved to the level and pushed to the session before the match.
This runner never treats missing output, emergency recovery, or a timeout as success.
Usage: python tools/run_npc_navigation_tests.py --config _Local/nav_triage/run.json
"""
import argparse
import json
import re
import math
import time
from pathlib import Path
from uefn_client import call_tool

SESSION = "ValkyrieFortniteToolset.SessionToolset"
OBJECT = "EditorToolset.ObjectToolset"
LEVEL = "EditorToolset.LevelToolset"


def value(toolset, tool, **args):
    # "Not run" = editor ocupado (validação do save, cook); a chamada não teve efeito e pode ser repetida
    deadline = time.monotonic() + 1800
    while True:
        result = call_tool(toolset, tool, args)
        if not (isinstance(result, str) and result.startswith("Not run")) or time.monotonic() > deadline:
            return result.get("returnValue", result) if isinstance(result, dict) else result
        time.sleep(5)


def script_path(device_path):
    # As propriedades @editable de um device Verse ficam no sub-objeto Script
    props = json.loads(value(OBJECT, "GetProperties", instance={"refPath": device_path}, properties=["Script"]))
    return props["Script"]["refPath"]


def set_script_props(device_path, props):
    value(OBJECT, "SetProperties", instance={"refPath": script_path(device_path)}, values=json.dumps(props))


def get_script_prop(device_path, name):
    return json.loads(value(OBJECT, "GetProperties", instance={"refPath": script_path(device_path)}, properties=[name]))[name]


def normalize(item):
    if isinstance(item, dict):
        return {k.lower(): normalize(v) for k, v in item.items()}
    if isinstance(item, list):
        return [normalize(v) for v in item]
    return item


def same(a, b):
    if isinstance(a, dict) and isinstance(b, dict):
        return a.keys() == b.keys() and all(same(a[k], b[k]) for k in a)
    if isinstance(a, list) and isinstance(b, list):
        return len(a) == len(b) and all(same(x, y) for x, y in zip(a, b))
    if isinstance(a, (int, float)) and isinstance(b, (int, float)) and not isinstance(a, bool):
        return abs(a - b) <= 0.01 * max(1.0, abs(b))
    return a == b


def configure_verified(settings):
    """Readback after every write: the session must see exactly the configured route."""
    for path, properties in settings.items():
        for name, desired in properties.items():
            for attempt in range(3):
                set_script_props(path, {name: desired})
                if same(normalize(get_script_prop(path, name)), normalize(desired)):
                    break
            else:
                raise RuntimeError(f"Setting readback mismatch: {path} {name}")
            print(f"VERIFIED {name} on {path}", flush=True)
    value(LEVEL, "SaveCurrentLevel")


def ensure_session():
    status = value(SESSION, "GetSessionStatus")
    if status == "Connected":
        value(SESSION, "PushChanges")
        return
    value(SESSION, "StartSession")
    deadline = time.monotonic() + 3600
    while value(SESSION, "GetSessionStatus") != "Connected":
        if time.monotonic() >= deadline:
            raise RuntimeError("Session did not connect")
        time.sleep(5)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", required=True)
    parser.add_argument("--timeout", type=float, default=240)
    parser.add_argument("--configure-only", action="store_true", help="Apply config.settings and verify every value; does not start a match")
    parser.add_argument("--observe-chase", action="store_true", help="Observe real chase telemetry for --timeout seconds instead of route END markers")
    parser.add_argument("--use-running-match", action="store_true", help="Attach after content push using config.cursor/runId captured before the push")
    args = parser.parse_args()
    config = json.loads(Path(args.config).read_text(encoding="utf-8"))
    if args.configure_only:
        configure_verified(config["settings"])
        return 0
    if not args.use_running_match:
        if config.get("settings"):
            configure_verified(config["settings"])
        ensure_session()
    output = Path(config["output"])
    output.mkdir(parents=True, exist_ok=True)
    expected = set(config["expected"])
    finished, entries, errors, samples = {}, [], [], []
    if not args.use_running_match and value(SESSION, "GetGameState") == "Running":
        value(SESSION, "StopGame")
    ready_deadline = time.monotonic() + 60
    while not args.use_running_match and value(SESSION, "GetGameState") != "CanStart":
        if time.monotonic() >= ready_deadline:
            raise RuntimeError("Match did not become startable")
        time.sleep(2)
    # Drena toda página retida ANTES de iniciar esta rodada
    cursor, run_id = config.get("cursor", 0), config.get("runId", "")
    while not args.use_running_match:
        page = value(SESSION, "GetVerseOutput", cursor=cursor, runId=run_id, maxResults=1000)
        cursor, run_id = page["nextCursor"], page["runId"]
        if not page["bHasMore"]:
            break
    try:
        outcome = "Completed" if args.use_running_match and value(SESSION, "GetGameState") == "Running" else value(SESSION, "StartGame")
        if outcome == "Failed":
            raise RuntimeError("StartGame failed")
        deadline = time.monotonic() + args.timeout
        while time.monotonic() < deadline:
            page = value(SESSION, "GetVerseOutput", cursor=cursor, runId=run_id, maxResults=1000)
            cursor, run_id = page["nextCursor"], page["runId"]
            if page.get("bEntriesDropped") or page.get("bCursorReset"):
                errors.append("Telemetry gap or editor restart")
            for entry in page["entries"]:
                message = entry["message"]
                if "[NPC_TEST]" in message or entry["severity"] == "Error" or (args.observe_chase and "Chase]" in message):
                    entries.append(entry)
                    print(message, flush=True)
                sample = re.search(r"NAV resumo: NPC=\(([^)]+)\) alvo=\(([^)]+)\)", message)
                if sample:
                    samples.append(tuple(tuple(float(v) for v in group.split(",")) for group in sample.groups()))
                match = re.search(r"\[NPC_TEST\] END npc=(.*?) failures=(\d+)", message)
                if match:
                    finished[match[1]] = int(match[2])
                if "[NPC_TEST] SETUP_FAIL" in message or entry["severity"] == "Error":
                    errors.append(message)
            if not args.observe_chase and expected <= finished.keys():
                break
            time.sleep(2)
    except Exception as exc:
        errors.append(str(exc))
    finally:
        def cleanup_call(toolset, tool, **kwargs):
            try:
                value(toolset, tool, **kwargs)
            except Exception as exc:
                errors.append(f"Cleanup {tool}: {exc}")
        cleanup_call(SESSION, "StopGame")
        # Tenta todo reset mesmo se um falhar; salva/envia o estado restaurado do editor antes da entrega
        def cleanup_props(device_path, names):
            try:
                set_script_props(device_path, {name: False for name in names})
            except Exception as exc:
                errors.append(f"Cleanup {device_path}: {exc}")
        for device_path in config["devices"]:
            cleanup_props(device_path, ["DiagNavigationRoutes"])
        cleanup_props(config["hud"], ["DiagAutoTestQuests", "DiagAutoSkip"])
        for device_path, names in config.get("cleanup", {}).items():
            cleanup_props(device_path, names)
        cleanup_call(LEVEL, "SaveCurrentLevel")
        (output / "entries.json").write_text(json.dumps(entries, ensure_ascii=False, indent=2), encoding="utf-8")
        report = {"finished": finished, "missing": sorted(expected - finished.keys()), "errors": errors}
        report["passed"] = not report["missing"] and not errors and all(v == 0 for v in finished.values())
        if args.observe_chase:
            def span(index):
                if not samples:
                    return 0.0
                return math.dist(tuple(min(s[index][axis] for s in samples) for axis in range(3)),
                                 tuple(max(s[index][axis] for s in samples) for axis in range(3)))
            recoveries = sum("RECOVERY" in e["message"] or "CAIU" in e["message"] for e in entries)
            nav_failures = sum(bool(re.search(r"NAV resultado.*(Blocked|Unreachable|PartiallyReached)", e["message"])) for e in entries)
            captures = sum("CAPTURA dist" in e["message"] for e in entries)
            report = {"samples": len(samples), "npc_span_cm": span(0), "target_span_cm": span(1),
                      "recoveries": recoveries, "navigation_failures": nav_failures, "captures": captures, "errors": errors,
                      "route_probes": finished, "missing_route_probes": sorted(expected - finished.keys()),
                      "passed": len(samples) >= 10 and span(0) >= 200 and span(1) >= 200 and recoveries == 0 and nav_failures == 0 and not errors
                      and expected <= finished.keys() and all(v == 0 for v in finished.values())}
        (output / "report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
        print(json.dumps(report), flush=True)
    return 0 if report["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
