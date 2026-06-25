# Validation Instructions

The workspace validator is a command-line check. Do not open `validate_workspace.ps1` as a text file to "run" it.

Preferred method on Windows:

```text
scripts\validate_workspace.bat
```

Use the `.bat` file when double-clicking from the Windows file manager because it keeps the window open after validation.

If you are already inside PowerShell, run:

```powershell
& '.\scripts\validate_workspace.ps1'
```

If the project path contains spaces, keep paths quoted. Example:

```powershell
& 'E:\AI Projects\dual-agent-workspace\scripts\validate_workspace.ps1'
```

Run validation:

- after Planner updates `02_plan`
- after Lead Planner creates a new run folder or output folder
- after Reuse Assessment or Source Freshness Gate changes
- before Executor starts a task
- after Executor finishes or blocks a task
- before final delivery

For multi-round projects, validation evidence should also confirm:

- current run work stays under `03_src/runs/RUN-xxx_*`
- current run has `reuse_assessment.md` and `source_freshness_report.md` when prior content is considered
- task-level folders, if used, are inside the current run folder
- final deliverables move only to the current run folder under `05_output/`
- old output folders are not overwritten unless the user explicitly requested overwrite and previous output was preserved or recorded
- `05_output/current`, if used, has a manifest or pointer to the source run, Reviewer acceptance, and validation result
