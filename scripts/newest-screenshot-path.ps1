# Copies the full path of your newest screenshot. Then press Ctrl+V in Claude Code or Codex.
# It reads the Screenshots folder inside your Pictures folder, wherever Windows keeps it.
# Changes: only the clipboard. Undo: copy something else.
# Guide: https://deskanvil.com/fixes/paste-screenshot-claude-code-windows/
Get-ChildItem (Join-Path ([Environment]::GetFolderPath('MyPictures')) 'Screenshots') -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName | Set-Clipboard
