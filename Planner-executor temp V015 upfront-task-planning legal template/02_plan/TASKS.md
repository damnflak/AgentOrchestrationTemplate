# TASKS

Lead Planner owns this task register. Executor and Reviewer subagents update only the evidence locations assigned to them.

## Status Key

- `todo`
- `in_progress`
- `blocked`
- `review`
- `done`

## Role Prompt References

Use these canonical files instead of copying role instructions into individual tasks:

- Lead Planner: `00_instructions/PLANNER_PROMPT_TEMPLATE.md`
- Executor: `00_instructions/EXECUTOR_PROMPT_TEMPLATE.md`
- Reviewer: `00_instructions/REVIEWER_PROMPT_TEMPLATE.md`
- Automated run: `00_instructions/AUTOMATED_RUN_PROMPT_TEMPLATE.md`
- Validation: `00_instructions/VALIDATION_INSTRUCTIONS.md`
- Subagent intelligence: `00_instructions/Subagent_Intelligence.md`
- Project entrypoint: `AGENTS.md`

## Task Rules

- Every task must have a task ID such as `TASK-001`.
- V015 requires upfront full or near-full task planning for predictable legal-context work.
- Initial planning should create a complete or near-complete task list, not only the next task.
- All material original-request finish conditions must be represented in planned tasks unless explicitly marked tentative, deferred, or out of scope with a reason and approval location.
- All known tasks must include full task-detail fields: allowed read paths, allowed write paths, acceptance criteria, validation required, reviewer required, expected evidence location, expected checkpoint or completion condition, and role-specific subagent intelligence where a spawned subagent is expected.
- Genuinely unknown future tasks may be marked tentative.
- Later re-planning is allowed only when facts change, blockers arise, user scope changes, or earlier assumptions prove wrong.
- Executor and Reviewer work must be performed by spawned subagents, not same-chat role switching.
- Spawned Executor and Reviewer handoffs must include role-specific intelligence, allowed paths, completion condition, expected checkpoint, and expected evidence location.
- Each Executor task should be bounded to one clear unit of work.
- User-requested cleanup is normal task work and must be planned upfront; the cleanup backlog rule must not make requested cleanup disappear.
- Cleanup work that comes from scanner or drift findings must cite an approved item in `06_quality/CLEANUP_BACKLOG.md`.
- Done tasks must have evidence in `04_review/EXECUTION_LOG.md` or `04_review/REVIEWER_REPORT.md`.
- Stale or partial subagent output is not accepted automatically.
- Lead Planner records stale subagent recovery decisions in `07_run_state/AUTOMATION_DECISIONS.md`.

## Task Template

### TASK-001 - [Short title]

- Status: todo
- Owner role: Executor / Reviewer / Lead Planner
- Spawned subagent required: yes / no
- Role-specific subagent intelligence:
- Source request:
- Original request item(s) covered:
- Objective:
- Allowed read paths:
- Allowed write paths:
- Completion condition:
- Expected checkpoint:
- Expected evidence location:
- Acceptance criteria:
- Validation required:
- Reviewer required:
- Stale subagent recovery status:
- Cleanup backlog item, if any:
- Related project experience/principle:
- Unresolved experience/principle findings:
- Notes:

## Tasks

No tasks yet.
