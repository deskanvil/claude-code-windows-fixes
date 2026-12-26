# Shows a Windows 11 notification. Made for Claude Code hooks, see notify-hooks.json.
# Needs no extra module. Run it with powershell.exe (Windows PowerShell 5.1), not with pwsh.
# Changes: nothing. It only shows the notification.
# Undo: take the "hooks" block out of your settings.json (or put your backup back) and delete this file.
# Guide: https://deskanvil.com/fixes/claude-code-hooks-windows-alerts/
param(
  [string]$Title = "Claude Code",
  [string]$Message = "Claude needs your attention or finished a turn."
)

# Drain piped hook JSON from stdin so Claude Code never blocks waiting on the pipe
try { [void][Console]::In.ReadToEnd() } catch {}

[void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
$template = [Windows.UI.Notifications.ToastTemplateType]::ToastText02
$xml = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent($template)

$nodes = $xml.GetElementsByTagName("text")
$null = $nodes.Item(0).AppendChild($xml.CreateTextNode($Title))
$null = $nodes.Item(1).AppendChild($xml.CreateTextNode($Message))

$toast = [Windows.UI.Notifications.ToastNotification]::new($xml)
$appId = "{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe"
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
