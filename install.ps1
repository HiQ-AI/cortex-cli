$ErrorActionPreference = 'Stop'
$bin = Join-Path $HOME '.local\bin'
New-Item -ItemType Directory -Force -Path $bin | Out-Null
$url = if ($env:CORTEX_MANIFEST_URL) { $env:CORTEX_MANIFEST_URL } else { 'https://download.hiq.earth/assistant/manifest.json' }
Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile "$bin\cortex-manifest.json"
$script = Invoke-RestMethod https://download.hiq.earth/assistant/cortex.ps1
[IO.File]::WriteAllText("$bin\cortex.ps1", $script, [Text.UTF8Encoding]::new($true))
$env:Path = "$bin;$env:Path"
Write-Output "Installed $bin\cortex.ps1. Add $bin to PATH."
