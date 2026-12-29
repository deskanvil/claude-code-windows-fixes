---
name: windows-fixes
description: Known fixes for Claude Code and Codex problems on Windows 11. Use when the user is on Windows and a screenshot won't paste, a hook fails with exit code 126 or never runs, black terminal windows keep popping up, ".claude.json is corrupted" appears, sessions use a lot of memory, they can't tell which session is waiting, the 5-hour limit drains after a break, Codex still says "You've hit your usage limit" after a reset, the Codex notification sound won't stop, or the Codex Chrome extension reports a missing resourcesPath.
---

# Windows fixes for Claude Code and Codex

Last checked: December 29, 2026. Both tools change often. If their own docs or changelog say something newer, trust those.

## How to help

1. Match the user's problem to one section below. If none fits, say so and troubleshoot normally. Don't force a match.
2. Give the short answer first.
3. Commands that only read may be run to find the cause. Before you change a settings file, show the change, make a backup copy next to the file, and ask.
4. Say how to undo each change.
5. Each section ends with the page it comes from. Give that link only if the user wants more detail.

## A screenshot won't paste

- In Claude Code and in Codex CLI, press **Alt+V**, not Ctrl+V. Windows Terminal keeps Ctrl+V for pasting text. In Claude Code, `[Image #1]` appears when it worked.
- If Alt+V does nothing, skip the clipboard and give the path of the image file in the prompt.
- Copy the path of the newest saved screenshot:

```powershell
Get-ChildItem (Join-Path ([Environment]::GetFolderPath('MyPictures')) 'Screenshots') -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName | Set-Clipboard
```

- "No image found in clipboard": one user fixed it by starting `claude` in a normal folder instead of `C:\Windows\System32`.
- Codex can take the image at the start: `codex -i "C:\path\error.png" "Explain this error"`

Source: https://deskanvil.com/fixes/paste-screenshot-claude-code-windows/

## A hook fails or never runs

- `exit code 126` or `Is a directory`: hooks often run through Git Bash, even when Claude Code was started from PowerShell. Bash mangles backslashes, spaces in paths and variables such as `$_`. Put the code in a `.ps1` file, set `"shell": "powershell"` on the hook and call the file with `powershell.exe -NoProfile -ExecutionPolicy Bypass -File`.
- A `Stop` hook never runs: remove `matcher` from it. On one Windows 11 PC, a `matcher` on `Stop` made Claude Code skip the hook without a message.
- The hook is a `.sh` file: save it with LF line endings, not CRLF.
- A missing comma in `settings.json` makes Claude Code ignore the whole file. Check that the JSON is valid.

Source: https://deskanvil.com/fixes/claude-code-hooks-windows-alerts/

## Black terminal windows keep popping up

Part of this is an open problem in Claude Code, so no single setting stops all of them. Find out which program opens them first. Look at the parent process of new console programs (`Win32_Process`, `ParentProcessId`):

| Started by | Likely source | What to try |
|---|---|---|
| `claude.exe` | Claude Code, a hook, the status line or an MCP server | Switch off one thing at a time: MCP servers in `/mcp`, then hooks and status line with `"disableAllHooks": true` |
| `Code.exe`, no `claude.exe` | VS Code or an extension | Update the Claude Code extension. A fix came in 2.1.271 |
| `svchost.exe` first, neither `claude.exe` nor `WindowsTerminal.exe` | Usually a scheduled task | Look for it in Task Scheduler |

`disableAllHooks` also switches off hooks that protect the user. Use it only as a short test and turn it back.

Source: https://deskanvil.com/fixes/claude-code-terminal-windows-popping-up/

## ".claude.json is corrupted"

Don't choose reset yet. Claude Code keeps only the five newest backups, so save them first.

1. Close all other Claude Code sessions: terminals, VS Code, the desktop app.
2. Copy `%USERPROFILE%\.claude.json` and the folder `%USERPROFILE%\.claude\backups` to a new folder, for example `%USERPROFILE%\claude-json-rescue`.
3. Pick the newest `.claude.json.backup` file that starts with `{`, ends with `}` and is about as big as the others.
4. With the user's OK, copy it over `%USERPROFILE%\.claude.json`.
5. Start one session. If the message is gone, run `claude update`. Since 2.1.332, Claude Code no longer reports the file as corrupted just because another session is saving it.

These files contain account details. Don't print their contents. Tell the user to delete the rescue folder once everything works. To undo, copy the broken file back from it.

Source: https://deskanvil.com/fixes/claude-json-corrupted-multiple-sessions/

## Sessions use a lot of memory

- What to expect: seven open sessions on a Windows 11 PC with 16 GB took 270 to 445 MB each, 2.8 GB together, measured December 26, 2026. Idle ones were hardly smaller.
- List them. "Committed" is the number to watch, Task Manager shows less:

```powershell
Get-Process claude -ErrorAction SilentlyContinue | Where-Object { $_.PrivateMemorySize64 -gt 50MB } | Sort-Object StartTime | Select-Object Id, StartTime, @{ n = 'Committed (MB)'; e = { [math]::Round($_.PrivateMemorySize64 / 1MB) } }
```

- Close one without losing the chat: `/exit`, later `claude --resume` in the same folder. Never end a session for the user.
- Older than 2.1.340: update. The changelog lists about a quarter less memory per session on Windows.

Source: https://deskanvil.com/fixes/claude-code-memory-usage-windows/

## Which session is waiting?

```powershell
(claude agents --json | ConvertFrom-Json) | Sort-Object status -Descending | Format-Table name, status, waitingFor
```

`waiting` needs the user, `idle` has usually finished, `busy` is still working. `/rename` gives a session a clear name. Codex shows `[ ! ] Action Required` in its tab title.

Source: https://deskanvil.com/fixes/which-claude-code-session-is-waiting/

## The 5-hour limit drains after a break

Every message sends the whole conversation again. On Pro and Max plans the cache that makes this cheap lasts one hour. After a longer break in a long chat:

1. Switch to a small model. The cache is gone already, so this costs nothing extra now.
2. Run `/compact` with a short note on what to keep.
3. Switch back.

Away for less than an hour: carry on and don't switch models.

Source: https://deskanvil.com/fixes/claude-code-compact-cache/

## Codex says "You've hit your usage limit" after the reset

- The message may be old. Check the real numbers with `/status` in Codex or at https://chatgpt.com/codex/settings/usage
- Room in every limit: send one short message. If Codex answers, the limit was already gone.
- Weekly limit used up: it is real. A new 5-hour window doesn't refill the week.
- Room, but Codex still refuses: try Codex somewhere else (terminal, app, web), then contact OpenAI Support.

Source: https://deskanvil.com/fixes/codex-limit-reached-after-reset/

## The Codex notification sound won't stop

Muting the app in the volume mixer doesn't work. Users found that a hidden PowerShell plays the sound.

- Desktop app: **Settings > General > Notifications > Notification sound > None**. The setting came with version 26.917.
- Terminal: in `%USERPROFILE%\.codex\config.toml`, set `notifications = false` under `[tui]`. If `[tui]` is already there, use that one, never add a second. Undo: `true`.

Source: https://deskanvil.com/fixes/codex-notification-sound-windows/

## Codex Chrome extension: "missing required path resourcesPath"

After an app update, two files can still point to the old version's folder. Reinstalling doesn't clear that.

1. Find the installed folder:

```powershell
Join-Path (Get-AppxPackage -Name 'OpenAI.Codex').InstallLocation 'app\resources'
```

2. Back up `%USERPROFILE%\.codex\chrome-native-hosts-v2.json` and `%LOCALAPPDATA%\OpenAI\Codex\chrome-native-hosts-v2.json`.
3. In both, change only the value of `resourcesPath` to that folder. In JSON, every backslash is written twice.
4. Open the side panel in Chrome again. If the error is still there, restart the Codex app.

Source: https://deskanvil.com/fixes/codex-chrome-resourcespath/
