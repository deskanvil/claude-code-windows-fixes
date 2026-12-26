# Lists your open Claude Code sessions: start time, memory and CPU minutes.
# "Committed" is the number to watch. The small helper process of each session is left out.
# Changes: nothing, it only reads the list of running programs. Nothing to undo.
# Guide: https://deskanvil.com/fixes/claude-code-memory-usage-windows/
Get-Process claude -ErrorAction SilentlyContinue |
  Where-Object { $_.PrivateMemorySize64 -gt 50MB } |
  Sort-Object StartTime |
  Select-Object Id, StartTime,
    @{ n = 'Where'; e = { if ($_.Path -match 'WindowsApps|AnthropicClaude|Claude\\claude-code') { 'desktop app' } elseif ($_.Path -like '*\extensions\*') { 'VS Code' } else { 'terminal' } } },
    @{ n = 'In RAM (MB)'; e = { [math]::Round($_.WorkingSet64 / 1MB) } },
    @{ n = 'Committed (MB)'; e = { [math]::Round($_.PrivateMemorySize64 / 1MB) } },
    @{ n = 'CPU minutes'; e = { [math]::Round($_.TotalProcessorTime.TotalMinutes, 1) } } |
  Format-Table -AutoSize
