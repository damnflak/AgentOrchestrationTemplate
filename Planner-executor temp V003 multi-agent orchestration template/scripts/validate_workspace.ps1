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
        Add-Error "Forbidden legacy path exists: $RelativePath"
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
    "scripts",
    "00_instructions\PLANNER_PROMPT_TEMPLATE.md",
    "00_instructions\EXPLORER_PROMPT_TEMPLATE.md",
    "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md",
    "00_instructions\REVIEWER_PROMPT_TEMPLATE.md",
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
    "07_experience\LONG_TERM_LESSONS.md"
)

foreach ($requiredPath in $requiredPaths) {
    Test-RequiredPath -RelativePath $requiredPath
}

$forbiddenPaths = @(
    "AGENTS.md",
    "03_src",
    "04_review",
    "05_output",
    "06_experience"
)

foreach ($forbiddenPath in $forbiddenPaths) {
    Test-ForbiddenPath -RelativePath $forbiddenPath
}

$promptChecks = @(
    @{ Path = "00_instructions\PLANNER_PROMPT_TEMPLATE.md"; Required = @('Lead Planner / Orchestrator', 'only role allowed', 'decide which subagents', 'move approved deliverables', 'Asset Trust Rule', '05_review/REVIEW_NOTES.md', '07_experience') },
    @{ Path = "00_instructions\EXPLORER_PROMPT_TEMPLATE.md"; Required = @('Information Collector / Explorer', 'read-only', '03_exploration/EXPLORATION_LOG.md', '03_exploration/EVIDENCE_MAP.md', '01_assets') },
    @{ Path = "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md"; Required = @('Executor / Worker', 'exactly one task', '04_src', '05_review/EXECUTION_LOG.md', '05_review/BLOCKERS.md', 'Asset Trust Rule') },
    @{ Path = "00_instructions\REVIEWER_PROMPT_TEMPLATE.md"; Required = @('Reviewer', 'read-only', '05_review/REVIEWER_REPORT.md', 'Do not implement fixes', 'Lead Planner') }
)

foreach ($check in $promptChecks) {
    $checkPath = Join-Path $Root $check.Path
    if (Test-Path -LiteralPath $checkPath) {
        $checkText = Get-Content -Raw -LiteralPath $checkPath
        foreach ($requiredText in $check.Required) {
            if ($checkText -notlike "*$requiredText*") {
                Add-Error "$($check.Path) is missing required role text: $requiredText"
            }
        }
    }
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
            "Rollback",
            "Notes for Executor"
        )

        foreach ($field in $fields) {
            if ($body -notmatch "(?m)^-\s+$([regex]::Escape($field)):" -and $body -notmatch "(?m)^-\s+$([regex]::Escape($field))\s*$") {
                Add-Error "$taskId is missing field: $field"
            }
        }

        $statusMatch = [regex]::Match($body, "(?m)^-\s+Status:\s+`?(todo|in_progress|blocked|done)`?")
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
