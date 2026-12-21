# Installs or updates this kit for Claude Code on Windows. Safe to run again after every `git pull`.
#
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
#
# - copies the savvy-flow skill and its worker agents into the Claude Code config folder
# - loads the savvy-progress and session-band mods from this folder (CLAUDE_CODE_PLUGIN_DIRS in settings.json)
# Everything it replaces is copied to <config folder>\backups\claude-kit-<time> first.
[CmdletBinding()]
param(
    # Defaults to CLAUDE_CONFIG_DIR, then ~\.claude.
    [string]$ConfigDir
)

$ErrorActionPreference = 'Stop'
$kit = $PSScriptRoot
if (-not $ConfigDir) { $ConfigDir = $env:CLAUDE_CONFIG_DIR }
if (-not $ConfigDir) { $ConfigDir = Join-Path $env:USERPROFILE '.claude' }

$flow = Join-Path $kit 'plugins\savvy-flow'
$mods = @('savvy-progress', 'session-band')
$agentsDir = Join-Path $ConfigDir 'agents'
$skillDir = Join-Path $ConfigDir 'skills\savvy-flow'
$settingsPath = Join-Path $ConfigDir 'settings.json'
$backup = Join-Path $ConfigDir ('backups\claude-kit-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))

# Read the settings before changing anything, so a broken file stops the install cleanly.
$settings = New-Object PSObject
if (Test-Path -LiteralPath $settingsPath) {
    $raw = [IO.File]::ReadAllText($settingsPath)
    if ($raw.Trim()) {
        try { $settings = $raw | ConvertFrom-Json }
        catch { throw "$settingsPath is not valid JSON. Nothing was changed. $($_.Exception.Message)" }
    }
}

New-Item -ItemType Directory -Force -Path $agentsDir, $skillDir, $backup | Out-Null
if (Test-Path -LiteralPath $settingsPath) { Copy-Item -LiteralPath $settingsPath -Destination $backup }
$old = @(Get-ChildItem -LiteralPath $agentsDir -Filter 'savvy-*.md' -File)
if ($old.Count) {
    New-Item -ItemType Directory -Force -Path (Join-Path $backup 'agents') | Out-Null
    $old | Copy-Item -Destination (Join-Path $backup 'agents')
}
$oldSkill = Join-Path $skillDir 'SKILL.md'
if (Test-Path -LiteralPath $oldSkill) { Copy-Item -LiteralPath $oldSkill -Destination $backup }

Copy-Item -Path (Join-Path $flow 'agents\savvy-*.md') -Destination $agentsDir -Force
Copy-Item -Path (Join-Path $flow 'skills\savvy-flow\*') -Destination $skillDir -Recurse -Force

# Keep other mods' folders; replace any older location of these two.
if (-not $settings.PSObject.Properties['env']) {
    $settings | Add-Member -NotePropertyName env -NotePropertyValue (New-Object PSObject)
}
$name = 'CLAUDE_CODE_PLUGIN_DIRS'
$current = ''
if ($settings.env.PSObject.Properties[$name]) { $current = [string]$settings.env.$name }
$others = @($current -split ';' | Where-Object { $_.Trim() -and ($mods -notcontains (Split-Path $_.Trim().TrimEnd('\', '/') -Leaf)) })
$wanted = (@($others) + @($mods | ForEach-Object { Join-Path $kit "plugins\$_" })) -join ';'
if ($wanted -ne $current) {
    $settings.env | Add-Member -NotePropertyName $name -NotePropertyValue $wanted -Force
    $json = $settings | ConvertTo-Json -Depth 100
    [IO.File]::WriteAllText($settingsPath, $json, (New-Object Text.UTF8Encoding $false))
}

foreach ($f in Get-ChildItem -LiteralPath (Join-Path $flow 'agents') -Filter 'savvy-*.md') {
    $copy = Join-Path $agentsDir $f.Name
    if ((Get-FileHash -LiteralPath $f.FullName).Hash -ne (Get-FileHash -LiteralPath $copy).Hash) { throw "$copy does not match the kit." }
    $head = Get-Content -LiteralPath $copy -TotalCount 8
    $model = ($head | Where-Object { $_ -like 'model:*' }) -replace '^model:\s*', ''
    $effort = ($head | Where-Object { $_ -like 'effort:*' }) -replace '^effort:\s*', ''
    '{0,-16} {1,-18} {2}' -f $f.BaseName, $model, $effort
}
''
"Installed to $ConfigDir. Previous files: $backup"
'Restart Claude Code to load it.'
