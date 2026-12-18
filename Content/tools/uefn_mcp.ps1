param (
    [string]$Action = "call",
    [string]$Toolset = "",
    [string]$Tool = "",
    [string]$ArgsJson = "{}",
    [string]$ArgsFile = ""
)

Add-Type -AssemblyName System.Net.Http

$client = [System.Net.Http.HttpClient]::new()

function Send-Mcp($payloadStr, $sessId = $null) {
    $req = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Post, "http://127.0.0.1:8000/mcp")
    $req.Content = [System.Net.Http.StringContent]::new($payloadStr, [System.Text.Encoding]::UTF8, "application/json")
    $req.Headers.Add("Accept", "application/json")
    if ($sessId) {
        $req.Headers.Add("Mcp-Session-Id", $sessId)
    }
    $resp = $client.SendAsync($req).Result
    $body = $resp.Content.ReadAsStringAsync().Result
    $retSess = $null
    if ($resp.Headers.Contains("Mcp-Session-Id")) {
        $retSess = [System.Linq.Enumerable]::FirstOrDefault($resp.Headers.GetValues("Mcp-Session-Id"))
    }
    return @{ StatusCode = $resp.StatusCode; Body = $body; SessionId = $retSess }
}

try {
    # 1. Initialize
    $r1 = Send-Mcp '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"antigravity","version":"1.0.0"}}}'
    if ($r1.StatusCode -ne "OK") {
        Write-Error "Failed to connect to UEFN MCP server: $($r1.StatusCode)"
        exit 1
    }
    $sessionId = $r1.SessionId

    # 2. Initialized
    [void](Send-Mcp '{"jsonrpc":"2.0","method":"notifications/initialized"}' $sessionId)

    if ($Action -eq "list") {
        $payload = '{"jsonrpc":"2.0","id":2,"method":"tools/list"}'
        $res = Send-Mcp $payload $sessionId
        Write-Output $res.Body
    } elseif ($Action -eq "toolsets") {
        $payload = '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"list_toolsets","arguments":{}}}'
        $res = Send-Mcp $payload $sessionId
        Write-Output $res.Body
    } elseif ($Action -eq "describe") {
        $payload = @{
            jsonrpc = "2.0"
            id = 2
            method = "tools/call"
            params = @{
                name = "describe_toolsets"
                arguments = @{ toolset_names = @($Toolset) }
            }
        } | ConvertTo-Json -Depth 5
        $res = Send-Mcp $payload $sessionId
        Write-Output $res.Body
    } elseif ($Action -eq "call") {
        if ($ArgsFile -and (Test-Path $ArgsFile)) {
            $ArgsJson = Get-Content -Path $ArgsFile -Raw
        }
        $argsObj = $ArgsJson | ConvertFrom-Json
        $payloadObj = @{
            jsonrpc = "2.0"
            id = 2
            method = "tools/call"
            params = @{
                name = "call_tool"
                arguments = @{
                    toolset_name = $Toolset
                    tool_name = $Tool
                    arguments = $argsObj
                }
            }
        }
        $payload = $payloadObj | ConvertTo-Json -Depth 20
        $res = Send-Mcp $payload $sessionId
        Write-Output $res.Body
    }
} catch {
    Write-Error "MCP execution error: $_"
}
