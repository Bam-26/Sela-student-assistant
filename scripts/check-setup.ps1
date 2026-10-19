# Quick check that everything the overnight builder needs is installed.
# Usage: powershell -ExecutionPolicy Bypass -File .\scripts\check-setup.ps1
$ok = $true
function Check([string]$Name, [string]$Cmd, [string]$VersionArgs, [string]$Hint) {
  $c = Get-Command $Cmd -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($null -eq $c) {
    Write-Host ("[X] {0} not found. {1}" -f $Name, $Hint) -ForegroundColor Red
    $script:ok = $false
    return
  }
  $v = (& $Cmd $VersionArgs.Split(' ') 2>&1 | Select-Object -First 1)
  Write-Host ("[OK] {0}: {1}" -f $Name, $v) -ForegroundColor Green
}
Check 'Git'         'git'     '--version' 'Install: winget install --id Git.Git -e'
Check 'Flutter'     'flutter' '--version' 'See MULAI-DI-SINI.md step 2 (and open a NEW terminal after editing PATH)'
Check 'Dart'        'dart'    '--version' 'Comes with Flutter (C:\src\flutter\bin)'
Check 'Claude Code' 'claude'  '--version' 'Install: irm https://claude.ai/install.ps1 | iex  (then open a NEW terminal)'

$root = Split-Path -Parent $PSScriptRoot
if ($root -match ' ') {
  Write-Host "[!] Project path contains a space: $root  -> move it to e.g. C:\dev\sela" -ForegroundColor Yellow
  $ok = $false
} else {
  Write-Host "[OK] Project folder: $root" -ForegroundColor Green
}
if ($ok) {
  Write-Host "`nAll set. Next: log in to Claude Code once (MULAI-DI-SINI.md step 5), then start the builder." -ForegroundColor Cyan
} else {
  Write-Host "`nFix the items above, open a new PowerShell window, and run this check again." -ForegroundColor Yellow
}
