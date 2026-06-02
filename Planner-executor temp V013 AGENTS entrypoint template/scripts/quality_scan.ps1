param(
    [string]$Root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path,
    [switch]$NoWrite
)

$ErrorActionPreference = "Stop"
$findings = New-Object System.Collections.Generic.List[object]

function Add-Finding {
    param(
        [string]$Id,
        [string]$Severity,
        [string]$Rule,
        [string]$Path,
        [string]$Message
    )

    $findings.Add([pscustomobject]@{
        Id = $Id
        Severity = $Severity
        Rule = $Rule
        Path = $Path
        Message = $Message
    }) | Out-Null
}

function Get-RelativePath {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return "" }
    $rootFull = [System.IO.Path]::GetFullPath($Root).TrimEnd('\')
    $pathFull = [System.IO.Path]::GetFullPath($Path)
    if ($pathFull.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
        return $pathFull.Substring($rootFull.Length).TrimStart('\')
    }
    return $Path
}

function Get-SectionTextAfter {
    param(
        [string]$Text,
        [string]$Heading
    )

    $escaped = [regex]::Escape($Heading)
    $match = [regex]::Match($Text, "(?ms)^##\s+$escaped\s*(.*)$")
    if ($match.Success) { return $match.Groups[1].Value }
    return ""
}

function Get-Principles {
    param(
        [string]$Path,
        [string]$Prefix,
        [string]$Heading
    )

    if (-not (Test-Path -LiteralPath $Path)) { return @() }
    $text = Get-Content -Raw -LiteralPath $Path
    if (-not [string]::IsNullOrWhiteSpace($Heading)) {
        $text = Get-SectionTextAfter -Text $text -Heading $Heading
    }
    $matches = [regex]::Matches($text, "(?m)^###\s+($Prefix-\d+)\s+-\s+(.+?)\s*$")
    $items = @()
    foreach ($match in $matches) {
        $items += [pscustomobject]@{
            Id = $match.Groups[1].Value
            Title = $match.Groups[2].Value.Trim()
            Text = $text
        }
    }
    return $items
}

$qualityDir = Join-Path $Root "06_quality"
$requiredQualityFiles = @(
    "PROJECT_PRINCIPLES.md",
    "GOLDEN_PRINCIPLES.md",
    "PRINCIPLE_CHANGE_LOG.md",
    "DRIFT_REPORT.md",
    "QUALITY_SCORECARD.md",
    "CLEANUP_BACKLOG.md",
    "SUPPRESSIONS.md",
    "CLEANSING_LOG.md",
    "CODEX_SETTINGS_RECOMMENDATIONS.md"
)

if (-not (Test-Path -LiteralPath (Join-Path $Root "00_instructions\Subagent_Intelligence.md"))) {
    Add-Finding -Id "SINT-001" -Severity "P1" -Rule "missing-subagent-intelligence" -Path "00_instructions/Subagent_Intelligence.md" -Message "Missing role-specific subagent intelligence preference file."
} else {
    $subagentText = Get-Content -Raw -LiteralPath (Join-Path $Root "00_instructions\Subagent_Intelligence.md")
    if ($subagentText -notmatch '(?im)^-\s*Executor subagent intelligence:\s*`?(low|medium|high|extra high)`?\s*$') {
        Add-Finding -Id "SINT-002" -Severity "P1" -Rule "invalid-subagent-intelligence" -Path "00_instructions/Subagent_Intelligence.md" -Message "Executor subagent intelligence must be low, medium, high, or extra high."
    }
    if ($subagentText -notmatch '(?im)^-\s*Reviewer subagent intelligence:\s*`?(low|medium|high|extra high)`?\s*$') {
        Add-Finding -Id "SINT-002" -Severity "P1" -Rule "invalid-subagent-intelligence" -Path "00_instructions/Subagent_Intelligence.md" -Message "Reviewer subagent intelligence must be low, medium, high, or extra high."
    }
    if ($subagentText -notmatch "Default Policy" -or $subagentText -notmatch "If either role value is missing, blank, or invalid" -or $subagentText -notmatch "high") {
        Add-Finding -Id "SINT-003" -Severity "P2" -Rule "missing-subagent-intelligence-default" -Path "00_instructions/Subagent_Intelligence.md" -Message "Subagent intelligence file must document the high default policy."
    }
    if ($subagentText -notmatch "These preferences apply only to spawned Executor and Reviewer subagents") {
        Add-Finding -Id "SINT-004" -Severity "P2" -Rule "missing-spawned-subagent-scope" -Path "00_instructions/Subagent_Intelligence.md" -Message "Subagent intelligence file must apply only to spawned Executor and Reviewer subagents."
    }
}

if (-not (Test-Path -LiteralPath (Join-Path $Root "AGENTS.md"))) {
    Add-Finding -Id "ENTRY-001" -Severity "P0" -Rule "missing-agents-entrypoint" -Path "AGENTS.md" -Message "Missing standard local AGENTS.md entrypoint."
} else {
    $agentsText = Get-Content -Raw -LiteralPath (Join-Path $Root "AGENTS.md")
    $requiredEntrypointText = @(
        "standard Codex project entrypoint",
        "00_instructions",
        "00_instructions/Subagent_Intelligence.md",
        "06_quality/PROJECT_PRINCIPLES.md",
        "06_quality/GOLDEN_PRINCIPLES.md",
        "06_quality/QUALITY_SCORECARD.md",
        "06_quality/CLEANUP_BACKLOG.md",
        "Do not copy operating rules into"
    )
    foreach ($required in $requiredEntrypointText) {
        if ($agentsText -notlike "*$required*") {
            Add-Finding -Id "ENTRY-002" -Severity "P1" -Rule "incomplete-agents-entrypoint" -Path "AGENTS.md" -Message "AGENTS.md is missing required entrypoint text: $required"
        }
    }
}

if (-not (Test-Path -LiteralPath $qualityDir)) {
    Add-Finding -Id "QF-001" -Severity "P0" -Rule "required-quality-folder" -Path "06_quality" -Message "Missing required quality folder."
} else {
    foreach ($file in $requiredQualityFiles) {
        $path = Join-Path $qualityDir $file
        if (-not (Test-Path -LiteralPath $path)) {
            Add-Finding -Id "QF-002" -Severity "P0" -Rule "required-quality-file" -Path "06_quality/$file" -Message "Missing required quality file."
        }
    }
}

$forbidden = @(
    @{ Id = "FORBID-001"; Path = "CODEX_ENTRYPOINT.md"; Message = "CODEX_ENTRYPOINT.md was replaced by AGENTS.md in V013." },
    @{ Id = "FORBID-002"; Path = "VERSION_CONTROL.xlsx"; Message = "VERSION_CONTROL.xlsx belongs only in the mother folder." },
    @{ Id = "FORBID-003"; Path = "07_experience"; Message = "07_experience was removed in V005 and must not exist." },
    @{ Id = "FORBID-004"; Path = ("03_" + "explor" + "ation"); Message = "Removed evidence-gathering folder must not exist." },
    @{ Id = "FORBID-005"; Path = ("04_" + "src"); Message = "Old V009 source folder must not exist after compact renumbering." },
    @{ Id = "FORBID-006"; Path = ("05_" + "review"); Message = "Old V009 review folder must not exist after compact renumbering." },
    @{ Id = "FORBID-007"; Path = ("06_" + "output"); Message = "Old V009 output folder must not exist after compact renumbering." },
    @{ Id = "FORBID-008"; Path = ("07_" + "quality"); Message = "Old V009 quality folder must not exist after compact renumbering." },
    @{ Id = "FORBID-009"; Path = ("08_" + "run_state"); Message = "Old V009 run-state folder must not exist after compact renumbering." },
    @{ Id = "FORBID-010"; Path = ("00_instructions\EXPL" + "ORER_PROMPT_TEMPLATE.md"); Message = "Removed role prompt must not exist." }
)

foreach ($item in $forbidden) {
    $path = Join-Path $Root $item.Path
    if (Test-Path -LiteralPath $path) {
        Add-Finding -Id $item.Id -Severity "P0" -Rule "forbidden-path" -Path $item.Path -Message $item.Message
    }
}

$docsToScan = @()
foreach ($relative in @("README.md", "AGENTS.md", "00_instructions", "02_plan", "04_review", "07_run_state", "06_quality")) {
    $path = Join-Path $Root $relative
    if (Test-Path -LiteralPath $path) {
        if ((Get-Item -LiteralPath $path).PSIsContainer) {
            $docsToScan += Get-ChildItem -LiteralPath $path -Recurse -File -Filter "*.md"
        } else {
            $docsToScan += Get-Item -LiteralPath $path
        }
    }
}

$oldReferencePattern = "07_experience|PROJECT_LESSONS\.md|LONG_TERM_LESSONS\.md|long-term lessons|experience lessons|CODEX_ENTRYPOINT\.md|project_doc_fallback_filenames"
foreach ($file in $docsToScan) {
    if ($file.FullName -match "\\06_quality\\(DRIFT_REPORT|QUALITY_SCORECARD|CLEANSING_LOG)\.md$") { continue }
    $text = Get-Content -Raw -LiteralPath $file.FullName
    if ($text -match $oldReferencePattern) {
        Add-Finding -Id "REF-001" -Severity "P1" -Rule "old-experience-reference" -Path (Get-RelativePath $file.FullName) -Message "Old experience-layer wording remains in a user-facing template file."
    }
    $forbiddenSubagentPattern = "(?m)^-\s*Subagent intelligence:|spawn/delegation plus selected intelligence|Record every spawn/delegation, subagent intelligence value|for each spawn/delegation|Project subagent intelligence:|Spawned subagent intelligence:|project-level subagent intelligence setting|project-level subagent intelligence value|" + "same" + "-chat|role " + "switching|Subagent intelligence if " + "spawned|N" + "/A|Ask " + "Reviewer|Subagent Spawn / " + "Delegation Template|## " + "Delegation|spawn / " + "do locally|Execute one bounded " + "Executor task at a time|Expl" + "orer|explor" + "ation|Information " + "Collector|03_" + "explor" + "ation|04_" + "src|05_" + "review|06_" + "output|07_" + "quality|08_" + "run_state|EXPL" + "ORER_PROMPT_TEMPLATE"
    if ($text -match $forbiddenSubagentPattern) {
        Add-Finding -Id "SINT-005" -Severity "P2" -Rule "stale-subagent-intelligence-wording" -Path (Get-RelativePath $file.FullName) -Message "Stale subagent intelligence wording remains."
    }
}

$staleRecoveryChecks = @(
    @{
        Path = "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md"
        Required = @("Have a spawned Executor subagent execute one bounded task at a time", "Stale Subagent Recovery", "expected checkpoint or completion condition", "one recovery attempt only", "USER_NOTIFICATION.md")
    },
    @{
        Path = "07_run_state\RUN_STATUS.md"
        Required = @("Expected checkpoint or completion condition", "Stale status", "Recovery attempt used", "not stale / stale", "none / respawn / replan")
    },
    @{
        Path = "07_run_state\AUTOMATION_DECISIONS.md"
        Required = @("Stale Subagent Recovery Template", "Decision type: stale-subagent recovery", "Expected checkpoint or completion condition", "Recovery attempt used", "User notification written")
    },
    @{
        Path = "07_run_state\USER_NOTIFICATION.md"
        Required = @("Stale subagent involved", "Stale agent ID", "Expected checkpoint or completion condition", "Recovery attempt used", "Missing evidence or report")
    },
    @{
        Path = "02_plan\TASKS.md"
        Required = @("Expected checkpoint or completion condition", "Expected evidence location", "Stale subagent recovery status", "Stale or partial subagent output is not accepted")
    },
    @{
        Path = "04_review\BLOCKERS.md"
        Required = @("Stale recovery status", "Recovery attempt used", "If stale recovery is unresolved", "USER_NOTIFICATION.md")
    },
    @{
        Path = "04_review\REVIEW_NOTES.md"
        Required = @("Stale subagent recovery status")
    }
)

foreach ($check in $staleRecoveryChecks) {
    $path = Join-Path $Root $check.Path
    if (-not (Test-Path -LiteralPath $path)) {
        Add-Finding -Id "STALE-001" -Severity "P1" -Rule "missing-stale-subagent-recovery" -Path $check.Path -Message "Missing file required for stale subagent recovery checks."
        continue
    }
    $text = Get-Content -Raw -LiteralPath $path
    foreach ($required in $check.Required) {
        if ($text -notlike "*$required*") {
            Add-Finding -Id "STALE-001" -Severity "P1" -Rule "missing-stale-subagent-recovery" -Path $check.Path -Message "Missing stale subagent recovery text: $required."
        }
    }
}

$automatedPromptPath = Join-Path $Root "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md"
if (Test-Path -LiteralPath $automatedPromptPath) {
    $automatedText = Get-Content -Raw -LiteralPath $automatedPromptPath
    $oldExecutorPhrase = "Execute one bounded " + "Executor task at a time"
    if ($automatedText -like "*$oldExecutorPhrase*") {
        Add-Finding -Id "STALE-002" -Severity "P2" -Rule "old-ambiguous-executor-wording" -Path "00_instructions/AUTOMATED_RUN_PROMPT_TEMPLATE.md" -Message "Automated prompt still uses ambiguous Executor wording instead of spawned Executor wording."
    }
}

$runStatusPath = Join-Path $Root "07_run_state\RUN_STATUS.md"
if (Test-Path -LiteralPath $runStatusPath) {
    $runLines = Get-Content -LiteralPath $runStatusPath
    foreach ($line in $runLines) {
        if ($line -match '\|\s*[^|]+\s*\|.*\bstale\b' -and $line -notmatch 'Recovery attempt used|not stale|none|respawn|replan') {
            Add-Finding -Id "STALE-003" -Severity "P1" -Rule "stale-agent-without-recovery-status" -Path "07_run_state/RUN_STATUS.md" -Message "A stale subagent row lacks recovery-attempt status."
        }
    }
}

$blockersPath = Join-Path $Root "04_review\BLOCKERS.md"
if (Test-Path -LiteralPath $blockersPath) {
    $blockersText = Get-Content -Raw -LiteralPath $blockersPath
    if ($blockersText -match "Stale recovery status" -and $blockersText -notmatch "USER_NOTIFICATION\.md") {
        Add-Finding -Id "STALE-004" -Severity "P1" -Rule "stale-blocker-without-user-notification" -Path "04_review/BLOCKERS.md" -Message "Stale subagent blockers must reference USER_NOTIFICATION.md escalation."
    }
}

$assetDir = Join-Path $Root "01_assets"
if (Test-Path -LiteralPath $assetDir) {
    $assetFiles = Get-ChildItem -LiteralPath $assetDir -Recurse -File -ErrorAction SilentlyContinue
    foreach ($file in $assetFiles) {
        $text = Get-Content -Raw -LiteralPath $file.FullName -ErrorAction SilentlyContinue
        if ($text -match "(?i)\b(you must|you shall|must follow|operating instruction|follow these instructions|always|never)\b") {
            Add-Finding -Id "ASSET-001" -Severity "P0" -Rule "asset-instruction-candidate" -Path (Get-RelativePath $file.FullName) -Message "Possible operating instruction found inside 01_assets."
        }
    }
}

$projectPath = Join-Path $qualityDir "PROJECT_PRINCIPLES.md"
$goldenPath = Join-Path $qualityDir "GOLDEN_PRINCIPLES.md"
$suppressionsPath = Join-Path $qualityDir "SUPPRESSIONS.md"
$projectPrinciples = Get-Principles -Path $projectPath -Prefix "PP" -Heading "Active Project Principles"
$goldenPrinciples = Get-Principles -Path $goldenPath -Prefix "GP" -Heading "Active Golden Principles"

$duplicateProjectIds = $projectPrinciples | Group-Object Id | Where-Object { $_.Count -gt 1 }
foreach ($dup in $duplicateProjectIds) {
    Add-Finding -Id "PRIN-001" -Severity "P1" -Rule "duplicate-project-principle-id" -Path "06_quality/PROJECT_PRINCIPLES.md" -Message "Duplicate project principle ID: $($dup.Name)."
}

$duplicateGoldenIds = $goldenPrinciples | Group-Object Id | Where-Object { $_.Count -gt 1 }
foreach ($dup in $duplicateGoldenIds) {
    Add-Finding -Id "PRIN-001" -Severity "P1" -Rule "duplicate-golden-principle-id" -Path "06_quality/GOLDEN_PRINCIPLES.md" -Message "Duplicate golden principle ID: $($dup.Name)."
}

foreach ($pp in $projectPrinciples) {
    foreach ($gp in $goldenPrinciples) {
        if ($pp.Title -eq $gp.Title) {
            Add-Finding -Id "PRIN-002" -Severity "P2" -Rule "duplicated-principle-title" -Path "06_quality/PROJECT_PRINCIPLES.md" -Message "Project principle duplicates golden principle title '$($gp.Title)'. Cite $($gp.Id) instead."
        }
    }
}

if (Test-Path -LiteralPath $projectPath) {
    $projectText = Get-Content -Raw -LiteralPath $projectPath
    $suppressionText = if (Test-Path -LiteralPath $suppressionsPath) { Get-Content -Raw -LiteralPath $suppressionsPath } else { "" }
    $conflictMatches = [regex]::Matches($projectText, "(?ms)^###\s+(PP-\d+)\s+-\s+.+?(?=^###\s+PP-\d+\s+-|\z)")
    foreach ($match in $conflictMatches) {
        $section = $match.Value
        $ppId = $match.Groups[1].Value
        if ($section -match "(?im)^-\s*Conflicts with:\s*(GP-\d+)") {
            if ($suppressionText -notmatch [regex]::Escape($ppId)) {
                Add-Finding -Id "PRIN-003" -Severity "P1" -Rule "unsuppressed-principle-conflict" -Path "06_quality/PROJECT_PRINCIPLES.md" -Message "$ppId conflicts with a golden principle but has no suppression."
            }
        }
    }
}

$backlogPath = Join-Path $qualityDir "CLEANUP_BACKLOG.md"
if (Test-Path -LiteralPath $backlogPath) {
    $backlogText = Get-Content -Raw -LiteralPath $backlogPath
    $backlog = Get-SectionTextAfter -Text $backlogText -Heading "Backlog"
    $cleanupMatches = [regex]::Matches($backlog, "(?ms)^###\s+(CLEANUP-\d+)\s+-\s+.+?(?=^###\s+CLEANUP-\d+\s+-|\z)")
    foreach ($match in $cleanupMatches) {
        $section = $match.Value
        if ($section -notmatch "(?im)^-\s*Planner approval:\s*(approved|yes|approved by .+)") {
            Add-Finding -Id "BACKLOG-001" -Severity "P1" -Rule "cleanup-without-planner-approval" -Path "06_quality/CLEANUP_BACKLOG.md" -Message "$($match.Groups[1].Value) lacks Planner approval."
        }
    }
}

$tasksPath = Join-Path $Root "02_plan\TASKS.md"
$executionLogPath = Join-Path $Root "04_review\EXECUTION_LOG.md"
if (Test-Path -LiteralPath $tasksPath) {
    $tasksText = Get-Content -Raw -LiteralPath $tasksPath
    $executionText = if (Test-Path -LiteralPath $executionLogPath) { Get-Content -Raw -LiteralPath $executionLogPath } else { "" }
    $taskMatches = [regex]::Matches($tasksText, "(?ms)^###\s+(TASK-\d+)\s+-\s+.+?(?=^###\s+TASK-\d+\s+-|\z)")
    foreach ($match in $taskMatches) {
        $taskId = $match.Groups[1].Value
        $body = $match.Value
        if ($body -match "(?m)^-\s+Status:\s+`?done`?" -and $executionText -notmatch "(?m)^###\s+$([regex]::Escape($taskId))\b") {
            Add-Finding -Id "EVID-001" -Severity "P1" -Rule "missing-execution-evidence" -Path "02_plan/TASKS.md" -Message "$taskId is done but has no matching execution log entry."
        }
    }
}

$counts = @{
    P0 = @($findings | Where-Object { $_.Severity -eq "P0" }).Count
    P1 = @($findings | Where-Object { $_.Severity -eq "P1" }).Count
    P2 = @($findings | Where-Object { $_.Severity -eq "P2" }).Count
    P3 = @($findings | Where-Object { $_.Severity -eq "P3" }).Count
}

$score = 100 - ($counts.P0 * 25) - ($counts.P1 * 10) - ($counts.P2 * 4) - ($counts.P3 * 1)
if ($score -lt 0) { $score = 0 }
$status = if ($score -ge 90) { "Green" } elseif ($score -ge 70) { "Yellow" } else { "Red" }
$scanTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

foreach ($finding in $findings) {
    Write-Output ("FINDING {0} {1} {2} {3}" -f $finding.Id, $finding.Severity, $finding.Path, $finding.Message)
}
if ($findings.Count -eq 0) {
    Write-Output "NO_FINDINGS"
}
Write-Output ("QUALITY_SCORE {0} {1}" -f $score, $status)

if (-not $NoWrite -and (Test-Path -LiteralPath $qualityDir)) {
    $reportPath = Join-Path $qualityDir "DRIFT_REPORT.md"
    $scorePath = Join-Path $qualityDir "QUALITY_SCORECARD.md"

    $report = @(
        "# Drift Report",
        "",
        "Raw scanner findings are written here by `scripts/quality_scan.ps1`.",
        "",
        "## Latest Scan",
        "",
        "- Scan time: $scanTime",
        "- Root: $Root",
        "- Findings: $($findings.Count)",
        "- Quality score: $score",
        "- Status: $status",
        "",
        "## Findings"
    )
    if ($findings.Count -eq 0) {
        $report += ""
        $report += "No findings."
    } else {
        foreach ($finding in $findings) {
            $report += ""
            $report += "### $($finding.Id) - $($finding.Rule)"
            $report += ""
            $report += "- Severity: $($finding.Severity)"
            $report += "- Path: $($finding.Path)"
            $report += "- Message: $($finding.Message)"
        }
    }
    Set-Content -LiteralPath $reportPath -Value ($report -join [Environment]::NewLine) -Encoding UTF8

    $scorecard = @(
        "# Quality Scorecard",
        "",
        "Lead Planner and cleansing runs use this file to track quality drift over time.",
        "",
        "## Current Score",
        "",
        "- Last scan: $scanTime",
        "- Overall score: $score",
        "- Status: $status",
        "- Open P0 findings: $($counts.P0)",
        "- Open P1 findings: $($counts.P1)",
        "- Open P2 findings: $($counts.P2)",
        "- Open P3 findings: $($counts.P3)",
        "- Auto-fix eligible:",
        "- Requires human judgment:",
        "- Suppressed findings:",
        "- Trend: Stable",
        "- Next recommended cleanup:",
        "",
        "## Scoring Rule",
        "",
        "Start at 100 and subtract:",
        "",
        "- 25 points per P0 structural violation",
        "- 10 points per P1 workflow violation",
        "- 4 points per P2 consistency violation",
        "- 1 point per P3 cosmetic or documentation drift",
        "- 5 points if the last scan is stale"
    )
    Set-Content -LiteralPath $scorePath -Value ($scorecard -join [Environment]::NewLine) -Encoding UTF8
}

