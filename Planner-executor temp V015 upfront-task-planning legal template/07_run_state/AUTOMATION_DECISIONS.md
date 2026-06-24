# AUTOMATION DECISIONS

Lead Planner records all unattended workflow decisions here.

## Subagent Spawn Template

### [YYYY-MM-DD HH:MM] - [Role] - [Scope]

- Decision type: spawn / Lead Planner local decision
- Role:
- Role-specific subagent intelligence:
- Assigned task, evidence, or review ID:
- Local decision scope: planning / orchestration / re-planning / review decision / quality decision / finalization only
- Reason:
- Allowed read paths:
- Allowed write paths:
- Conflict check:
- Expected evidence:
- Completion condition:
- Expected checkpoint:
- Stale recovery allowed: yes / no

## Auto-Replan Template

### [YYYY-MM-DD HH:MM] - [Blocker or task]

- Decision type: auto-replan
- Blocker:
- First replan for this blocker: yes / no
- Replan summary:
- Files updated:
- Validation or review gate affected:
- Stop condition triggered:

## Stale Subagent Recovery Template

### [YYYY-MM-DD HH:MM] - [Agent ID] - [Task or review]

- Decision type: stale-subagent recovery
- Agent ID:
- Role:
- Assigned task or review ID:
- Expected checkpoint or completion condition:
- Last usable update:
- Missing evidence or report:
- Stale status recorded in RUN_STATUS: yes / no
- Recovery attempt used: none / respawn / replan
- Recovery decision:
- Human decision required: yes / no
- User notification written: yes / no
- Codex-facing message left: yes / no
- Evidence location:
- Stop condition triggered:

## Validation And Finalization Template

### [YYYY-MM-DD HH:MM] - [Gate]

- Decision type: validation gate / finalization gate / stop
- Task:
- Original request coverage reviewed:
- Requested deliverables/tests/cleanup/review items completed or approved as deferred/out of scope:
- Validation result:
- Reviewer blocking findings:
- Finalization decision:
- Structural validation alone is not enough:
- Stop reason:
- Evidence location:

## Entries

No automation decisions yet.
