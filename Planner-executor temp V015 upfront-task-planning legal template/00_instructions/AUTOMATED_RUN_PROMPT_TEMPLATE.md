# Automated Run Prompt Template

Use this prompt when the user wants the template to run for an extended period without interruption.

## Unattended Loop

1. Plan or re-plan from the user objective, `AGENTS.md`, `00_instructions/PLANNER_PROMPT_TEMPLATE.md`, `00_instructions/Subagent_Intelligence.md`, `02_plan/PLAN.md`, `02_plan/TASKS.md`, `07_run_state/RUN_STATUS.md`, and only relevant quality, review, or asset files.
2. Update the `02_plan/PLAN.md` Original Request Coverage Gate so material user-request finish conditions are mapped before spawned work begins.
3. For predictable legal-context work, write all or most known tasks in full before spawning subagents. All material original-request finish conditions must be represented unless explicitly tentative, deferred, or out of scope with a reason and approval location.
4. Read `00_instructions/Subagent_Intelligence.md` before spawning subagents.
5. Spawn an Executor subagent when bounded evidence, inventory, implementation, validation, or cleanup work is needed; the Executor reads only its assigned task, relevant plan sections, validation instructions, allowed files/assets, and relevant quality controls.
6. Have a spawned Executor subagent execute one bounded task at a time.
7. Validate according to `00_instructions/VALIDATION_INSTRUCTIONS.md` and the checks recorded in `02_plan/PLAN.md`.
8. Spawn a Reviewer subagent when review is required; the Reviewer reads only its assigned review scope, Executor evidence, relevant work product, and relevant quality controls.
9. Accept, request rework, block, or finalize based on evidence, validation, review, and original-request coverage.
10. Update `07_run_state/RUN_STATUS.md` after each task, review, replan, validation gate, cleanup decision, and finalization decision.
11. Continue until the objective is complete or a stop condition is reached.

## Lead Planner Authority

Lead Planner may interpret the objective, create or revise the plan, spawn Executor and Reviewer subagents, assign task IDs, decide rework, approve or reject results, approve cleanup backlog items, update project experience/principles, and finalize output when gates pass.

Every spawned subagent must be recorded in `07_run_state/AUTOMATION_DECISIONS.md` with role, role-specific intelligence, task/review ID, allowed paths, expected evidence, completion condition, expected checkpoint, and stale recovery setting.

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

Lead Planner may move deliverables into `05_output` without human approval only when acceptance criteria pass, validation passes, Reviewer has no blocking findings, no unresolved experience/principle issue affects the result, and the Original Request Coverage Gate confirms requested deliverables, tests, cleanup, review items, sample runs, and visual QA are completed or approved as deferred/out of scope. Structural validation alone is not enough.

## Stop Conditions

- Missing credentials or inaccessible required files.
- Destructive or irreversible operation not explicitly authorized.
- Unresolved asset-embedded instruction requiring human approval.
- Validation failure after one rework attempt.
- Conflicting write scopes or unsafe parallel edits.
- Stale spawned subagent after one recovery attempt.
- Human judgment required.
