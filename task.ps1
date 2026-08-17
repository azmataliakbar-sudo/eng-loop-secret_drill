param(
    [ValidateSet("envfile", "envvar")]
    [string]$Mode = "envfile"
)

$result = ""
if ($Mode -eq "envfile") {
    # Read token from .env file (this fails in a fresh clone).
    $envFile = ".env"
    if (Test-Path $envFile) {
        $tokenLine = Get-Content $envFile | Where-Object { $_ -match '^TOKEN=' }
        if ($tokenLine) {
            $result = "SUCCESS: token found in .env"
        } else {
            $result = "FAILED: TOKEN not found in .env"
        }
    } else {
        $result = "FAILED: .env file absent (gitignored, not in fresh clone)"
    }
} else {
    # Read token from environment variable.
    $envToken = $env:TOKEN
    if ($envToken) {
        $result = "SUCCESS: TOKEN found in environment"
    } else {
        $result = "FAILED: TOKEN environment variable not set"
    }
}

Write-Output $result
