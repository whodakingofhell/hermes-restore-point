# Hermes Restore Point

One-command rollback for broken or corrupted Hermes installs.

## Usage

```powershell
powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\hermes\scripts\restore-hermes.ps1" -Snapshot "$env:LOCALAPPDATA\hermes\backups\snapshot_<timestamp>"
```

## Flags
- `-NoRestart` — restore files/task without restarting gateway

## What it restores
- `config.yaml`, `.env`, `auth.json`
- `gateway-service/`, `cron/`
- `Hermes_Gateway` scheduled task

## License

This project is licensed under the [MIT License](LICENSE).
