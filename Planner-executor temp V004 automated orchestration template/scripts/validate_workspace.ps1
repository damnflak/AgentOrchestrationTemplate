param(
    [string]$Root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$errors = New-Object System.Collections.Generic.List[string]

function Add-Error {
    param([string]$Message)
    $errors.Add($Message) | Out-Null
}

function Test-RequiredPath {
    param([string]$RelativePath)
    $path = Join-Path $Root $RelativePath
    if (-not (Test-Path -LiteralPath $path)) {
        Add-Error "Missing required path: $RelativePath"
    }
}

function Test-ForbiddenPath {
    param([string]$RelativePath)
    $path = Join-Path $Root $RelativePath
    if (Test-Path -LiteralPath $path) {
        Add-Error "Forbidden path exists: $RelativePath"
    }
}

function Test-TextContains {
    param(
        [string]$RelativePath,
        [string[]]$RequiredText
    )

    $path = Join-Path $Root $RelativePath
    if (-not (Test-Path -LiteralPath $path)) {
        return
    }

    $text = Get-Content -Raw -LiteralPath $path
    foreach ($item in $RequiredText) {
        if ($text -notlike "*$item*") {
            Add-Error "$RelativePath is missing required text: $item"
        }
    }
}

$requiredPaths = @(
    "00_instructions",
    "01_assets",
    "02_plan",
    "03_exploration",
    "04_src",
    "05_review",
    "06_output",
    "07_experience",
    "08_run_state",
    "scripts",
    "00_instructions\PLANNER_PROMPT_TEMPLATE.md",
    "00_instructions\EXPLORER_PROMPT_TEMPLATE.md",
    "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md",
    "00_instructions\REVIEWER_PROMPT_TEMPLATE.md",
    "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md",
    "00_instructions\VALIDATION_INSTRUCTIONS.md",
    "02_plan\PLAN.md",
    "02_plan\TASKS.md",
    "02_plan\TESTS.md",
    "02_plan\RISKS.md",
    "03_exploration\EXPLORATION_LOG.md",
    "03_exploration\EVIDENCE_MAP.md",
    "05_review\EXECUTION_LOG.md",
    "05_review\BLOCKERS.md",
    "05_review\REVIEW_NOTES.md",
    "05_review\REVIEWER_REPORT.md",
    "07_experience\README.md",
    "07_experience\PROJECT_LESSONS.md",
    "07_experience\LONG_TERM_LESSONS.md",
    "08_run_state\RUN_STATUS.md",
    "08_run_state\CHECKPOINTS.md",
    "08_run_state\AUTOMATION_DECISIONS.md",
    "08_run_state\USER_NOTIFICATION.md"
)

foreach ($requiredPath in $requiredPaths) {
    Test-RequiredPath -RelativePath $requiredPath
}

$forbiddenPaths = @(
    "AGENTS.md",
    "VERSION_CONTROL.xlsx",
    "03_src",
    "04_review",
    "05_output",
    "06_experience"
)

foreach ($forbiddenPath in $forbiddenPaths) {
    Test-ForbiddenPath -RelativePath $forbiddenPath
}

$agentFiles = Get-ChildItem -LiteralPath $Root -Recurse -Force -Filter "AGENTS.md" -ErrorAction SilentlyContinue
foreach ($agentFile in $agentFiles) {
    Add-Error "Forbidden AGENTS.md exists: $($agentFile.FullName)"
}

$promptChecks = @(
    @{
        Path = "00_instructions\PLANNER_PROMPT_TEMPLATE.md"
        Required = @(
            "Lead Planner / Orchestrator",
            "only role allowed",
            "spawn subagents",
            "Explorer, Executor, and Reviewer",
            "08_run_state/AUTOMATION_DECISIONS.md",
            "08_run_state/USER_NOTIFICATION.md",
            "Codex-facing message",
            "Auto-replan once per blocker",
            "finalization gate",
            "06_output",
            "Asset Trust Rule",
            "07_experience"
        )
    },
    @{
        Path = "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md"
        Required = @(
            "Unattended Loop",
            "Spawn/delegate if useful",
            "08_run_state/RUN_STATUS.md",
            "08_run_state/CHECKPOINTS.md",
            "08_run_state/AUTOMATION_DECISIONS.md",
            "08_run_state/USER_NOTIFICATION.md",
            "Codex-facing user notification",
            "one automatic replan",
            "Final-If-Validated Output Rule",
            "validation passes",
            "Reviewer has no blocking findings"
        )
    },
    @{
        Path = "00_instructions\EXPLORER_PROMPT_TEMPLATE.md"
        Required = @(
            "Information Collector / Explorer",
            "read-only",
            "03_exploration/EXPLORATION_LOG.md",
            "03_exploration/EVIDENCE_MAP.md",
            "automated",
            "01_assets"
        )
    },
    @{
        Path = "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md"
        Required = @(
            "Executor / Worker",
            "exactly one task",
            "04_src",
            "05_review/EXECUTION_LOG.md",
            "05_review/BLOCKERS.md",
            "validation result",
            "finalization readiness",
            "Asset Trust Rule"
        )
    },
    @{
        Path = "00_instructions\REVIEWER_PROMPT_TEMPLATE.md"
        Required = @(
            "Reviewer",
            "read-only",
            "05_review/REVIEWER_REPORT.md",
            "Do not implement fixes",
            "blocking",
            "finalization gate",
            "Lead Planner"
        )
    }
)

foreach ($check in $promptChecks) {
    Test-TextContains -RelativePath $check.Path -RequiredText $check.Required
}

$reviewTemplateChecks = @(
    @{ Path = "05_review\EXECUTION_LOG.md"; Required = @("Validation result", "Reviewer blocking findings", "Finalization readiness", "Stop reason") },
    @{ Path = "05_review\REVIEW_NOTES.md"; Required = @("Validation result", "Reviewer blocking findings", "Finalization decision", "Stop reason", "08_run_state/USER_NOTIFICATION.md", "Codex-facing message") },
    @{ Path = "05_review\REVIEWER_REPORT.md"; Required = @("Blocking findings", "Validation result reviewed", "Finalization gate impact", "Stop reason") },
    @{ Path = "05_review\BLOCKERS.md"; Required = @("Auto-replan already used", "Human decision required", "08_run_state/USER_NOTIFICATION.md", "Codex-facing message") },
    @{ Path = "02_plan\TESTS.md"; Required = @("Automated Finalization Gate", "Reviewer has no blocking findings", "08_run_state/AUTOMATION_DECISIONS.md") },
    @{ Path = "02_plan\TASKS.md"; Required = @("08_run_state/USER_NOTIFICATION.md", "Codex-facing message", "auto-replan once per blocker", "Move final deliverables to 06_output") },
    @{ Path = "README.md"; Required = @("08_run_state", "Codex-facing message", "one automatic replan per blocker", "finalize into", "06_output") }
)

foreach ($check in $reviewTemplateChecks) {
    Test-TextContains -RelativePath $check.Path -RequiredText $check.Required
}

$tasksPath = Join-Path $Root "02_plan\TASKS.md"
if (Test-Path -LiteralPath $tasksPath) {
    $tasksText = Get-Content -Raw -LiteralPath $tasksPath
    $executionLogPath = Join-Path $Root "05_review\EXECUTION_LOG.md"
    $blockersPath = Join-Path $Root "05_review\BLOCKERS.md"
    $executionLogText = if (Test-Path -LiteralPath $executionLogPath) { Get-Content -Raw -LiteralPath $executionLogPath } else { "" }
    $blockersText = if (Test-Path -LiteralPath $blockersPath) { Get-Content -Raw -LiteralPath $blockersPath } else { "" }
    $taskMatches = [regex]::Matches($tasksText, "(?ms)^###\s+(TASK-\d+)\s+-\s+(.+?)(?=^###\s+TASK-\d+\s+-|\z)")
    $inProgressCount = 0

    foreach ($match in $taskMatches) {
        $taskId = $match.Groups[1].Value
        $body = $match.Groups[0].Value
        $fields = @(
            "Status",
            "Goal",
            "Scope",
            "Input files",
            "Output files",
            "Allowed directories",
            "Steps",
            "Acceptance criteria",
            "Validation result",
            "Reviewer blocking findings",
            "Finalization decision",
            "Stop reason",
            "Rollback",
            "Notes for Executor"
        )

        foreach ($field in $fields) {
            if ($body -notmatch "(?m)^-\s+$([regex]::Escape($field)):" -and $body -notmatch "(?m)^-\s+$([regex]::Escape($field))\s*$") {
                Add-Error "$taskId is missing field: $field"
            }
        }

        $statusMatch = [regex]::Match($body, '(?m)^-\s+Status:\s+`?(todo|in_progress|blocked|done)`?')
        if (-not $statusMatch.Success) {
            Add-Error "$taskId has missing or invalid status"
        } elseif ($statusMatch.Groups[1].Value -eq "in_progress") {
            $inProgressCount++
        } elseif ($statusMatch.Groups[1].Value -eq "done" -and $executionLogText -notmatch [regex]::Escape($taskId)) {
            Add-Error "$taskId is done but has no matching execution log entry"
        } elseif ($statusMatch.Groups[1].Value -eq "blocked" -and $blockersText -notmatch [regex]::Escape($taskId)) {
            Add-Error "$taskId is blocked but has no matching blocker entry"
        }
    }

    if ($inProgressCount -gt 1) {
        Add-Error "Only one task may be in_progress unless the Lead Planner explicitly assigns non-overlapping write scopes; found $inProgressCount"
    }
}

if ($errors.Count -gt 0) {
    Write-Host "Workspace validation failed:" -ForegroundColor Red
    foreach ($errorItem in $errors) {
        Write-Host " - $errorItem" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Workspace validation passed." -ForegroundColor Green
