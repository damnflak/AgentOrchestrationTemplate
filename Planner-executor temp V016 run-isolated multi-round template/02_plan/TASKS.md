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
- V016 requires upfront full or near-full task planning for predictable legal-context work and run-level source/output isolation for multi-round work.
- Initial planning should create a complete or near-complete task list, not only the next task.
- All material original-request finish conditions must be represented in planned tasks unless explicitly marked tentative, deferred, or out of scope with a reason and approval location.
- All known tasks must include full task-detail fields: current run folder, allowed current source folders, allowed prior-run baseline folders, forbidden stale/superseded paths, allowed read paths, allowed write paths, acceptance criteria, validation required, reviewer required, expected evidence location, expected checkpoint or completion condition, and role-specific subagent intelligence where a spawned subagent is expected.
- Genuinely unknown future tasks may be marked tentative.
- Later re-planning is allowed only when facts change, blockers arise, user scope changes, or earlier assumptions prove wrong.
- Executor and Reviewer work must be performed by spawned subagents, not same-chat role switching.
- Spawned Executor and Reviewer handoffs must include role-specific intelligence, allowed paths, completion condition, expected checkpoint, and expected evidence location.
- Each Executor task should be bounded to one clear unit of work.
- Task folders may be used inside a run folder, but the top-level isolation unit is the run / amendment round / user-instruction round, not a single task.
- No substantive Executor implementation, cleanup, generation, or final-output task may start until the Reuse Assessment and Source Freshness Gate are complete or updated after inventory evidence.
- If source freshness requires inventory or evidence checking, Lead Planner may spawn a bounded read-only Executor inventory task first.
- A pre-gate inventory task may read only declared current/prior candidate sources and write evidence only to the assigned run folder and `04_review/EXECUTION_LOG.md`.
- The pre-gate inventory exception is for evidence/inventory only, not implementation.
- Prior run folders, old output folders, old matrices, reports, generated scripts, and draft artifacts may be used only as classified in the Reuse Assessment.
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
- Current run ID:
- Current run folder:
- Current run output folder, if deliverable-producing:
- Task phase: preliminary inventory / implementation / cleanup / generation / validation / review / final-output
- Preliminary inventory exception used: yes / no
- Reuse assessment path:
- Source freshness report path:
- Reuse Assessment status before this task:
- Source Freshness Gate status before this task:
- Post-inventory gate update required before implementation: yes / no
- Current source file(s)/folder(s):
- Reusable reference file(s)/folder(s):
- Prior-run baseline only file(s)/folder(s):
- Stale / superseded file(s)/folder(s):
- Final approved output file(s)/folder(s), if reviewed:
- Old-file reuse reason and verification status:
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
