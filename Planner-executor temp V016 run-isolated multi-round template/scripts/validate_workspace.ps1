param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$Root = (Resolve-Path -LiteralPath $Root).Path
$failures = @()

function Add-Failure {
    param([string]$Message)
    $script:failures += $Message
}

function Join-Root {
    param([string]$RelativePath)
    return (Join-Path $Root $RelativePath)
}

function Test-RelPath {
    param([string]$RelativePath)
    return (Test-Path -LiteralPath (Join-Root $RelativePath))
}

function Require-Path {
    param([string]$RelativePath)
    if (!(Test-RelPath $RelativePath)) {
        Add-Failure "Missing required path: $RelativePath"
    }
}

function Forbid-Path {
    param([string]$RelativePath)
    if (Test-RelPath $RelativePath) {
        Add-Failure "Forbidden retired path exists: $RelativePath"
    }
}

function Get-Text {
    param([string]$RelativePath)
    $path = Join-Root $RelativePath
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        return ""
    }
    return (Get-Content -LiteralPath $path -Raw)
}

$requiredDirs = @(
    "00_instructions",
    "01_assets",
    "02_plan",
    "03_src",
    "03_src\runs",
    "03_src\canonical",
    "03_src\shared",
    "04_review",
    "05_output",
    "05_output\current",
    "06_quality",
    "07_run_state",
    "scripts"
)

$requiredFiles = @(
    "AGENTS.md",
    "README.md",
    "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md",
    "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md",
    "00_instructions\INITIAL_REQUEST.md",
    "00_instructions\PLANNER_PROMPT_TEMPLATE.md",
    "00_instructions\REVIEWER_PROMPT_TEMPLATE.md",
    "00_instructions\Subagent_Intelligence.md",
    "00_instructions\VALIDATION_INSTRUCTIONS.md",
    "02_plan\PLAN.md",
    "02_plan\TASKS.md",
    "03_src\README.md",
    "04_review\BLOCKERS.md",
    "04_review\EXECUTION_LOG.md",
    "04_review\REVIEWER_REPORT.md",
    "04_review\REVIEW_NOTES.md",
    "06_quality\PROJECT_EXPERIENCE.md",
    "06_quality\CLEANUP_BACKLOG.md",
    "06_quality\SUPPRESSIONS.md",
    "07_run_state\AUTOMATION_DECISIONS.md",
    "07_run_state\RUN_STATUS.md",
    "07_run_state\USER_NOTIFICATION.md",
    "05_output\README.md",
    "scripts\quality_scan.ps1",
    "scripts\test_quality_scan.ps1",
    "scripts\validate_workspace.bat",
    "scripts\validate_workspace.ps1"
)

$forbiddenPaths = @(
    "CODEX_ENTRYPOINT.md",
    "VERSION_CONTROL.xlsx",
    "02_plan\TESTS.md",
    "02_plan\RISKS.md",
    "07_run_state\CHECKPOINTS.md",
    "00_instructions\CLEANSING_RUN_PROMPT_TEMPLATE.md",
    "06_quality\CODEX_SETTINGS_RECOMMENDATIONS.md",
    "06_quality\DRIFT_REPORT.md",
    "06_quality\QUALITY_SCORECARD.md",
    "06_quality\CLEANSING_LOG.md",
    "06_quality\GOLDEN_PRINCIPLES.md",
    "06_quality\PRINCIPLE_CHANGE_LOG.md",
    "06_quality\PROJECT_PRINCIPLES.md",
    "07_experience",
    "03_exploration",
    "04_src",
    "05_review",
    "06_output",
    "08_run_state",
    "tests\quality_scan\fixtures"
)

foreach ($dir in $requiredDirs) { Require-Path $dir }
foreach ($file in $requiredFiles) { Require-Path $file }
foreach ($path in $forbiddenPaths) { Forbid-Path $path }

$settingsText = Get-Text "00_instructions\Subagent_Intelligence.md"
$allowedValues = @("low", "medium", "high", "extra high")
foreach ($role in @("Executor", "Reviewer")) {
    $pattern = [regex]::Escape("$role subagent intelligence:") + '\s*`?([^`\r\n]+)`?'
    $match = [regex]::Match($settingsText, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if (!$match.Success) {
        Add-Failure "Missing role-specific subagent intelligence setting for $role."
        continue
    }
    $value = $match.Groups[1].Value.Trim().Trim('`').ToLowerInvariant()
    if ($allowedValues -notcontains $value) {
        Add-Failure "Invalid $role subagent intelligence value: $value"
    }
}

if ($failures.Count -gt 0) {
    Write-Host "VALIDATION_FAILED"
    foreach ($failure in $failures) {
        Write-Host "- $failure"
    }
    exit 1
}

Write-Host "VALIDATION_PASSED"
Write-Host "Root: $Root"
Write-Host "V016 run-isolated multi-round template structure is valid."
exit 0
