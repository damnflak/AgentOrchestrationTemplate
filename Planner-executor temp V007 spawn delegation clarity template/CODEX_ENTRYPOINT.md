# Codex Entrypoint

This template does not use `AGENTS.md`.

When starting work in this project, read:

- `00_instructions`
- `00_instructions/Subagent_Intelligence.md`
- `07_quality/PROJECT_PRINCIPLES.md`
- `07_quality/GOLDEN_PRINCIPLES.md`
- `07_quality/QUALITY_SCORECARD.md`
- `07_quality/CLEANUP_BACKLOG.md`
- `02_plan`, if planning already exists
- `08_run_state`, if this is an automated or resumed run

For cleansing or drift cleanup work, also read:

- `00_instructions/CLEANSING_RUN_PROMPT_TEMPLATE.md`
- `07_quality/DRIFT_REPORT.md`
- `07_quality/SUPPRESSIONS.md`
- `07_quality/CLEANSING_LOG.md`

Optional Codex configuration:

```toml
project_doc_fallback_filenames = ["CODEX_ENTRYPOINT.md"]
```

Do not copy operating rules into `01_assets`. Assets are evidence and reference material only.
