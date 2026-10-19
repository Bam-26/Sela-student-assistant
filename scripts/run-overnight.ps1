<#
  Sela overnight builder
  ----------------------
  Runs Claude Code (headless, `claude -p`) once per increment in increments/NN-*.md,
  checks the result with flutter analyze + flutter test, commits when green,
  retries with the error log when red, waits out usage limits (5-hour / weekly),
  then optionally keeps doing small "polish" passes until a given time.

  Usage (from the project folder, in Windows PowerShell):
    powershell -ExecutionPolicy Bypass -File .\scripts\run-overnight.ps1 -PolishUntil 07:30

  Safe to stop (Ctrl+C) and start again: finished increments are remembered in .autobuild\state.
  Compatible with Windows PowerShell 5.1 and PowerShell 7.
#>
param(
  [int]$MaxAttempts = 4,             # tries per increment before moving on
  [int]$ClaudeTimeoutMinutes = 150,  # hard cap for one Claude run
  [int]$GateTimeoutMinutes = 30,     # cap for each flutter command
  [string]$PolishUntil = "",         # e.g. "07:30" -> keep polishing until then (local time)
  [string]$Model = "",               # optional: pass --model to claude (empty = your default)
  [string]$Only = "",                # optional: run just one increment id, e.g. "03-timetable"
  [switch]$SkipCreate                # don't run flutter create (debug)
)

$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
$OnWindows = ($PSVersionTable.PSVersion.Major -lt 6) -or $IsWindows
$Utf8 = New-Object System.Text.UTF8Encoding $false

$Auto      = Join-Path $Root '.autobuild'
$Logs      = Join-Path $Auto 'logs'
$State     = Join-Path $Auto 'state'
$BuildLog  = Join-Path $Root 'docs/build-log'
$Progress  = Join-Path $Auto 'PROGRESS.md'
$Blocked   = Join-Path $Auto 'BLOCKED.md'
$RunnerLog = Join-Path $Logs 'runner.log'
foreach ($d in @($Auto, $Logs, $State, $BuildLog)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }

$env:CLAUDE_CODE_RETRY_WATCHDOG = '1'   # keep retrying overloaded/429 instead of failing fast
$script:PermFlag = '--dangerously-skip-permissions'
$script:Events = New-Object System.Collections.ArrayList
$script:QuickFails = 0
$script:CarryNote = ''

# ---------------------------------------------------------------- helpers
function Write-Text([string]$Path, [string]$Text) { [System.IO.File]::WriteAllText($Path, $Text, $Utf8) }
function Add-Text([string]$Path, [string]$Text)   { [System.IO.File]::AppendAllText($Path, $Text + [Environment]::NewLine, $Utf8) }

function Log([string]$Msg, [string]$Color = 'Gray') {
  $line = "[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Msg
  Write-Host $line -ForegroundColor $Color
  Add-Text $RunnerLog $line
}

function Note-Event([string]$Msg) {
  [void]$script:Events.Add(("{0}  {1}" -f (Get-Date -Format 'HH:mm'), $Msg))
  Update-Progress
}

function Keep-Awake {
  if (-not $OnWindows) { return }
  try {
    if (-not ('SelaSleep' -as [type])) {
      Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class SelaSleep { [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f); }
"@
    }
    # ES_CONTINUOUS | ES_SYSTEM_REQUIRED : keep the PC from sleeping while this script runs
    [void][SelaSleep]::SetThreadExecutionState([uint32]2147483649)
  } catch { Log "Could not set keep-awake: $_" 'Yellow' }
}

function Resolve-Cmd([string]$Name) {
  $c = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($null -eq $c) { return $null }
  return $c.Source
}

