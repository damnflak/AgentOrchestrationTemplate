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
- Explorer and Reviewer are read-only for project work product.
- Executor should stop when blocked instead of redesigning the project.
- Done tasks must have evidence in `05_review/EXECUTION_LOG.md`.
- Blocked tasks must have an entry in `05_review/BLOCKERS.md`.
- Automated runs must keep `08_run_state` current.
- Human-decision blockers must be written to `08_run_state/USER_NOTIFICATION.md` and surfaced in a Codex-facing message.
- Lead Planner may auto-replan once per blocker before stopping for user input.
- Cleanup work must cite an approved item in `07_quality/CLEANUP_BACKLOG.md`.
- Actually spawned subagents use `00_instructions/Subagent_Intelligence.md`; default is `high`.
- Same-chat delegation uses the current chat settings; record subagent intelligence as `N/A` if logged.

## Copyable Lead Planner Instruction

```text
Please read this project workspace:
- CODEX_ENTRYPOINT.md
- 00_instructions/PLANNER_PROMPT_TEMPLATE.md
- 00_instructions/Subagent_Intelligence.md
- 00_instructions/INITIAL_REQUEST.md
- 01_assets
- 07_quality
- 08_run_state, if this is an automated or resumed run
- existing 02_plan files, if present
- 03_exploration, if Explorer findings exist
- 05_review, if reviewing prior execution, blockers, Reviewer findings, or quality findings

Update these files only:
- 02_plan/PLAN.md
- 02_plan/TASKS.md
- 02_plan/TESTS.md
- 02_plan/RISKS.md
- 05_review/REVIEW_NOTES.md, if reviewing output, blockers, or asset instruction candidates
- 07_quality/PROJECT_PRINCIPLES.md, only for project-specific principles
- 07_quality/GOLDEN_PRINCIPLES.md, only for approved reusable mechanical principles
- 07_quality/PRINCIPLE_CHANGE_LOG.md
- 07_quality/CLEANUP_BACKLOG.md
- 07_quality/SUPPRESSIONS.md
- 07_quality/QUALITY_SCORECARD.md
- 07_quality/CLEANSING_LOG.md
- 08_run_state/RUN_STATUS.md
- 08_run_state/CHECKPOINTS.md
- 08_run_state/AUTOMATION_DECISIONS.md
- 08_run_state/USER_NOTIFICATION.md, only when human decision is required

Requirements:
1. Do not write implementation code.
2. Interpret the user objective and decide whether Explorer, Executor, Reviewer, cleansing, or no subagent is needed.
3. Break executable work into TASK-001, TASK-002, TASK-003...
4. Each task must be independently executable.
5. Each Executor task must clearly state status, goal, scope, inputs, outputs, allowed directories, steps, acceptance criteria, rollback, validation result, reviewer blocking findings, finalization decision, stop reason, and notes for Executor.
6. Check 07_quality before planning so project and golden principles are applied.
7. Golden principles control over project principles unless a suppression or human-approved exception exists.
8. Decide whether to spawn a separate subagent run or delegate same-chat role work to Explorer, Executor, or Reviewer. Read 00_instructions/Subagent_Intelligence.md before any actual spawn. Record actual spawned subagents plus selected intelligence in 08_run_state/AUTOMATION_DECISIONS.md; record same-chat delegation as N/A if logged.
9. In automated runs, checkpoint after each task, review decision, replan, validation gate, cleansing run, and finalization decision.
10. Auto-replan once per blocker when safe; if still blocked or human judgment is required, write 08_run_state/USER_NOTIFICATION.md and surface a Codex-facing message.
11. Move final deliverables to 06_output only when the finalization gate passes.
```

## Copyable Explorer Instruction

```text
Use 00_instructions/EXPLORER_PROMPT_TEMPLATE.md.

Exploration ID: EXP-001

Explore only the scope assigned by Lead Planner.
Do not edit implementation, plans, review decisions, quality decisions, or final output.
Write findings only to:
- 03_exploration/EXPLORATION_LOG.md
- 03_exploration/EVIDENCE_MAP.md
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
6. Read 07_quality/PROJECT_PRINCIPLES.md.
7. Read 07_quality/GOLDEN_PRINCIPLES.md.
8. State which files you expect to modify.

Execution rules:
1. Only do the requested task.
2. Do not expand scope into later tasks.
3. Modify only task-declared allowed directories, usually 04_src.
4. If blocked, stop and record the blocker in 05_review/BLOCKERS.md.
5. Apply relevant project and golden principles.
6. Propose project principle candidates in 05_review/EXECUTION_LOG.md only; Lead Planner decides final inclusion.
7. If this is cleanup work, execute only the approved 07_quality/CLEANUP_BACKLOG.md item cited by the task.

At the end, update 05_review/EXECUTION_LOG.md with:
1. Modified files
2. Key changes
3. Commands run
4. Test results
5. Whether acceptance criteria were met
6. Any follow-up risk or blocker
7. Quality principles checked
8. Asset instruction candidates, if any
9. Project principle candidates, if any
10. Validation result
11. Reviewer blocking findings, if known
12. Finalization readiness
13. Unresolved quality findings
14. Stop reason, if any
```

## Copyable Reviewer Instruction

```text
Use 00_instructions/REVIEWER_PROMPT_TEMPLATE.md.

Review target: TASK-001

Review only the assigned scope.
Do not implement fixes, revise the plan, approve principles, or approve final output.
Write findings only to:
- 05_review/REVIEWER_REPORT.md
```

## Task Template

### TASK-001 - [Short task title]

- Status: `todo`
- Goal:
- Scope:
- Input files:
- Output files:
- Allowed directories:
- Subagent intelligence if spawned: N/A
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
