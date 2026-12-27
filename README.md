# Claude Code and Codex fixes for Windows 11

Built by [Desk Anvil](https://deskanvil.com/) (free, MIT open source).

Short fixes for problems that keep coming up with Claude Code and Codex on Windows 11. The answer comes first. The full guide, with its sources, is one click away.

The [scripts](#the-scripts) are short, and each one says at the top what it does and how to undo it. Commands with `.\scripts\` in them run from the folder of this repository.

Last updated December 27, 2026. Both tools change often. If their own docs say something newer, trust the docs.

**Claude Code**

- [Ctrl+V doesn't paste a screenshot](#claude-code-ctrlv-doesnt-paste-a-screenshot-on-windows)
- [Get a notification when Claude Code is waiting or done](#get-a-notification-when-claude-code-is-waiting-or-done)
- [A hook fails with "exit code 126", or never runs](#claude-code-hook-fails-with-exit-code-126-on-windows-or-never-runs)
- [Black terminal windows keep popping up](#black-terminal-windows-keep-popping-up-while-claude-code-works)
- [".claude.json is corrupted"](#claude-code-says-claudejson-is-corrupted)
- [How much memory does one session use?](#how-much-memory-does-a-claude-code-session-use)
- [One message after a break eats the 5-hour limit](#claude-code-uses-up-the-5-hour-limit-after-a-break)

**Codex**

- ["You've hit your usage limit", even after the reset](#codex-says-youve-hit-your-usage-limit-after-the-reset)
- [Turn off the notification sound](#how-to-turn-off-the-codex-notification-sound-on-windows)
- [Paste a screenshot into Codex CLI](#paste-a-screenshot-into-codex-cli-on-windows)
- [Chrome extension: "missing required path resourcesPath"](#codex-chrome-extension-missing-required-path-resourcespath)

**Claude Code and Codex**

- [Continue a ChatGPT or Gemini chat in Claude Code or Codex](#how-to-continue-a-chatgpt-or-gemini-chat-in-claude-code-or-codex)

---

## Claude Code

### Claude Code: Ctrl+V doesn't paste a screenshot on Windows

Press **Alt+V**, not Ctrl+V. Windows Terminal keeps Ctrl+V for pasting text. When it works, `[Image #1]` appears in your prompt.

If Alt+V does nothing, give Claude Code the file instead. That skips the clipboard:

```
Look at C:\Screenshots\error.png and tell me what's wrong
```

This line copies the path of your newest screenshot. Run it in PowerShell, then press Ctrl+V in Claude Code:

```powershell
Get-ChildItem (Join-Path ([Environment]::GetFolderPath('MyPictures')) 'Screenshots') -File | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName | Set-Clipboard
```

It needs a saved screenshot. Win+PrtScn saves one, and so does Snipping Tool, unless you turned that off. The same line as a file: [`newest-screenshot-path.ps1`](scripts/newest-screenshot-path.ps1).

**"No image found in clipboard"?** One user fixed it by starting `claude` in a normal folder instead of `C:\Windows\System32`.

Full guide: [Can't paste a screenshot in Claude Code on Windows? 3 ways](https://deskanvil.com/fixes/paste-screenshot-claude-code-windows/)

### Get a notification when Claude Code is waiting or done

**The short way:** install our free plugin. In Claude Code 2.1.275 or later:

```
/plugin install deskanvil-windows-alerts --marketplace deskanvil/claude-code-windows-fixes
```

You get a normal Windows 11 notification when a permission question has been waiting for about 6 seconds, when Claude finished a minute ago and you haven't typed since, and when your usage limit is back. What it runs and how to turn things off: [plugin page](plugins/deskanvil-windows-alerts/README.md).

**By hand:** Claude Code can run a small script when it needs your approval, waits for your input or finishes. This one shows a normal Windows 11 notification and needs no extra module. Use one of the two ways, not both.

1. Back up your settings, in PowerShell:

   ```powershell
   Copy-Item "$env:USERPROFILE\.claude\settings.json" "$env:USERPROFILE\.claude\settings.json.bak" -ErrorAction SilentlyContinue
   ```

2. Save [`notify.ps1`](scripts/notify.ps1) as `%USERPROFILE%\.claude\hooks\notify.ps1` (create the `hooks` folder if it isn't there), then test it:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\hooks\notify.ps1" -Title "Claude Code" -Message "Test alert"
   ```

   No banner? Open **Settings > System > Notifications**. Windows PowerShell has to be allowed there, and Do Not Disturb has to be off.

3. Add the `hooks` block from [`notify-hooks.json`](scripts/notify-hooks.json) to `%USERPROFILE%\.claude\settings.json`. If the file already has content, put the block inside the existing `{ }`. If it already has a `hooks` block, add the three entries to that one. Mind the commas: with one missing, Claude Code ignores the whole file and tells you so when it starts.

**Undo:** take the block out again, or put the backup back:

```powershell
Copy-Item "$env:USERPROFILE\.claude\settings.json.bak" "$env:USERPROFILE\.claude\settings.json" -Force
```

Full guide: [Claude Code hooks and waiting alerts on Windows 11](https://deskanvil.com/fixes/claude-code-hooks-windows-alerts/)

### Claude Code hook fails with "exit code 126" on Windows, or never runs

- **`exit code 126` or `Is a directory`:** hooks often run through Git Bash, even when you start Claude Code from PowerShell. Bash mangles backslashes, spaces in paths and PowerShell variables such as `$_`. Put your code in a `.ps1` file, set `"shell": "powershell"` and call the file:

  ```json
  {
    "type": "command",
    "shell": "powershell",
    "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"$env:USERPROFILE/.claude/hooks/notify.ps1\""
  }
  ```

- **A `Stop` hook never runs:** leave out `matcher`. On my own PC, a `matcher` on `Stop` made Claude Code skip the hook without a message.
- **Your hook is a `.sh` file:** save it with LF line endings, not Windows CRLF.

Full guide: [Claude Code hooks and waiting alerts on Windows 11](https://deskanvil.com/fixes/claude-code-hooks-windows-alerts/)

### Black terminal windows keep popping up while Claude Code works

Part of this is an open problem in Claude Code itself, so no single setting stops all of them. But some come from your own hooks, your status line, an MCP server, or a program that has nothing to do with Claude Code. So find out first which program it is.

[`what-opens-terminal-windows.ps1`](scripts/what-opens-terminal-windows.ps1) watches for 60 seconds, then lists which console programs started and what started them. It changes nothing:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\what-opens-terminal-windows.ps1
```

| "Started by" shows | Likely source | What you can do |
|---|---|---|
| `claude.exe` | Claude Code, a hook, your status line or an MCP server | Switch off one thing at a time: MCP servers in `/mcp`, hooks and status line with `"disableAllHooks": true` in `settings.json` |
| `Code.exe`, but no `claude.exe` | VS Code or one of its extensions | Update the Claude Code extension. A fix came in 2.1.271 |
| `svchost.exe` first, no `claude.exe`, no `WindowsTerminal.exe` | Usually a scheduled task | Look for it in Task Scheduler |

`disableAllHooks` also switches off hooks that protect you, so use it only as a quick test. And a start in the list doesn't always mean a window: many programs start hidden.

Full guide: [Claude Code terminal windows keep popping up? Find what opens them](https://deskanvil.com/fixes/claude-code-terminal-windows-popping-up/)

### Claude Code says ".claude.json is corrupted"

Don't reset yet. Claude Code keeps backups of this file, but only the five newest, so save them first.

1. Close every Claude Code session: terminals, VS Code and the desktop app. If Claude Code asks whether to exit or reset, choose exit.
2. Run [`claude-json-save-backups.ps1`](scripts/claude-json-save-backups.ps1). It copies the broken file and all backups to a new folder, `claude-json-rescue`, and lists them:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\claude-json-save-backups.ps1
   ```

   Pick the newest `.claude.json.backup` file where **Complete** says True and the size looks like the others.

3. Put that file name between the quotes in [`claude-json-restore.ps1`](scripts/claude-json-restore.ps1), save it and run it the same way.
4. Start one session. If the message is gone, run `claude update`. Since 2.1.332, Claude Code no longer reports the file as corrupted just because another session is saving it.

Claude Code often prints a line for step 3 itself: `You can manually restore it by running: cp ...`. Paste the part from `cp` on into PowerShell. If it starts with `cp -f`, delete the `-f`.

**Undo:** the broken file is still in `claude-json-rescue`. Delete that folder once everything works, because it contains your account details.

Full guide: [Claude Code ".claude.json is corrupted": get your settings back](https://deskanvil.com/fixes/claude-json-corrupted-multiple-sessions/)

### How much memory does a Claude Code session use?

About 400 MB. On December 26, 2026, I had seven sessions open on a Windows 11 PC with 16 GB. They took 270 to 445 MB each, 2.8 GB together, and the idle ones were hardly smaller. Task Manager shows less, because it only counts what is in RAM at that moment.

[`claude-session-memory.ps1`](scripts/claude-session-memory.ps1) lists your own sessions and changes nothing:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\claude-session-memory.ps1
```

- **Close one without losing the chat:** type `/exit`. Later, run `claude --resume` in the same folder.
- **Older than version 2.1.340?** Update. For Windows, the changelog lists "improved memory use, by about a quarter for each session".
- **Claude Code shows a memory warning?** Close that session and run `claude --continue`.

Full guide: [Claude Code memory usage on Windows 11: 7 open sessions, measured](https://deskanvil.com/fixes/claude-code-memory-usage-windows/)

### Claude Code uses up the 5-hour limit after a break

Every message sends the whole conversation again. On a Pro or Max plan, the cache that makes this cheap lasts one hour. After a longer break, your next message reads everything again at full price. For a long chat:

1. Switch to a small model, such as Haiku 5.5. The cache is gone already, so the switch costs nothing extra now.
2. Run `/compact` with a short note on what to keep:

   ```
   /compact Keep the open bug, the file paths we touched, and the next step.
   ```

3. Switch back to the model you want.

Away for less than an hour? Carry on, and don't switch models.

Full guide: [When to /compact in Claude Code and Antigravity](https://deskanvil.com/fixes/claude-code-compact-cache/)

---

## Codex

### Codex says "You've hit your usage limit" after the reset

The message in your window may be old. Look at the real numbers first: [your usage page](https://chatgpt.com/codex/settings/usage), or `/status` in Codex.

- **There is room in every limit:** send one short message, such as `Reply with just: OK`. If Codex answers, the limit was already gone.
- **The weekly limit is used up:** then it is real. A new 5-hour window doesn't refill the week.
- **There is room, but Codex still refuses:** it may be a mismatch on OpenAI's side. Try Codex somewhere else (terminal, app or web), which worked for some people. In the GitHub reports I found, a restart, a new sign-in or a reinstall didn't help. If it stays like that, contact OpenAI Support.

Full guide: [Codex says "You've hit your usage limit" after a reset? What to do](https://deskanvil.com/fixes/codex-limit-reached-after-reset/)

### How to turn off the Codex notification sound on Windows

Muting the app in the volume mixer doesn't work. Users found that a hidden PowerShell plays the sound, not the app.

- **Desktop app:** open **Settings > General > Notifications** and set **Notification sound** to **None**. If you still hear it, quit the app completely and start it again. No such setting? Update the app, it came with version 26.917.
- **Codex in a terminal:** add this at the end of `%USERPROFILE%\.codex\config.toml`. If `[tui]` or a `notifications` line is already there, use that one instead of adding a second:

  ```toml
  [tui]
  notifications = false
  ```

  Undo: set it to `true`.

Full guide: [How to turn off the Codex notification sound on Windows](https://deskanvil.com/fixes/codex-notification-sound-windows/)

### Paste a screenshot into Codex CLI on Windows

Press **Alt+V** in the input box. Windows Terminal catches Ctrl+V first. You can also paste the path of an image file, and Codex attaches the image. Or hand it over when you start Codex:

```powershell
codex -i "$env:USERPROFILE\Pictures\Screenshots\error.png" "Explain this error and suggest the smallest fix"
```

Full guide: [Paste a screenshot in Claude Code or Codex CLI](https://deskanvil.com/fixes/paste-screenshot-claude-code-windows/)

### Codex Chrome extension: "missing required path resourcesPath"

After an update of the Codex app, two files can still point to the folder of the old version. Reinstalling doesn't clear that.

**The easy way:** if the Codex app still opens, ask it to repair this:

```
Compare resourcesPath in my two chrome-native-hosts-v2.json files with the installed Codex folder and fix any stale path. Back up first.
```

**By hand:**

1. Run [`codex-chrome-resources-path.ps1`](scripts/codex-chrome-resources-path.ps1). It prints the right folder, and below it `True`:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\codex-chrome-resources-path.ps1
   ```

2. Make a copy of these two files, then open them:

   ```
   %USERPROFILE%\.codex\chrome-native-hosts-v2.json
   %LOCALAPPDATA%\OpenAI\Codex\chrome-native-hosts-v2.json
   ```

3. In each file, replace only the value of `resourcesPath` with that folder. In a JSON file every backslash is written twice (`\\`), so double them in the path you paste.
4. Save, then open the ChatGPT side panel in Chrome again. If the error is still there, restart the Codex app.

**Undo:** put your two copies back.

Full guide: [Codex Chrome extension: "missing required path resourcesPath"](https://deskanvil.com/fixes/codex-chrome-resourcespath/)

---

## Claude Code and Codex

### How to continue a ChatGPT or Gemini chat in Claude Code or Codex

There is no button for it, but a file does the job.

1. As the last message in the web chat, ask for a brief:

   ```
   We're done here. A coding agent that hasn't seen this chat will pick it up.
   Write a short handoff brief in Markdown with these headings:
   Goal, Decisions (with the reason), Files, Don't change, Open questions.
   Only what we actually decided. Leave out ideas we dropped.
   ```

2. Save the whole chat as a Markdown file in your project folder. The brief is short on purpose. The rest is there for the details it left out.
3. Start Claude Code or Codex in that folder and ask:

   ```
   Read notes/handoff/my-chat.md. The handoff brief is the last reply.
   Check it against the rest of the chat, then list what's decided
   and what's still open before you change anything.
   ```

Full guide: [How to continue a ChatGPT or Gemini chat in Claude Code or Codex](https://deskanvil.com/fixes/move-ai-chat-to-claude-code/)

---

## The scripts

They are short, so read one before you run it. Download this repository (**Code > Download ZIP**), unpack it, open PowerShell in that folder and start a script like this:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\claude-session-memory.ps1
```

Or open the file and paste its text into PowerShell.

| Script | What it does | What it changes |
|---|---|---|
| [`claude-session-memory.ps1`](scripts/claude-session-memory.ps1) | Lists your open Claude Code sessions with start time and memory | Nothing |
| [`what-opens-terminal-windows.ps1`](scripts/what-opens-terminal-windows.ps1) | Watches for 60 seconds which console programs start, and what started them | Nothing |
| [`codex-chrome-resources-path.ps1`](scripts/codex-chrome-resources-path.ps1) | Prints the folder of the installed Codex app | Nothing |
| [`newest-screenshot-path.ps1`](scripts/newest-screenshot-path.ps1) | Copies the path of your newest screenshot | Your clipboard |
| [`notify.ps1`](scripts/notify.ps1) | Shows a Windows notification. The hooks below use it | Nothing |
| [`notify-hooks.json`](scripts/notify-hooks.json) | The hook settings for `notify.ps1`. Undo: take the block out again | Your `settings.json`, once you add it there |
| [`claude-json-save-backups.ps1`](scripts/claude-json-save-backups.ps1) | Copies a broken `.claude.json` and its backups to a safe folder and lists them | Adds the folder `claude-json-rescue` |
| [`claude-json-restore.ps1`](scripts/claude-json-restore.ps1) | Puts the backup you picked back | Replaces `.claude.json` |

None of them needs admin rights, and none of them sends anything over the internet. They run in Windows PowerShell 5.1 and in PowerShell 7. The exception is `notify.ps1`: keep that one on `powershell.exe` (5.1).

Something wrong or out of date? Open an issue or write to [hello@deskanvil.com](mailto:hello@deskanvil.com).

This is an independent project. It is not affiliated with Anthropic, OpenAI, Google or Microsoft.

---

Built by [Desk Anvil](https://deskanvil.com/), a one-person software maker. I also make [Perch](https://deskanvil.com/tools/perch/?from=github), a paid Windows 11 app that shows which Claude Code, Codex or Antigravity session is waiting for you.