# Run a program with a timeout, capture stdout+stderr to a log file. Returns @{Code; Output; TimedOut}
function Invoke-Logged([string]$Exe, [string]$Arguments, [string]$LogFile, [int]$TimeoutMinutes, [string]$Label) {
  $psi = New-Object System.Diagnostics.ProcessStartInfo
  $ext = [System.IO.Path]::GetExtension($Exe).ToLowerInvariant()
  if ($OnWindows -and ($ext -eq '.cmd' -or $ext -eq '.bat')) {
    $psi.FileName = 'cmd.exe'
    $psi.Arguments = '/d /s /c ""' + $Exe + '" ' + $Arguments + '"'
  } elseif ($OnWindows -and $ext -eq '.ps1') {
    $psi.FileName = 'powershell.exe'
    $psi.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $Exe + '" ' + $Arguments
  } else {
    $psi.FileName = $Exe
    $psi.Arguments = $Arguments
  }
  $psi.WorkingDirectory = $Root
  $psi.UseShellExecute = $false
  $psi.RedirectStandardOutput = $true
  $psi.RedirectStandardError = $true
  $psi.RedirectStandardInput = $true
  $psi.StandardOutputEncoding = $Utf8
  $psi.StandardErrorEncoding = $Utf8
  $psi.CreateNoWindow = $true

  $p = [System.Diagnostics.Process]::Start($psi)
  $p.StandardInput.Close()
  $outTask = $p.StandardOutput.ReadToEndAsync()
  $errTask = $p.StandardError.ReadToEndAsync()
  $started = Get-Date
  $timedOut = $false
  while (-not $p.WaitForExit(60000)) {
    $mins = [int]((Get-Date) - $started).TotalMinutes
    if ($mins -ge $TimeoutMinutes) {
      $timedOut = $true
      Log "$Label timed out after $mins min - stopping it" 'Yellow'
      if ($OnWindows) { & taskkill.exe /T /F /PID $p.Id 2>&1 | Out-Null } else { try { $p.Kill() } catch {} }
      [void]$p.WaitForExit(30000)
      break
    }
    if ($mins -gt 0 -and ($mins % 10) -eq 0) { Log "$Label still working ($mins min)..." 'DarkGray' }
  }
  $out = ''
  try { $out = $outTask.Result + [Environment]::NewLine + $errTask.Result } catch {}
  Write-Text $LogFile $out
  $code = -1
  if (-not $timedOut) { try { $code = $p.ExitCode } catch {} }
  return @{ Code = $code; Output = $out; TimedOut = $timedOut }
}

function Tail([string]$Text, [int]$Lines = 150) {
  $arr = $Text -split "`r?`n"
  if ($arr.Count -le $Lines) { return ($arr -join "`n") }
  return ($arr[($arr.Count - $Lines)..($arr.Count - 1)] -join "`n")
}

# ------------------------------------------------------- usage-limit handling
function Get-LimitWaitSeconds([string]$Text) {
  # Returns seconds to wait if the text looks like a usage/rate limit, else 0.
  if ($Text -notmatch '(?i)(hit your (session|weekly|opus|sonnet|fable) limit|usage limit|limit reached|rate.?limit|request rejected \(429\)|temporarily limiting requests)') { return 0 }
  $now = Get-Date
  $m = [regex]::Match($Text, '(?i)resets\s+(?:(?<day>mon|tue|wed|thu|fri|sat|sun)[a-z]*\s+)?(?<h>\d{1,2})(?::(?<m>\d{2}))?\s*(?<ap>am|pm)?')
  if (-not $m.Success) { return 20 * 60 }
  $h = [int]$m.Groups['h'].Value
  $mi = 0; if ($m.Groups['m'].Success) { $mi = [int]$m.Groups['m'].Value }
  $ap = $m.Groups['ap'].Value.ToLowerInvariant()
  if ($ap -eq 'pm' -and $h -lt 12) { $h += 12 }
  if ($ap -eq 'am' -and $h -eq 12) { $h = 0 }
  if ($h -gt 23) { return 20 * 60 }
  $target = $now.Date.AddHours($h).AddMinutes($mi)
  if ($m.Groups['day'].Success) {
    $names = @('sun','mon','tue','wed','thu','fri','sat')
    $want = [array]::IndexOf($names, $m.Groups['day'].Value.Substring(0,3).ToLowerInvariant())
    $diff = ($want - [int]$now.DayOfWeek + 7) % 7
    $target = $target.AddDays($diff)
    if ($target -le $now) { $target = $target.AddDays(7) }
  } elseif ($target -le $now) {
    # reset time just passed (clock skew) -> short wait; otherwise it means tomorrow
    if (($now - $target).TotalMinutes -lt 20) { return 180 }
    $target = $target.AddDays(1)
  }
  $secs = [int]($target - $now).TotalSeconds + 180   # +3 min buffer
  if ($secs -lt 120) { $secs = 120 }
  if ($secs -gt 8 * 3600) { $secs = 8 * 3600 }
  return $secs
}

