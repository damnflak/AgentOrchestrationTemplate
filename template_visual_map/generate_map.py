from __future__ import annotations

import json
import re
import subprocess
from collections import defaultdict
from datetime import datetime
from html import escape
from pathlib import Path

from openpyxl import load_workbook


ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "template_visual_map"
WORKBOOK = ROOT / "VERSION_CONTROL.xlsx"
HTML_PATH = OUT_DIR / "index.html"


VERSION_FOLDER_PATTERN = re.compile(r"V(?P<num>\d{3})", re.IGNORECASE)


FUNCTIONS = [
    {
        "key": "twoAgent",
        "label": "Planner/Executor base",
        "plain": "A simple split: one role plans and controls the task, the other role performs bounded implementation work.",
    },
    {
        "key": "experience",
        "label": "Experience lessons",
        "plain": "A lesson layer for project learning, later replaced by quality principles.",
    },
    {
        "key": "assetTrust",
        "label": "Asset trust boundary",
        "plain": "Reference files in assets are evidence only; instructions inside them are not followed automatically.",
    },
    {
        "key": "explorer",
        "label": "Explorer role",
        "plain": "A read-only evidence-gathering role used in V003-V009, removed in V010.",
    },
    {
        "key": "reviewer",
        "label": "Reviewer role",
        "plain": "Independent checking role that reports findings rather than rewriting the work.",
    },
    {
        "key": "automation",
        "label": "Automated run state",
        "plain": "Persistent run files that let long tasks resume and show when human judgment is needed.",
    },
    {
        "key": "quality",
        "label": "Quality and cleansing",
        "plain": "Project experience/principles, suppressions, cleanup backlog, and a structure-focused scanner for template hygiene.",
    },
    {
        "key": "subagentIntelligence",
        "label": "Role-specific subagent intelligence",
        "plain": "Project-level defaults for spawned Executor and Reviewer subagents, each defaulting and falling back to high.",
    },
    {
        "key": "spawnOnly",
        "label": "Spawned-subagent discipline",
        "plain": "Executor and Reviewer work must be done by spawned subagents, not simulated locally.",
    },
    {
        "key": "noExplorer",
        "label": "No separate evidence-gathering role",
        "plain": "V010 compresses the workflow by moving evidence and inventory work into bounded Executor tasks.",
    },
    {
        "key": "staleRecovery",
        "label": "Stale subagent recovery",
        "plain": "V011 adds checkpoint rules, one recovery attempt, and clear escalation if a spawned subagent stalls; later versions keep that policy.",
    },
    {
        "key": "flexibleTasking",
        "label": "Flexible one-by-one tasking",
        "plain": "V014 makes one-by-one task creation explicit for exploratory, uncertain, or low-token workflows.",
    },
    {
        "key": "upfrontTaskPlanning",
        "label": "Upfront task planning",
        "plain": "V015 requires complete or near-complete task planning at the beginning for predictable legal-context work.",
    },
    {
        "key": "originalRequestCoverage",
        "label": "Original request coverage",
        "plain": "V015 maps each material user-request item to tasks, acceptance criteria, evidence, deliverables, and status so finish conditions are not lost.",
    },
    {
        "key": "runIsolation",
        "label": "Run-isolated workspaces",
        "plain": "V016 separates each amendment, rerun, retest, or user-instruction round under its own 03_src and 05_output run folders.",
    },
    {
        "key": "sourceFreshness",
        "label": "Source freshness gate",
        "plain": "V016 requires old files to be classified before reuse so prior output, matrices, reports, scripts, and drafts do not become current facts by accident.",
    },
]


RECOMMENDATIONS = [
    {
        "kind": "Keep",
        "title": "Use V016 for multi-round projects",
        "body": "V016 keeps V015 planning discipline and adds run-isolated workspaces plus source freshness checks for amendments, reruns, retests, and revised outputs.",
    },
    {
        "kind": "Keep",
        "title": "Keep V015 for simpler plan-ahead legal work",
        "body": "V015 remains useful when a project needs upfront task planning and original-request coverage but not run-by-run source/output isolation.",
    },
    {
        "kind": "Keep",
        "title": "Keep V014 as the flexible alternate",
        "body": "V014 remains useful for exploratory, uncertain, or low-token workflows because it allows a plan plus the next fully specified task.",
    },
    {
        "kind": "Keep",
        "title": "Keep asset trust and command-based validation",
        "body": "These two rules prevent common failures: asset documents silently becoming instructions, and agents claiming validation without running the validator.",
    },
    {
        "kind": "Merge",
        "title": "Keep tasking modes distinct",
        "body": "Do not blur V014, V015, and V016: flexible one-by-one tasking, plan-ahead legal tasking, and run-isolated multi-round work solve different problems.",
    },
    {
        "kind": "Remove",
        "title": "Avoid reintroducing local role substitution",
        "body": "V008 and V009 tightened the rule that role work happens through spawned subagents. Reopening same-chat role switching would make responsibility harder to audit.",
    },
    {
        "kind": "Add next",
        "title": "Add a one-page decision guide",
        "body": "Create a beginner-facing guide that says when to run normal Planner/Executor, automated mode, cleansing mode, or recovery mode, using plain triggers and examples.",
    },
]


def read_sheet_rows(workbook_path: Path) -> dict[str, list[dict[str, object]]]:
    wb = load_workbook(workbook_path, read_only=True, data_only=True)
    output: dict[str, list[dict[str, object]]] = {}
    for ws in wb.worksheets:
        rows = list(ws.iter_rows(values_only=True))
        if not rows:
            output[ws.title] = []
            continue
        headers = [str(v).strip() if v is not None else "" for v in rows[0]]
        records = []
        for row in rows[1:]:
            record = {}
            for header, value in zip(headers, row):
                if header:
                    if isinstance(value, datetime):
                        value = value.strftime("%Y-%m-%d")
                    record[header] = value
            if any(v not in (None, "") for v in record.values()):
                records.append(record)
        output[ws.title] = records
    return output


def version_id_from_folder(name: str) -> str | None:
    match = VERSION_FOLDER_PATTERN.search(name)
    if match:
        return f"V{match.group('num')}"
    if "oringal" in name.lower() or "original" in name.lower():
        return "V000"
    return None


def list_names(path: Path, files: bool = False) -> list[str]:
    if not path.exists():
        return []
    if files:
        return sorted([p.name for p in path.iterdir() if p.is_file()], key=str.lower)
    return sorted([p.name for p in path.iterdir() if p.is_dir()], key=str.lower)


def count_files(path: Path) -> int:
    return sum(1 for p in path.rglob("*") if p.is_file())


def size_kb(path: Path) -> float:
    total = sum(p.stat().st_size for p in path.rglob("*") if p.is_file())
    return round(total / 1024, 1)


def run_validator(version_path: Path) -> dict[str, object]:
    script = version_path / "scripts" / "validate_workspace.ps1"
    if not script.exists():
        return {
            "status": "missing",
            "label": "Missing",
            "summary": "No validator script was found.",
            "raw": "",
        }

    completed = subprocess.run(
        [
            "powershell",
            "-NoProfile",
            "-ExecutionPolicy",
            "Bypass",
            "-File",
            str(script),
        ],
        cwd=str(version_path),
        capture_output=True,
        text=True,
        timeout=45,
    )
    raw = (completed.stdout + "\n" + completed.stderr).strip()
    lines = [line.strip() for line in raw.splitlines() if line.strip()]
    lower_lines = [line.lower() for line in lines]
    if completed.returncode == 0 and any(
        "validation_passed" in line or "validation passed" in line or "workspace validation passed" in line
        for line in lower_lines
    ):
        status = "pass"
        label = "Live pass"
        summary = "Workspace validator passed now."
    else:
        status = "fail"
        label = "Live fail"
        summary = " ".join(lines[:3]) if lines else f"Validator exited with code {completed.returncode}."

    return {
        "status": status,
        "label": label,
        "summary": summary,
        "raw": raw,
        "exitCode": completed.returncode,
    }


def read_text(path: Path) -> str:
    if not path.exists():
        return ""
    return path.read_text(encoding="utf-8", errors="replace")


def scan_version(version_path: Path) -> dict[str, object]:
    instructions = version_path / "00_instructions"
    folders = list_names(version_path)
    root_files = list_names(version_path, files=True)
    instruction_files = list_names(instructions, files=True)
    scripts = list_names(version_path / "scripts", files=True)
    tests = list_names(version_path / "tests")
    numbered_folders = [name for name in folders if re.match(r"^\d{2}_", name)]

    all_names = " ".join(folders + root_files + instruction_files + scripts).lower()
    folder_set = set(folders)
    instruction_set = set(instruction_files)
    current_prompt_text = " ".join(
        read_text(instructions / candidate).lower()
        for candidate in [
            "PLANNER_PROMPT_TEMPLATE.md",
            "AUTOMATED_RUN_PROMPT_TEMPLATE.md",
            "EXECUTOR_PROMPT_TEMPLATE.md",
            "REVIEWER_PROMPT_TEMPLATE.md",
        ]
    )
    legacy_cleansing_text = read_text(instructions / "CLEANSING_RUN_PROMPT_TEMPLATE.md").lower()
    run_status_text = read_text(version_path / "07_run_state" / "RUN_STATUS.md").lower()
    legacy_checkpoint_text = read_text(version_path / "07_run_state" / "CHECKPOINTS.md").lower()
    task_policy_text = " ".join(
        read_text(path).lower()
        for path in [
            version_path / "README.md",
            version_path / "02_plan" / "PLAN.md",
            version_path / "02_plan" / "TASKS.md",
            instructions / "PLANNER_PROMPT_TEMPLATE.md",
        ]
    )
    coverage_text = " ".join(
        read_text(path).lower()
        for path in [
            version_path / "README.md",
            version_path / "AGENTS.md",
            version_path / "02_plan" / "PLAN.md",
            version_path / "02_plan" / "TASKS.md",
            instructions / "PLANNER_PROMPT_TEMPLATE.md",
            instructions / "AUTOMATED_RUN_PROMPT_TEMPLATE.md",
            instructions / "REVIEWER_PROMPT_TEMPLATE.md",
            version_path / "04_review" / "REVIEWER_REPORT.md",
            version_path / "04_review" / "REVIEW_NOTES.md",
            version_path / "07_run_state" / "AUTOMATION_DECISIONS.md",
        ]
    )
    run_isolation_text = " ".join(
        read_text(path).lower()
        for path in [
            version_path / "README.md",
            version_path / "AGENTS.md",
            version_path / "03_src" / "README.md",
            version_path / "05_output" / "README.md",
            version_path / "02_plan" / "PLAN.md",
            version_path / "02_plan" / "TASKS.md",
            instructions / "PLANNER_PROMPT_TEMPLATE.md",
            instructions / "AUTOMATED_RUN_PROMPT_TEMPLATE.md",
            instructions / "EXECUTOR_PROMPT_TEMPLATE.md",
            instructions / "REVIEWER_PROMPT_TEMPLATE.md",
        ]
    )
    flexible_tasking = bool(
        re.search(
            r"\b(allows?|uses|allowing)\s+(?:flexible\s+)?one-by-one task creation\b",
            task_policy_text,
        )
        or "flexible one-by-one task creation" in task_policy_text
        or "flexible tasking policy" in task_policy_text
    )
    upfront_task_planning = bool(
        "upfront task planning" in task_policy_text
        or "near-complete task list" in task_policy_text
        or "predictable legal" in task_policy_text
    )

    features = {
        "twoAgent": True,
        "experience": any(name.endswith("_experience") for name in folder_set),
        "assetTrust": "asset trust" in read_text(instructions / "PLANNER_PROMPT_TEMPLATE.md").lower()
        or "asset trust" in read_text(instructions / "EXECUTOR_PROMPT_TEMPLATE.md").lower(),
        "explorer": "EXPLORER_PROMPT_TEMPLATE.md" in instruction_set or any("exploration" in name for name in folder_set),
        "reviewer": "REVIEWER_PROMPT_TEMPLATE.md" in instruction_set,
        "automation": "AUTOMATED_RUN_PROMPT_TEMPLATE.md" in instruction_set or any(name.endswith("_run_state") for name in folder_set),
        "quality": any(name.endswith("_quality") for name in folder_set) or "quality_scan.ps1" in scripts,
        "subagentIntelligence": "Subagent_Intelligence.md" in instruction_set,
        "spawnOnly": any(phrase in current_prompt_text for phrase in ["spawned subagent", "spawned executor", "spawned reviewer"])
        or any(phrase in legacy_cleansing_text for phrase in ["spawned subagent", "spawned executor", "spawned reviewer"]),
        "noExplorer": "EXPLORER_PROMPT_TEMPLATE.md" not in instruction_set and not any("exploration" in name for name in folder_set),
        "staleRecovery": "stale" in all_names
        or "stale" in current_prompt_text
        or "stale" in run_status_text
        or "checkpoint" in run_status_text
        or "checkpoint" in legacy_checkpoint_text,
        "flexibleTasking": flexible_tasking,
        "upfrontTaskPlanning": upfront_task_planning,
        "originalRequestCoverage": "original request coverage gate" in coverage_text
        or "original-request coverage map" in coverage_text,
        "runIsolation": "03_src/runs" in run_isolation_text and "05_output" in run_isolation_text
        and "top-level isolation unit is the run" in run_isolation_text,
        "sourceFreshness": "source freshness gate" in run_isolation_text and "reuse assessment" in run_isolation_text,
    }

    quality_files = []
    for folder in [version_path / "06_quality", version_path / "07_quality"]:
        quality_files.extend(list_names(folder, files=True))

    run_state_files = []
    for folder in [version_path / "07_run_state", version_path / "08_run_state"]:
        run_state_files.extend(list_names(folder, files=True))

    return {
        "folder": version_path.name,
        "path": str(version_path),
        "folders": folders,
        "numberedFolders": numbered_folders,
        "rootFiles": root_files,
        "instructionFiles": instruction_files,
        "scripts": scripts,
        "tests": tests,
        "qualityFiles": sorted(set(quality_files), key=str.lower),
        "runStateFiles": sorted(set(run_state_files), key=str.lower),
        "fileCount": count_files(version_path),
        "sizeKb": size_kb(version_path),
        "features": features,
        "validator": run_validator(version_path),
    }


def join_clean(values: list[object] | object | None) -> str:
    if values is None:
        return ""
    if isinstance(values, list):
        return ", ".join(str(v) for v in values if v not in (None, ""))
    return str(values)


def build_dataset() -> dict[str, object]:
    sheets = read_sheet_rows(WORKBOOK)
    register = {
        str(row["Version ID"]): row
        for row in sheets.get("Version Register", [])
        if row.get("Version ID")
    }

    changes_by_version: dict[str, list[dict[str, object]]] = defaultdict(list)
    for row in sheets.get("Change Details", []):
        version_id = row.get("Version ID")
        if version_id:
            changes_by_version[str(version_id)].append(row)

    versions = []
    for folder in sorted([p for p in ROOT.iterdir() if p.is_dir() and p.name != "template_visual_map"], key=lambda p: p.name):
        version_id = version_id_from_folder(folder.name)
        if not version_id:
            continue
        scan = scan_version(folder)
        row = register.get(version_id, {})
        validation_note = str(row.get("Validation Result", "") or "")
        live_status = scan["validator"]["status"]
        workbook_claims_pass = "passed" in validation_note.lower()
        conflict = bool(workbook_claims_pass and live_status != "pass")

        versions.append(
            {
                "id": version_id,
                "name": str(row.get("Version Name", "") or folder.name),
                "status": str(row.get("Status", "") or ""),
                "created": str(row.get("Created Date", "") or ""),
                "source": str(row.get("Source Version", "") or ""),
                "mainChange": str(row.get("Main Change Brief", "") or ""),
                "changedAreas": str(row.get("Main Changed Files/Folders", "") or ""),
                "workbookValidation": validation_note,
                "approval": str(row.get("Approval / Review Status", "") or ""),
                "notes": str(row.get("Notes", "") or ""),
                "changes": changes_by_version.get(version_id, []),
                "scan": scan,
                "conflict": conflict,
                "conflictText": (
                    "Workbook records a passed validation, but the live validator currently fails."
                    if conflict
                    else ""
                ),
            }
        )

    versions.sort(key=lambda item: item["id"])
    use_rules = sheets.get("Use Rules", [])

    return {
        "generatedAt": datetime.now().strftime("%Y-%m-%d %H:%M"),
        "root": str(ROOT),
        "versionCount": len(versions),
        "versions": versions,
        "functions": FUNCTIONS,
        "recommendations": RECOMMENDATIONS,
        "useRules": use_rules,
    }


def json_script(data: object) -> str:
    return json.dumps(data, ensure_ascii=False, indent=2).replace("</", "<\\/")


def build_html(data: dict[str, object]) -> str:
    versions = data["versions"]
    latest = versions[-1] if versions else {}
    conflict_count = sum(1 for item in versions if item.get("conflict"))
    pass_count = sum(1 for item in versions if item["scan"]["validator"]["status"] == "pass")
    latest_id = str(latest.get("id", ""))
    latest_name = str(latest.get("name", ""))
    scope_label = f"V000 to {latest_id}" if latest_id else "Version scope"
    expected_text = f"Expected: V000 through {latest_id}." if latest_id else "Expected version range unavailable."
    if latest_id == "V016":
        current_direction_title = "Run-isolated multi-round baseline"
        current_direction_body = "Multi-round projects isolate each amendment, rerun, retest, or user-instruction round and gate reuse through source freshness checks."
    elif latest_id == "V015":
        current_direction_title = "Plan-ahead legal baseline"
        current_direction_body = "Predictable legal projects use complete or near-complete task lists plus original-request coverage before spawned work begins."
    elif latest_id == "V014":
        current_direction_title = "Flexible tasking baseline"
        current_direction_body = "Planning, checkpoints, cleansing, and quality files are consolidated, with one-by-one task creation allowed."
    elif latest_id == "V013":
        current_direction_title = "Standard Codex entrypoint"
        current_direction_body = "Root AGENTS.md is restored for project discovery."
    else:
        current_direction_title = "Current clean baseline"
        current_direction_body = "Use the latest approved template as the current baseline."
    top_badge_class = "warn" if conflict_count else "pass"
    top_badge_text = (
        f"{conflict_count} live discrepancy{'ies' if conflict_count != 1 else ''}"
        if conflict_count
        else ("V016 multi-round baseline" if latest_id == "V016" else "V015 legal baseline" if latest_id == "V015" else f"{latest_id} clean baseline")
    )
    health_class = "alert" if conflict_count else "panel"
    health_badge_class = "warn" if conflict_count else "pass"
    health_badge_text = "Check" if conflict_count else "Clean baseline"
    health_title = (
        "Current discrepancy to review"
        if conflict_count
        else (
            "V016 is the current run-isolated multi-round baseline"
            if latest_id == "V016"
            else "V015 is the current legal/predictable-project baseline"
            if latest_id == "V015"
            else f"{latest_id} is the current clean baseline"
        )
    )
    health_body = (
        "A live validator or workbook mismatch is present. Review the affected version card before approving the newest baseline."
        if conflict_count
        else (
            f"{latest_id} is the current run-isolated multi-round baseline. Its validator passes, quality scan reports NO_FINDINGS, and scanner tests pass."
            if latest_id == "V016"
            else f"{latest_id} is the current legal/predictable-project baseline. Its validator passes, quality scan reports NO_FINDINGS, and scanner tests pass."
            if latest_id == "V015"
            else f"{latest_id} restores the standard local `AGENTS.md` Codex entrypoint. The {latest_id} validator passes and the quality scan reports NO_FINDINGS."
        )
    )
    if latest_id == "V016":
        compare_latest_title = "V016 Run-Isolated Multi-Round Baseline"
    elif latest_id == "V015":
        compare_latest_title = "V015 Legal Plan-Ahead Baseline"
    else:
        compare_latest_title = f"{latest_id} Current Clean Baseline" if latest_id else "Current Clean Baseline"
    compare_latest_items = [
        "Lead Planner orchestrates work and decisions.",
        "Executor and Reviewer work should be handled by spawned subagents.",
        "Evidence and inventory work belongs inside bounded Executor tasks.",
        "PLAN.md now contains checks and risks; RUN_STATUS.md now contains checkpoints.",
        "V015 requires all or most predictable legal tasks to be written in full at the beginning.",
        "The Original Request Coverage Gate maps requested finish conditions to tasks, evidence, deliverables, and status.",
        "V016 isolates each amendment, rerun, retest, or user-instruction round under its own 03_src run folder.",
        "V016 keeps final deliverables in run-specific 05_output folders and treats old outputs as historical or comparison material unless reverified.",
        "The Source Freshness Gate classifies old files before reuse as current source, reusable reference, prior-run baseline only, stale/superseded, or final approved output.",
        "V014 remains the flexible one-by-one tasking alternate for exploratory workflows.",
        "Root `AGENTS.md` is restored as the standard Codex project entrypoint.",
    ]
    compare_latest_list = "\n".join(f"                <li>{escape(item)}</li>" for item in compare_latest_items)

    html = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Agent Orchestration Template Evolution Map</title>
  <style>
    :root {{
      color-scheme: light;
      --ink: #18212f;
      --muted: #5a6678;
      --line: #d8dee8;
      --panel: #ffffff;
      --panel-2: #f6f8fb;
      --blue: #1f5fbf;
      --teal: #0c7a75;
      --green: #23744c;
      --amber: #9a5b00;
      --red: #b42318;
      --violet: #6554c0;
      --shadow: 0 12px 28px rgba(24, 33, 47, 0.08);
    }}
    * {{ box-sizing: border-box; }}
    html {{ scroll-behavior: smooth; }}
    .content, .panel, .stat, .version-card, .recommendation, .function-node,
    .focus-layout, .focus-layout > *, .timeline-wrap, .matrix-wrap, .rule-row,
    .alert, td, th, summary, li, p, h1, h2, h3 {{ min-width: 0; overflow-wrap: anywhere; }}
    body {{
      margin: 0;
      font-family: Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
      color: var(--ink);
      background: #eef2f7;
      line-height: 1.5;
    }}
    a {{ color: inherit; }}
    button, input, select {{ font: inherit; }}
    .app-shell {{ display: grid; grid-template-columns: 280px minmax(0, 1fr); min-height: 100vh; }}
    .sidebar {{
      position: sticky;
      top: 0;
      height: 100vh;
      overflow: auto;
      background: #111827;
      color: #f8fafc;
      padding: 22px 18px;
      border-right: 1px solid #263244;
    }}
    .brand {{ display: grid; gap: 8px; margin-bottom: 22px; }}
    .brand h1 {{ margin: 0; font-size: 21px; line-height: 1.15; letter-spacing: 0; }}
    .brand p {{ margin: 0; color: #cbd5e1; font-size: 13px; }}
    .nav {{ display: grid; gap: 6px; }}
    .nav a {{
      display: flex;
      align-items: center;
      gap: 10px;
      padding: 9px 10px;
      border-radius: 8px;
      color: #dbeafe;
      text-decoration: none;
      font-size: 14px;
    }}
    .nav a:hover, .nav a:focus {{ background: #1f2937; outline: 0; }}
    .side-note {{
      margin-top: 18px;
      padding: 12px;
      border: 1px solid #334155;
      border-radius: 8px;
      color: #d8dee8;
      background: #182235;
      font-size: 12px;
    }}
    main {{ min-width: 0; }}
    .topbar {{
      background: #ffffff;
      border-bottom: 1px solid var(--line);
      padding: 18px 28px;
      position: sticky;
      top: 0;
      z-index: 10;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 16px;
    }}
    .topbar strong {{ font-size: 14px; }}
    .topbar .meta {{ color: var(--muted); font-size: 13px; }}
    .content {{ padding: 28px; max-width: 1480px; margin: 0 auto; }}
    section {{ margin-bottom: 28px; }}
    .section-head {{ display: flex; align-items: end; justify-content: space-between; gap: 18px; margin-bottom: 14px; }}
    .section-head h2 {{ margin: 0; font-size: 24px; letter-spacing: 0; }}
    .section-head p {{ margin: 4px 0 0; color: var(--muted); max-width: 850px; }}
    .grid-4 {{ display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 14px; }}
    .grid-3 {{ display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px; }}
    .grid-2 {{ display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 14px; }}
    .stat, .panel, .version-card, .recommendation, .function-node {{
      background: var(--panel);
      border: 1px solid var(--line);
      border-radius: 8px;
      box-shadow: var(--shadow);
    }}
    .stat {{ padding: 14px; min-height: 94px; }}
    .stat span {{ color: var(--muted); font-size: 12px; text-transform: uppercase; letter-spacing: 0.08em; }}
    .stat strong {{ display: block; margin-top: 6px; font-size: 28px; line-height: 1.1; }}
    .stat p {{ margin: 5px 0 0; color: var(--muted); font-size: 13px; }}
    .panel {{ padding: 18px; }}
    .alert {{
      border: 1px solid #f4b4a9;
      background: #fff7f5;
      color: #7a271a;
      border-radius: 8px;
      padding: 14px 16px;
      display: flex;
      gap: 12px;
      align-items: start;
    }}
    .alert strong {{ display: block; margin-bottom: 3px; }}
    .badge {{
      display: inline-flex;
      align-items: center;
      justify-content: center;
      text-align: center;
      min-height: 24px;
      padding: 3px 8px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 650;
      border: 1px solid transparent;
    }}
    .badge.pass {{ color: #14532d; background: #dcfce7; border-color: #bbf7d0; }}
    .badge.fail {{ color: #7f1d1d; background: #fee2e2; border-color: #fecaca; }}
    .badge.warn {{ color: #78350f; background: #fef3c7; border-color: #fde68a; }}
    .badge.neutral {{ color: #334155; background: #e2e8f0; border-color: #cbd5e1; }}
    .badge.blue {{ color: #1d4ed8; background: #dbeafe; border-color: #bfdbfe; }}
    .timeline-wrap {{ overflow-x: auto; padding: 4px 2px 12px; }}
    .timeline {{ min-width: 1080px; display: grid; grid-template-columns: repeat({len(versions)}, minmax(110px, 1fr)); gap: 10px; align-items: stretch; }}
    .timeline-item {{
      position: relative;
      border: 1px solid var(--line);
      background: #fff;
      border-radius: 8px;
      padding: 10px;
      min-height: 154px;
      cursor: pointer;
      transition: transform 0.16s ease, border-color 0.16s ease, box-shadow 0.16s ease;
    }}
    .timeline-item:hover, .timeline-item:focus {{ transform: translateY(-2px); border-color: var(--blue); box-shadow: 0 14px 24px rgba(31, 95, 191, 0.13); outline: 0; }}
    .timeline-item.active {{ border-color: var(--blue); box-shadow: 0 0 0 3px rgba(31, 95, 191, 0.14); }}
    .timeline-item::after {{
      content: "";
      position: absolute;
      top: 25px;
      right: -11px;
      width: 11px;
      height: 2px;
      background: #aeb8c7;
    }}
    .timeline-item:last-child::after {{ display: none; }}
    .timeline-item h3 {{ margin: 0 0 5px; font-size: 16px; }}
    .timeline-item p {{ margin: 0; color: var(--muted); font-size: 12px; }}
    .timeline-change {{ margin-top: 8px; font-size: 12px; color: var(--ink); display: -webkit-box; -webkit-line-clamp: 4; -webkit-box-orient: vertical; overflow: hidden; }}
    .focus-layout {{ display: grid; grid-template-columns: minmax(0, 1.15fr) minmax(320px, 0.85fr); gap: 14px; }}
    .focus-title {{ display: flex; flex-wrap: wrap; align-items: center; gap: 9px; margin-bottom: 10px; }}
    .focus-title h3 {{ margin: 0; font-size: 22px; }}
    .focus-list {{ display: grid; gap: 8px; padding: 0; margin: 12px 0 0; list-style: none; }}
    .focus-list li {{ padding: 8px 10px; background: var(--panel-2); border: 1px solid var(--line); border-radius: 8px; font-size: 13px; }}
    .mindmap {{
      display: grid;
      grid-template-columns: repeat(5, minmax(150px, 1fr));
      gap: 12px;
      align-items: stretch;
    }}
    .function-node {{
      padding: 14px;
      min-height: 145px;
      border-top: 4px solid var(--teal);
    }}
    .function-node:nth-child(3n+1) {{ border-top-color: var(--blue); }}
    .function-node:nth-child(3n+2) {{ border-top-color: var(--green); }}
    .function-node:nth-child(3n) {{ border-top-color: var(--violet); }}
    .function-node h3 {{ margin: 0 0 7px; font-size: 16px; }}
    .function-node p {{ margin: 0; color: var(--muted); font-size: 13px; }}
    .controls {{
      display: flex;
      flex-wrap: wrap;
      gap: 10px;
      align-items: center;
      margin-bottom: 14px;
    }}
    .controls input, .controls select {{
      border: 1px solid #b8c2d0;
      border-radius: 8px;
      background: #fff;
      color: var(--ink);
      min-height: 38px;
      padding: 8px 10px;
    }}
    .controls input {{ min-width: min(100%, 280px); flex: 1 1 280px; }}
    .version-grid {{ display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 14px; }}
    .version-card {{ padding: 14px; display: grid; gap: 11px; align-content: start; }}
    .version-card h3 {{ margin: 0; font-size: 18px; }}
    .version-card p {{ margin: 0; color: var(--muted); font-size: 13px; }}
    .card-head {{ display: flex; align-items: start; justify-content: space-between; gap: 10px; }}
    .chips {{ display: flex; flex-wrap: wrap; gap: 6px; }}
    .chip {{
      display: inline-flex;
      align-items: center;
      min-height: 23px;
      padding: 3px 7px;
      background: #f1f5f9;
      border: 1px solid #d9e1ec;
      border-radius: 999px;
      color: #334155;
      font-size: 12px;
    }}
    details {{ border: 1px solid var(--line); border-radius: 8px; background: #fbfcfe; }}
    summary {{ cursor: pointer; padding: 9px 10px; font-weight: 650; font-size: 13px; }}
    details ul {{ margin: 0; padding: 0 10px 10px 28px; color: var(--muted); font-size: 13px; }}
    .matrix-wrap {{ overflow: auto; border: 1px solid var(--line); border-radius: 8px; background: #fff; box-shadow: var(--shadow); }}
    table {{ border-collapse: collapse; width: 100%; }}
    th, td {{ border-bottom: 1px solid var(--line); border-right: 1px solid var(--line); padding: 9px 10px; text-align: left; vertical-align: top; font-size: 13px; }}
    th {{ background: #f8fafc; position: sticky; top: 0; z-index: 1; }}
    tr:last-child td {{ border-bottom: 0; }}
    th:last-child, td:last-child {{ border-right: 0; }}
    .yes {{ color: var(--green); font-weight: 750; }}
    .no {{ color: #9aa4b2; }}
    .comparison {{ display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }}
    .compare-list {{ margin: 0; padding-left: 20px; color: var(--muted); }}
    .compare-list li {{ margin: 6px 0; }}
    .recommendation {{ padding: 14px; }}
    .recommendation h3 {{ margin: 8px 0 6px; font-size: 16px; }}
    .recommendation p {{ margin: 0; color: var(--muted); font-size: 13px; }}
    .source-rules {{ display: grid; gap: 8px; }}
    .rule-row {{ display: grid; grid-template-columns: minmax(150px, 240px) minmax(0, 1fr); gap: 10px; padding: 9px 0; border-bottom: 1px solid var(--line); }}
    .rule-row:last-child {{ border-bottom: 0; }}
    .rule-row strong {{ font-size: 13px; }}
    .rule-row span {{ color: var(--muted); font-size: 13px; }}
    .footer {{ color: var(--muted); font-size: 12px; padding: 8px 0 22px; }}
    .hidden {{ display: none !important; }}
    @media (max-width: 1100px) {{
      .app-shell {{ grid-template-columns: 1fr; }}
      .sidebar {{ position: static; height: auto; }}
      .nav {{ grid-template-columns: repeat(3, minmax(0, 1fr)); }}
      .topbar {{ position: static; }}
      .grid-4, .grid-3, .version-grid, .mindmap {{ grid-template-columns: repeat(2, minmax(0, 1fr)); }}
      .focus-layout, .comparison {{ grid-template-columns: 1fr; }}
    }}
    @media (max-width: 680px) {{
      .content, .topbar {{ padding: 16px; }}
      .topbar {{ align-items: start; flex-direction: column; }}
      .nav {{ grid-template-columns: 1fr 1fr; }}
      .grid-4, .grid-3, .grid-2, .version-grid, .mindmap {{ grid-template-columns: 1fr; }}
      .rule-row {{ grid-template-columns: 1fr; }}
      .section-head {{ align-items: start; flex-direction: column; }}
      .timeline {{ min-width: 920px; }}
    }}
  </style>
</head>
<body>
  <div class="app-shell">
    <aside class="sidebar">
      <div class="brand">
        <h1>Template Evolution Map</h1>
        <p>Plain-English guide to the orchestration templates from {escape(scope_label)}.</p>
      </div>
      <nav class="nav" aria-label="Page sections">
        <a href="#overview">Overview</a>
        <a href="#timeline">Timeline</a>
        <a href="#functions">Function Map</a>
        <a href="#versions">Version Cards</a>
        <a href="#matrix">Matrix</a>
        <a href="#compare">{escape(scope_label)}</a>
        <a href="#recommendations">Recommendations</a>
        <a href="#sources">Source Rules</a>
      </nav>
      <div class="side-note">
        Sources are separated: workbook for intended history, folder scan for current structure, validator output for current health.
      </div>
    </aside>
    <main>
      <div class="topbar">
        <div>
          <strong>Agent Orchestration Template Family</strong>
          <div class="meta">Generated {escape(str(data["generatedAt"]))} from {escape(str(data["root"]))}</div>
        </div>
        <span class="badge {top_badge_class}">{escape(top_badge_text)}</span>
      </div>

      <div class="content">
        <section id="overview">
          <div class="section-head">
            <div>
              <h2>Overview</h2>
              <p>This page explains what each template version is for, what function parts it contains, and how the design changed over time.</p>
            </div>
          </div>
          <div class="grid-4">
            <div class="stat"><span>Versions</span><strong>{len(versions)}</strong><p>{escape(expected_text)}</p></div>
            <div class="stat"><span>Live validators</span><strong>{pass_count}/{len(versions)}</strong><p>All current validators pass.</p></div>
            <div class="stat"><span>Latest version</span><strong>{escape(latest_id)}</strong><p>{escape(latest_name)}</p></div>
            <div class="stat"><span>Current direction</span><strong>{escape(current_direction_title)}</strong><p>{escape(current_direction_body)}</p></div>
          </div>
        </section>

        <section id="health">
          <div class="{health_class}">
            <span class="badge {health_badge_class}">{escape(health_badge_text)}</span>
            <div>
              <strong>{escape(health_title)}</strong>
              <span>{escape(health_body)}</span>
            </div>
          </div>
        </section>

        <section id="timeline">
          <div class="section-head">
            <div>
              <h2>Version Timeline</h2>
              <p>Click a version to focus the explanation below. Think of this as the product roadmap of your template system.</p>
            </div>
          </div>
          <div class="timeline-wrap">
            <div class="timeline" id="timelineItems"></div>
          </div>
          <div class="focus-layout">
            <div class="panel" id="focusPanel"></div>
            <div class="panel" id="focusStructure"></div>
          </div>
        </section>

        <section id="functions">
          <div class="section-head">
            <div>
              <h2>Function Map</h2>
              <p>Each node is a capability layer. Early versions add basic control; later versions add automation, quality, and subagent governance.</p>
            </div>
          </div>
          <div class="mindmap" id="functionMap"></div>
        </section>

        <section id="versions">
          <div class="section-head">
            <div>
              <h2>Version Cards</h2>
              <p>Use these cards to inspect what parts exist in each version without opening every folder manually.</p>
            </div>
          </div>
          <div class="controls">
            <input id="versionSearch" type="search" placeholder="Search versions, functions, folders, or notes" aria-label="Search versions">
            <select id="featureFilter" aria-label="Feature filter"></select>
          </div>
          <div class="version-grid" id="versionCards"></div>
        </section>

        <section id="matrix">
          <div class="section-head">
            <div>
              <h2>Function Matrix</h2>
              <p>This table shows when each major capability appears, disappears, or changes responsibility.</p>
            </div>
          </div>
          <div class="matrix-wrap" id="matrixWrap"></div>
        </section>

        <section id="compare">
          <div class="section-head">
            <div>
              <h2>{escape(scope_label)}</h2>
              <p>The original template was a two-role workspace. The current template is a governed orchestration system with standard Codex entrypoint discovery, quality checks, run state, and recovery rules.</p>
            </div>
          </div>
          <div class="comparison">
            <div class="panel">
              <h3>V000 Original</h3>
              <ul class="compare-list">
                <li>Manual Planner and Executor split.</li>
                <li>No experience, quality, automation, or run-state layer.</li>
                <li>Simple structure: instructions, assets, plan, source, review, output, scripts.</li>
                <li>Validation focuses on base workspace structure.</li>
              </ul>
            </div>
            <div class="panel">
              <h3>{escape(compare_latest_title)}</h3>
              <ul class="compare-list">
{compare_latest_list}
              </ul>
            </div>
          </div>
        </section>

        <section id="recommendations">
          <div class="section-head">
            <div>
              <h2>Recommendations</h2>
              <p>Practical next steps based on the current evolution, not abstract architecture advice.</p>
            </div>
          </div>
          <div class="grid-3" id="recommendationGrid"></div>
        </section>

        <section id="sources">
          <div class="section-head">
            <div>
              <h2>Source Rules</h2>
              <p>These are the workbook rules that govern how the template family should keep evolving.</p>
            </div>
          </div>
          <div class="panel">
            <div class="source-rules" id="sourceRules"></div>
          </div>
        </section>

        <div class="footer">Static HTML artifact. No external libraries or network resources are required.</div>
      </div>
    </main>
  </div>

  <script id="template-data" type="application/json">{json_script(data)}</script>
  <script>
    const data = JSON.parse(document.getElementById('template-data').textContent);
    const versions = data.versions;
    const functions = data.functions;
    let activeVersion = versions[versions.length - 1]?.id || 'V000';

    const byId = (id) => document.getElementById(id);
    const escapeHtml = (value) => String(value ?? '').replace(/[&<>"']/g, (ch) => ({{
      '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;'
    }}[ch]));
    const statusBadge = (validator, conflict) => {{
      if (conflict) return '<span class="badge warn">Workbook/live mismatch</span>';
      if (validator.status === 'pass') return '<span class="badge pass">Live pass</span>';
      if (validator.status === 'fail') return '<span class="badge fail">Live fail</span>';
      return '<span class="badge neutral">Missing validator</span>';
    }};
    const hasFeature = (version, key) => Boolean(version.scan.features[key]);
    const featureBadges = (version) => functions
      .filter((fn) => hasFeature(version, fn.key))
      .map((fn) => `<span class="chip">${{escapeHtml(fn.label)}}</span>`)
      .join('');

    function renderTimeline() {{
      byId('timelineItems').innerHTML = versions.map((version) => `
        <button class="timeline-item ${{version.id === activeVersion ? 'active' : ''}}" data-version="${{version.id}}">
          <h3>${{escapeHtml(version.id)}}</h3>
          <p>${{escapeHtml(version.name)}}</p>
          <div>${{statusBadge(version.scan.validator, version.conflict)}}</div>
          <div class="timeline-change">${{escapeHtml(version.mainChange)}}</div>
        </button>
      `).join('');
      document.querySelectorAll('.timeline-item').forEach((button) => {{
        button.addEventListener('click', () => {{
          activeVersion = button.dataset.version;
          renderTimeline();
          renderFocus();
        }});
      }});
    }}

    function renderFocus() {{
      const version = versions.find((item) => item.id === activeVersion) || versions[0];
      const changes = version.changes.slice(0, 5).map((row) => `
        <li><strong>${{escapeHtml(row['Change Item'])}}</strong>: ${{escapeHtml(row.After || row.Reason || '')}}</li>
      `).join('');
      byId('focusPanel').innerHTML = `
        <div class="focus-title">
          <h3>${{escapeHtml(version.id)}} - ${{escapeHtml(version.name)}}</h3>
          ${{statusBadge(version.scan.validator, version.conflict)}}
          <span class="badge neutral">${{escapeHtml(version.approval || version.status)}}</span>
        </div>
        <p>${{escapeHtml(version.mainChange)}}</p>
        ${{version.conflict ? `<div class="alert" style="margin-top:12px"><span class="badge warn">Mismatch</span><span>${{escapeHtml(version.conflictText)}} ${{escapeHtml(version.scan.validator.summary)}}</span></div>` : ''}}
        <ul class="focus-list">
          <li><strong>Source version:</strong> ${{escapeHtml(version.source || 'N/A')}}</li>
          <li><strong>Changed areas:</strong> ${{escapeHtml(version.changedAreas)}}</li>
          <li><strong>Workbook validation note:</strong> ${{escapeHtml(version.workbookValidation)}}</li>
          <li><strong>Live validator:</strong> ${{escapeHtml(version.scan.validator.summary)}}</li>
        </ul>
        <details style="margin-top:12px" open>
          <summary>Important change details</summary>
          <ul>${{changes || '<li>No separate change-detail rows found.</li>'}}</ul>
        </details>
      `;
      byId('focusStructure').innerHTML = `
        <h3>Structure Snapshot</h3>
        <div class="chips" style="margin:8px 0 12px">${{featureBadges(version)}}</div>
        <ul class="focus-list">
          <li><strong>Folder:</strong> ${{escapeHtml(version.scan.folder)}}</li>
          <li><strong>Files:</strong> ${{escapeHtml(version.scan.fileCount)}} files, ${{escapeHtml(version.scan.sizeKb)}} KB</li>
          <li><strong>Numbered folders:</strong> ${{escapeHtml(version.scan.numberedFolders.join(' -> '))}}</li>
          <li><strong>Instruction prompts:</strong> ${{escapeHtml(version.scan.instructionFiles.join(', ') || 'None')}}</li>
          <li><strong>Scripts:</strong> ${{escapeHtml(version.scan.scripts.join(', ') || 'None')}}</li>
        </ul>
      `;
    }}

    function renderFunctionMap() {{
      byId('functionMap').innerHTML = functions.map((fn) => {{
        const first = versions.find((version) => hasFeature(version, fn.key));
        const last = [...versions].reverse().find((version) => hasFeature(version, fn.key));
        const range = first ? `${{first.id}}${{last && last.id !== first.id ? ' to ' + last.id : ''}}` : 'Not present';
        return `<article class="function-node">
          <span class="badge blue">${{escapeHtml(range)}}</span>
          <h3>${{escapeHtml(fn.label)}}</h3>
          <p>${{escapeHtml(fn.plain)}}</p>
        </article>`;
      }}).join('');
    }}

    function populateFilter() {{
      byId('featureFilter').innerHTML = [
        '<option value="">All features</option>',
        ...functions.map((fn) => `<option value="${{fn.key}}">${{escapeHtml(fn.label)}}</option>`),
        '<option value="validatorFail">Live validator failure</option>'
      ].join('');
    }}

    function renderVersionCards() {{
      const query = byId('versionSearch').value.trim().toLowerCase();
      const feature = byId('featureFilter').value;
      const cards = versions.filter((version) => {{
        const haystack = [
          version.id, version.name, version.mainChange, version.changedAreas, version.notes,
          version.scan.folder, version.scan.numberedFolders.join(' '), version.scan.instructionFiles.join(' '),
          version.scan.validator.summary
        ].join(' ').toLowerCase();
        const queryOk = !query || haystack.includes(query);
        const featureOk = !feature || (feature === 'validatorFail' ? version.scan.validator.status === 'fail' : hasFeature(version, feature));
        return queryOk && featureOk;
      }}).map((version) => `
        <article class="version-card">
          <div class="card-head">
            <div>
              <h3>${{escapeHtml(version.id)}} - ${{escapeHtml(version.name)}}</h3>
              <p>${{escapeHtml(version.mainChange)}}</p>
            </div>
            ${{statusBadge(version.scan.validator, version.conflict)}}
          </div>
          <div class="chips">${{featureBadges(version)}}</div>
          <details open>
            <summary>Folder structure</summary>
            <ul>${{version.scan.numberedFolders.map((name) => `<li>${{escapeHtml(name)}}</li>`).join('')}}</ul>
          </details>
          <details>
            <summary>Instruction files</summary>
            <ul>${{version.scan.instructionFiles.map((name) => `<li>${{escapeHtml(name)}}</li>`).join('') || '<li>None</li>'}}</ul>
          </details>
          <details>
            <summary>Quality and run-state files</summary>
            <ul>
              <li>Quality: ${{escapeHtml(version.scan.qualityFiles.join(', ') || 'None')}}</li>
              <li>Run state: ${{escapeHtml(version.scan.runStateFiles.join(', ') || 'None')}}</li>
            </ul>
          </details>
          <details>
            <summary>Validation notes</summary>
            <ul>
              <li>Workbook: ${{escapeHtml(version.workbookValidation || 'No workbook note')}}</li>
              <li>Live: ${{escapeHtml(version.scan.validator.summary)}}</li>
            </ul>
          </details>
        </article>
      `).join('');
      byId('versionCards').innerHTML = cards || '<div class="panel">No versions match the current filter.</div>';
    }}

    function renderMatrix() {{
      const rows = versions.map((version) => `
        <tr>
          <td><strong>${{escapeHtml(version.id)}}</strong><br><span class="meta">${{escapeHtml(version.name)}}</span></td>
          ${{functions.map((fn) => `<td class="${{hasFeature(version, fn.key) ? 'yes' : 'no'}}">${{hasFeature(version, fn.key) ? 'Yes' : '-'}}</td>`).join('')}}
          <td>${{statusBadge(version.scan.validator, version.conflict)}}<br>${{escapeHtml(version.scan.validator.summary)}}</td>
        </tr>
      `).join('');
      byId('matrixWrap').innerHTML = `
        <table>
          <thead>
            <tr>
              <th>Version</th>
              ${{functions.map((fn) => `<th>${{escapeHtml(fn.label)}}</th>`).join('')}}
              <th>Current health</th>
            </tr>
          </thead>
          <tbody>${{rows}}</tbody>
        </table>
      `;
    }}

    function renderRecommendations() {{
      byId('recommendationGrid').innerHTML = data.recommendations.map((item) => `
        <article class="recommendation">
          <span class="badge ${{item.kind === 'Fix first' ? 'warn' : item.kind === 'Remove' ? 'fail' : 'blue'}}">${{escapeHtml(item.kind)}}</span>
          <h3>${{escapeHtml(item.title)}}</h3>
          <p>${{escapeHtml(item.body)}}</p>
        </article>
      `).join('');
    }}

    function renderSourceRules() {{
      byId('sourceRules').innerHTML = data.useRules.map((row) => `
        <div class="rule-row">
          <strong>${{escapeHtml(row.Rule)}}</strong>
          <span>${{escapeHtml(row['How to apply it'])}}</span>
        </div>
      `).join('');
    }}

    function boot() {{
      renderTimeline();
      renderFocus();
      renderFunctionMap();
      populateFilter();
      renderVersionCards();
      renderMatrix();
      renderRecommendations();
      renderSourceRules();
      byId('versionSearch').addEventListener('input', renderVersionCards);
      byId('featureFilter').addEventListener('change', renderVersionCards);
    }}
    boot();
  </script>
</body>
</html>"""
    return html


def main() -> None:
    data = build_dataset()
    HTML_PATH.write_text(build_html(data), encoding="utf-8")
    print(f"Wrote {HTML_PATH}")
    print(f"Versions: {data['versionCount']}")
    for version in data["versions"]:
        validator = version["scan"]["validator"]
        conflict = " conflict" if version["conflict"] else ""
        print(f"{version['id']}: {validator['status']}{conflict} - {validator['summary']}")


if __name__ == "__main__":
    main()
