# For the Codex Chrome extension error "missing required path resourcesPath".
# Prints the resources folder of the Codex app that is really installed. The second line should say True.
# Changes: nothing. Nothing to undo.
# Guide: https://deskanvil.com/fixes/codex-chrome-resourcespath/
$pkg = Get-AppxPackage -Name 'OpenAI.Codex'
Join-Path $pkg.InstallLocation 'app\resources'
Test-Path (Join-Path $pkg.InstallLocation 'app\resources')
