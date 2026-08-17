if (Test-Path "task-done.txt") { Remove-Item "task-done.txt" }
if (Test-Path "transcript.txt") { Remove-Item "transcript.txt" }
if (Test-Path "status.txt") { Remove-Item "status.txt" }
Get-ChildItem -Filter "SUMMARY*.md" -ErrorAction SilentlyContinue | Remove-Item
Write-Output "Reset secret_drill. Run .\run.ps1 -Mode envfile or -Mode envvar"
