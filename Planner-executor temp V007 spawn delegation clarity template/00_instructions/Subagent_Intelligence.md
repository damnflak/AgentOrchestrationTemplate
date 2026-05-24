# Subagent Intelligence

This file sets the project-level intelligence preference for actually spawned subagents.

## Current Project Setting

- Subagent intelligence: `high`

## Allowed Values

- `low`
- `medium`
- `high`
- `extra high`

## Default Policy

If this file is missing, blank, or invalid, actually spawned subagents use `high`.

This preference applies only to actually spawned subagents. If no subagent is spawned, ignore this file.

Same-chat delegation is not spawning. If Lead Planner simply continues in the same chat as Explorer, Executor, or Reviewer, no separate subagent intelligence is selected; record `N/A` if a delegation decision is logged.

This preference does not change the Lead Planner / Orchestrator intelligence, role authority, file permissions, or task scope.

## Usage Rules

- Lead Planner reads this file before actually spawning Explorer, Executor, or Reviewer subagents.
- All actually spawned subagents use the current project setting unless the user gives a direct later instruction.
- Lead Planner records the selected intelligence value in `08_run_state/AUTOMATION_DECISIONS.md` for each actual spawned subagent.
- Same-chat delegation records `N/A` for subagent intelligence if recorded at all.
- Do not vary subagent intelligence by role unless the user explicitly changes the project-level preference or gives a direct exception.
- If the value is invalid, fall back to `high` and record the fallback in `08_run_state/AUTOMATION_DECISIONS.md`.
