Add-Type -AssemblyName System.Net.Http

$script:client = [System.Net.Http.HttpClient]::new()
$script:sessionId = $null

function Connect-UefnMcp {
    if ($script:sessionId) { return $script:sessionId }
    $req = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Post, "http://127.0.0.1:8000/mcp")
    $initPayload = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"antigravity","version":"1.0.0"}}}'
    $req.Content = [System.Net.Http.StringContent]::new($initPayload, [System.Text.Encoding]::UTF8, "application/json")
    $req.Headers.Add("Accept", "application/json")
    $resp = $script:client.SendAsync($req).Result
    if ($resp.StatusCode -ne "OK") {
        throw "Failed to connect to UEFN MCP server: $($resp.StatusCode)"
    }
    if ($resp.Headers.Contains("Mcp-Session-Id")) {
        $script:sessionId = [System.Linq.Enumerable]::FirstOrDefault($resp.Headers.GetValues("Mcp-Session-Id"))
    }
    
    $reqInit = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Post, "http://127.0.0.1:8000/mcp")
    $reqInit.Content = [System.Net.Http.StringContent]::new('{"jsonrpc":"2.0","method":"notifications/initialized"}', [System.Text.Encoding]::UTF8, "application/json")
    $reqInit.Headers.Add("Accept", "application/json")
    if ($script:sessionId) {
        $reqInit.Headers.Add("Mcp-Session-Id", $script:sessionId)
    }
    [void]$script:client.SendAsync($reqInit).Result
    return $script:sessionId
}

function Invoke-UefnTool {
    param (
        [string]$Toolset = "",
        [string]$Tool = "",
        [hashtable]$Arguments = @{}
    )
    $sessId = Connect-UefnMcp
    $req = [System.Net.Http.HttpRequestMessage]::new([System.Net.Http.HttpMethod]::Post, "http://127.0.0.1:8000/mcp")
    if ($sessId) {
        $req.Headers.Add("Mcp-Session-Id", $sessId)
    }
    $req.Headers.Add("Accept", "application/json")
    
    $payloadObj = @{
        jsonrpc = "2.0"
        id = [System.DateTime]::UtcNow.Ticks % 1000000
        method = "tools/call"
        params = @{
            name = "call_tool"
            arguments = @{
                toolset_name = $Toolset
                tool_name = $Tool
                arguments = $Arguments
            }
        }
    }
    $jsonStr = $payloadObj | ConvertTo-Json -Depth 20 -Compress
    $req.Content = [System.Net.Http.StringContent]::new($jsonStr, [System.Text.Encoding]::UTF8, "application/json")
    $resp = $script:client.SendAsync($req).Result
    $body = $resp.Content.ReadAsStringAsync().Result
    $json = $body | ConvertFrom-Json
    if ($json.error) {
        throw "MCP Tool Error: $($json.error.message)"
    }
    if ($json.result.isError) {
        throw "Tool Execution Error: $($json.result.content[0].text)"
    }
    if ($json.result.content -and $json.result.content.Count -gt 0) {
        $rawText = $json.result.content[0].text
        if ($rawText.StartsWith("{") -or $rawText.StartsWith("[")) {
            try {
                return ($rawText | ConvertFrom-Json)
            } catch {
                return $rawText
            }
        }
        return $rawText
    }
    return $json.result
}

Export-ModuleMember -Function Connect-UefnMcp, Invoke-UefnTool
