---
name: hermes-restore-point
description: "Use when Hermes is broken, corrupted, or needs rollback. Restores Hermes from a timestamped snapshot with one command."
version: 1.0.0
---

# Hermes Restore Point

Quick one-command recovery when Hermes is damaged, misconfigured, or broken.

## Restore

```powershell
powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\hermes\scripts\restore-hermes.ps1" -Snapshot "$env:LOCALAPPDATA\hermes\backups\snapshot_<TIMESTAMP>"
```

Example with the latest snapshot:
```powershell
$latest = Get-ChildItem "$env:LOCALAPPDATA\hermes\backups\snapshot_*" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\hermes\scripts\restore-hermes.ps1" -Snapshot $latest.FullName
```

## What it restores
- `config.yaml`, `.env`, `auth.json`, `auth.lock`
- `gateway-service/Hermes_Gateway.vbs` + `.cmd`
- `cloudflared-service.ps1`, `cloudflared-watchdog.bat`
- `cron/` jobs
- Re-registers `Hermes_Gateway` scheduled task
- Restarts gateway once

## Safety
- Current state is backed up to `backups\rollback_<timestamp>` before restore
- To undo: run the same command with `-Snapshot <rollback_dir>`

## Flags
- `-NoRestart` — restore files/task without restarting gateway
