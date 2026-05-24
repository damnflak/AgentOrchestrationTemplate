# Quality Scan Fixtures

`scripts/test_quality_scan.ps1` creates temporary fixture workspaces from the live template and mutates each copy for a specific scenario.

Fixture scenarios covered:

- clean template
- missing `06_quality`
- duplicate project/golden principle
- asset operational instruction candidate
- done task missing execution evidence
- forbidden `AGENTS.md`
- accidental `07_experience`
- project principle conflict without suppression

