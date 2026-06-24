# PLAN

Lead Planner owns this file. Subagents read it for context but do not revise it.

## Goal

Describe the user objective in one or two sentences.

## Current Inputs

- Initial instructions:
- Key assets:
- Existing source or prior work:
- Executor evidence and inventory findings:
- Project experience/principles:
- Cleanup backlog:
- Suppressions:

## Original Request Coverage Gate

Lead Planner maps each material user-request item here before spawning subagents and reviews this map again before finalization. Requested cleanup, tests, sample runs, visual QA, final output checks, and review steps must appear here if the user asked for them.

| Request Item ID | Material user-request item | Planned task ID(s) | Acceptance criteria | Required validation/test/review evidence | Final deliverable location | Status | Approval location if deferred/out of scope |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OR-001 |  |  |  |  |  | planned |  |

## Scope

- In scope:
- Out of scope:
- Allowed edit areas:
- Required read-only areas:

## Approach

- Smallest working version:
- Evidence and inventory strategy:
- Implementation path:
- Review strategy:
- Cleanup strategy:

## Task Planning Mode

V015 uses upfront full or near-full task planning for predictable legal-context work. Initial planning should define all or most tasks in `02_plan/TASKS.md`, with full task-detail fields for every known task.

Use tentative tasks only for genuinely unknown future work. Re-plan only when facts change, blockers arise, user scope changes, or earlier assumptions prove wrong. Do not spawn an Executor or Reviewer until that specific task has full task-detail fields in `02_plan/TASKS.md`.

## Subagent Spawning

- Executor subagent needed: yes / no
- Reviewer subagent needed: yes / no
- Executor subagent intelligence:
- Reviewer subagent intelligence:
- Spawn reason:
- Expected checkpoint or completion condition:
- Expected evidence location:

## Checks And Validation

Lead Planner defines required checks here. Executor runs task-relevant checks and records results in `04_review/EXECUTION_LOG.md`. Reviewer checks whether evidence and coverage are sufficient.

- Per-task checks:
- Executor evidence checks:
- Reviewer checks:
- Project experience/principles checked:
- Cleanup backlog and suppressions checked:
- Required validation commands:
- Manual review checks:

## Risks And Re-Plan Triggers

- Open questions:
- Risks and mitigations:
- Re-plan triggers:
  - New requirement changes accepted scope.
  - Executor or Reviewer reports a blocker that cannot be solved inside current task scope.
  - Acceptance criteria are no longer valid or complete.
  - A spawned subagent becomes stale after one recovery attempt.
- Execution or review blockers: see `04_review/BLOCKERS.md`.

## Acceptance Criteria

- Functional:
- Evidence:
- Validation:
- Review:
- Final output:

## Finalization Gate

- Original request coverage reviewed:
- Requested deliverables/tests/cleanup/review items completed or approved as deferred/out of scope:
- Validation result:
- Reviewer blocking findings:
- Unresolved experience/principle findings:
- Finalization decision:
- Structural validation alone is not enough:
- Stop reason, if any:
