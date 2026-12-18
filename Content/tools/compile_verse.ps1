$mcp = Join-Path $PSScriptRoot "uefn_mcp.ps1"
$subsystem = "SolarisEditor.VerseSourceEditorSubsystem"

& $mcp -Action call -Toolset $subsystem -Tool "BuildAll" -ArgsJson "{}" | Write-Output
& $mcp -Action call -Toolset $subsystem -Tool "GetLastBuildDiagnostics" -ArgsJson "{}" | Write-Output
