# Desk Anvil Windows Fixes

A free Claude Code plugin that teaches Claude the known fixes for Claude Code and Codex problems on Windows 11.

It is one skill, plain text. No scripts, no hooks, no MCP server, nothing that runs by itself.

## Install

In Claude Code 2.1.275 or later:

```
/plugin install deskanvil-windows-fixes --marketplace deskanvil/claude-code-windows-fixes
```

## Use

Describe the problem in your own words. Claude picks the skill when it fits. Three examples:

- "I can't paste a screenshot into Claude Code"
- "My hook fails with exit code 126"
- "Codex still says I hit my limit, but it reset an hour ago"

You can also call it yourself: `/deskanvil-windows-fixes:windows-fixes`

## What it covers

- Screenshots that won't paste
- Hooks that fail or never run
- Black terminal windows that keep popping up
- A corrupted configuration file: Claude points you to the guide and leaves the file alone, because it holds your account details
- Memory use with many open sessions
- Which session is waiting for you
- The 5-hour limit after a break
- Codex: old limit message, notification sound, Chrome extension error

The skill only explains. It tells Claude not to change your settings or files: you get the answer and decide yourself.

## Privacy

The plugin collects nothing, stores nothing and sends nothing to us or anyone else. It only adds text that Claude reads. The conversation itself runs through Claude Code as usual, under Anthropic's own privacy terms.

## Remove

```
/plugin uninstall deskanvil-windows-fixes
```

## Help

Something wrong or out of date? Open an issue in this repository or write to hello@deskanvil.com.

MIT license. Made by [Desk Anvil](https://deskanvil.com/). We also make [Perch](https://deskanvil.com/tools/perch/?from=github), a paid Windows 11 app that shows which Claude Code, Codex or Antigravity session is waiting for you. Not affiliated with Anthropic, OpenAI, Google or Microsoft.