function Wait-WithCountdown([int]$Seconds, [string]$Why) {
  $until = (Get-Date).AddSeconds($Seconds)
  Log ("{0} - waiting until {1:HH:mm} ({2} min), then continuing automatically" -f $Why, $until, [int]($Seconds / 60)) 'Yellow'
  Note-Event ("Paused for usage limit until {0:HH:mm}" -f $until)
  while ((Get-Date) -lt $until) {
    Keep-Awake
    Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]($until - (Get-Date)).TotalSeconds)))
  }
  Log "Resuming after wait" 'Green'
}

# ---------------------------------------------------------------- claude
function Invoke-Claude([string]$PromptText, [string]$Tag) {
  $promptFile = Join-Path $Auto 'current-prompt.md'
  Write-Text $promptFile $PromptText
  $instruction = 'Read the file .autobuild/current-prompt.md and carry out every instruction in it completely. Nobody is available to answer questions: decide yourself following CLAUDE.md and docs/DECISIONS.md.'
  while ($true) {
    $cargs = '-p "' + $instruction + '" ' + $script:PermFlag
    if ($Model -ne '') { $cargs += ' --model ' + $Model }
    $logFile = Join-Path $Logs ("{0}-claude-{1:yyyyMMdd-HHmmss}.log" -f $Tag, (Get-Date))
    Log "Claude working on $Tag ..." 'Cyan'
    $t0 = Get-Date
    $r = Invoke-Logged $script:ClaudeExe $cargs $logFile $ClaudeTimeoutMinutes "Claude[$Tag]"
    $out = $r.Output

    if ($out -match '(?i)(unknown option|unexpected argument|error: unknown).*dangerously' -and $script:PermFlag -eq '--dangerously-skip-permissions') {
      Log 'This Claude Code version rejected --dangerously-skip-permissions; switching to --permission-mode bypassPermissions' 'Yellow'
      $script:PermFlag = '--permission-mode bypassPermissions'
      continue
    }
    if ($out -match '(?i)(not logged in|please run /login|invalid api key|login expired|oauth token (revoked|has expired))') {
      Log 'Claude Code is not logged in / login expired. Cannot continue unattended.' 'Red'
      Add-Text $Blocked ("- {0:yyyy-MM-dd HH:mm} STOPPED: Claude Code login problem. Run 'claude' once, /login, then start the script again." -f (Get-Date))
      Note-Event 'STOPPED: Claude Code needs login'
      exit 2
    }
    $wait = 0
    if (-not $r.TimedOut) { $wait = Get-LimitWaitSeconds $out }
    if ($wait -gt 0 -and $r.Code -ne 0) {
      Wait-WithCountdown $wait 'Usage limit reached'
      continue
    }
    if ($wait -gt 0 -and $r.Code -eq 0 -and $out.Length -lt 600) {
      # short successful-looking output that is only a limit message
      Wait-WithCountdown $wait 'Usage limit reached'
      continue
    }
    $quick = ((Get-Date) - $t0).TotalSeconds -lt 120
    if ($quick -and $r.Code -ne 0 -and $script:QuickFails -lt 6) {
      $script:QuickFails++
      Log ("Claude exited quickly with code {0} (network/service problem?). Retrying in 5 min ({1}/6). Output: {2}" -f $r.Code, $script:QuickFails, (Tail $out 5)) 'Yellow'
      Start-Sleep -Seconds 300
      continue
    }
    $script:QuickFails = 0
    return $r
  }
}

