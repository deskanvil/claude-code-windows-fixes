# Desk Anvil Windows Alerts
# Claude Code starts this script when it waits for you and passes the event as JSON.
# The script shows one Windows notification and ends. It sends nothing anywhere,
# writes no files and does not read your chats.
# Needs Windows PowerShell 5.1 (powershell.exe), which is part of Windows 11.

$ErrorActionPreference = 'Stop'

try {
    # Claude Code sends UTF-8. Windows PowerShell would read it with the old console code page.
    $reader = New-Object System.IO.StreamReader([Console]::OpenStandardInput(), (New-Object System.Text.UTF8Encoding($false)))
    $hook = $reader.ReadToEnd() | ConvertFrom-Json

    # The options arrive as environment variables. No value means: use the default, on.
    $sound = $env:CLAUDE_PLUGIN_OPTION_SOUND -notmatch '^(false|0)$'
    $finished = $env:CLAUDE_PLUGIN_OPTION_FINISHED -notmatch '^(false|0)$'

    $kind = if ($hook.hook_event_name -eq 'StopFailure') { "error:$($hook.error)" } else { [string]$hook.notification_type }

    $text = switch ($kind) {
        'permission_prompt'           { 'Claude needs your OK' }
        'idle_prompt'                 { 'Claude is done, your turn' }
        'elicitation_dialog'          { 'Claude has a question for you' }
        'elicitation_url_dialog'      { 'Claude wants you to open a page' }
        'agent_needs_input'           { 'A background session needs you' }
        'agent_completed'             { 'A background session has ended' }
        'quota_auto_resume_fired'     { 'Your limit is back, Claude continues' }
        'quota_auto_resume_stale'     { 'Your limit is back, press Enter to continue' }
        'quota_auto_resume_disabled'  { 'Claude stopped waiting for your limit' }
        'error:rate_limit'            { 'Claude stopped: limit reached' }
        'error:server_error'          { 'Claude stopped: server error' }
        'error:authentication_failed' { 'Claude stopped: please sign in again' }
        'error:billing_error'         { 'Claude stopped: billing problem' }
        default                       { $null }
    }
    if (-not $text) { exit 0 }
    if ($kind -eq 'idle_prompt' -and -not $finished) { exit 0 }

    # Second line: the project folder. Third line: what Claude Code itself says about it.
    $folder = if ($hook.cwd) { Split-Path -Leaf ([string]$hook.cwd) } else { '' }
    $detail = [string]$hook.message
    if ($detail.Length -gt 140) { $detail = $detail.Substring(0, 137) + '...' }

    [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
    [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]

    $lines = foreach ($line in @($text, $folder, $detail)) {
        if ($line) { '<text>' + [System.Security.SecurityElement]::Escape($line) + '</text>' }
    }
    $audio = if ($sound) { '' } else { '<audio silent="true"/>' }
    $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
    $xml.LoadXml('<toast><visual><binding template="ToastGeneric">' + (-join $lines) + '</binding></visual>' + $audio + '</toast>')

    $toast = New-Object Windows.UI.Notifications.ToastNotification($xml)
    # One notification per session: a new one replaces the old one, so nothing piles up.
    $toast.Group = 'deskanvil-alerts'
    $id = [string]$hook.session_id
    if ($id) { $toast.Tag = $id.Substring(0, [Math]::Min(60, $id.Length)) }

    $app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show($toast)
}
catch {
    # An alert must never disturb your session. Run "claude --debug" to see this line.
    [Console]::Error.WriteLine("deskanvil-windows-alerts: $($_.Exception.Message)")
}
exit 0
