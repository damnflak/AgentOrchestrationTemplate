# TASKS

Planner owns task design. Executor executes exactly one task at a time.

## Status Key

- `todo`: not started
- `in_progress`: currently being executed
- `blocked`: cannot continue until Planner resolves a blocker
- `done`: completed and verified against acceptance criteria

## Rules

- Keep all subtasks for this project in this file.
- Do not create a new folder tree for each subtask.
- Only one task may be `in_progress`.
- Every task must have a clear scope boundary.
- Executor should stop when blocked instead of redesigning the project.
- Done tasks must have evidence in `04_review/EXECUTION_LOG.md`.
- Blocked tasks must have an entry in `04_review/BLOCKERS.md`.

## Copyable Planner Instruction

```text
Please read this project workspace:
- 00_instructions/PLANNER_PROMPT_TEMPLATE.md
- 00_instructions/INITIAL_REQUEST.md
- 01_assets
- 06_experience
- existing 02_plan files, if present
- 04_review, if reviewing prior execution

Update these files only:
- 02_plan/PLAN.md
- 02_plan/TASKS.md
- 02_plan/TESTS.md
- 02_plan/RISKS.md
- 06_experience/PROJECT_LESSONS.md, only for high-value project-wide lessons
- 06_experience/LONG_TERM_LESSONS.md, only for rare cross-project lessons
- 04_review/REVIEW_NOTES.md, if reviewing output or blockers

Requirements:
1. Do not write implementation code.
2. Break the work into TASK-001, TASK-002, TASK-003...
3. Each task must be independently executable.
4. Each task must clearly state status, goal, scope, inputs, outputs, allowed directories, steps, acceptance criteria, rollback, and notes for Executor.
5. Prefer the smallest working version first.
6. Mark each task with one status: todo, in_progress, blocked, or done.
7. Check `06_experience` before planning so repeated mistakes are not carried forward.
8. Planner decides whether lesson candidates are project-wide, long-term, or not worth recording.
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
6. Read 06_experience.
7. State which files you expect to modify.

Execution rules:
1. Only do the requested task.
2. Do not expand scope into later tasks.
3. Modify only task-declared allowed directories, usually 03_src.
4. If blocked, stop and record the blocker in 04_review/BLOCKERS.md.
5. Apply relevant lessons from 06_experience.
6. Propose lesson candidates in 04_review/EXECUTION_LOG.md only; Planner decides final inclusion.

At the end, update 04_review/EXECUTION_LOG.md with:
1. Modified files
2. Key changes
3. Commands run
4. Test results
5. Whether acceptance criteria were met
6. Any follow-up risk or blocker
7. Experience lessons checked
8. Lesson candidates, if any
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
- Rollback:
- Notes for Executor:
