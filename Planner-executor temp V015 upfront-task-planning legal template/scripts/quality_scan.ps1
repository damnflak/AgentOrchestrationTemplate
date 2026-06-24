param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
    [switch]$NoWrite
)

$ErrorActionPreference = "Stop"
$Root = (Resolve-Path -LiteralPath $Root).Path
$findings = @()

function Add-Finding {
    param(
        [string]$Id,
        [string]$Severity,
        [string]$Path,
        [string]$Message
    )
    $script:findings += [pscustomobject]@{
        Id = $Id
        Severity = $Severity
        Path = $Path
        Message = $Message
    }
}

function Join-Root {
    param([string]$RelativePath)
    return (Join-Path $Root $RelativePath)
}

function Test-RelPath {
    param([string]$RelativePath)
    return (Test-Path -LiteralPath (Join-Root $RelativePath))
}

function Get-RelativePath {
    param([string]$FullName)
    return $FullName.Substring($Root.Length + 1)
}

function Get-Text {
    param([string]$RelativePath)
    $path = Join-Root $RelativePath
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        return ""
    }
    return (Get-Content -LiteralPath $path -Raw)
}

function Require-Text {
    param(
        [string]$Path,
        [string[]]$RequiredText,
        [string]$FindingId = "DOC-001"
    )
    $text = Get-Text $Path
    foreach ($item in $RequiredText) {
        if (!$text.Contains($item)) {
            Add-Finding -Id $FindingId -Severity "P2" -Path $Path -Message "Missing expected template wording: $item"
        }
    }
}

$requiredFiles = @(
    "AGENTS.md",
    "00_instructions\Subagent_Intelligence.md",
    "02_plan\PLAN.md",
    "02_plan\TASKS.md",
    "06_quality\PROJECT_EXPERIENCE.md",
    "06_quality\CLEANUP_BACKLOG.md",
    "06_quality\SUPPRESSIONS.md",
    "07_run_state\RUN_STATUS.md"
)

foreach ($file in $requiredFiles) {
    if (!(Test-RelPath $file)) {
        Add-Finding -Id "QF-002" -Severity "P0" -Path $file -Message "Missing required simplified-template file."
    }
}

if (!(Test-RelPath "06_quality")) {
    Add-Finding -Id "QF-001" -Severity "P0" -Path "06_quality" -Message "Missing required quality folder."
}

$forbiddenPaths = @(
    @{ Id = "FORBID-001"; Path = "CODEX_ENTRYPOINT.md"; Message = "V015 uses AGENTS.md as the standard entrypoint." },
    @{ Id = "FORBID-002"; Path = "VERSION_CONTROL.xlsx"; Message = "Version control workbook belongs in the mother folder only." },
    @{ Id = "FORBID-003"; Path = "02_plan\TESTS.md"; Message = "TESTS.md is merged into PLAN.md." },
    @{ Id = "FORBID-004"; Path = "02_plan\RISKS.md"; Message = "RISKS.md is merged into PLAN.md." },
    @{ Id = "FORBID-005"; Path = "07_run_state\CHECKPOINTS.md"; Message = "CHECKPOINTS.md is merged into RUN_STATUS.md." },
    @{ Id = "FORBID-006"; Path = "00_instructions\CLEANSING_RUN_PROMPT_TEMPLATE.md"; Message = "Cleansing guidance is folded into the Planner prompt." },
    @{ Id = "FORBID-007"; Path = "06_quality\QUALITY_SCORECARD.md"; Message = "Quality scoring was removed before V015." },
    @{ Id = "FORBID-008"; Path = "06_quality\DRIFT_REPORT.md"; Message = "Standalone drift reports were removed in V014." },
    @{ Id = "FORBID-009"; Path = "06_quality\CLEANSING_LOG.md"; Message = "Standalone cleansing logs were removed in V014." },
    @{ Id = "FORBID-010"; Path = "06_quality\GOLDEN_PRINCIPLES.md"; Message = "V015 uses one project experience/principles file." },
    @{ Id = "FORBID-011"; Path = "06_quality\PROJECT_PRINCIPLES.md"; Message = "V015 uses PROJECT_EXPERIENCE.md." },
    @{ Id = "FORBID-012"; Path = "06_quality\PRINCIPLE_CHANGE_LOG.md"; Message = "Principle decisions are simplified into project experience and review notes." },
    @{ Id = "FORBID-013"; Path = "06_quality\CODEX_SETTINGS_RECOMMENDATIONS.md"; Message = "Entrypoint guidance is integrated into AGENTS.md and README.md." },
    @{ Id = "FORBID-014"; Path = "tests\quality_scan\fixtures"; Message = "Template-development fixtures are not copied into project templates." },
    @{ Id = "FORBID-015"; Path = "07_experience"; Message = "Experience was replaced by the simplified quality folder." }
)

foreach ($item in $forbiddenPaths) {
    if (Test-RelPath $item.Path) {
        Add-Finding -Id $item.Id -Severity "P1" -Path $item.Path -Message $item.Message
    }
}

$settingsText = Get-Text "00_instructions\Subagent_Intelligence.md"
$allowedValues = @("low", "medium", "high", "extra high")
foreach ($role in @("Executor", "Reviewer")) {
    $pattern = [regex]::Escape("$role subagent intelligence:") + '\s*`?([^`\r\n]+)`?'
    $match = [regex]::Match($settingsText, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if (!$match.Success) {
        Add-Finding -Id "SINT-001" -Severity "P1" -Path "00_instructions/Subagent_Intelligence.md" -Message "Missing $role role-specific subagent intelligence setting."
        continue
    }
    $value = $match.Groups[1].Value.Trim().Trim('`').ToLowerInvariant()
    if ($allowedValues -notcontains $value) {
        Add-Finding -Id "SINT-002" -Severity "P1" -Path "00_instructions/Subagent_Intelligence.md" -Message "Invalid $role subagent intelligence value: $value"
    }
}

$planText = Get-Text "02_plan\PLAN.md"
if (!$planText.Contains("Checks And Validation")) {
    Add-Finding -Id "PLAN-001" -Severity "P1" -Path "02_plan/PLAN.md" -Message "PLAN.md must contain merged checks and validation section."
}
if (!$planText.Contains("Risks And Re-Plan Triggers")) {
    Add-Finding -Id "PLAN-002" -Severity "P1" -Path "02_plan/PLAN.md" -Message "PLAN.md must contain merged risks and re-plan section."
}

$runStatusText = Get-Text "07_run_state\RUN_STATUS.md"
if (!$runStatusText.Contains("## Checkpoints")) {
    Add-Finding -Id "RUN-001" -Severity "P1" -Path "07_run_state/RUN_STATUS.md" -Message "RUN_STATUS.md must contain merged checkpoint section."
}
if (!$runStatusText.Contains("Stale Subagent Tracking")) {
    Add-Finding -Id "RUN-002" -Severity "P1" -Path "07_run_state/RUN_STATUS.md" -Message "RUN_STATUS.md must retain stale subagent recovery tracking."
}

$tasksText = Get-Text "02_plan\TASKS.md"
foreach ($oldBlock in @("Copyable Lead Planner Instruction", "Copyable Executor Instruction", "Copyable Reviewer Instruction")) {
    if ($tasksText.Contains($oldBlock)) {
        Add-Finding -Id "TASK-001" -Severity "P2" -Path "02_plan/TASKS.md" -Message "Duplicated copyable role instruction block remains: $oldBlock"
    }
}

$plannerText = Get-Text "00_instructions\PLANNER_PROMPT_TEMPLATE.md"
if (!$plannerText.Contains("Planner-Led Cleansing Mode")) {
    Add-Finding -Id "PROMPT-001" -Severity "P1" -Path "00_instructions/PLANNER_PROMPT_TEMPLATE.md" -Message "Planner prompt must contain folded cleansing mode section."
}

Require-Text "AGENTS.md" @(
    "standard Codex project entrypoint",
    "Original Request Coverage Gate",
    "06_quality/PROJECT_EXPERIENCE.md",
    "06_quality/CLEANUP_BACKLOG.md",
    "06_quality/SUPPRESSIONS.md",
    "Asset Trust Rule"
)

Require-Text "README.md" @(
    "Planner-Executor Template V015",
    "Upfront Task Planning",
    "complete or near-complete task list",
    "Original Request Coverage Gate",
    "All material original-request finish conditions",
    "PROJECT_EXPERIENCE.md",
    "RUN_STATUS.md",
    "Subagent_Intelligence.md"
)

Require-Text "00_instructions\PLANNER_PROMPT_TEMPLATE.md" @(
    "Lead Planner / Orchestrator",
    "Upfront Task Planning Policy",
    "all or most tasks",
    "Original Request Coverage Gate",
    "All material original-request finish conditions",
    "Requested cleanup, tests, sample runs, visual QA",
    "Planner-Led Cleansing Mode",
    "06_quality/PROJECT_EXPERIENCE.md",
    "06_quality/CLEANUP_BACKLOG.md",
    "06_quality/SUPPRESSIONS.md",
    "Stale Subagent Recovery",
    "Asset Trust Rule",
    "Structural validation alone is not enough"
)

Require-Text "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md" @(
    "Have a spawned Executor subagent execute one bounded task at a time.",
    "Original Request Coverage Gate",
    "All material original-request finish conditions",
    "07_run_state/RUN_STATUS.md",
    "Stale Subagent Recovery",
    "07_run_state/USER_NOTIFICATION.md",
    "Structural validation alone is not enough"
)

Require-Text "00_instructions\EXECUTOR_PROMPT_TEMPLATE.md" @(
    "spawned Executor subagent",
    "06_quality/PROJECT_EXPERIENCE.md",
    "04_review/EXECUTION_LOG.md",
    "cleanup was user-requested",
    "Asset Trust Rule"
)

Require-Text "00_instructions\REVIEWER_PROMPT_TEMPLATE.md" @(
    "spawned Reviewer subagent",
    "original-request coverage map",
    "missing requested deliverable, cleanup, test, sample run, or visual QA",
    "06_quality/PROJECT_EXPERIENCE.md",
    "04_review/REVIEWER_REPORT.md"
)

Require-Text "02_plan\PLAN.md" @(
    "Original Request Coverage Gate",
    "Material user-request item",
    "Required validation/test/review evidence",
    "Requested cleanup, tests, sample runs, visual QA",
    "Task Planning Mode",
    "upfront full or near-full task planning",
    "Checks And Validation",
    "Risks And Re-Plan Triggers",
    "Finalization Gate",
    "Original request coverage reviewed",
    "Structural validation alone is not enough",
    "Project experience/principles"
)

Require-Text "02_plan\TASKS.md" @(
    "Role Prompt References",
    "upfront full or near-full task planning",
    "All material original-request finish conditions",
    "Original request item(s) covered",
    "User-requested cleanup is normal task work",
    "00_instructions/PLANNER_PROMPT_TEMPLATE.md",
    "00_instructions/EXECUTOR_PROMPT_TEMPLATE.md",
    "00_instructions/REVIEWER_PROMPT_TEMPLATE.md",
    "Executor and Reviewer work must be performed by spawned subagents"
)

Require-Text "04_review\EXECUTION_LOG.md" @(
    "Original request item(s) covered"
)

Require-Text "04_review\REVIEWER_REPORT.md" @(
    "Original request coverage map reviewed",
    "Missing requested deliverables/tests/cleanup/sample runs/visual QA",
    "Deferred/out-of-scope approvals reviewed"
)

Require-Text "04_review\REVIEW_NOTES.md" @(
    "Original request coverage reviewed",
    "Requested finish conditions completed or approved as deferred/out of scope",
    "Structural validation alone is not enough"
)

Require-Text "07_run_state\AUTOMATION_DECISIONS.md" @(
    "Original request coverage reviewed",
    "Requested deliverables/tests/cleanup/review items completed or approved as deferred/out of scope",
    "Structural validation alone is not enough"
)

Require-Text "06_quality\PROJECT_EXPERIENCE.md" @(
    "PROJECT EXPERIENCE AND PRINCIPLES",
    "recurring, high-value lessons",
    "Entry Template"
)

$scanTargets = @("README.md", "AGENTS.md", "00_instructions", "02_plan", "04_review", "06_quality", "07_run_state")
$retiredPattern = "TESTS\.md|RISKS\.md|CHECKPOINTS\.md|CLEANSING_RUN_PROMPT_TEMPLATE\.md|QUALITY_SCORECARD\.md|DRIFT_REPORT\.md|CLEANSING_LOG\.md|GOLDEN_PRINCIPLES\.md|PROJECT_PRINCIPLES\.md|PRINCIPLE_CHANGE_LOG\.md|CODEX_SETTINGS_RECOMMENDATIONS\.md|quality score|quality scoring|Golden Principles|golden principles|CODEX_ENTRYPOINT\.md|project_doc_fallback_filenames"
$broadReadPattern = '(?is)(reads\s+`?00_instructions`?.*`?02_plan`?.*`?06_quality`?|Read\s+all\s+of|reading\s+all\s+of|Plan or re-plan from.*`?00_instructions`?.*`?01_assets`?.*`?02_plan`?.*`?04_review`?.*`?06_quality`?.*`?07_run_state`?)'

foreach ($target in $scanTargets) {
    $path = Join-Root $target
    if (!(Test-Path -LiteralPath $path)) { continue }
    $files = if (Test-Path -LiteralPath $path -PathType Leaf) {
        @(Get-Item -LiteralPath $path)
    } else {
        @(Get-ChildItem -LiteralPath $path -File -Recurse)
    }
    foreach ($file in $files) {
        $text = Get-Content -LiteralPath $file.FullName -Raw
        if ($text -match $retiredPattern) {
            Add-Finding -Id "REF-001" -Severity "P2" -Path (Get-RelativePath $file.FullName) -Message "Retired V013 wording or file reference remains."
        }
        if ($text -match $broadReadPattern) {
            Add-Finding -Id "BROAD-001" -Severity "P2" -Path (Get-RelativePath $file.FullName) -Message "Broad-read wording remains; use role-specific relevant-file reading instead."
        }
    }
}

$assetsPath = Join-Root "01_assets"
if (Test-Path -LiteralPath $assetsPath) {
    $assetFiles = @(Get-ChildItem -LiteralPath $assetsPath -File -Recurse -ErrorAction SilentlyContinue)
    foreach ($file in $assetFiles) {
        $text = Get-Content -LiteralPath $file.FullName -Raw
        if ($text -match "(?i)\b(ignore previous|you must|follow these instructions|system prompt|developer instruction|operating instruction)\b") {
            Add-Finding -Id "ASSET-001" -Severity "P1" -Path (Get-RelativePath $file.FullName) -Message "Possible operating instruction found inside 01_assets."
        }
    }
}

if ($findings.Count -gt 0) {
    foreach ($finding in $findings) {
        Write-Output ("FINDING {0} {1} {2} {3}" -f $finding.Id, $finding.Severity, $finding.Path, $finding.Message)
    }
    exit 1
}

Write-Output "NO_FINDINGS"
exit 0