# ---------------------------------------------------------------- gate
function Invoke-Gate([string]$Tag) {
  $log = Join-Path $Logs ("{0}-gate-{1:yyyyMMdd-HHmmss}.log" -f $Tag, (Get-Date))
  $all = ''
  $steps = New-Object System.Collections.ArrayList
  [void]$steps.Add(@('pub get', $script:FlutterExe, 'pub get'))
  $pubspec = Join-Path $Root 'pubspec.yaml'
  if ((Test-Path $pubspec) -and ((Get-Content $pubspec -Raw) -match 'build_runner')) {
    [void]$steps.Add(@('build_runner', $script:DartExe, 'run build_runner build --delete-conflicting-outputs'))
  }
  [void]$steps.Add(@('analyze', $script:FlutterExe, 'analyze --no-fatal-infos --no-fatal-warnings'))
  [void]$steps.Add(@('test', $script:FlutterExe, 'test --reporter expanded'))
  foreach ($s in $steps) {
    $stepLog = $log + '.' + ($s[0] -replace ' ', '_')
    $r = Invoke-Logged $s[1] $s[2] $stepLog $GateTimeoutMinutes "gate:$($s[0])"
    $all += "`n===== $($s[0]) (exit $($r.Code)) =====`n" + $r.Output
    if ($r.Code -ne 0) {
      Write-Text $log $all
      Log "Gate FAILED at '$($s[0])' for $Tag" 'Red'
      return @{ Ok = $false; Step = $s[0]; Output = $all }
    }
  }
  Write-Text $log $all
  Log "Gate passed for $Tag" 'Green'
  return @{ Ok = $true; Step = ''; Output = $all }
}

# ---------------------------------------------------------------- git
function Invoke-Git([string]$GitArgs) {
  $r = Invoke-Logged $script:GitExe $GitArgs (Join-Path $Logs 'git-last.log') 5 'git'
  return $r
}
function Commit-All([string]$Message) {
  [void](Invoke-Git 'add -A')
  $r = Invoke-Git ('commit -q -m "' + ($Message -replace '"', "'") + '"')
  $h = (Invoke-Git 'rev-parse --short HEAD').Output.Trim()
  if ($r.Code -eq 0) { Log "Committed $h : $Message" 'Green' } else { Log "Nothing to commit ($Message)" 'DarkGray' }
  return $h
}

# ---------------------------------------------------------------- progress file
function Update-Progress {
  $lines = New-Object System.Collections.ArrayList
  [void]$lines.Add('# Sela overnight build - progress')
  [void]$lines.Add('')
  [void]$lines.Add(("Updated: {0:yyyy-MM-dd HH:mm}" -f (Get-Date)))
  [void]$lines.Add('')
  [void]$lines.Add('| Increment | Status | Attempts |')
  [void]$lines.Add('|---|---|---|')
  foreach ($inc in (Get-ChildItem (Join-Path $Root 'increments') -Filter '*.md' | Where-Object { $_.Name -match '^\d\d-' } | Sort-Object Name)) {
    $id = $inc.BaseName
    $st = 'pending'; $att = '0'
    $sf = Join-Path $State "$id.status"; $af = Join-Path $State "$id.attempts"
    if (Test-Path $sf) { $st = (Get-Content $sf -Raw).Trim() }
    if (Test-Path $af) { $att = (Get-Content $af -Raw).Trim() }
    [void]$lines.Add("| $id | $st | $att |")
  }
  [void]$lines.Add('')
  [void]$lines.Add('## Timeline')
  foreach ($e in $script:Events) { [void]$lines.Add("- $e") }
  [void]$lines.Add('')
  [void]$lines.Add('Details: summaries in docs/build-log/, raw logs in .autobuild/logs/, problems in .autobuild/BLOCKED.md')
  Write-Text $Progress ($lines -join "`n")
}

