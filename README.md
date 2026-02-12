# h34tsink-powershell

Terminal environment backup and deployment for Windows machines.

## Quick Deploy (new machine)

Open PowerShell 7 as admin and run:

```powershell
irm https://raw.githubusercontent.com/h34tsink/h34tsink-powershell/main/deploy.ps1 | iex
```

Or clone and run manually:

```powershell
git clone https://github.com/h34tsink/h34tsink-powershell.git $env:USERPROFILE\.dotfiles
& "$env:USERPROFILE\.dotfiles\deploy.ps1"
```

## What gets deployed

| Component | Source | Destination |
|-----------|--------|-------------|
| Git config | `git/.gitconfig` | `~/.gitconfig` |
| SSH config | `ssh/config` | `~/.ssh/config` |
| Oh-My-Posh theme | `powershell/profile.ps1` | `$PROFILE.CurrentUserAllHosts` |
| PS execution policy | `powershell/powershell.config.json` | PS config dir |
| Windows Terminal | `terminal/settings.json` | WT LocalState |
| Winget packages | `packages/winget-packages.json` | System-wide install |
| PS modules | `packages/ps-modules.txt` | CurrentUser scope |
| Nerd Font | CaskaydiaMono | Via oh-my-posh |
| CTT Profile | ChrisTitusTech/powershell-profile | `$PROFILE` |

## Options

```powershell
.\deploy.ps1 -SkipPackages    # Skip winget install (fast deploy)
.\deploy.ps1 -SkipModules     # Skip PS module install
.\deploy.ps1 -SkipFont        # Skip Nerd Font install
.\deploy.ps1 -DryRun          # Preview what would happen
```

## Manual steps after deploy

1. **SSH keys** — Copy your private keys to `~/.ssh/` (not stored in repo for security)
2. **Restart Terminal** — Close and reopen Windows Terminal to load new settings
3. **VS Code** — Settings Sync handles VS Code separately

## Updating

Edit files in the repo, commit, push. On the target machine:

```powershell
git -C $env:USERPROFILE\.dotfiles pull
& "$env:USERPROFILE\.dotfiles\deploy.ps1" -SkipPackages
```

## Color schemes

- **xcad** — Purple/blue theme (default PowerShell profile)
- **BlueBerryPie** — Dark berry theme (terminal defaults)

## Structure

```
h34tsink-powershell/
  deploy.ps1                    # One-command deployment script
  git/.gitconfig                # Git user config
  ssh/config                    # SSH host aliases
  powershell/
    profile.ps1                 # Oh-My-Posh theme init (AllHosts profile)
    powershell.config.json      # Execution policy
  terminal/
    settings.json               # Windows Terminal settings
  packages/
    winget-packages.json        # Winget import file (bulk install)
    ps-modules.txt              # PowerShell modules list
    user-path.txt               # User PATH reference
```
