# can call this with,
# `cat .\apps\oh-my-posh\enable-reload.test.ps1 | Out-String | Invoke-Expression`

# Init Config
oh-my-posh init pwsh --config .\apps\oh-my-posh\ashprompt.omp.json | Invoke-Expression

# Enable live reload
oh-my-posh enable reload

# Turn off
# oh-my-posh disable reload
