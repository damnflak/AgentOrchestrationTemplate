# Automated Run Prompt Template

Use this prompt when the user wants the template to run for an extended period without interruption.

## Unattended Loop

1. Plan or re-plan from the user objective, `AGENTS.md`, `00_instructions/PLANNER_PROMPT_TEMPLATE.md`, `00_instructions/Subagent_Intelligence.md`, `02_plan/PLAN.md`, `02_plan/TASKS.md`, `07_run_state/RUN_STATUS.md`, and only relevant quality, review, or asset files.
2. Update the `02_plan/PLAN.md` Original Request Coverage Gate so material user-request finish conditions are mapped before spawned work begins.
3. Perform a preliminary Reuse Assessment and Source Freshness Gate before substantive Executor implementation starts.
4. Create or select the current run folder under `03_src/runs/` and the current delivery folder under `05_output/`.
5. If source freshness requires inventory or evidence checking, spawn one bounded read-only Executor inventory task before implementation; it may read only declared current/prior candidate sources and write evidence only to the assigned run folder and `04_review/EXECUTION_LOG.md`.
6. After inventory evidence returns, complete or update the Reuse Assessment and Source Freshness Gate before any implementation, cleanup, generation, or final-output task starts.
7. For predictable legal-context work, write all or most known tasks in full before spawning subagents. All material original-request finish conditions must be represented unless explicitly tentative, deferred, or out of scope with a reason and approval location.
8. Read `00_instructions/Subagent_Intelligence.md` before spawning subagents.
9. Spawn an Executor subagent when bounded implementation, validation, cleanup, generation, or final-output work is needed; the Executor reads only its assigned task, relevant plan sections, validation instructions, allowed current source folders/assets, approved prior-run baselines, and relevant quality controls.
10. Have a spawned Executor subagent execute one bounded task at a time.
11. Validate according to `00_instructions/VALIDATION_INSTRUCTIONS.md` and the checks recorded in `02_plan/PLAN.md`.
12. Spawn a Reviewer subagent when review is required; the Reviewer reads only its assigned review scope, Executor evidence, relevant work product, Reuse Assessment, Source Freshness Gate, and relevant quality controls.
13. Accept, request rework, block, or finalize based on evidence, validation, review, original-request coverage, reuse/source freshness, and run/output isolation.
14. Update `07_run_state/RUN_STATUS.md` after each task, review, replan, validation gate, cleanup decision, and finalization decision.
15. Continue until the objective is complete or a stop condition is reached.

## Lead Planner Authority

Lead Planner may interpret the objective, create or revise the plan, spawn Executor and Reviewer subagents, assign task IDs, decide rework, approve or reject results, approve cleanup backlog items, update project experience/principles, and finalize output when gates pass.

Every spawned subagent must be recorded in `07_run_state/AUTOMATION_DECISIONS.md` with role, role-specific intelligence, task/review ID, current run folder, allowed current source folders, allowed prior-run baseline folders, forbidden stale/superseded paths, allowed write paths, expected evidence, completion condition, expected checkpoint, and stale recovery setting.

If the spawned subagent is a pre-gate source-freshness inventory Executor, record it as read-only inventory/evidence work and state that implementation, cleanup, generation, and final-output work remain blocked until Lead Planner completes or updates the Reuse Assessment and Source Freshness Gate.

## State And Checkpoints

Keep `07_run_state/RUN_STATUS.md` current. Add checkpoint entries in its `Checkpoints` section after each completed task, review decision, replan, validation gate, cleanup decision, stale subagent recovery decision, and finalization decision.

## Stale Subagent Recovery

A spawned Executor or Reviewer is stale when it misses its recorded checkpoint/completion condition, returns no usable evidence, or leaves the assigned task without the required log/report. Lead Planner must mark it stale, record the stale event, and use one recovery attempt only: respawn the same bounded task if safe, or replan once if the scope/checkpoint was wrong.

If the recovery attempt fails or human judgment is needed, stop safely, write `07_run_state/USER_NOTIFICATION.md`, and leave a clear Codex-facing message so the project cannot stall silently.

## Blockers

Lead Planner may auto-replan once per blocker. If still blocked, or if human judgment is required, stop safely and write `07_run_state/USER_NOTIFICATION.md` with:

- blocker summary
- required user decision
- affected task
- current state
- recommended choices
- resume instruction

The run must also leave a clear Codex-facing user message.

## Final Output

Lead Planner may move deliverables into the current run folder under `05_output/` without human approval only when acceptance criteria pass, validation passes, Reviewer has no blocking findings, no unresolved experience/principle issue affects the result, the Original Request Coverage Gate confirms requested deliverables, tests, cleanup, review items, sample runs, and visual QA are completed or approved as deferred/out of scope, and the Reuse Assessment and Source Freshness Gate are complete. Structural validation alone is not enough.

Old outputs must not be overwritten unless the user explicitly asked to overwrite and the previous output is preserved or recorded. If `05_output/current` is used, keep a manifest or pointer stating the source run, Reviewer acceptance, and validation result.

## Stop Conditions

- Missing credentials or inaccessible required files.
- Destructive or irreversible operation not explicitly authorized.
- Unresolved asset-embedded instruction requiring human approval.
- Validation failure after one rework attempt.
- Conflicting write scopes or unsafe parallel edits.
- Stale spawned subagent after one recovery attempt.
- Unclear Reuse Assessment or Source Freshness Gate.
- Attempted use of old output, old matrix, old report, generated script, or draft artifact as current source without revalidation.
- Attempted implementation, cleanup, generation, or final-output task before inventory evidence has been incorporated into the Reuse Assessment and Source Freshness Gate.
- Human judgment required.
