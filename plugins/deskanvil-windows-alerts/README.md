# Desk Anvil Windows Alerts

A Windows 11 notification when Claude Code has been waiting for you.

Claude Code asks "may I run this?", you are in another window, and ten minutes later you notice that nothing happened. This plugin tells you with a normal Windows notification. In the terminal it stays quiet while you are typing, because Claude Code only sends these events after a short wait.

## When you get one

| What happened | What the notification says |
| - | - |
| A permission question has been waiting for about 6 seconds | Claude needs your OK |
| Claude finished about a minute ago and you haven't typed since | Claude is done, your turn |
| A connected tool asks you something, or wants you to open a page | Claude has a question for you |
| Your usage limit has reset and Claude goes on by itself | Your limit is back, Claude continues |
| Your limit reset while the PC was asleep | Your limit is back, press Enter to continue |
| A turn ended with an error, such as a reached limit or a lost sign-in | Claude stopped: limit reached |
| A background session needs you or has ended, while agent view is open | A background session needs you |

The second line is the name of your project folder, so you know which project it is. Each session has one notification: a new one replaces the old one.

## Install

In Claude Code:

```
/plugin install deskanvil-windows-alerts --marketplace deskanvil/claude-code-windows-fixes
```

That line needs Claude Code 2.1.275 or later. The plugin needs Windows 11 and Claude Code running on Windows itself. It does nothing useful on macOS, on Linux or inside WSL, so leave it out there.

## Three examples

1. **Approve and go on.** Ask Claude to run your tests, then switch to the browser. When the permission question has waited 6 seconds, "Claude needs your OK" appears with your project name.
2. **A long task.** Ask for a bigger change and do something else. About a minute after Claude is done, you see "Claude is done, your turn".
3. **Back after the limit.** You ran into the 5-hour limit and let Claude Code wait. When the limit resets, you see "Your limit is back, Claude continues".

## Options

Open `/config` and look for the plugin's two rows:

- **Play a sound**: on by default. Turn it off for silent notifications.
- **Alert when Claude has finished**: on by default. Turn it off if you only want to hear about questions, limits and errors.

## What it runs

One script, [`scripts/alert.ps1`](scripts/alert.ps1), started with the Windows PowerShell 5.1 that comes with Windows. It runs only when one of the events above happens, takes about half a second in the background, and ends.

- It connects to nothing on the internet.
- It writes no files and doesn't read your chats. Claude Code hands it the event, the folder name and one short line, and that is what it shows.
- Windows keeps the notification in its notification center, like any other.
- `-ExecutionPolicy Bypass` in the hook applies to this one script start. It doesn't change your PC's setting.

## If nothing shows up

1. Open Windows Settings > System > Notifications. "Windows PowerShell" has to be allowed, and Do not disturb has to be off. The notifications come from there because Windows needs a known app as the sender.
2. Run `/hooks` in Claude Code. You should see this plugin under Notification and StopFailure.
3. Start `claude --debug` and look for a line with `deskanvil-windows-alerts`.
4. A notification for a permission question comes after about 6 seconds. If you answer sooner, there is none. That is on purpose.

Clicking a notification doesn't bring the right terminal window to the front. This plugin can't do that.

## Remove it

```
/plugin uninstall deskanvil-windows-alerts
```

## Help

Questions or a bug: open an [issue](https://github.com/deskanvil/claude-code-windows-fixes/issues) or write to hello@deskanvil.com.

Made by [Desk Anvil](https://deskanvil.com/). We also make [Perch](https://deskanvil.com/tools/perch/), a paid Windows app that shows all your sessions side by side and opens the right window with one click. You don't need it for this plugin.

Not affiliated with Anthropic or Microsoft. MIT license.
