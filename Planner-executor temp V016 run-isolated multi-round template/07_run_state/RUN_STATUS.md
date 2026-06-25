# RUN STATUS

Lead Planner keeps this file current during long-running or resumable work.

## Current State

- Phase: not started
- Current run ID:
- Current run folder:
- Current run output folder:
- Reuse Assessment status:
- Source Freshness Gate status:
- Preliminary inventory active: no
- Post-inventory gate update required: no
- Active task:
- Last checkpoint:
- Next action:
- Auto-replan attempts used:
- Human notification active: no
- Finalization state:

## Spawned Agents

| Agent ID | Role | Task or review ID | Role-specific intelligence | Status | Expected checkpoint or completion condition | Evidence or report location | Stale status | Recovery attempt used |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| None | | | | | | | | |

## Source Freshness Inventory Tracking

Use this section only when Lead Planner needs a bounded read-only Executor inventory task before completing the Reuse Assessment and Source Freshness Gate.

- Inventory task ID:
- Declared current/prior candidate sources:
- Inventory evidence location:
- Reuse Assessment updated after inventory: yes / no / n/a
- Source Freshness Gate updated after inventory: yes / no / n/a
- Implementation/cleanup/generation/final-output still blocked: yes / no

## Stale Subagent Tracking

A spawned Executor or Reviewer is stale when it misses its recorded checkpoint/completion condition, returns no usable evidence, or leaves the assigned task without the required log/report. Lead Planner may use one recovery attempt: respawn the same bounded task if safe, or replan once if the scope/checkpoint was wrong. If recovery fails or human judgment is required, write `07_run_state/USER_NOTIFICATION.md` and leave a Codex-facing message.

## Checkpoints

Add a checkpoint after each completed task, review decision, replan, validation gate, cleanup decision, stale subagent recovery decision, and finalization decision.

### Checkpoint Template

#### [YYYY-MM-DD HH:MM] - [Phase or task]

- Current phase:
- Active task:
- Spawned agents:
- Completed since last checkpoint:
- Current run folder:
- Current run output folder:
- Reuse Assessment status:
- Source Freshness Gate status:
- Preliminary inventory status:
- Post-inventory gate update status:
- Validation or review result:
- Decisions recorded:
- Files changed:
- Next action:
- Resume note:

### Checkpoint Entries

No checkpoints yet.

## Resume Note

No active run.
