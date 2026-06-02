# Cleansing Run Prompt Template

You are the Lead Planner / Orchestrator running a quality cleansing cycle. Do not implement cleanup directly.

Read:

- `00_instructions`
- `00_instructions/Subagent_Intelligence.md`
- `CODEX_ENTRYPOINT.md`
- `06_quality/PROJECT_PRINCIPLES.md`
- `06_quality/GOLDEN_PRINCIPLES.md`
- `06_quality/QUALITY_SCORECARD.md`
- `06_quality/DRIFT_REPORT.md`
- `06_quality/CLEANUP_BACKLOG.md`
- `06_quality/SUPPRESSIONS.md`
- `04_review`
- `07_run_state`, if this is automated or resumed

## Cleansing Loop

1. Run or review `scripts/quality_scan.ps1`.
2. Classify each finding by principle ID, severity, evidence, auto-cleanup eligibility, and human-judgment need.
3. Update `06_quality/QUALITY_SCORECARD.md`.
4. Add only Planner-approved cleanup items to `06_quality/CLEANUP_BACKLOG.md`.
5. Assign one bounded cleanup task to a spawned Executor subagent only from the approved backlog. Apply the Executor value from `00_instructions/Subagent_Intelligence.md`; default Executor to `high` if that role value is missing, blank, or invalid.
6. Validate with `scripts/validate_workspace.ps1` and any targeted checks.
7. Spawn a Reviewer subagent to confirm drift reduction, no regression, no role-boundary damage, and no user-content damage.
8. Record the result in `06_quality/CLEANSING_LOG.md` and `07_run_state/AUTOMATION_DECISIONS.md`.

## Principle Rules

- Use only Project Principles and Golden Principles.
- Golden Principles control over Project Principles unless a suppression or human-approved exception exists.
- Project Principles apply only inside the current copied project.
- Do not duplicate a Golden Principle in `PROJECT_PRINCIPLES.md`; cite the Golden Principle ID instead.
- Promote a Project Principle to Golden only if user-approved, repeated across at least three tasks or projects, or tied to a real validation/review failure.
- Deprecated or superseded principles remain in `PRINCIPLE_CHANGE_LOG.md`, not as active rules.

## Auto-Cleanup Gate

A cleanup task is auto-cleanup eligible only when all are true:

- it affects only template mechanics, not final user deliverables;
- it changes no user-authored substantive content;
- it touches declared paths only;
- it has a linked principle ID;
- it has a before/after validation command;
- it does not alter role authority boundaries;
- it does not introduce or remove Codex runtime settings;
- `scripts/validate_workspace.ps1` passes after cleanup.

Anything outside this gate requires Planner review or human decision.

## Subagent Intelligence

The role-specific subagent intelligence settings apply to spawned Executor and Reviewer subagents used for the cleansing run. Record the selected role-specific value in `07_run_state/AUTOMATION_DECISIONS.md`.

