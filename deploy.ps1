#Requires -Version 7.0
<#
.SYNOPSIS
    Deploy h34tsink terminal environment to a new machine.
.DESCRIPTION
    Clones or updates the dotfiles repo, then deploys:
    - Git config
    - SSH config
    - PowerShell profile (oh-my-posh theme)
    - PowerShell config (execution policy)
    - Windows Terminal settings (color schemes, fonts, profiles)
    - Winget packages (bulk install)
    - PowerShell modules
    - CaskaydiaMono Nerd Font
.NOTES
    Run from an elevated PowerShell 7+ prompt:
      irm https://raw.githubusercontent.com/h34tsink/h34tsink-powershell/main/deploy.ps1 | iex
    Or after cloning:
      .\deploy.ps1
#>

param(
    [switch]$SkipPackages,
    [switch]$SkipModules,
    [switch]$SkipFont,
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
$repoUrl = 'https://github.com/h34tsink/h34tsink-powershell.git'
$repoDir = "$env:USERPROFILE\.dotfiles"

function Write-Step { param($msg) Write-Host "`n>> $msg" -ForegroundColor Cyan }
function Write-Ok   { param($msg) Write-Host "   $msg" -ForegroundColor Green }
function Write-Skip { param($msg) Write-Host "   SKIP: $msg" -ForegroundColor Yellow }
function Write-Err  { param($msg) Write-Host "   ERROR: $msg" -ForegroundColor Red }

# ============================================================
# 0. Clone or update the repo
# ============================================================
Write-Step "Setting up dotfiles repo"

if (Test-Path "$repoDir\.git") {
    Write-Ok "Repo exists at $repoDir, pulling latest..."
    git -C $repoDir pull --ff-only 2>$null
} else {
    if (Test-Path $repoDir) { Remove-Item $repoDir -Recurse -Force }
    Write-Ok "Cloning to $repoDir..."
    git clone $repoUrl $repoDir
}

if (-not (Test-Path $repoDir)) {
    Write-Err "Failed to set up repo at $repoDir"
    exit 1
}

# ============================================================
# 1. Git config
# ============================================================
Write-Step "Deploying .gitconfig"

$gitconfigSrc = "$repoDir\git\.gitconfig"
$gitconfigDst = "$env:USERPROFILE\.gitconfig"

if (Test-Path $gitconfigSrc) {
    if ($DryRun) { Write-Skip "DryRun: would copy $gitconfigSrc -> $gitconfigDst" }
    else {
        Copy-Item $gitconfigSrc $gitconfigDst -Force
        # Update safe directories for new machine username
        $currentUser = $env:USERNAME
        if ($currentUser -ne 'strep') {
            (Get-Content $gitconfigDst) -replace 'C:/Users/strep', "C:/Users/$currentUser" | Set-Content $gitconfigDst
            Write-Ok "Updated paths for user: $currentUser"
        }
        Write-Ok "Deployed .gitconfig"
    }
} else { Write-Skip ".gitconfig not found in repo" }

# ============================================================
# 2. SSH config
# ============================================================
Write-Step "Deploying SSH config"

$sshSrc = "$repoDir\ssh\config"
$sshDir = "$env:USERPROFILE\.ssh"
$sshDst = "$sshDir\config"

if (Test-Path $sshSrc) {
    if ($DryRun) { Write-Skip "DryRun: would copy $sshSrc -> $sshDst" }
    else {
        if (-not (Test-Path $sshDir)) { New-Item $sshDir -ItemType Directory -Force | Out-Null }
        if (Test-Path $sshDst) {
            $backup = "$sshDst.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Copy-Item $sshDst $backup
            Write-Ok "Backed up existing SSH config to $backup"
        }
        Copy-Item $sshSrc $sshDst -Force
        Write-Ok "Deployed SSH config"
    }
} else { Write-Skip "SSH config not found in repo" }

# ============================================================
# 3. PowerShell profile (oh-my-posh theme selector)
# ============================================================
Write-Step "Deploying PowerShell profile (oh-my-posh)"

$psSrc = "$repoDir\powershell\profile.ps1"
$psDir = Split-Path $PROFILE.CurrentUserAllHosts
$psDst = $PROFILE.CurrentUserAllHosts

if (Test-Path $psSrc) {
    if ($DryRun) { Write-Skip "DryRun: would copy $psSrc -> $psDst" }
    else {
        if (-not (Test-Path $psDir)) { New-Item $psDir -ItemType Directory -Force | Out-Null }
        if (Test-Path $psDst) {
            $backup = "$psDst.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
            Copy-Item $psDst $backup
            Write-Ok "Backed up existing profile to $backup"
        }
        Copy-Item $psSrc $psDst -Force
        Write-Ok "Deployed oh-my-posh profile to $psDst"
    }
} else { Write-Skip "profile.ps1 not found in repo" }

# PowerShell config
$psCfgSrc = "$repoDir\powershell\powershell.config.json"
$psCfgDst = "$psDir\powershell.config.json"
if (Test-Path $psCfgSrc) {
    if (-not $DryRun) {
        Copy-Item $psCfgSrc $psCfgDst -Force
        Write-Ok "Deployed powershell.config.json"
    }
}

# ============================================================
# 4. Windows Terminal settings
# ============================================================
Write-Step "Deploying Windows Terminal settings"

$wtSrc = "$repoDir\terminal\settings.json"
$wtDir = Get-ChildItem "$env:LOCALAPPDATA\Packages" -Filter "Microsoft.WindowsTerminal*" -ErrorAction SilentlyContinue | Select-Object -First 1
if ($wtDir) {
    $wtDst = Join-Path $wtDir.FullName "LocalState\settings.json"
    if (Test-Path $wtSrc) {
        if ($DryRun) { Write-Skip "DryRun: would copy $wtSrc -> $wtDst" }
        else {
            if (Test-Path $wtDst) {
                $backup = "$wtDst.bak.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
                Copy-Item $wtDst $backup
                Write-Ok "Backed up existing WT settings"
            }
            Copy-Item $wtSrc $wtDst -Force
            Write-Ok "Deployed Windows Terminal settings"
        }
    }
} else {
    Write-Skip "Windows Terminal not installed yet — install it first, then re-run"
}

# ============================================================
# 5. Install CaskaydiaMono Nerd Font
# ============================================================
if (-not $SkipFont) {
    Write-Step "Installing CaskaydiaMono Nerd Font"

    $fontInstalled = (Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Windows\Fonts" -Filter "CaskaydiaMono*" -ErrorAction SilentlyContinue) -or
                     (Get-ChildItem "$env:WINDIR\Fonts" -Filter "CaskaydiaMono*" -ErrorAction SilentlyContinue)

    if ($fontInstalled) {
        Write-Ok "CaskaydiaMono Nerd Font already installed"
    } elseif ($DryRun) {
        Write-Skip "DryRun: would install CaskaydiaMono Nerd Font via oh-my-posh"
    } else {
        try {
            if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
                oh-my-posh font install CascadiaMono
                Write-Ok "Installed CaskaydiaMono Nerd Font"
            } else {
                Write-Err "oh-my-posh not found — install it first: winget install JanDeDobbeleer.OhMyPosh"
            }
        } catch {
            Write-Err "Font install failed: $_"
        }
    }
} else { Write-Skip "Font install (--SkipFont)" }

# ============================================================
# 6. Winget packages
# ============================================================
if (-not $SkipPackages) {
    Write-Step "Installing winget packages"

    $pkgFile = "$repoDir\packages\winget-packages.json"
    if (Test-Path $pkgFile) {
        if ($DryRun) {
            $pkgs = (Get-Content $pkgFile | ConvertFrom-Json).Sources[0].Packages
            Write-Skip "DryRun: would install $($pkgs.Count) packages"
        } else {
            Write-Ok "Running winget import (this may take a while)..."
            winget import -i $pkgFile --accept-package-agreements --accept-source-agreements --ignore-versions
            Write-Ok "Winget import complete"
        }
    } else { Write-Skip "winget-packages.json not found" }
} else { Write-Skip "Package install (--SkipPackages)" }

# ============================================================
# 7. PowerShell modules
# ============================================================
if (-not $SkipModules) {
    Write-Step "Installing PowerShell modules"

    $modFile = "$repoDir\packages\ps-modules.txt"
    if (Test-Path $modFile) {
        $modules = Get-Content $modFile | Where-Object { $_ -and $_ -notmatch '^\s*#' }
        foreach ($mod in $modules) {
            $mod = $mod.Trim()
            if (-not $mod) { continue }
            if ($DryRun) {
                Write-Skip "DryRun: would install module $mod"
            } else {
                $existing = Get-Module -ListAvailable -Name $mod -ErrorAction SilentlyContinue
                if ($existing) {
                    Write-Ok "$mod already installed ($(($existing | Select-Object -First 1).Version))"
                } else {
                    Write-Ok "Installing $mod..."
                    Install-Module $mod -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck
                }
            }
        }
    } else { Write-Skip "ps-modules.txt not found" }
} else { Write-Skip "Module install (--SkipModules)" }

# ============================================================
# 8. Install Chris Titus Tech PowerShell profile
# ============================================================
Write-Step "Installing ChrisTitusTech PowerShell profile"

$cttProfile = Split-Path $PROFILE | Join-Path -ChildPath "Microsoft.PowerShell_profile.ps1"
if (Test-Path $cttProfile) {
    $content = Get-Content $cttProfile -Raw -ErrorAction SilentlyContinue
    if ($content -match 'ChrisTitusTech') {
        Write-Ok "CTT profile already installed at $cttProfile"
    } else {
        Write-Ok "Profile exists but is not CTT — skipping (run CTT installer manually if desired)"
    }
} else {
    if ($DryRun) {
        Write-Skip "DryRun: would install CTT profile"
    } else {
        Write-Ok "Installing CTT PowerShell profile..."
        try {
            $url = "https://raw.githubusercontent.com/ChrisTitusTech/powershell-profile/main/Microsoft.PowerShell_profile.ps1"
            Invoke-RestMethod $url -OutFile $cttProfile
            Write-Ok "CTT profile installed to $cttProfile"
        } catch {
            Write-Err "CTT profile install failed: $_"
        }
    }
}

# ============================================================
# Done
# ============================================================
Write-Host "`n" -NoNewline
Write-Host "============================================" -ForegroundColor Green
Write-Host "  Deployment complete!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Next steps:" -ForegroundColor Yellow
Write-Host "  1. Restart Windows Terminal" -ForegroundColor White
Write-Host "  2. Copy SSH keys to ~/.ssh/ (not stored in repo)" -ForegroundColor White
Write-Host "  3. Run 'Update-Profile' to sync CTT profile" -ForegroundColor White
Write-Host ""
