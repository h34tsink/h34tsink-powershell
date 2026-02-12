# Oh-My-Posh theme — uses local file if deployed, falls back to URL
$themeDir = Join-Path (Split-Path $PROFILE.CurrentUserAllHosts) "themes"
$localTheme = Join-Path $themeDir "atomic.omp.json"

if (Test-Path $localTheme) {
    oh-my-posh init pwsh --config $localTheme | Invoke-Expression
} else {
    oh-my-posh init pwsh --config 'https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/atomic.omp.json' | Invoke-Expression
}

# Alternative themes (uncomment one to switch):
# oh-my-posh init pwsh --config (Join-Path $themeDir "cobalt2.omp.json") | Invoke-Expression
# oh-my-posh init pwsh --config 'https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/tokyo.omp.json' | Invoke-Expression
# oh-my-posh init pwsh --config 'https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/powerlevel10k_rainbow.omp.json' | Invoke-Expression
