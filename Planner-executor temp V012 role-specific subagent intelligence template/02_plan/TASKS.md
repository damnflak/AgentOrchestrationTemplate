# TASKS

Lead Planner owns task design. Subagents execute only assigned work.

## Status Key

- `todo`: not started
- `in_progress`: currently assigned
- `blocked`: cannot continue until Lead Planner resolves a blocker
- `done`: completed and verified against acceptance criteria

## Rules

- Keep all subtasks for this project in this file.
- Do not create a new folder tree for each subtask.
- Only one Executor task may be `in_progress` unless Lead Planner explicitly assigns non-overlapping write scopes.
- Every task must have a clear scope boundary.
- Reviewer is read-only for project work product.
- Executor should stop when blocked instead of redesigning the project.
- Done tasks must have evidence in `04_review/EXECUTION_LOG.md`.
- Blocked tasks must have an entry in `04_review/BLOCKERS.md`.
- Automated runs must keep `07_run_state` current.
- Human-decision blockers must be written to `07_run_state/USER_NOTIFICATION.md` and surfaced in a Codex-facing message.
- Lead Planner may auto-replan once per blocker before stopping for user input.
- Cleanup work must cite an approved item in `06_quality/CLEANUP_BACKLOG.md`.
- Executor and Reviewer work must be performed by spawned subagents.
- Every spawned Executor or Reviewer handoff must state an expected checkpoint or completion condition and expected evidence location.
- Stale or partial subagent output is not accepted unless evidence, validation, and review gates pass.
- Spawned Executor and Reviewer subagents use role-specific values from `00_instructions/Subagent_Intelligence.md`; each role defaults to `high`.
- Lead Planner may work locally only on planning, orchestration, re-planning, review decisions, quality decisions, and finalization.

## Copyable Lead Planner Instruction

```text
Please read this project workspace:
- CODEX_ENTRYPOINT.md
- 00_instructions/PLANNER_PROMPT_TEMPLATE.md
- 00_instructions/Subagent_Intelligence.md
- 00_instructions/INITIAL_REQUEST.md
- 01_assets
- 06_quality
- 07_run_state, if this is an automated or resumed run
- existing 02_plan files, if present
- 04_review, if reviewing prior execution, blockers, Reviewer findings, or quality findings

Update these files only:
- 02_plan/PLAN.md
- 02_plan/TASKS.md
- 02_plan/TESTS.md
- 02_plan/RISKS.md
- 04_review/REVIEW_NOTES.md, if reviewing output, blockers, or asset instruction candidates
- 06_quality/PROJECT_PRINCIPLES.md, only for project-specific principles
- 06_quality/GOLDEN_PRINCIPLES.md, only for approved reusable mechanical principles
- 06_quality/PRINCIPLE_CHANGE_LOG.md
- 06_quality/CLEANUP_BACKLOG.md
- 06_quality/SUPPRESSIONS.md
- 06_quality/QUALITY_SCORECARD.md
- 06_quality/CLEANSING_LOG.md
- 07_run_state/RUN_STATUS.md
- 07_run_state/CHECKPOINTS.md
- 07_run_state/AUTOMATION_DECISIONS.md
- 07_run_state/USER_NOTIFICATION.md, only when human decision is required

Requirements:
1. Do not write implementation code.
2. Interpret the user objective and decide whether Executor, Reviewer, cleansing, or no subagent is needed.
3. Break executable work into TASK-001, TASK-002, TASK-003...
4. Each task must be independently executable.
5. Each Executor task must clearly state status, goal, scope, inputs, outputs, allowed directories, steps, acceptance criteria, rollback, validation result, reviewer blocking findings, finalization decision, stop reason, and notes for Executor.
6. Check 06_quality before planning so project and golden principles are applied.
7. Golden principles control over project principles unless a suppression or human-approved exception exists.
8. Decide whether Executor or Reviewer work is needed. If yes, spawn the appropriate subagent, read 00_instructions/Subagent_Intelligence.md first, and record the selected role-specific intelligence in 07_run_state/AUTOMATION_DECISIONS.md.
9. In automated runs, checkpoint after each task, review decision, replan, validation gate, cleansing run, and finalization decision.
10. For every spawned Executor or Reviewer, record the expected checkpoint or completion condition and evidence location before the subagent starts.
11. If a spawned subagent becomes stale, mark it stale, use one recovery attempt only, then notify the user if still unresolved.
12. Auto-replan once per blocker when safe; if still blocked or human judgment is required, write 07_run_state/USER_NOTIFICATION.md and surface a Codex-facing message.
13. Move final deliverables to 05_output only when the finalization gate passes.
```

## Copyable Executor Instruction

```text
Execute exactly one task from 02_plan/TASKS.md.

Task ID: TASK-001

Before changing files:
1. Read 00_instructions/EXECUTOR_PROMPT_TEMPLATE.md.
2. Read 00_instructions/VALIDATION_INSTRUCTIONS.md.
3. Read 02_plan/PLAN.md.
4. Read 02_plan/TASKS.md.
5. Read 02_plan/TESTS.md.
6. Read 06_quality/PROJECT_PRINCIPLES.md.
7. Read 06_quality/GOLDEN_PRINCIPLES.md.
8. State which files you expect to modify.

Execution rules:
1. Only do the requested task.
2. Do not expand scope into later tasks.
3. Modify only task-declared allowed directories, usually 03_src.
4. If blocked, stop and record the blocker in 04_review/BLOCKERS.md.
5. Apply relevant project and golden principles.
6. Propose project principle candidates in 04_review/EXECUTION_LOG.md only; Lead Planner decides final inclusion.
7. If this is cleanup work, execute only the approved 06_quality/CLEANUP_BACKLOG.md item cited by the task.

At the end, update 04_review/EXECUTION_LOG.md with:
1. Evidence and inventory findings
2. Modified files
3. Key changes
4. Commands run
5. Test results
6. Whether acceptance criteria were met
7. Any follow-up risk or blocker
8. Quality principles checked
9. Asset instruction candidates, if any
10. Project principle candidates, if any
11. Validation result
12. Reviewer blocking findings, if known
13. Finalization readiness
14. Unresolved quality findings
15. Stop reason, if any
```

## Copyable Reviewer Instruction

```text
Use 00_instructions/REVIEWER_PROMPT_TEMPLATE.md.

Review target: TASK-001

Review only the assigned scope.
Do not implement fixes, revise the plan, approve principles, or approve final output.
Write findings only to:
- 04_review/REVIEWER_REPORT.md
```

## Task Template

### TASK-001 - [Short task title]

- Status: `todo`
- Goal:
- Scope:
- Input files:
- Output files:
- Allowed directories:
- Executor subagent intelligence:
- Reviewer subagent intelligence:
- Expected checkpoint or completion condition:
- Expected evidence location:
- Stale subagent recovery status:
- Steps:
  1.
  2.
  3.
- Acceptance criteria:
  - [ ]
  - [ ]
- Validation result:
- Reviewer blocking findings:
- Unresolved quality findings:
- Finalization decision:
- Stop reason:
- Rollback:
- Notes for Executor:

