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
    "CODEX_ENTRYPOINT.md",
    "00_instructions",
    "01_assets",
    "02_plan",
    "03_src",
    "04_review",
    "05_output",
    "06_quality",
    "07_run_state",
    "scripts",
    "tests",
    "00_instructions\PLANNER_PROMPT_TEMPLATE.md",
    "00_instructions\Subagent_Intelligence.md",
    "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md",
    "00_instructions\REVIEWER_PROMPT_TEMPLATE.md",
    "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md",
    "00_instructions\CLEANSING_RUN_PROMPT_TEMPLATE.md",
    "00_instructions\VALIDATION_INSTRUCTIONS.md",
    "02_plan\PLAN.md",
    "02_plan\TASKS.md",
    "02_plan\TESTS.md",
    "02_plan\RISKS.md",
    "04_review\EXECUTION_LOG.md",
    "04_review\BLOCKERS.md",
    "04_review\REVIEW_NOTES.md",
    "04_review\REVIEWER_REPORT.md",
    "06_quality\PROJECT_PRINCIPLES.md",
    "06_quality\GOLDEN_PRINCIPLES.md",
    "06_quality\PRINCIPLE_CHANGE_LOG.md",
    "06_quality\DRIFT_REPORT.md",
    "06_quality\QUALITY_SCORECARD.md",
    "06_quality\CLEANUP_BACKLOG.md",
    "06_quality\SUPPRESSIONS.md",
    "06_quality\CLEANSING_LOG.md",
    "06_quality\CODEX_SETTINGS_RECOMMENDATIONS.md",
    "07_run_state\RUN_STATUS.md",
    "07_run_state\CHECKPOINTS.md",
    "07_run_state\AUTOMATION_DECISIONS.md",
    "07_run_state\USER_NOTIFICATION.md",
    "scripts\quality_scan.ps1",
    "scripts\test_quality_scan.ps1",
    "tests\quality_scan\fixtures\README.md"
)

foreach ($requiredPath in $requiredPaths) {
    Test-RequiredPath -RelativePath $requiredPath
}

$forbiddenPaths = @(
    "AGENTS.md",
    "VERSION_CONTROL.xlsx",
    ("03_" + "explor" + "ation"),
    ("04_" + "src"),
    ("05_" + "review"),
    ("06_" + "output"),
    ("07_" + "quality"),
    ("08_" + "run_state"),
    ("00_instructions\EXPL" + "ORER_PROMPT_TEMPLATE.md"),
    "06_experience",
    "07_experience"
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
        Path = "CODEX_ENTRYPOINT.md"
        Required = @("06_quality/PROJECT_PRINCIPLES.md", "06_quality/GOLDEN_PRINCIPLES.md", "project_doc_fallback_filenames", "does not use")
    },
    @{
        Path = "00_instructions\PLANNER_PROMPT_TEMPLATE.md"
        Required = @(
            "Lead Planner / Orchestrator",
            "Subagent_Intelligence.md",
            "Subagent Intelligence Rule",
            "Local Work Boundary",
            "must not locally act as Executor or Reviewer",
            "default",
            "06_quality",
            "Project Principles",
            "Golden Principles",
            "CLEANUP_BACKLOG",
            "SUPPRESSIONS",
            "Codex-facing message",
            "finalization gate",
            "approve cleanup backlog items"
        )
    },
    @{
        Path = "00_instructions\Subagent_Intelligence.md"
        Required = @(
            "role-specific intelligence preferences",
            "Executor subagent intelligence",
            "Reviewer subagent intelligence",
            "low",
            "medium",
            "high",
            "extra high",
            "Default Policy",
            "If either role value is missing, blank, or invalid",
            "These preferences apply only to spawned Executor and Reviewer subagents"
        )
    },
    @{
        Path = "00_instructions\CLEANSING_RUN_PROMPT_TEMPLATE.md"
        Required = @(
            "Cleansing Loop",
            "Subagent_Intelligence.md",
            "Apply the Executor value",
            "default Executor to",
            "role-specific subagent intelligence settings",
            "spawned Executor subagent",
            "Spawn a Reviewer subagent",
            "scripts/quality_scan.ps1",
            "06_quality/CLEANUP_BACKLOG.md",
            "Auto-Cleanup Gate",
            "Golden Principles control over Project Principles",
            "SUPPRESSIONS"
        )
    },
    @{
        Path = "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md"
        Required = @(
            "Unattended Loop",
            "Have a spawned Executor subagent execute one bounded task at a time",
            "Stale Subagent Recovery",
            "expected checkpoint or completion condition",
            "one recovery attempt only",
            "Subagent_Intelligence.md",
            "role-specific subagent intelligence setting",
            "Executor and Reviewer each have their own value",
            "requires a spawned subagent",
            "06_quality",
            "07_run_state/USER_NOTIFICATION.md",
            "Codex-facing user notification",
            "one automatic replan",
            "Final-If-Validated Output Rule",
            "unresolved quality finding"
        )
    },
    @{
        Path = "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md"
        Required = @(
            "Executor / Worker",
            "exactly one task",
            "evidence collection",
            "06_quality/PROJECT_PRINCIPLES.md",
            "06_quality/GOLDEN_PRINCIPLES.md",
            "06_quality/CLEANUP_BACKLOG.md",
            "project principle candidates",
            "quality principles checked"
        )
    },
    @{
        Path = "00_instructions\REVIEWER_PROMPT_TEMPLATE.md"
        Required = @(
            "Reviewer",
            "read-only",
            "06_quality",
            "quality principle compliance",
            "drift was reduced",
            "Lead Planner"
        )
    }
)

foreach ($check in $promptChecks) {
    Test-TextContains -RelativePath $check.Path -RequiredText $check.Required
}

$templateChecks = @(
    @{ Path = "README.md"; Required = @("06_quality", "Project Principles", "Golden Principles", "CLEANUP_BACKLOG", "Subagent Intelligence", "role-specific intelligence values", "Executor subagent intelligence defaults", "Reviewer subagent intelligence defaults", "must not locally perform Executor or Reviewer work", "stale subagents get one recovery attempt", "07_run_state/USER_NOTIFICATION.md") },
    @{ Path = "CODEX_ENTRYPOINT.md"; Required = @("00_instructions/Subagent_Intelligence.md") },
    @{ Path = "02_plan\PLAN.md"; Required = @("Project principles", "Golden principles", "Subagent Spawning", "Evidence and inventory strategy", "Executor subagent task sequence", "Reviewer subagent needed", "Executor subagent intelligence", "Reviewer subagent intelligence", "Subagent spawn rules", "Lead Planner local work only", "Unresolved quality findings") },
    @{ Path = "02_plan\TASKS.md"; Required = @("06_quality", "CLEANUP_BACKLOG", "Subagent_Intelligence.md", "Executor subagent intelligence", "Reviewer subagent intelligence", "Executor and Reviewer work must be performed by spawned subagents", "Expected checkpoint or completion condition", "Expected evidence location", "Stale subagent recovery status", "Project Principles", "Golden Principles", "Unresolved quality findings") },
    @{ Path = "02_plan\TESTS.md"; Required = @("Project principles checked", "Golden principles checked", "No unresolved quality findings remain") },
    @{ Path = "04_review\EXECUTION_LOG.md"; Required = @("Quality principles checked", "Project principle candidates", "Unresolved quality findings") },
    @{ Path = "04_review\REVIEW_NOTES.md"; Required = @("Project principles reviewed", "Golden principles reviewed", "Stale subagent recovery status", "06_quality/PRINCIPLE_CHANGE_LOG.md") },
    @{ Path = "04_review\REVIEWER_REPORT.md"; Required = @("Quality principle violations", "Cleansing Review Template", "Drift reduced") },
    @{ Path = "04_review\BLOCKERS.md"; Required = @("Quality principle affected", "Stale recovery status", "Recovery attempt used", "If stale recovery is unresolved", "07_run_state/USER_NOTIFICATION.md", "Codex-facing message") },
    @{ Path = "06_quality\GOLDEN_PRINCIPLES.md"; Required = @("GP-001", "GP-002", "GP-003", "GP-004", "GP-005", "GP-006") },
    @{ Path = "06_quality\PROJECT_PRINCIPLES.md"; Required = @("Project principles may narrow", "Do not duplicate a golden principle") },
    @{ Path = "06_quality\CLEANUP_BACKLOG.md"; Required = @("Raw scanner findings", "Planner approval") },
    @{ Path = "06_quality\SUPPRESSIONS.md"; Required = @("Expires", "Review condition") },
    @{ Path = "07_run_state\RUN_STATUS.md"; Required = @("Executor subagent intelligence", "Reviewer subagent intelligence", "Expected checkpoint or completion condition", "Stale status", "Recovery attempt used", "not stale / stale", "none / respawn / replan") },
    @{ Path = "07_run_state\AUTOMATION_DECISIONS.md"; Required = @("Subagent Spawn Template", "Decision type: spawn / Lead Planner local decision", "Role-specific subagent intelligence", "Expected checkpoint", "Stale recovery allowed", "Stale Subagent Recovery Template", "Decision type: stale-subagent recovery", "User notification written", "Codex-facing message left", "Local decision scope: planning / orchestration / re-planning / review decision / quality decision / finalization only") },
    @{ Path = "07_run_state\USER_NOTIFICATION.md"; Required = @("Stale subagent involved", "Stale agent ID", "Expected checkpoint or completion condition", "Recovery attempt used", "Missing evidence or report") }
)

foreach ($check in $templateChecks) {
    Test-TextContains -RelativePath $check.Path -RequiredText $check.Required
}

$subagentPath = Join-Path $Root "00_instructions\Subagent_Intelligence.md"
if (Test-Path -LiteralPath $subagentPath) {
    $subagentText = Get-Content -Raw -LiteralPath $subagentPath
    $executorMatch = [regex]::Match($subagentText, '(?im)^-\s*Executor subagent intelligence:\s*`?(low|medium|high|extra high)`?\s*$')
    if (-not $executorMatch.Success) {
        Add-Error "00_instructions\Subagent_Intelligence.md must set Executor subagent intelligence to low, medium, high, or extra high"
    }
    $reviewerMatch = [regex]::Match($subagentText, '(?im)^-\s*Reviewer subagent intelligence:\s*`?(low|medium|high|extra high)`?\s*$')
    if (-not $reviewerMatch.Success) {
        Add-Error "00_instructions\Subagent_Intelligence.md must set Reviewer subagent intelligence to low, medium, high, or extra high"
    }
}

$staleSubagentPhrases = @(
    "spawn/delegation plus selected intelligence",
    "Record every spawn/delegation, subagent intelligence value",
    "for each spawn/delegation",
    ("same" + "-chat"),
    ("role " + "switching"),
    ("Subagent intelligence if " + "spawned"),
    ("- Subagent intelligence:"),
    ("Project subagent intelligence:"),
    ("Spawned subagent intelligence:"),
    ("N" + "/A"),
    ("Ask " + "Reviewer"),
    ("Subagent Spawn / " + "Delegation Template"),
    ("## " + "Delegation"),
    ("spawn / " + "do locally"),
    ("Expl" + "orer"),
    ("explor" + "ation"),
    ("Information " + "Collector"),
    ("03_" + "explor" + "ation"),
    ("04_" + "src"),
    ("05_" + "review"),
    ("06_" + "output"),
    ("07_" + "quality"),
    ("08_" + "run_state"),
    ("EXPL" + "ORER_PROMPT_TEMPLATE"),
    ("Execute one bounded " + "Executor task at a time")
)
foreach ($relative in @("README.md", "00_instructions", "02_plan", "07_run_state")) {
    $path = Join-Path $Root $relative
    if (Test-Path -LiteralPath $path) {
        $files = if ((Get-Item -LiteralPath $path).PSIsContainer) { Get-ChildItem -LiteralPath $path -Recurse -File -Filter "*.md" } else { @(Get-Item -LiteralPath $path) }
        foreach ($file in $files) {
            $text = Get-Content -Raw -LiteralPath $file.FullName
            foreach ($phrase in $staleSubagentPhrases) {
                if ($text -like "*$phrase*") {
                    Add-Error "Stale subagent intelligence wording remains in $($file.FullName): $phrase"
                }
            }
        }
    }
}

$automatedPromptPath = Join-Path $Root "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md"
if (Test-Path -LiteralPath $automatedPromptPath) {
    $automatedPromptText = Get-Content -Raw -LiteralPath $automatedPromptPath
    $oldExecutorPhrase = "Execute one bounded " + "Executor task at a time"
    if ($automatedPromptText -like "*$oldExecutorPhrase*") {
        Add-Error "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md contains old ambiguous Executor wording: $oldExecutorPhrase"
    }
}

$oldReferenceFiles = @()
foreach ($relative in @("README.md", "CODEX_ENTRYPOINT.md", "00_instructions", "02_plan", "04_review", "07_run_state", "06_quality")) {
    $path = Join-Path $Root $relative
    if (Test-Path -LiteralPath $path) {
        if ((Get-Item -LiteralPath $path).PSIsContainer) {
            $oldReferenceFiles += Get-ChildItem -LiteralPath $path -Recurse -File -Filter "*.md"
        } else {
            $oldReferenceFiles += Get-Item -LiteralPath $path
        }
    }
}

$oldPattern = "07_experience|PROJECT_LESSONS\.md|LONG_TERM_LESSONS\.md|long-term lessons|experience lessons"
foreach ($file in $oldReferenceFiles) {
    $text = Get-Content -Raw -LiteralPath $file.FullName
    if ($text -match $oldPattern) {
        Add-Error "Old experience-layer reference remains in $($file.FullName)"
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
            "Executor subagent intelligence",
            "Reviewer subagent intelligence",
            "Expected checkpoint or completion condition",
            "Expected evidence location",
            "Stale subagent recovery status",
            "Steps",
            "Acceptance criteria",
            "Validation result",
            "Reviewer blocking findings",
            "Unresolved quality findings",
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

