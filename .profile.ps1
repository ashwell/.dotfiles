# --- Add to `code $PROFILE`
<#
  # Source Other User Locations
  $possibleProfiles = @("$HOME\.dotfiles\.profile.ps1", "$HOME\.profile.ps1")
  foreach ($profilePath in $possibleProfiles) {
      if (Test-Path $profilePath) {
          . $profilePath
      }
  }
#>
# --- End Add to $PROFILE

#! Module Imports
Import-Module -Name Terminal-Icons
Import-Module -Name PSReadLine
Import-Module -Name CompletionPredictor
Import-Module -Name NerdFonts
Import-Module -Name z
# is ref'd when git-completion is imported
$GitCompletionSettings = @{
  ShowAllOptions = $false
  ShowAllCommand = $true
  IgnoreCase = $true
  ExcludeCommands = @('history', 'survey')
}
Import-Module -Name git-completion # see setup below
#* This was added by the winget install, here for ref (powertoys)
# Import-Module -Name Microsoft.WinGet.CommandNotFound

#! Environment Variables
$env:PAGER = "less"
$env:EDITOR = "nvim"
$env:VISUAL = "nvim"
#! Path
$env:Path += ";.\node_modules\.bin"

#! Config Paths
$env:BAT_CONFIG_PATH = "$env:USERPROFILE\.dotfiles\source\bat.config"

#! Settings
#! PSReadLineOption
function OnViModeChange {
    # 'Command' or 'Insert'
    if($args[0] -eq 'Command') {
        # Block
        Write-Host -NoNewline "`e[2 q"
    } else {
        # Bar
        Write-Host -NoNewline "`e[5 q"
    }
}
# Block     - blink: "`e[1 q", steady: "`e[2 q"
# Bar       - blink: "`e[5 q", steady: "`e[6 q"
# Underline - blink: "`e[3 q", steady: "`e[4 q"
$PSReadLineOption = @{
    EditMode = "Vi"
    PredictionView = "ListView"
    # ViModeIndicator = "Cursor"
    ViModeIndicator = "Script"
    ViModeChangeHandler = $Function:OnViModeChange
    HistoryNoDuplicates = $true
    HistorySearchCursorMovesToEnd = $true
}
Set-PSReadLineOption @PSReadLineOption

# vi mode binds this to PossibleCompletions
# MenuComplete mirrors EditMode = "Windows"
Set-PSReadLineKeyHandler -Chord 'Ctrl+Spacebar' -ViMode Insert -Function MenuComplete
Set-PSReadLineKeyHandler -Chord 'UpArrow' -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord 'DownArrow' -Function HistorySearchForward

#! Aliases
Set-Alias ll Get-ChildItem
Set-Alias which Get-Command
Set-Alias c clear

#! Prompt
# Oh My Posh setup
# Note, to easily test other configs comment this out
oh-my-posh init pwsh --config "$HOME\.dotfiles\apps\oh-my-posh\ashprompt.omp.json" --eval | Invoke-Expression
# oh-my-posh init pwsh --config "darkblood" --eval | Invoke-Expression
# oh-my-posh init pwsh --config "star" --eval | Invoke-Expression

#! Completions and Hooks
# git-completion module's required registrations
Register-ArgumentCompleter -CommandName gitk -Native -ScriptBlock {
    param($wordToComplete, $CommandAst, $CursorPosition)
    return (Complete-Gitk -CommandAst $CommandAst -CursorPosition $CursorPosition)
}
Register-ArgumentCompleter -CommandName git -Native -ScriptBlock {
    param($wordToComplete, $CommandAst, $CursorPosition)
    return (Complete-Git -CommandAst $CommandAst -CursorPosition $CursorPosition)
}

# Fast Node Manager Setup (fnm)
if (Get-Command "fnm" -ErrorAction SilentlyContinue) {
    fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression
    fnm completions --shell powershell | Out-String | Invoke-Expression
}
if (Get-Command "gh" -ErrorAction SilentlyContinue) {
    gh completion -s powershell | Out-String | Invoke-Expression
}
if (Get-Command "bat" -ErrorAction SilentlyContinue) {
    bat --completion ps1 | Out-String | Invoke-Expression
}
if (Get-Command "pnpm" -ErrorAction SilentlyContinue) {
    pnpm completion pwsh | Out-String | Invoke-Expression
}
if(Get-Command "uv" -ErrorAction SilentlyContinue) {
    uv generate-shell-completion powershell | Out-String | Invoke-Expression
    uvx --generate-shell-completion powershell | Out-String | Invoke-Expression
}

# winget
Register-ArgumentCompleter -Native -CommandName winget -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
        [Console]::InputEncoding = [Console]::OutputEncoding = $OutputEncoding = [System.Text.Utf8Encoding]::new()
        $Local:word = $wordToComplete.Replace('"', '""')
        $Local:ast = $commandAst.ToString().Replace('"', '""')
        winget complete --word="$Local:word" --commandline "$Local:ast" --position $cursorPosition | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
}
