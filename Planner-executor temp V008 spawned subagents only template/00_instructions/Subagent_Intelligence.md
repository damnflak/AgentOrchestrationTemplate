# Subagent Intelligence

This file sets the project-level intelligence preference for spawned Explorer, Executor, and Reviewer subagents.

## Current Project Setting

- Subagent intelligence: `high`

## Allowed Values

- `low`
- `medium`
- `high`
- `extra high`

## Default Policy

If this file is missing, blank, or invalid, spawned Explorer, Executor, and Reviewer subagents use `high`.

This preference applies to every spawned Explorer, Executor, and Reviewer subagent. If no subagent is spawned, ignore this file.

This preference does not change the Lead Planner / Orchestrator intelligence, role authority, file permissions, or task scope.

## Usage Rules

- Lead Planner reads this file before spawning Explorer, Executor, or Reviewer subagents.
- All spawned Explorer, Executor, and Reviewer subagents use the current project setting unless the user gives a direct later instruction.
- Lead Planner records the selected intelligence value in `08_run_state/AUTOMATION_DECISIONS.md` for each spawned subagent.
- Do not vary subagent intelligence by role unless the user explicitly changes the project-level preference or gives a direct exception.
- If the value is invalid, fall back to `high` and record the fallback in `08_run_state/AUTOMATION_DECISIONS.md`.
