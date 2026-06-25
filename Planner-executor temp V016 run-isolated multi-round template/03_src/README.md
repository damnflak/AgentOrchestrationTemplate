# 03_src

Use this folder for run-isolated work product.

Canonical run folders live under `03_src/runs/`.

```text
03_src/
  runs/
    RUN-001_initial/
      tasks/
      working_matrices/
      reports/
      generated_artifacts/
      reuse_assessment.md
      source_freshness_report.md
  canonical/
  shared/
```

The top-level isolation unit is the run, amendment round, rerun/retest, or user-instruction round. Task folders may exist inside a run folder, but a task folder is not its own source-of-truth round.

Do not treat prior run folders, old matrices, old reports, generated scripts, draft artifacts, or old outputs as current facts unless the current Reuse Assessment and Source Freshness Gate approve that use.
