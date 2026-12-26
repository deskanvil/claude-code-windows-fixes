# For "Claude configuration file ... .claude.json is corrupted". Step 2 of 2, after claude-json-save-backups.ps1.
# Put the file name you picked from the list between the quotes in the line that starts with $backup. Save, then run it.
# Changes: replaces .claude.json in your user folder with that backup.
# Undo: the file as it was before is still in claude-json-rescue. Copy it back from there.
# Guide: https://deskanvil.com/fixes/claude-json-corrupted-multiple-sessions/
$backup = "PASTE-THE-NAME-HERE"
Copy-Item "$env:USERPROFILE\claude-json-rescue\backups\$backup" "$env:USERPROFILE\.claude.json" -Force
