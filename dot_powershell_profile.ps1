$env:readmes = "c:\Users\Phil\ownroc\readmes"
$tl =  "~\repos\eoas_tlef"
# Set-PSReadLineOption -EditMode Emacs
# --- noctty: per-task window color and title (as in dot_zshrc) ---
#   task <color|'#hex'> <title>     reset: task off
# The prompt reapplies this shell's color and title each time, so leaving
# `pixi shell` puts back what the window showed before it.
$__task_on = $env:TERM_PROGRAM -eq 'ghostty' -and -not $env:INSIDE_EMACS
if ($__task_on) {
    $env:CLAUDE_CODE_DISABLE_TERMINAL_TITLE = '1'
    $__task_bg = ''        # '' = default background
    $__task_title = ''     # '' = current directory
    $__task_now = $null    # active pixi workspace at the last prompt
    $__task_dir = $null    # directory at the last prompt

    function __task_osc
    {
        $title = if ($global:__task_title) { $global:__task_title } else { __short_cwd }
        $title = $title -replace '[\x00-\x1f\x7f-\x9f]'
        $esc = [char]27; $bel = [char]7
        $bg = if ($global:__task_bg) { "$esc]11;$global:__task_bg$bel" } else { "$esc]111$bel" }
        return "$bg$esc]2;$title$bel"
    }
    function __task_write { if (-not [Console]::IsOutputRedirected) { [Console]::Write((__task_osc)) } }

    function task
    {
        param([string]$Color, [Parameter(ValueFromRemainingArguments)][string[]]$Title)
        $colors = @{ red = '#2d1517'; green = '#12261a'; blue = '#131f35'; purple = '#251a35'; amber = '#2b2110' }
        if ($Color -eq 'off') { $global:__task_bg = ''; $global:__task_title = '' }
        elseif ($colors.ContainsKey($Color) -or $Color -match '^#[0-9a-f]{6}$') {
            $global:__task_bg = if ($colors.ContainsKey($Color)) { $colors[$Color] } else { $Color }
            $global:__task_title = $Title -join ' '
        }
        else { Write-Host "usage: task red|green|blue|purple|amber|'#rrggbb' <title>  (or: task off)"; return }
        __task_write
    }

    # No color until `pixi shell` is active, then blue with the workspace as title.
    # Add a line per project for other colors, e.g.  'e440' { task green 'e440 clouds' }
    function __task_show($ws)
    {
        switch ($ws) {
            ''      { task off }
            default { task blue $ws }
        }
    }
    # Every prompt: a cd or a change of pixi workspace replaces a color set by hand
    function __task_check
    {
        $ws = if ($env:PIXI_PROJECT_NAME) { $env:PIXI_PROJECT_NAME } else { "$env:PIXI_WORKSPACE_NAME" }
        if ($ws -ne $global:__task_now -or $PWD.Path -ne $global:__task_dir) {
            $global:__task_now = $ws; $global:__task_dir = $PWD.Path
            __task_show $ws
        }
        else { __task_write }
    }
}

function __short_cwd
{
    $cwd = $PWD.Path
    if ($cwd -eq $HOME) { $cwd = '~' }
    elseif ($cwd.StartsWith("$HOME\", 'OrdinalIgnoreCase')) { $cwd = '~' + $cwd.Substring($HOME.Length) }
    return $cwd.Replace('\', '/')
}
# --- prompt: same as ~/repos/dotfiles/dot_zshrc ---
#   ~/repos/e440_clouds [dev] (pixi:clouds)
#   %
function __pixi_workspace
{
    # Inside `pixi shell`: workspace, plus :env if not the default environment
    $ws = if ($env:PIXI_PROJECT_NAME) { $env:PIXI_PROJECT_NAME } else { $env:PIXI_WORKSPACE_NAME }
    if ($ws) {
        $e = $env:PIXI_ENVIRONMENT_NAME
        if ($e -and $e -ne 'default') { return "${ws}:$e" }
        return $ws
    }
    # Otherwise: nearest enclosing pixi workspace (not activated), marked with ~
    if ($PWD.Provider.Name -ne 'FileSystem') { return }
    $dir = [IO.DirectoryInfo]$PWD.ProviderPath
    while ($dir) {
        $pyproject = [IO.Path]::Combine($dir.FullName, 'pyproject.toml')
        if ([IO.File]::Exists([IO.Path]::Combine($dir.FullName, 'pixi.toml')) -or
            ([IO.File]::Exists($pyproject) -and
             (Select-String -LiteralPath $pyproject -Pattern '^\[tool\.pixi' -Quiet))) {
            return "~$($dir.Name)"
        }
        $dir = $dir.Parent
    }
}
function prompt
{
    $exit = $global:LASTEXITCODE    # git, below, would overwrite it
    if ($__task_on) { __task_check }
    $esc = [char]27
    $p = "$esc[1;34m$(__short_cwd)$esc[0m"

    if ($PWD.Provider.Name -eq 'FileSystem' -and (Get-Command git -ErrorAction Ignore)) {
        $branch = git symbolic-ref --short HEAD 2>$null
        if (-not $branch) { $branch = git rev-parse --short HEAD 2>$null }
        if ($branch) { $p += " $esc[35m[$branch]$esc[0m" }
    }
    $pixi = __pixi_workspace
    if ($pixi) { $p += " $esc[33m(pixi:$pixi)$esc[0m" }
    # pixi activation also sets CONDA_* vars, so skip conda when the env is pixi's
    if ($env:CONDA_DEFAULT_ENV -and $env:CONDA_DEFAULT_ENV -ne 'base' -and
        -not ($env:PIXI_PROJECT_NAME -or $env:PIXI_WORKSPACE_NAME) -and
        $env:CONDA_PREFIX -notmatch '[\\/]\.pixi[\\/]envs[\\/]') {
        $p += " $esc[32m(conda:$env:CONDA_DEFAULT_ENV)$esc[0m"
    }
    $global:LASTEXITCODE = $exit
    return "$p`n% "
}
function strip_file
{
    $d=(Get-Item $profile).DirectoryName
    write-output "your powershell directory is $d"
    # write-output "stored in the variable powerdir"
    return $d
}
#$powerdir=strip_file
$options = Get-PSReadLineOption
$options.StringColor = 'DarkBlue'
$options.StringColor = 'White'

# Chocolatey profile
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
  Import-Module "$ChocolateyProfile"
}
write-output "through Microsoft.PowerShell_profile.ps1"
