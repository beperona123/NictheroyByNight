$r = & (Join-Path $PSScriptRoot "uefn_mcp.ps1") -Action call -Toolset "VerseToolset.VerseToolset" -Tool "BuildAll" -ArgsJson "{}"
Write-Output $r