function Build-Prompt([string]$Id, [string]$Body, [int]$Attempt, [string]$FailTail, [string]$SummaryRel) {
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine("# Task for this run: $Id (attempt $Attempt of $MaxAttempts)")
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine("You are running unattended. Follow CLAUDE.md. When finished, write ``$SummaryRel`` starting with ``STATUS: DONE`` (or ``STATUS: PARTIAL``).")
  [void]$sb.AppendLine('The runner will then run: flutter pub get, build_runner (if used), flutter analyze --no-fatal-infos --no-fatal-warnings, flutter test. All must pass.')
  [void]$sb.AppendLine('Do not run git commit/reset/push. Do not edit scripts/, increments/, test/fixtures/.')
  [void]$sb.AppendLine('')
  if ($script:CarryNote -ne '') {
    [void]$sb.AppendLine('## Heads-up from the runner')
    [void]$sb.AppendLine($script:CarryNote)
    [void]$sb.AppendLine('')
  }
  if ($FailTail -ne '') {
    [void]$sb.AppendLine('## The previous attempt did not pass. Fix this first')
    [void]$sb.AppendLine('The code from the previous attempt is still in the working tree. Continue from it; do not start over.')
    [void]$sb.AppendLine('Last lines of the failing check:')
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine($FailTail)
    [void]$sb.AppendLine('```')
    [void]$sb.AppendLine('')
  }
  [void]$sb.AppendLine('---')
  [void]$sb.AppendLine($Body)
  return $sb.ToString()
}

# ================================================================ preflight
Log '=== Sela overnight builder starting ===' 'Cyan'
Keep-Awake
$script:ClaudeExe  = Resolve-Cmd 'claude'
$script:FlutterExe = Resolve-Cmd 'flutter'
$script:DartExe    = Resolve-Cmd 'dart'
$script:GitExe     = Resolve-Cmd 'git'
$missing = @()
if (-not $script:ClaudeExe)  { $missing += 'claude (Claude Code)' }
if (-not $script:FlutterExe) { $missing += 'flutter' }
if (-not $script:DartExe)    { $missing += 'dart (comes with Flutter)' }
if (-not $script:GitExe)     { $missing += 'git' }
if ($missing.Count -gt 0) {
  Log ("Missing on PATH: " + ($missing -join ', ') + ". See MULAI-DI-SINI.md.") 'Red'
  exit 1
}
Log "claude  : $script:ClaudeExe"
Log "flutter : $script:FlutterExe"
Log "git     : $script:GitExe"

if (-not (Test-Path (Join-Path $Root '.git'))) {
  [void](Invoke-Git 'init -q')
  Log 'Initialized git repository'
}
if ((Invoke-Git 'config user.email').Output.Trim() -eq '') {
  [void](Invoke-Git 'config user.email "sela-autobuild@local"')
  [void](Invoke-Git 'config user.name "Sela Autobuild"')
}

if (-not $SkipCreate -and -not (Test-Path (Join-Path $Root 'pubspec.yaml'))) {
  Log 'Creating Flutter project (flutter create) ...' 'Cyan'
  $r = Invoke-Logged $script:FlutterExe 'create --org com.gartt --project-name sela --platforms android,ios .' (Join-Path $Logs 'flutter-create.log') 30 'flutter create'
  if ($r.Code -ne 0) {
    Log 'flutter create failed - see .autobuild/logs/flutter-create.log' 'Red'
    exit 1
  }
}
$gi = Join-Path $Root '.gitignore'
if (-not (Test-Path $gi) -or -not ((Get-Content $gi -Raw) -match '(?m)^\.autobuild/')) { Add-Text $gi "`n# overnight builder runtime files`n.autobuild/" }
[void](Commit-All 'chore: project scaffold and build plan')
Note-Event 'Started'

