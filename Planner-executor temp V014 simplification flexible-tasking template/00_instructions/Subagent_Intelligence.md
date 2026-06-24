# Subagent Intelligence

This file sets project-level, role-specific intelligence preferences for spawned Executor and Reviewer subagents.

## Current Project Settings

- Executor subagent intelligence: `high`
- Reviewer subagent intelligence: `high`

## Allowed Values

- `low`
- `medium`
- `high`
- `extra high`

## Default Policy

If either role value is missing, blank, or invalid, that role falls back to `high`.

These preferences apply only to spawned Executor and Reviewer subagents. If no subagent is spawned, ignore this file.

These preferences do not change the Lead Planner / Orchestrator intelligence, role authority, file permissions, or task scope.

## Usage Rules

- Lead Planner reads this file before spawning Executor or Reviewer subagents.
- Spawned Executor subagents use the Executor value.
- Spawned Reviewer subagents use the Reviewer value.
- Lead Planner records the selected role-specific intelligence value in `07_run_state/AUTOMATION_DECISIONS.md` for each spawned subagent.
- If a role value is missing, blank, or invalid, use `high` for that role and record the fallback in `07_run_state/AUTOMATION_DECISIONS.md`.

