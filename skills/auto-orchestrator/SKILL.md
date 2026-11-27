---
name: auto-orchestrator
description: >-
  Automatically evaluate any incoming task and route it to the most economical,
  scalable, and safe execution tier: direct execution, invoke_subagent,
  run_workflow, orch-pipeline, or native /swarm. Use whenever a task spans
  multiple files, parallel lanes, audits, refactors, features, or when deciding
  whether to spin up subagents, workflows, or a swarm.
---

# Auto-Orchestrator (Task Triage & Execution Router)

Evaluate every non-trivial request before spawning agents. Pick the lowest-cost tier that satisfies scope, parallelism, and verification needs.

## 1. Decision Matrix (Lowest Cost → Highest Cost)

| Tier | Mode | Trigger Condition | Model Tiering | Write Isolation |
| :--- | :--- | :--- | :--- | :--- |
| **Tier 0** | **Direct execution** | 1–3 files, clear change, or quick lookup. | Active model (`inherit`). | Current workspace. |
| **Tier 1** | **`invoke_subagent`** | 1 isolated side task (browser check, focused research, single test/review). | `flash` (or `flash_lite` for trivial). | `inherit` (read-only) or `share` (edits). |
| **Tier 2** | **`run_workflow`** | Structured fan-out or multi-stage pipeline across ≥4 files, modules, audits, or batch checks without peer debate. | `flash_lite` / `flash` for workers; `inherit` for synthesis/judgment. | `share` (parallel edits) or `inherit` (read-only). |
| **Tier 3** | **`orch-pipeline`** | End-to-end feature, bug fix, behavior change, refactor, or MVP needing Plan + TDD + Review + Commit gates. | Per `orch-*` phase (`orch-add-feature`, `orch-fix-defect`, `orch-change-feature`, `orch-refine-code`, `orch-build-mvp`). | Worktree or feature branch. |
| **Tier 4** | **Native `swarm`** | ≥3 independent workstreams requiring peer-to-peer coordination AND adversarial `@verifier` review loops. | Default `inherit`; switch to lighter model if user requests or quota drops. | `workspace:"share"` for concurrent authors; `inherit` for readers/verifiers. |
| **Tier 5** | **`/boost` or `/teamwork`** | One deeply coupled stubborn bug/algorithm (`/boost`) OR multi-day milestone project (`/teamwork`). | Platform-managed. | Recommend slash command to user. |

## 2. Mandatory Pre-Flight Checks

Run these checks before escalating above Tier 0:

1. **Zero-token discovery first:** Query `graphify` (`graphify-out/graph.json`) and use `agy-fast` (`batch_search`, `quick_outline`) before spawning exploration agents.
2. **No orchestration tax:** Never spawn a swarm or workflow for work that finishes faster in 1–2 direct turns.
3. **Prefer `run_workflow` over `swarm` for fan-outs:** Use `run_workflow` (`parallel()`, `pipeline()`, strict JSON `schema`) whenever workers do not need to debate each other. `run_workflow` avoids coordinator turns and board broadcasts.
4. **Verify-command gate:** Before launching Tier 2, 3, or 4 code edits, identify a concrete verification command (e.g., `npm run quality`, `pytest`, `cargo test`).

## 3. Swarm Activation & Guardrails (Tier 4)

Use `swarm` **only** when ALL conditions hold:
- Work splits cleanly into ≥3 independent targets (distinct files, modules, or domains).
- Workers benefit from shared-board coordination and a dedicated `@verifier`.
- A concrete verification command proves completion.
- Quota cost is justified by task breadth.

When launching a swarm:
1. Keep the roster lean: `2–4` workers + `1` `@verifier` (plus `@monitor` when available).
2. Assign `workspace:"share"` to every worker that edits or builds concurrently.
3. State in each worker's brief: owned paths, forbidden paths, exact verification command, and `[done]` completion signal.
4. Include `agy-fast --cli` usage hints in codebase worker briefs (`node "$HOME/.gemini/config/plugins/agy-fast/dist/mcp-server.mjs" --cli ...`), because swarm workers do not mount MCP servers or `SessionStart` hooks.
5. Split into `channels` when exceeding 6–8 workers or spanning 2+ independent areas.
6. Land changes (merge or cherry-pick) before calling `swarm{action:"kill"}`.
7. Never run unattended or infinite swarm loops.

## 4. Reporting Format

Before executing Tier 1–5 work, emit one concise routing line:

```text
Routing: Tier <0-5> (<tool/mode> · <model>) — <reason in ≤12 words>
```

Examples:
- `Routing: Tier 0 (direct + agy-fast) — 2-file bug fix with known root cause`
- `Routing: Tier 2 (run_workflow · flash) — independent audit across 14 route modules`
- `Routing: Tier 3 (orch-add-feature) — new multi-layer feature requiring plan and TDD gates`
- `Routing: Tier 4 (swarm · 3 workers + verifier) — parallel frontend, API, and test workstreams`

## 5. Quota & Context Hygiene

- Route bulk read/search/classification workers to `flash_lite` or `flash`.
- Delegate image/screenshot inspection to a subagent returning text-only findings to protect prompt cache in long coding sessions.
- Suggest `/compact` or a fresh handoff when conversation context grows past ~100k–150k tokens or after major milestones.