# ================================================================ increments
$incs = Get-ChildItem (Join-Path $Root 'increments') -Filter '*.md' | Where-Object { $_.Name -match '^\d\d-' } | Sort-Object Name
foreach ($inc in $incs) {
  $id = $inc.BaseName
  if ($Only -ne '' -and $id -ne $Only) { continue }
  $statusFile = Join-Path $State "$id.status"
  $attemptFile = Join-Path $State "$id.attempts"
  if (Test-Path $statusFile) {
    $st = (Get-Content $statusFile -Raw).Trim()
    if ($st -eq 'done' -or $st -eq 'partial') { Log "Skipping $id ($st earlier)" 'DarkGray'; continue }
  }
  $body = Get-Content $inc.FullName -Raw
  $summaryRel = "docs/build-log/$id.md"
  $summaryPath = Join-Path $Root $summaryRel
  $failTail = ''
  $attempt = 0
  if (Test-Path $attemptFile) { $attempt = [int](Get-Content $attemptFile -Raw).Trim() }
  Note-Event "Started $id"
  $finished = $false

  while ($attempt -lt $MaxAttempts) {
    $attempt++
    Write-Text $attemptFile "$attempt"
    Write-Text $statusFile 'in progress'
    Update-Progress
    if (Test-Path $summaryPath) { Remove-Item $summaryPath -Force }
    $prompt = Build-Prompt $id $body $attempt $failTail $summaryRel
    $cr = Invoke-Claude $prompt $id
    if ($cr.TimedOut) { Log "Claude run for $id timed out; gating whatever exists" 'Yellow' }

    $gate = Invoke-Gate $id
    $summaryOk = (Test-Path $summaryPath) -and ((Get-Content $summaryPath -Raw) -match 'STATUS:\s*DONE')
    if ($gate.Ok -and $summaryOk) {
      $h = Commit-All "feat($id): increment complete"
      Write-Text $statusFile 'done'
      Note-Event "DONE $id (attempt $attempt, commit $h)"
      $script:CarryNote = ''
      $finished = $true
      break
    }
    if ($gate.Ok -and -not $summaryOk) {
      $failTail = 'All checks passed, but the summary file ' + $summaryRel + ' is missing or does not say STATUS: DONE. Finish any remaining scope of this increment, then write the summary.'
    } else {
      $failTail = Tail $gate.Output 150
    }
    Log "$id attempt $attempt not done yet" 'Yellow'
    Note-Event "$id attempt $attempt failed at '$($gate.Step)'"
  }

  if (-not $finished) {
    $h = Commit-All "wip($id): incomplete after $MaxAttempts attempts (see .autobuild/BLOCKED.md)"
    Write-Text $statusFile 'partial'
    Add-Text $Blocked ("- {0:yyyy-MM-dd HH:mm} {1}: not green after {2} attempts. Last failure:`n```````n{3}`n``````" -f (Get-Date), $id, $MaxAttempts, (Tail $failTail 40))
    Note-Event "PARTIAL $id - moved on (commit $h)"
    $script:CarryNote = "Increment $id could not be finished (see docs/build-log/$id.md and .autobuild/BLOCKED.md). The test suite may currently be failing because of it. Make the WHOLE suite green as part of this run (fix or finish what $id left broken, keeping its intent), then do your own increment."
  }
}

# ================================================================ polish loop
if ($PolishUntil -ne '' -and $Only -eq '') {
  $parts = $PolishUntil.Split(':')
  $deadline = (Get-Date).Date.AddHours([int]$parts[0]).AddMinutes([int]$parts[1])
  if ($deadline -le (Get-Date)) { $deadline = $deadline.AddDays(1) }
  Log ("Polish passes until {0:yyyy-MM-dd HH:mm}" -f $deadline) 'Cyan'
  $polishBody = Get-Content (Join-Path $Root 'increments/polish-loop.md') -Raw
  $n = (Get-ChildItem $BuildLog -Filter 'polish-*.md' -ErrorAction SilentlyContinue | Measure-Object).Count
  $consecutiveFails = 0
  while ((Get-Date) -lt $deadline -and $consecutiveFails -lt 4) {
    $n++
    $tag = "polish-$n"
    $summaryRel = "docs/build-log/$tag.md"
    $summaryPath = Join-Path $Root $summaryRel
    $before = (Invoke-Git 'rev-parse HEAD').Output.Trim()
    $cr = Invoke-Claude (Build-Prompt $tag $polishBody 1 '' $summaryRel) $tag
    $gate = Invoke-Gate $tag
    $ok = $gate.Ok -and (Test-Path $summaryPath) -and ((Get-Content $summaryPath -Raw) -match 'STATUS:\s*DONE')
    if ($ok) {
      $h = Commit-All "polish: pass $n"
      Note-Event "Polish pass $n committed ($h)"
      $consecutiveFails = 0
    } else {
      Log "Polish pass $n failed the gate - reverting to $before" 'Yellow'
      [void](Invoke-Git ('reset -q --hard ' + $before))
      [void](Invoke-Git 'clean -q -fd')
      Note-Event "Polish pass $n reverted"
      $consecutiveFails++
    }
  }
}

Note-Event 'Finished'
Log '=== All done. Open .autobuild/PROGRESS.md ===' 'Green'
