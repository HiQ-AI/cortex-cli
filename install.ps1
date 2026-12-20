$ErrorActionPreference = 'Stop'
$bin = Join-Path $HOME '.local\bin'
New-Item -ItemType Directory -Force -Path $bin | Out-Null
$url = if ($env:CORTEX_MANIFEST_URL) { $env:CORTEX_MANIFEST_URL } else { 'https://download.hiq.earth/assistant/manifest.json' }
$skillUrl = if ($env:CORTEX_SKILL_URL) { $env:CORTEX_SKILL_URL } else { 'https://download.hiq.earth/assistant/cortex-skill.md' }
$skillDir = Join-Path $bin 'skills\cortex'
New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
$tmp = Join-Path $skillDir ([IO.Path]::GetRandomFileName())
try {
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 30 -Uri $skillUrl -OutFile $tmp
    if (!(Get-Item -LiteralPath $tmp).Length) { throw 'Empty Cortex skill download' }
    Move-Item -LiteralPath $tmp -Destination "$skillDir\SKILL.md" -Force
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
}
Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile "$bin\cortex-manifest.json"
$script = Invoke-RestMethod https://download.hiq.earth/assistant/cortex.ps1
[IO.File]::WriteAllText("$bin\cortex.ps1", $script, [Text.UTF8Encoding]::new($true))
& "$bin\cortex.ps1" skill install
$env:Path = "$bin;$env:Path"
Write-Output "Installed $bin\cortex.ps1. Add $bin to PATH."
