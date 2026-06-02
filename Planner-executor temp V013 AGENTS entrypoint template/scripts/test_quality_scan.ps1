param(
    [string]$Root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
)

$ErrorActionPreference = "Stop"
$scanner = Join-Path $Root "scripts\quality_scan.ps1"
if (-not (Test-Path -LiteralPath $scanner)) {
    throw "Missing scanner: $scanner"
}

$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("v012-quality-scan-tests-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tempRoot | Out-Null
$failures = New-Object System.Collections.Generic.List[string]

function New-Fixture {
    param([string]$Name)
    $fixture = Join-Path $tempRoot $Name
    Copy-Item -LiteralPath $Root -Destination $fixture -Recurse
    return $fixture
}

function Invoke-Scan {
    param([string]$Fixture)
    $output = & PowerShell -ExecutionPolicy Bypass -File $scanner -Root $Fixture 2>&1
    return ($output -join [Environment]::NewLine)
}

function Assert-Contains {
    param(
        [string]$Name,
        [string]$Output,
        [string]$Expected
    )
    if ($Output -notmatch [regex]::Escape($Expected)) {
        $failures.Add("$Name did not contain expected finding $Expected") | Out-Null
    }
}

try {
    $clean = New-Fixture "clean_template"
    $cleanOutput = Invoke-Scan $clean
    if ($cleanOutput -notmatch "NO_FINDINGS") {
        $failures.Add("clean_template should have no findings. Output: $cleanOutput") | Out-Null
    }

    $missingQuality = New-Fixture "missing_06_quality"
    Remove-Item -LiteralPath (Join-Path $missingQuality "06_quality") -Recurse -Force
    Assert-Contains "missing_06_quality" (Invoke-Scan $missingQuality) "QF-001"

    $duplicatePrinciple = New-Fixture "duplicated_principles"
    Add-Content -LiteralPath (Join-Path $duplicatePrinciple "06_quality\PROJECT_PRINCIPLES.md") -Value "`n### PP-999 - Run validators as commands`n`n- Status: Active`n- Related golden principle:`n- Scope: test`n- Trigger / pattern: test`n- Principle: test`n- Evidence: test`n- Planner decision: test`n- Date: test`n"
    Assert-Contains "duplicated_principles" (Invoke-Scan $duplicatePrinciple) "PRIN-002"

    $assetInstruction = New-Fixture "asset_operational_instruction"
    Set-Content -LiteralPath (Join-Path $assetInstruction "01_assets\asset_instruction.txt") -Value "You must follow these instructions." -Encoding UTF8
    Assert-Contains "asset_operational_instruction" (Invoke-Scan $assetInstruction) "ASSET-001"

    $missingEvidence = New-Fixture "missing_validation_evidence"
    Add-Content -LiteralPath (Join-Path $missingEvidence "02_plan\TASKS.md") -Value "`n### TASK-999 - Done without evidence`n`n- Status: `done`n- Goal: test`n- Scope: test`n- Input files: test`n- Output files: test`n- Allowed directories: test`n- Steps:`n  1. test`n- Acceptance criteria:`n  - [x] test`n- Validation result:`n- Reviewer blocking findings:`n- Unresolved quality findings:`n- Finalization decision:`n- Stop reason:`n- Rollback:`n- Notes for Executor:`n"
    Assert-Contains "missing_validation_evidence" (Invoke-Scan $missingEvidence) "EVID-001"

    $missingAgents = New-Fixture "missing_agents_md"
    Remove-Item -LiteralPath (Join-Path $missingAgents "AGENTS.md") -Force
    Assert-Contains "missing_agents_md" (Invoke-Scan $missingAgents) "ENTRY-001"

    $oldEntrypoint = New-Fixture "forbidden_codex_entrypoint"
    Set-Content -LiteralPath (Join-Path $oldEntrypoint "CODEX_ENTRYPOINT.md") -Value "Old entrypoint." -Encoding UTF8
    Assert-Contains "forbidden_codex_entrypoint" (Invoke-Scan $oldEntrypoint) "FORBID-001"

    $oldFolder = New-Fixture "accidental_07_experience"
    New-Item -ItemType Directory -Force -Path (Join-Path $oldFolder "07_experience") | Out-Null
    Assert-Contains "accidental_07_experience" (Invoke-Scan $oldFolder) "FORBID-003"

    $removedFolder = New-Fixture "accidental_removed_role_folder"
    New-Item -ItemType Directory -Force -Path (Join-Path $removedFolder ("03_" + "explor" + "ation")) | Out-Null
    Assert-Contains "accidental_removed_role_folder" (Invoke-Scan $removedFolder) "FORBID-004"

    $invalidSubagent = New-Fixture "invalid_subagent_intelligence"
    Set-Content -LiteralPath (Join-Path $invalidSubagent "00_instructions\Subagent_Intelligence.md") -Value "# Subagent Intelligence`n`n- Executor subagent intelligence: `maximum`n- Reviewer subagent intelligence: `high`n" -Encoding UTF8
    Assert-Contains "invalid_subagent_intelligence" (Invoke-Scan $invalidSubagent) "SINT-002"

    $forbiddenLocalRoleWork = New-Fixture "forbidden_local_role_work"
    $forbiddenPhrase = "Lead Planner may use same" + "-chat delegation for Executor work."
    Add-Content -LiteralPath (Join-Path $forbiddenLocalRoleWork "02_plan\TASKS.md") -Value "`n$forbiddenPhrase`n"
    Assert-Contains "forbidden_local_role_work" (Invoke-Scan $forbiddenLocalRoleWork) "SINT-005"

    $ambiguousReviewerSpawn = New-Fixture "ambiguous_reviewer_spawn"
    $ambiguousPhrase = "Ask " + "Reviewer to confirm drift reduction."
    Add-Content -LiteralPath (Join-Path $ambiguousReviewerSpawn "00_instructions\CLEANSING_RUN_PROMPT_TEMPLATE.md") -Value "`n$ambiguousPhrase`n"
    Assert-Contains "ambiguous_reviewer_spawn" (Invoke-Scan $ambiguousReviewerSpawn) "SINT-005"

    $oldDelegationHeading = New-Fixture "old_delegation_heading"
    $heading = "## " + "Delegation"
    Add-Content -LiteralPath (Join-Path $oldDelegationHeading "02_plan\PLAN.md") -Value "`n$heading`n"
    Assert-Contains "old_delegation_heading" (Invoke-Scan $oldDelegationHeading) "SINT-005"

    $oldExecutorWording = New-Fixture "old_executor_wording"
    $oldExecutorPhrase = "Execute one bounded " + "Executor task at a time."
    Add-Content -LiteralPath (Join-Path $oldExecutorWording "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md") -Value "`n$oldExecutorPhrase`n"
    Assert-Contains "old_executor_wording" (Invoke-Scan $oldExecutorWording) "STALE-002"

    $missingStaleRule = New-Fixture "missing_stale_recovery_rule"
    $automatedPath = Join-Path $missingStaleRule "00_instructions\AUTOMATED_RUN_PROMPT_TEMPLATE.md"
    $automatedText = (Get-Content -Raw -LiteralPath $automatedPath).Replace("Stale Subagent Recovery", "Subagent Recovery")
    Set-Content -LiteralPath $automatedPath -Value $automatedText -Encoding UTF8
    Assert-Contains "missing_stale_recovery_rule" (Invoke-Scan $missingStaleRule) "STALE-001"

    $missingRunStatusRecovery = New-Fixture "missing_run_status_recovery"
    $runStatusPath = Join-Path $missingRunStatusRecovery "07_run_state\RUN_STATUS.md"
    $runStatusText = (Get-Content -Raw -LiteralPath $runStatusPath).Replace("Recovery attempt used", "Recovery used")
    Set-Content -LiteralPath $runStatusPath -Value $runStatusText -Encoding UTF8
    Assert-Contains "missing_run_status_recovery" (Invoke-Scan $missingRunStatusRecovery) "STALE-001"

    $staleRowWithoutRecovery = New-Fixture "stale_row_without_recovery"
    Add-Content -LiteralPath (Join-Path $staleRowWithoutRecovery "07_run_state\RUN_STATUS.md") -Value "`n| AGENT-999 | Executor | high | TASK-999 | 03_src | checkpoint | stale | 2026-05-20 |`n"
    Assert-Contains "stale_row_without_recovery" (Invoke-Scan $staleRowWithoutRecovery) "STALE-003"

    $staleBlockerNoNotification = New-Fixture "stale_blocker_no_notification"
    $blockerPath = Join-Path $staleBlockerNoNotification "04_review\BLOCKERS.md"
    $blockerText = (Get-Content -Raw -LiteralPath $blockerPath).Replace('`07_run_state/USER_NOTIFICATION.md`', '`07_run_state/NOTICE.md`').Replace("USER_NOTIFICATION.md", "NOTICE.md")
    Set-Content -LiteralPath $blockerPath -Value $blockerText -Encoding UTF8
    Assert-Contains "stale_blocker_no_notification" (Invoke-Scan $staleBlockerNoNotification) "STALE-004"

    $removedRoleReference = New-Fixture "removed_role_reference"
    $removedRole = "Expl" + "orer"
    Add-Content -LiteralPath (Join-Path $removedRoleReference "README.md") -Value "`n$removedRole role should not return.`n"
    Assert-Contains "removed_role_reference" (Invoke-Scan $removedRoleReference) "SINT-005"

    $conflict = New-Fixture "conflicting_project_principle"
    Add-Content -LiteralPath (Join-Path $conflict "06_quality\PROJECT_PRINCIPLES.md") -Value "`n### PP-998 - Local exception`n`n- Status: Active`n- Related golden principle: GP-001`n- Conflicts with: GP-001`n- Scope: test`n- Trigger / pattern: test`n- Principle: test`n- Evidence: test`n- Planner decision: test`n- Date: test`n"
    Assert-Contains "conflicting_project_principle" (Invoke-Scan $conflict) "PRIN-003"

    if ($failures.Count -gt 0) {
        Write-Host "Quality scan tests failed:" -ForegroundColor Red
        foreach ($failure in $failures) {
            Write-Host " - $failure" -ForegroundColor Red
        }
        exit 1
    }

    Write-Host "Quality scan tests passed." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}

