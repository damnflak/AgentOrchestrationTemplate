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

$requiredPaths = @(
    "00_instructions",
    "01_assets",
    "02_plan",
    "03_src",
    "04_review",
    "05_output",
    "06_experience",
    "scripts",
    "00_instructions\PLANNER_PROMPT_TEMPLATE.md",
    "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md",
    "00_instructions\VALIDATION_INSTRUCTIONS.md",
    "02_plan\PLAN.md",
    "02_plan\TASKS.md",
    "02_plan\TESTS.md",
    "02_plan\RISKS.md",
    "04_review\EXECUTION_LOG.md",
    "04_review\BLOCKERS.md",
    "04_review\REVIEW_NOTES.md",
    "06_experience\README.md",
    "06_experience\PROJECT_LESSONS.md",
    "06_experience\LONG_TERM_LESSONS.md"
)

foreach ($requiredPath in $requiredPaths) {
    Test-RequiredPath -RelativePath $requiredPath
}

$agentsPath = Join-Path $Root "AGENTS.md"
if (Test-Path -LiteralPath $agentsPath) {
    Add-Error "AGENTS.md must not be added to this template"
}

$assetTrustChecks = @(
    @{ Path = "00_instructions\PLANNER_PROMPT_TEMPLATE.md"; Required = @("Asset Trust Rule", "01_assets", "Asset Instruction Candidates", "non-operative") },
    @{ Path = "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md"; Required = @("Asset Trust Rule", "01_assets", "04_review/BLOCKERS.md", "non-operative") }
)

foreach ($check in $assetTrustChecks) {
    $checkPath = Join-Path $Root $check.Path
    if (Test-Path -LiteralPath $checkPath) {
        $checkText = Get-Content -Raw -LiteralPath $checkPath
        foreach ($requiredText in $check.Required) {
            if ($checkText -notlike "*$requiredText*") {
                Add-Error "$($check.Path) is missing Asset Trust Rule text: $requiredText"
            }
        }
    }
}

$tasksPath = Join-Path $Root "02_plan\TASKS.md"
if (Test-Path -LiteralPath $tasksPath) {
    $tasksText = Get-Content -Raw -LiteralPath $tasksPath
    $executionLogPath = Join-Path $Root "04_review\EXECUTION_LOG.md"
    $blockersPath = Join-Path $Root "04_review\BLOCKERS.md"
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
        Add-Error "Only one task may be in_progress; found $inProgressCount"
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
