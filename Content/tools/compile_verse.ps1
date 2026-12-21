$mcp = Join-Path $PSScriptRoot "uefn_mcp.ps1"
$subsystem = "SolarisEditor.VerseSourceEditorSubsystem"

# Com o editor ocupado a chamada volta "Not run" sem efeito; espera e tenta de novo por até 30 min
$deadline = (Get-Date).AddMinutes(30)
do {
    $build = & $mcp -Action call -Toolset $subsystem -Tool "BuildAll" -ArgsJson "{}" | Out-String
    $busy = $build -match "Not run"
    if ($busy) { Start-Sleep -Seconds 10 }
} while ($busy -and (Get-Date) -lt $deadline)
Write-Output $build
& $mcp -Action call -Toolset $subsystem -Tool "GetLastBuildDiagnostics" -ArgsJson "{}" | Write-Output
