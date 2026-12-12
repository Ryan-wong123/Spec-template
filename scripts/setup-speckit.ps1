# One-shot Spec Kit setup: core skills + the bundled bug extension together.
# Run from the repository root (new empty repo or existing project).
#
# Usage: scripts\setup-speckit.ps1 [-Integrations claude,codex] [-ScriptType sh|ps|py] [-NoInit]
param(
  [string[]]$Integrations = @('claude', 'codex'),
  [string]$ScriptType = 'sh',
  [switch]$NoInit
)
$ErrorActionPreference = 'Stop'

if (-not (Get-Command specify -ErrorAction SilentlyContinue)) {
  Write-Error 'specify not found. Install it first: uv tool install specify-cli'
}

function Invoke-Specify {
  & specify @args
  if ($LASTEXITCODE -ne 0) { throw "specify $($args -join ' ') failed (exit $LASTEXITCODE)" }
}

$first = $Integrations[0]
if (-not $NoInit) {
  # Install the bug extension during init, together with the core skills.
  $extArgs = @()
  if ((& specify init --help | Out-String) -match '--extension') { $extArgs = @('--extension', 'bug') }
  Write-Host "==> specify init --here --integration $first --script $ScriptType $extArgs"
  Invoke-Specify init --here --integration $first --script $ScriptType @extArgs
}

# Install remaining integrations BEFORE the bug extension so its skills are
# registered for every integration.
foreach ($i in $Integrations) {
  if (-not $NoInit -and $i -eq $first) { continue }
  Write-Host "==> specify integration install $i"
  try { Invoke-Specify integration install $i }
  catch { Write-Warning "integration install '$i' failed or already present: $_" }
}

$ext = (& specify extension list) -join "`n"
if ($ext -match '(?i)\bbug\b') {
  Write-Host '==> bug extension already installed'
} else {
  Write-Host '==> specify extension add bug'
  Invoke-Specify extension add bug
}

# Verify the three bug skills exist for each requested integration.
$missing = $false
foreach ($i in $Integrations) {
  $dir = switch ($i) { 'claude' { '.claude/skills' } 'codex' { '.agents/skills' } default { $null } }
  if (-not $dir) { Write-Host "NOTE: no skill-path check for integration '$i'"; continue }
  foreach ($s in 'assess', 'fix', 'test') {
    if (-not (Test-Path "$dir/speckit-bug-$s")) {
      Write-Warning "MISSING: $dir/speckit-bug-$s ($i)"; $missing = $true
    }
  }
}
if ($missing) {
  Write-Error "Some bug skills were not registered. Check 'specify extension list' and 'specify extension --help' for this version's re-registration step; do not reinstall blindly."
}
Write-Host 'Done. Restart your agent sessions to load the 12 skills (9 core + 3 bug).'
