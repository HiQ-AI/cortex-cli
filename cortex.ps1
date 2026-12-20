$ErrorActionPreference = 'Stop'
$action = $args[0]
if ($action -eq 'version') {
    if ($env:VERSION) { $env:VERSION } else { '1.0.1' }
    return
}
if ($action -eq 'skill') {
    if ($args[1] -ne 'install' -or $args.Count -gt 3) { throw 'Usage: cortex skill install [directory]' }
    $config = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
    $dir = if ($args[2]) { $args[2] } else { Join-Path $config 'skills/cortex' }
    $dest = Join-Path $dir 'SKILL.md'
    if ((Test-Path -LiteralPath $dest) -and (Get-Item -LiteralPath $dest).Length) { "Kept $dest"; return }
    $src = Join-Path $PSScriptRoot 'skills/cortex/SKILL.md'
    if (!(Test-Path -LiteralPath $src)) { $src = Join-Path $PSScriptRoot 'cortex-skill.md' }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    Copy-Item -LiteralPath $src -Destination $dest
    "Installed $dest"
    return
}
$path = if ($env:CORTEX_MANIFEST) { $env:CORTEX_MANIFEST } else { Join-Path $PSScriptRoot 'cortex-manifest.json' }
if (!$env:CORTEX_MANIFEST -and !(Test-Path -LiteralPath $path)) { $path = Join-Path $PSScriptRoot 'manifest.json' }
$manifest = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
$tools = $manifest.tools
function Resolve-Tool($name) {
    if ($name -notmatch '^[a-z0-9_-]+$') { throw 'Usage: cortex install|upgrade|doctor|version|skill install|<tool>' }
    $names = $tools.$name.commands
    if (!$names) { $names = @("cortex-$name") }
    foreach ($candidate in $names) {
        $cmd = Get-Command $candidate -CommandType Application,ExternalScript -ErrorAction SilentlyContinue
        if ($cmd) {
            if ($candidate -eq 'hiq-editor') { Write-Warning 'hiq-editor 已改名 tinker，执行 cortex upgrade tinker 升级。' }
            return @($cmd)[0].Source
        }
    }
}
function Show-Installed($name,$tool) {
    $flag = if ($tools.$name.version) { $tools.$name.version } else { 'version' }
    $version = & $tool $flag
    "$name 已装 $version，在 $tool"
}
$rest = @($args | Select-Object -Skip 1)
if ($action -in 'install','upgrade','doctor') {
    $list = !$rest -and $action -eq 'install'
    if (!$rest) {
        $rest = @($tools.PSObject.Properties | Where-Object { $action -eq 'doctor' -or $_.Value.installer } | ForEach-Object Name)
    } else {
        $rest = @($rest | ForEach-Object {
            if ($_.StartsWith('@')) {
                $role = $_.Substring(1)
                if (!$manifest.roles.$role) { throw "Unknown role: $role" }
                $manifest.roles.$role
            } else { $_ }
        } | Select-Object -Unique)
        foreach ($name in $rest) {
            if (!$tools.$name) { throw "Unknown tool: $name" }
            if ($action -ne 'doctor' -and !$tools.$name.installer) { throw "No installer: $name" }
        }
    }
}
if ($action -in 'install','upgrade') {
    if ($list) {
        foreach ($name in $rest) {
            $tool = Resolve-Tool $name
            if ($tool) { Show-Installed $name $tool } else { "$name 未装：$($tools.$name.audience)" }
        }
        return
    }
    foreach ($name in $rest) {
        $tool = Resolve-Tool $name
        if ($tool -and $action -eq 'install') { Show-Installed $name $tool; continue }
        if (!$tool -and $action -eq 'upgrade') { continue }
        if ($tool -and $tools.$name.selfUpgrade) { & $tool upgrade }
        else {
            $url = "$($tools.$name.installer).ps1".Replace("'", "''")
            & powershell.exe -NoProfile -Command "irm '$url' | iex"
        }
        if ($LASTEXITCODE) { exit $LASTEXITCODE }
    }
    if ($action -eq 'upgrade') { return }
    $action = 'doctor'
}
if ($action -eq 'doctor') {
    $status = 0
    "Tool`tInstalled`tIdentity`tNext"
    foreach ($name in $rest) {
        $tool = Resolve-Tool $name
        if (!$tool) { continue }
        if ($name -eq 'handler') {
            & $tool --help > $null
            "handler`tyes`t-`toptional, CLI runnable: $($LASTEXITCODE -eq 0); not open to personal assistants"
            continue
        }
        if ($name -eq 'comms') {
            try {
                $ErrorActionPreference = 'Continue'
                & $tool status *> $null
            } finally {
                $ErrorActionPreference = 'Stop'
            }
            if ($LASTEXITCODE -eq 0) {
                "comms`tyes`tlocal (daemon running)`t-"
            } else {
                "comms`tyes`tlocal (daemon down)`tcomms status"
                $status = 1
            }
            continue
        }
        if ($name -eq 'merc') {
            try {
                $ErrorActionPreference = 'Continue'
                $ver = & $tool version 2>$null | Select-Object -First 1
            } finally {
                $ErrorActionPreference = 'Stop'
            }
            if ($LASTEXITCODE -eq 0 -and $ver) {
                "merc`tyes`tlocal ($ver)`t-"
            } else {
                "merc`tyes`t-`tmerc version"
                $status = 1
            }
            continue
        }
        if ($name -eq 'fixer' -and !(& $tool login --help | Select-String -SimpleMatch '--token-stdin')) {
            "fixer`tyes`t-`t先执行 cortex upgrade fixer，再运行 cortex doctor fixer；保留现有登录。"
            $status = 1
            continue
        }
        if ($name -in 'fixer','tinker') {
            $encoding = [Console]::OutputEncoding
            try {
                [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
                $ErrorActionPreference = 'Continue'
                $result = & $tool whoami --json 2>&1
            } finally {
                $ErrorActionPreference = 'Stop'
                [Console]::OutputEncoding = $encoding
            }
            if ($LASTEXITCODE) {
                $reason = "$result" -replace '先运行 fixer login .*','请查看助理接入说明。' -replace '.*No credential\. Set HIQ_EDITOR_TOKEN.*','未登录，请查看助理接入说明。' -replace 'Run tinker login again\.','请核对助理授权。'
                "$name`tyes`t-`t$reason 保留现有登录。"
                $status = 1
                continue
            }
            $i = $result | ConvertFrom-Json
        }
        $authorized = $true
        $who = switch ($name) {
            fixer {
                $m = $i.member
                $authorized = $m.kind -eq 'agent' -and $m.owner_id -and $m.id -and $m.owner_id -ne $m.id -and $m.is_admin -eq $false
                if ($m) { "成员：$($m.name) ($($m.kind), ID $($m.id)) 归属人：$($m.owner) $($m.owner_id) 管理员：$($m.is_admin)" }
            }
            tinker {
                $authorized = $i.act.sub -and $i.sub -and $i.tenantId
                $actor = if ($i.act.sub) { "助理：$($i.act.sub)" } else { '无助理委托' }
                if ($i) { "授权人：$($i.userName) $($i.sub) 企业：$($i.tenantName) $($i.tenantId) $actor" }
            }
            gtm {
                try {
                    $ErrorActionPreference = 'Continue'
                    $gtmResult = & $tool doctor --json 2>$null
                } finally {
                    $ErrorActionPreference = 'Stop'
                }
                if ($LASTEXITCODE -eq 0 -and $gtmResult) { ($gtmResult | ConvertFrom-Json).data.userId }
            }
            dws { & $tool contact +me --format json --jq '.name // .data.name' }
            default { (& $tool whoami --json | ConvertFrom-Json).userId }
        }
        $next = '-'
        if (!$authorized -or $LASTEXITCODE -or !$who -or $who -eq 'null') {
            $status = 1
            if ($name -in 'fixer','tinker') { $next = '保留现有登录，请在助理专用环境核对身份与授权。' }
            if ($name -eq 'gtm') { $next = 'cortex-gtm login --json' }
            if ($name -eq 'dws') { $next = 'dws auth login' }
            if ($next -eq '-') { $next = "$name login" }
            if (!$who) { $who = '-' }
        }
        "$name`tyes`t$who`t$next"
    }
    exit $status
}
$tool = Resolve-Tool $action
if (!$tool) { throw "Tool not found: $action" }
& $tool @rest
exit $LASTEXITCODE
