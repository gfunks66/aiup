# aiup — AI CLI Updater

Checks for and applies updates to Claude Code and OpenClaw. Only updates when a newer version is actually available — no unnecessary restarts.

## Scripts

- **`aiup.sh`** — version check + update for Claude Code and OpenClaw
- **`setup-aiup-mac.sh`** — one-shot setup script for macOS (installs deps, copies script, schedules cron)

## Usage

### Run manually
```bash
bash ~/aiup.sh
```

### macOS setup (one-liner)
```bash
curl -fsSL https://raw.githubusercontent.com/gfunks66/aiup/main/setup-aiup-mac.sh | bash
```

### Windows (WSL/Ubuntu)
Copy `aiup.sh` into WSL, then schedule via PowerShell:
```powershell
$action = New-ScheduledTaskAction -Execute "wsl" -Argument "bash ~/aiup.sh >> /tmp/aiup.log 2>&1"
$trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At 3:03AM
Register-ScheduledTask -TaskName "aiup-weekly" -Action $action -Trigger $trigger -RunLevel Highest
```

## Schedule
Runs automatically every Sunday at 3:03 AM. Logs to `/tmp/aiup.log`.
