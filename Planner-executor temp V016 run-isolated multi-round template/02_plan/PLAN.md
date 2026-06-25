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

## Run Identification

- Current run ID:
- Current run type: initial / amendment / rerun / retest / new user instruction / other
- Current run folder: `03_src/runs/RUN-xxx_*`
- Current run output folder: `05_output/RUN-xxx_*_output`
- Prior run(s) considered:
- Current source freshness report: `03_src/runs/RUN-xxx_*/source_freshness_report.md`
- Reuse assessment file: `03_src/runs/RUN-xxx_*/reuse_assessment.md`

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

## Reuse Assessment

Lead Planner completes this before any substantive Executor implementation starts. Every reused old file must explain why it can be reused and whether it has been reverified against the current original source. If not reverified, it may be used only as comparison baseline.

If source freshness requires inventory or evidence checking, Lead Planner may first spawn a bounded read-only Executor inventory task. That task may read only declared current/prior candidate sources and write evidence only to this run folder and `04_review/EXECUTION_LOG.md`. After inventory evidence returns, Lead Planner must complete or update this Reuse Assessment before any implementation, cleanup, generation, or final-output task starts.

| File or folder | Classification | Why reusable or blocked | Reverified against current source? | Allowed use this run | Required task ID |
| --- | --- | --- | --- | --- | --- |
|  | current source / reusable reference / prior-run baseline only / stale or superseded / final approved output |  | yes / no / n/a |  |  |

## Preliminary Inventory Exception

- Source freshness unclear: yes / no
- Read-only inventory task needed: yes / no
- Inventory task ID:
- Declared current/prior candidate sources:
- Inventory allowed write locations:
- Inventory evidence returned:
- Reuse Assessment updated after inventory:
- Source Freshness Gate updated after inventory:
- Implementation/cleanup/generation/final-output tasks blocked until update complete: yes / no

## Source Freshness Gate

- Current facts for this run come from:
- Old content allowed as reusable reference:
- Old content allowed as prior-run baseline only:
- Old content marked stale / superseded / forbidden:
- Fresh extraction from `01_assets` or new user files required: yes / no
- Old matrices/reports/scripts/drafts reverified item by item: yes / no / n/a
- Old `05_output` deliverables classified as: current source / comparison baseline / historical output only / not used
- If any answer is unclear, old output/matrix/report/script/draft is blocked as current source:
- If inventory was needed, gate updated from inventory evidence before implementation/cleanup/generation/final-output work:

## Run Workspace Plan

- Work for this run stays under:
- Task folders, if used, stay under the current run folder:
- Working matrices location:
- Reports location:
- Generated artifacts location:
- Draft artifacts location:
- Prior-run folders readable only if named in Reuse Assessment:
- `03_src/canonical` use approved for this run: yes / no / n/a
- `03_src/shared` use approved for this run: yes / no / n/a

## Output Isolation Plan

- Final deliverables for this run go to:
- Old output folders preserved:
- Overwrite requested by user: yes / no
- Previous output preservation or record location:
- `05_output/current` update needed: yes / no
- Current manifest or pointer location:

## Approach

- Smallest working version:
- Evidence and inventory strategy:
- Implementation path:
- Review strategy:
- Cleanup strategy:

## Task Planning Mode

V016 uses upfront full or near-full task planning for predictable legal-context work, plus run-level workspace and output isolation. Initial planning should define all or most tasks in `02_plan/TASKS.md`, with full task-detail fields for every known task.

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
- Reuse Assessment checked:
- Source Freshness Gate checked:
- Preliminary inventory exception used only for evidence/inventory:
- Post-inventory gate update checked:
- Current run folder isolation checked:
- Output folder isolation checked:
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
- Reuse Assessment reviewed:
- Source Freshness Gate reviewed:
- Current run folder reviewed:
- Output isolation reviewed:
- Requested deliverables/tests/cleanup/review items completed or approved as deferred/out of scope:
- Validation result:
- Reviewer blocking findings:
- Unresolved experience/principle findings:
- Finalization decision:
- Structural validation alone is not enough:
- Stop reason, if any:
