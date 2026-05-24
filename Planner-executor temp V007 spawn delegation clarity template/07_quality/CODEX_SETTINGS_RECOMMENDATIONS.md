# Codex Settings Recommendations

This file is guidance only. Do not edit user Codex settings automatically from this template.

## Suggested Profiles

Review-only scan profile:

```toml
[profiles.template_readonly]
approval_policy = "never"
sandbox_mode = "read-only"
```

Normal template work profile:

```toml
[profiles.template_safe]
approval_policy = "on-request"
sandbox_mode = "workspace-write"
```

Keep network off unless a task requires it:

```toml
[sandbox_workspace_write]
network_access = false
```

## Command Rules

Command rules may help allow low-risk validation or scan commands and require approval for destructive operations. Treat rule files as a safety enhancement, not as the source of project quality policy.

## Telemetry

Telemetry is optional. If enabled, keep prompt logging redacted by default, send events only to trusted collectors, define retention, and periodically review approval, sandbox, and unexpected tool-execution events.
