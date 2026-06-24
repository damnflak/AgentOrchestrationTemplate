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
- before Executor starts a task
- after Executor finishes or blocks a task
- before final delivery
