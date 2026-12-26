# Watches for 60 seconds which console programs start, and what started them. Keep working as usual meanwhile.
# Read "Started by" from left to right: bash.exe < claude.exe means Claude Code started bash.
# Changes: nothing, and it needs no admin rights. Nothing to undo.
# Want the time and the full command of each one? Paste this whole text into PowerShell instead of running the file. Then type:
#   $starts | Format-List Time, Program, StartedBy, CommandLine
# Look before you share that second list. Commands can contain API keys, passwords and your user name.
# Guide: https://deskanvil.com/fixes/claude-code-terminal-windows-popping-up/
$starts = & {
  $watch = 'cmd','powershell','pwsh','conhost','OpenConsole','WindowsTerminal','node','python','git','bash','sh','gh','uvx','bun'
  $seen = @{}; $firstPass = $true; $end = (Get-Date).AddSeconds(60)
  Write-Host 'Watching for 60 seconds. Keep working as usual.'
  while ((Get-Date) -lt $end) {
    $fresh = foreach ($p in Get-CimInstance Win32_Process -Property ProcessId, ParentProcessId, Name, CommandLine, CreationDate) {
      $old = $seen[[int]$p.ProcessId]
      if (-not $old -or $old.CreationDate -ne $p.CreationDate) { $seen[[int]$p.ProcessId] = $p; $p }
    }
    if (-not $firstPass) {
      foreach ($p in $fresh) {
        if ($watch -notcontains ($p.Name -replace '\.exe$')) { continue }
        $chain = @(); $parent = $seen[[int]$p.ParentProcessId]
        while ($parent -and $chain.Count -lt 8) { $chain += $parent.Name; $parent = $seen[[int]$parent.ParentProcessId] }
        if (-not $chain) { $chain = '(already closed)' }
        [pscustomobject]@{ Time = '{0:HH:mm:ss}' -f $p.CreationDate; Program = $p.Name; StartedBy = $chain -join ' < '; CommandLine = $p.CommandLine }
      }
    }
    $firstPass = $false
    Start-Sleep -Milliseconds 100
  }
}
$starts | Group-Object Program, StartedBy | Sort-Object Count -Descending |
  Select-Object Count, @{ n = 'Program'; e = { $_.Group[0].Program } }, @{ n = 'Started by'; e = { $_.Group[0].StartedBy } } |
  Format-Table -AutoSize -Wrap
