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

## Copyable Lead Planner Instruction

```text
Please read this project workspace:
- 00_instructions/PLANNER_PROMPT_TEMPLATE.md
- 00_instructions/INITIAL_REQUEST.md
- 01_assets
- 07_experience
- 08_run_state, if this is an automated or resumed run
- existing 02_plan files, if present
- 03_exploration, if Explorer findings exist
- 05_review, if reviewing prior execution, blockers, or Reviewer findings

Update these files only:
- 02_plan/PLAN.md
- 02_plan/TASKS.md
- 02_plan/TESTS.md
- 02_plan/RISKS.md
- 07_experience/PROJECT_LESSONS.md, only for high-value project-wide lessons
- 07_experience/LONG_TERM_LESSONS.md, only for rare cross-project lessons
- 05_review/REVIEW_NOTES.md, if reviewing output, blockers, or asset instruction candidates
- 08_run_state/RUN_STATUS.md
- 08_run_state/CHECKPOINTS.md
- 08_run_state/AUTOMATION_DECISIONS.md
- 08_run_state/USER_NOTIFICATION.md, only when human decision is required

Requirements:
1. Do not write implementation code.
2. Interpret the user objective and decide whether Explorer, Executor, Reviewer, or no subagent is needed.
3. Break executable work into TASK-001, TASK-002, TASK-003...
4. Each task must be independently executable.
5. Each Executor task must clearly state status, goal, scope, inputs, outputs, allowed directories, steps, acceptance criteria, rollback, and notes for Executor.
6. Prefer the smallest working version first.
7. Mark each task with one status: todo, in_progress, blocked, or done.
8. Check 07_experience before planning so repeated mistakes are not carried forward.
9. Decide whether lesson candidates are project-wide, long-term, or not worth recording.
10. Decide whether to spawn or delegate Explorer, Executor, or Reviewer work; record every spawn/delegation in 08_run_state/AUTOMATION_DECISIONS.md.
11. In automated runs, checkpoint after each task, review decision, replan, validation gate, and finalization decision.
12. Auto-replan once per blocker when safe; if still blocked or human judgment is required, write 08_run_state/USER_NOTIFICATION.md and surface a Codex-facing message.
13. Move final deliverables to 06_output only when the finalization gate passes.
```

## Copyable Explorer Instruction

```text
Use 00_instructions/EXPLORER_PROMPT_TEMPLATE.md.

Exploration ID: EXP-001

Explore only the scope assigned by Lead Planner.
Do not edit implementation, plans, review decisions, or final output.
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
6. Read 07_experience.
7. State which files you expect to modify.

Execution rules:
1. Only do the requested task.
2. Do not expand scope into later tasks.
3. Modify only task-declared allowed directories, usually 04_src.
4. If blocked, stop and record the blocker in 05_review/BLOCKERS.md.
5. Apply relevant lessons from 07_experience.
6. Propose lesson candidates in 05_review/EXECUTION_LOG.md only; Lead Planner decides final inclusion.

At the end, update 05_review/EXECUTION_LOG.md with:
1. Modified files
2. Key changes
3. Commands run
4. Test results
5. Whether acceptance criteria were met
6. Any follow-up risk or blocker
7. Experience lessons checked
8. Asset instruction candidates, if any
9. Lesson candidates, if any
10. Validation result
11. Reviewer blocking findings, if known
12. Finalization readiness
13. Stop reason, if any
```

## Copyable Reviewer Instruction

```text
Use 00_instructions/REVIEWER_PROMPT_TEMPLATE.md.

Review target: TASK-001

Review only the assigned scope.
Do not implement fixes, revise the plan, or approve final output.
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
- Steps:
  1.
  2.
  3.
- Acceptance criteria:
  - [ ]
  - [ ]
- Validation result:
- Reviewer blocking findings:
- Finalization decision:
- Stop reason:
- Rollback:
- Notes for Executor:
