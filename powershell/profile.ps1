#: Functions {{{
#: Init cache helper
function Use-CachedInit {
  param(
    [Parameter(Mandatory)] [string]$Name,
    [Parameter(Mandatory)] [scriptblock]$Generate
  )

  $dir = Join-Path $env:LOCALAPPDATA "pwsh.d"
  $cache = Join-Path $dir "$Name.ps1"

  if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
  }

  if (-not (Test-Path $cache)) {
    & $Generate | Set-Content -Encoding utf8 $cache
  }

  . $cache
}
#: }}}

#: Environment {{{
#: jdx/mise
$env:YAZI_FILE_ONE=(Join-Path (scoop prefix git) '.\usr\bin\file.exe')
#: }}}

#: Aliases {{{
#: git
function Ensure-GitAliases {
  if (-not (Get-Module git-aliases)) {
    Import-Module git-aliases -DisableNameChecking
  }
}
#: }}}

#: Integrations {{{
#: jdx/mise
if ($PSVersionTable.PSVersion -le [version]"7.4") {
  $env:MISE_PWSH_CHPWD_WARNING = 0
}
Use-CachedInit mise {
  mise activate pwsh
  # https://github.com/jdx/mise/discussions/10036
  mise --env windows shell-alias ls --no-header | Where-Object { $_.Trim() } | ForEach-Object {
    $name, $command = $_.Trim() -split '\s+', 2
    "Remove-Item -Force -ErrorAction Ignore -LiteralPath 'Alias:/$name'"
    "function Global:$name { $command @args }"
  }
}

#: ajeetdsouza/zoxide
Use-CachedInit zoxide { zoxide init --cmd=cd powershell }

if ($PSVersionTable.PSVersion -ge [version]"7.4") {
  #: PSReadLine (must be loaded before atuin, which depends on it)
  Import-Module PSReadLine -ErrorAction SilentlyContinue

  #: atuinsh/atuin
  Use-CachedInit atuin { atuin init powershell }

  #: starship/starship
  Use-CachedInit starship { starship init powershell --print-full-init }
}
#: }}}
