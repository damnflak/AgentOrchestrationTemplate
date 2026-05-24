# Experience Lessons

This folder stores only narrow, reusable lessons that help agents avoid repeated mistakes.

## Files

- `PROJECT_LESSONS.md`: lessons that apply only inside the current copied project.
- `LONG_TERM_LESSONS.md`: rare lessons that should be reused across future projects or template versions.

## Ownership

- Lead Planner decides whether a lesson is project-wide, long-term, or not worth recording.
- Subagents read this folder before assigned work and apply relevant lessons.
- Executor may propose lesson candidates in `05_review/EXECUTION_LOG.md`, but should not add final lessons unless the task explicitly allows it.

## Inclusion Threshold

Record a lesson only when all are true:

1. It prevents a likely repeated mistake.
2. It is specific enough to act on.
3. It is reusable beyond the immediate sentence, file, or command.
4. It is supported by execution evidence, review notes, or a clear Planner decision.

Do not record raw facts, long narratives, one-off preferences, or weak observations.

## Entry Format

```text
### LESSON-001 - [Short title]

- Type: `project-wide` or `long-term`
- Trigger / mistake:
- Rule to follow:
- Source / evidence:
- Date:
- Planner decision:
```
