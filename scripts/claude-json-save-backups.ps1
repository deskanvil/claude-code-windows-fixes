# For "Claude configuration file ... .claude.json is corrupted". Step 1 of 2. Close every Claude Code session first.
# Copies the broken file and all backups to a new folder in your user folder, claude-json-rescue, and lists them.
# In the list, pick the newest .claude.json.backup file where Complete says True and the size looks like the others.
# MCP says True if your own MCP servers are in it.
# Changes: nothing in the originals. Undo: delete the folder claude-json-rescue.
# That folder contains your account details. Don't share it, and delete it once everything works.
# Guide: https://deskanvil.com/fixes/claude-json-corrupted-multiple-sessions/
$safe = "$env:USERPROFILE\claude-json-rescue"
New-Item -ItemType Directory -Force $safe | Out-Null
Copy-Item "$env:USERPROFILE\.claude.json" $safe -Force
Copy-Item "$env:USERPROFILE\.claude\backups" $safe -Recurse -Force
Get-ChildItem $safe -Recurse -Force -File | Sort-Object LastWriteTime -Descending | ForEach-Object {
  $text = "$(Get-Content -LiteralPath $_.FullName -Raw)".Trim()
  [pscustomobject]@{
    Saved    = $_.LastWriteTime
    KB       = [math]::Round($_.Length / 1KB, 1)
    Complete = $text.StartsWith('{') -and $text.EndsWith('}')
    MCP      = $text -match '"mcpServers"\s*:\s*\{\s*"'
    Name     = $_.Name
  }
} | Format-Table -AutoSize
