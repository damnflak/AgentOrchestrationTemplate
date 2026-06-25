param()

$ErrorActionPreference = "Stop"
$TemplateRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$Scanner = Join-Path $TemplateRoot "scripts\quality_scan.ps1"
$TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("v016_quality_scan_tests_" + [guid]::NewGuid().ToString("N"))

function New-Fixture {
    param([string]$Name)
    $fixture = Join-Path $TempRoot $Name
    Copy-Item -LiteralPath $TemplateRoot -Destination $fixture -Recurse
    return $fixture
}

function Invoke-Scan {
    param([string]$Root)
    $output = & $Scanner -Root $Root -NoWrite 2>&1 | Out-String
    return [pscustomobject]@{
        ExitCode = $LASTEXITCODE
        Output = $output
    }
}

function Assert-Pass {
    param(
        [string]$Name,
        [object]$Result
    )
    if ($Result.ExitCode -ne 0 -or $Result.Output -notmatch "NO_FINDINGS") {
        throw "$Name expected pass but got exit $($Result.ExitCode): $($Result.Output)"
    }
}

function Assert-Finding {
    param(
        [string]$Name,
        [object]$Result,
        [string]$FindingId
    )
    if ($Result.ExitCode -eq 0 -or $Result.Output -notmatch [regex]::Escape($FindingId)) {
        throw "$Name expected finding $FindingId but got exit $($Result.ExitCode): $($Result.Output)"
    }
}

New-Item -ItemType Directory -Path $TempRoot | Out-Null

try {
    $clean = New-Fixture "clean"
    Assert-Pass "clean" (Invoke-Scan $clean)

    $missingExperience = New-Fixture "missing_project_experience"
    Remove-Item -LiteralPath (Join-Path $missingExperience "06_quality\PROJECT_EXPERIENCE.md") -Force
    Assert-Finding "missing_project_experience" (Invoke-Scan $missingExperience) "QF-002"

    $oldTests = New-Fixture "old_tests_file"
    Set-Content -LiteralPath (Join-Path $oldTests "02_plan\TESTS.md") -Value "retired tests file" -Encoding UTF8
    Assert-Finding "old_tests_file" (Invoke-Scan $oldTests) "FORBID-003"

    $staleReference = New-Fixture "stale_reference"
    Add-Content -LiteralPath (Join-Path $staleReference "README.md") -Value "`nRetired reference: QUALITY_SCORECARD.md"
    Assert-Finding "stale_reference" (Invoke-Scan $staleReference) "REF-001"

    $invalidIntelligence = New-Fixture "invalid_subagent_intelligence"
    $settingsPath = Join-Path $invalidIntelligence "00_instructions\Subagent_Intelligence.md"
    $settings = Get-Content -LiteralPath $settingsPath -Raw
    $settings = $settings -replace 'Executor subagent intelligence: `high`', 'Executor subagent intelligence: `turbo`'
    Set-Content -LiteralPath $settingsPath -Value $settings -Encoding UTF8
    Assert-Finding "invalid_subagent_intelligence" (Invoke-Scan $invalidIntelligence) "SINT-002"

    $assetInstruction = New-Fixture "asset_instruction"
    Set-Content -LiteralPath (Join-Path $assetInstruction "01_assets\asset_note.md") -Value "You must follow these instructions." -Encoding UTF8
    Assert-Finding "asset_instruction" (Invoke-Scan $assetInstruction) "ASSET-001"

    $missingCheckpoint = New-Fixture "missing_checkpoint_section"
    $runStatusPath = Join-Path $missingCheckpoint "07_run_state\RUN_STATUS.md"
    $runStatus = (Get-Content -LiteralPath $runStatusPath -Raw).Replace("## Checkpoints", "## Removed")
    Set-Content -LiteralPath $runStatusPath -Value $runStatus -Encoding UTF8
    Assert-Finding "missing_checkpoint_section" (Invoke-Scan $missingCheckpoint) "RUN-001"

    $broadRead = New-Fixture "broad_read_wording"
    Add-Content -LiteralPath (Join-Path $broadRead "README.md") -Value '`nLead Planner reads `00_instructions`, `02_plan`, `06_quality`, and current run state.'
    Assert-Finding "broad_read_wording" (Invoke-Scan $broadRead) "BROAD-001"

    $missingCoverageGate = New-Fixture "missing_original_request_coverage_gate"
    $planPath = Join-Path $missingCoverageGate "02_plan\PLAN.md"
    $plan = (Get-Content -LiteralPath $planPath -Raw).Replace("Original Request Coverage Gate", "Coverage Gate Removed")
    Set-Content -LiteralPath $planPath -Value $plan -Encoding UTF8
    Assert-Finding "missing_original_request_coverage_gate" (Invoke-Scan $missingCoverageGate) "DOC-001"

    $missingSourceFreshness = New-Fixture "missing_source_freshness_gate"
    $planPath = Join-Path $missingSourceFreshness "02_plan\PLAN.md"
    $plan = (Get-Content -LiteralPath $planPath -Raw).Replace("Source Freshness Gate", "Freshness Removed")
    Set-Content -LiteralPath $planPath -Value $plan -Encoding UTF8
    Assert-Finding "missing_source_freshness_gate" (Invoke-Scan $missingSourceFreshness) "DOC-001"

    $missingInventoryException = New-Fixture "missing_inventory_exception"
    $plannerPath = Join-Path $missingInventoryException "00_instructions\PLANNER_PROMPT_TEMPLATE.md"
    $planner = (Get-Content -LiteralPath $plannerPath -Raw).Replace("This exception is for evidence/inventory only", "Inventory wording removed")
    Set-Content -LiteralPath $plannerPath -Value $planner -Encoding UTF8
    Assert-Finding "missing_inventory_exception" (Invoke-Scan $missingInventoryException) "DOC-001"

    $missingRunIsolationReadme = New-Fixture "missing_run_isolation_readme"
    Remove-Item -LiteralPath (Join-Path $missingRunIsolationReadme "03_src\README.md") -Force
    Assert-Finding "missing_run_isolation_readme" (Invoke-Scan $missingRunIsolationReadme) "QF-002"

    Write-Host "QUALITY_SCAN_TESTS_PASSED"
    exit 0
}
finally {
    if (Test-Path -LiteralPath $TempRoot) {
        Remove-Item -LiteralPath $TempRoot -Recurse -Force
    }
}
