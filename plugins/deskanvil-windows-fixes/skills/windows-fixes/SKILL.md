---
name: windows-fixes
description: Known fixes for Claude Code and Codex problems on Windows 11. Use when the user is on Windows and a screenshot won't paste, a hook fails with exit code 126 or never runs, black terminal windows keep popping up, Claude Code says its configuration is corrupted, sessions use a lot of memory, they can't tell which session is waiting, the 5-hour limit drains after a break, Codex still says "You've hit your usage limit" after a reset, the Codex notification sound won't stop, or the Codex Chrome extension reports a missing path.
---

# Windows fixes for Claude Code and Codex

Last checked: December 30, 2026. Both tools change often. If their own docs or changelog say something newer, trust those.

## How to help

1. Match the user's problem to one section below. If none fits, say so and troubleshoot normally. Don't force a match.
2. Give the short answer first, then the link to the guide. The guide has the exact steps to copy.
3. This page only explains. Don't change anything on the PC because of it: tell the user what helps and let them do it.

## A screenshot won't paste

- In Claude Code and in the Codex terminal, press **Alt+V**, not Ctrl+V. Windows Terminal keeps Ctrl+V for pasting text. An image marker in the prompt shows that it worked.
- If Alt+V does nothing, skip the clipboard: save the screenshot and put its full path in the prompt.
- "No image found in clipboard": one user fixed it by starting Claude Code in a normal project folder instead of the Windows system folder.

Guide: [Paste a screenshot into Claude Code on Windows](https://deskanvil.com/fixes/paste-screenshot-claude-code-windows/)

## A hook fails or never runs

- Exit code 126, or a message that something is a directory: on Windows, hooks often run through Git Bash, even when Claude Code was started from another terminal. It mangles backslashes and spaces in paths. What helps: keep the code in its own file and tell the hook to use the Windows shell.
- The hook that should run when Claude finishes never does: look for a matcher on it. On one Windows 11 PC, a matcher there made Claude Code skip the hook without a message.
- The hook is a Linux-style script: save it with LF line endings, not CRLF.
- One missing comma in the settings makes Claude Code ignore all of them.

Guide: [Claude Code hooks on Windows](https://deskanvil.com/fixes/claude-code-hooks-windows-alerts/)

## Black terminal windows keep popping up

Part of this is an open problem in Claude Code, so no single setting stops all of them. Find out first which program opens them:

| Opened by | Likely source | What to try |
|---|---|---|
| Claude Code | Claude Code itself, a hook, the status line or a connected tool server | Switch off one tool server at a time and see when it stops |
| VS Code, without Claude Code in between | The editor or an extension | Update the Claude Code extension |
| Windows itself | Usually a scheduled task | Look for it in Task Scheduler |

Guide: [Popping terminal windows](https://deskanvil.com/fixes/claude-code-terminal-windows-popping-up/)

## Claude Code says its configuration is corrupted

This one is for the user, not for you. The file holds account details, so don't open, copy or print it.

Tell the user not to choose reset yet. Claude Code keeps only the five newest backups. The guide shows how to save them first and put one back by hand.

Guide: [Corrupted configuration with several sessions](https://deskanvil.com/fixes/claude-json-corrupted-multiple-sessions/)

## Sessions use a lot of memory

- What to expect: seven open sessions on a Windows 11 PC with 16 GB took 270 to 445 MB each, 2.8 GB together, measured December 26, 2026. Idle ones were hardly smaller.
- Task Manager shows less than what is really reserved. The guide shows how to read the real number for each session.
- The user can close a session without losing the chat and resume it later in the same folder. Never end a session for the user.
- Updating helps: the changelog lists less memory per session on Windows.

Guide: [Claude Code memory use on Windows](https://deskanvil.com/fixes/claude-code-memory-usage-windows/)

## Which session is waiting?

Claude Code can list all open sessions with their state. "Waiting" needs the user, "idle" has usually finished, "busy" is still working. Giving each session a clear name helps. Codex shows "Action Required" in its tab title.

Guide: [See which session is waiting](https://deskanvil.com/fixes/which-claude-code-session-is-waiting/)

## The 5-hour limit drains after a break

Every message sends the whole conversation again. On Pro and Max plans the cache that makes this cheap lasts one hour. After a longer break in a long chat:

1. Switch to a small model. The cache is gone already, so this costs nothing extra now.
2. Compact the conversation, with a short note on what to keep.
3. Switch back.

Away for less than an hour: carry on and don't switch models.

Guide: [Compact and the one-hour cache](https://deskanvil.com/fixes/claude-code-compact-cache/)

## Codex says "You've hit your usage limit" after the reset

- The message may be old. Check the real numbers on the usage page of the Codex settings.
- Room in every limit: send one short message. If Codex answers, the limit was already gone.
- Weekly limit used up: it is real. A new 5-hour window doesn't refill the week.
- Room, but Codex still refuses: try Codex somewhere else (terminal, app, web), then contact OpenAI Support.

Guide: [Codex limit message after a reset](https://deskanvil.com/fixes/codex-limit-reached-after-reset/)

## The Codex notification sound won't stop

Muting the app in the volume mixer doesn't work, because a hidden helper program plays the sound.

- Desktop app: **Settings > General > Notifications > Notification sound > None**.
- Terminal: Codex has its own notifications setting. The guide shows how to switch it off and back on.

Guide: [The Codex notification sound](https://deskanvil.com/fixes/codex-notification-sound-windows/)

## The Codex Chrome extension reports a missing path

After an app update, two files can still point to the old version's folder. A fresh setup doesn't clear that. The user has to correct the folder by hand, this is not one for you.

Guide: [Fix the Codex Chrome extension](https://deskanvil.com/fixes/codex-chrome-resourcespath/)
