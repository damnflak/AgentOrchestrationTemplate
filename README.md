# Agent Orchestration Template

This repository stores a versioned family of Planner/Executor and multi-agent orchestration workspace templates.

The templates are designed for project folders where AI agents work with clear role boundaries, validation evidence, review logs, and reusable operating rules. The repository keeps each version as a separate folder so the evolution from the original template to the newest orchestration template can be inspected and compared.

## What Is Included

- `Planner-executor temp oringal ver`: original V000 baseline.
- `Planner-executor temp V001 ...` through `Planner-executor temp V016 ...`: versioned template copies.
- `VERSION_CONTROL.xlsx`: workbook tracking version history, validation notes, change details, and use rules.
- `template_visual_map/index.html`: interactive visual map explaining the version evolution, structure, function parts, and current recommendations.

## Current Version Direction

The newest template direction is V016, the run-isolated multi-round template. It keeps the V015 upfront task-planning and original-request coverage rules, then adds run-level `03_src` workspaces and run-level `05_output` folders for amendment, rerun, retest, and user-instruction rounds.

V016 is the recommended baseline for multi-round projects where old outputs, matrices, reports, generated scripts, or draft artifacts could be confused with current source. V015 remains the simpler plan-ahead legal baseline when run isolation is not needed. V014 remains the alternate flexible-tasking baseline for exploratory, uncertain, or low-token workflows where one-by-one task creation is useful.

## How To Use This Repository

1. Open `template_visual_map/index.html` to understand the version history.
2. Choose the template version that matches the workflow you want.
3. Copy that version folder into a new project-specific workspace.
4. Keep one actual project per copied workspace.
5. Run the copied workspace validator before and after meaningful changes.

## Future Updates

When changing the templates, update the relevant version folder, record the change in `VERSION_CONTROL.xlsx`, run the validator and quality scan, regenerate `template_visual_map/index.html` when tracking or visual-map inputs changed, then commit the change with Git.

Basic Git update flow:

```powershell
git status
git add .
git commit -m "Describe the template change"
git push
```

Use short commit messages that explain the change in plain language.
