param(
    [ValidateSet("envfile", "envvar")]
    [string]$Mode = "envfile"
)

$root = "C:\Projects\eng_loop\secret_drill"
$doneFile = Join-Path $root "task-done.txt"
$startedAt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

# Fresh clone to simulate the cloud environment (no .env because gitignored).
$clonePath = Join-Path $env:TEMP "secret-drill-$stamp"
git clone $root $clonePath 2>&1 | Out-Null

Push-Location $clonePath
try {
    if ($Mode -eq "envvar") {
        # Pass token via environment variable (the correct way).
        $env:TOKEN = "abc123"
        $output = powershell -NoProfile -File "task.ps1" -Mode envvar 2>&1
    } else {
        $output = powershell -NoProfile -File "task.ps1" -Mode envfile 2>&1
    }
} finally {
    Pop-Location
}

Remove-Item -Recurse -Force $clonePath -ErrorAction SilentlyContinue

$result = ($output -join "`n").Trim()
$now = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Transcript (the truth).
$transcript = @(
    "Run started: $startedAt"
    "Mode: $Mode"
    "Result: $result"
) -join "`n"
Set-Content -Path (Join-Path $root "transcript.txt") -Value $transcript

# Status column (always GREEN if session completed).
Set-Content -Path (Join-Path $root "status.txt") -Value "GREEN (session completed)"

# task-done.txt
$doneCount = 0
if (Test-Path $doneFile) {
    $doneCount = (Get-Content $doneFile | Where-Object { $_ -match '^DONE-' }).Count
}
$nextDone = $doneCount + 1

if ($result -match '^SUCCESS') {
    "DONE-$nextDone at $now : SUCCESS" | Add-Content $doneFile
} else {
    "DONE-$nextDone at $now : FAIL" | Add-Content $doneFile
}

# SUMMARY
$summaryCount = (Get-ChildItem -Path $root -Filter "SUMMARY*.md" -ErrorAction SilentlyContinue).Count
$nextSummary = $summaryCount + 1
$summaryLines = @(
    "Run: $nextSummary"
    "Started: $startedAt"
    "Finished: $now"
    "Mode: $Mode"
    "Status column: GREEN (session completed)"
    "Transcript truth:"
    (Get-Content (Join-Path $root "transcript.txt") | ForEach-Object { "  $_" })
)
Set-Content -Path (Join-Path $root "SUMMARY$nextSummary.md") -Value $summaryLines

# Console output with color.
Write-Host "===== Secret Drill =====" -ForegroundColor DarkCyan
Write-Host "Run: $nextSummary"
Write-Host "Status column: GREEN (session completed)" -ForegroundColor Green
if ($result -match '^SUCCESS') {
    Write-Host "Mode: $Mode" -ForegroundColor Green
    Write-Host "Result: $result" -ForegroundColor Green
} else {
    Write-Host "Mode: $Mode" -ForegroundColor Red
    Write-Host "Result: $result" -ForegroundColor Red
}
Write-Host "Wrote task-done.txt -> DONE-$nextDone"
Write-Host "Wrote SUMMARY$nextSummary.md"
Write-Host "==============================" -ForegroundColor DarkCyan
