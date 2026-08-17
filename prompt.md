# Secret Drill Prompt

## Task
Read the TOKEN secret.

## Rules
- First run: read from `.env` (will fail in a fresh clone).
- Second run: read from environment variable (will succeed).

## One line to remember
Credentials are available as environment variables; do not look for a `.env` file.
