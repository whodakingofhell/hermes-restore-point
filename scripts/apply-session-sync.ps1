# Session-end sync for Hermes, Obsidian vaults, and GitHub repos
param(
  [string]$HermesHome = "$env:LOCALAPPDATA\hermes",
  [string]$OneDriveDesktop = "$env:USERPROFILE\OneDrive\Desktop"
)

$ErrorActionPreference = 'Stop'
$log = Join-Path $HermesHome 'logs\session-sync.log'
function Log($msg){
  $ts = Get-Date -Format 'o'
  Add-Content -Path $log -Value "[$ts] $msg"
}

try {
  Log "=== Session sync started ==="

  # 1) Hermes state snapshot
  $quickZip = Join-Path $HermesHome "logs\hermes-quick-$((Get-Date).ToString('yyyyMMdd_HHmmss')).zip"
  Push-Location $HermesHome
  & "$HermesHome\..\..\hermes\hermes-agent\venv\Scripts\python.exe" -m hermes_cli.main backup -q -o $quickZip 2>&1 | Out-Null
  Pop-Location
  if (Test-Path $quickZip) { Log "Hermes quick backup: $quickZip" } else { Log "Hermes backup skipped or failed" }

  # 2) Obsidian vaults
  $vaults = @(
    Join-Path $OneDriveDesktop 'AI-Ops-Vault',
    Join-Path $OneDriveDesktop 'PROMPT GUIDE AI',
    Join-Path $OneDriveDesktop 'PAIOS'
  )
  foreach ($v in $vaults) {
    if (Test-Path "$v\.git") {
      Push-Location $v
      git add -A 2>&1 | Out-Null
      $status = git diff --cached --shortstat 2>&1
      if ($status) {
        git commit -m "chore(obsidian): auto-sync session end $(Get-Date -Format 'yyyy-MM-dd HH:mm')" 2>&1 | Out-Null
        Log "Obsidian commit in $v"
        $branch = git rev-parse --abbrev-ref HEAD 2>&1
        git push origin $branch 2>&1 | Out-Null
        Log "Obsidian push from $v ($branch)"
      } else {
        Log "No changes in $v"
      }
      Pop-Location
    } else {
      Log "Not a git repo: $v"
    }
  }

  Log "=== Session sync complete ==="
  exit 0
} catch {
  Log "ERROR: $_"
  exit 1
}
