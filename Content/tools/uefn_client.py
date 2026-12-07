import urllib.request
import json
import sys

MCP_URL = "http://127.0.0.1:8000/mcp"
_session_id = None

def init_mcp():
    global _session_id
    if _session_id:
        return _session_id
    
    init_data = json.dumps({
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
            "protocolVersion": "2024-11-05",
            "capabilities": {},
            "clientInfo": {"name": "antigravity", "version": "1.0.0"}
        }
    }).encode("utf-8")
    
    req = urllib.request.Request(MCP_URL, data=init_data, headers={"Content-Type": "application/json", "Accept": "application/json"})
    with urllib.request.urlopen(req) as resp:
        _session_id = resp.headers.get("Mcp-Session-Id")
        
    init_notify = json.dumps({
        "jsonrpc": "2.0",
        "method": "notifications/initialized"
    }).encode("utf-8")
    req2 = urllib.request.Request(MCP_URL, data=init_notify, headers={"Content-Type": "application/json", "Accept": "application/json", "Mcp-Session-Id": _session_id})
    with urllib.request.urlopen(req2) as resp:
        pass
        
    return _session_id

def call_tool(toolset_name, tool_name, arguments, raw=False):
    sess_id = init_mcp()
    payload = json.dumps({
        "jsonrpc": "2.0",
        "id": 2,
        "method": "tools/call",
        "params": {
            "name": "call_tool",
            "arguments": {
                "toolset_name": toolset_name,
                "tool_name": tool_name,
                "arguments": arguments
            }
        }
    }).encode("utf-8")
    
    req = urllib.request.Request(MCP_URL, data=payload, headers={"Content-Type": "application/json", "Accept": "application/json", "Mcp-Session-Id": sess_id})
    with urllib.request.urlopen(req) as resp:
        res = json.loads(resp.read().decode("utf-8"))
        
    if "error" in res:
        raise RuntimeError(f"MCP RPC Error: {res['error']}")
    result = res.get("result", {})
    if result.get("isError"):
        raise RuntimeError(f"Tool Error: {result.get('content')}")
    
    if raw:
        return result

    # Try parsing text content as JSON if possible
    content = result.get("content", [])
    images = [c for c in content if c.get("type") == "image"]
    if content and content[0].get("type") == "text":
        txt = content[0].get("text")
        try:
            parsed = json.loads(txt)
            if images and isinstance(parsed, dict):
                parsed["_images"] = images
            return parsed
        except Exception:
            return txt
    return result

if __name__ == "__main__":
    print(init_mcp())
