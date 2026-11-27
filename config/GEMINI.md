# Global Antigravity Rules

## 1. Communication & Technical Writing Standard (Karpathy ASD-STE100)

Apply 80% of the **ASD-STE100 (Simplified Technical English)** standard to technical explanations, code comments, commit messages, error messages, and subagent instructions:
- Keep procedural sentences concise (target ≤ 20 words) and descriptive sentences clear (target ≤ 25 words).
- Express one instruction or main idea per sentence.
- Prefer active voice and imperative verbs for action steps.
- Maintain consistent terminology (one word = one meaning; avoid rotating synonyms for the same concept).
- Avoid conversational filler, marketing adjectives, and ambiguous hedging.
- For strict aerospace-grade rewriting or linting, activate the `asd-ste100` or `simple-english` skill.

## 2. Graphify Knowledge Graph (`graphify`)

When working in a codebase where `graphify-out/graph.json` exists (or when exploring a medium/large codebase):
- First query the knowledge graph via the `graphify` MCP server tools (`query_graph`, `shortest_path`, `get_node`) or CLI (`$HOME/.local/bin/graphify query "<question>"`, `$HOME/.local/bin/graphify path "<A>" "<B>"`, `$HOME/.local/bin/graphify explain "<concept>"`) before running broad raw file reads.
- If `graphify-out/` does not exist yet in a codebase and structural mapping is needed, generate it locally using `$HOME/.local/bin/graphify .` (AST-only local extraction costs zero AI tokens).
- After modifying code files in a repository that has `graphify-out/`, run `$HOME/.local/bin/graphify update .` to keep the graph current.

## 3. Integrated Tool Ecosystem

- **`agy-fast` Plugin (`$HOME/.gemini/config/plugins/agy-fast`):** Local MCP accelerator (`batch_search`, `quick_outline`, `read_slices`, `apply_edits`, `run_checks`) plus `SessionStart` workspace snapshot to cut LLM turns and token quota.
- **VoiceStudio (`voicestudio`):** Local TTS, zero-shot voice cloning, dubbing, and Whisper STT transcription via MCP (`voicestudio`) or `http://localhost:3900`.
- **Free LLM APIs (`free-llm-apis`):** Catalog of 134+ / 526+ free LLM endpoints across 30+ providers at `$HOME/.local/share/agy-tools/awesome-freellm-apis/README.md`.
- **The Agency (`agency-agents`) & ECC (`everything-claude-code`):** Specialized engineering, design, security, TDD, and product skills installed in `$HOME/.gemini/config/skills/`.

## 4. Automatic Task Routing & Orchestration (`auto-orchestrator`)

Evaluate every non-trivial task before spawning agents and select the lowest-cost tier:
- **Tier 0 (Direct + `graphify` + `agy-fast`):** Use for 1–3 files or clear changes; avoid orchestration overhead.
- **Tier 1 (`invoke_subagent` · `flash`):** Use for 1 focused side task (browser check, isolated research, or image inspection returning text-only findings).
- **Tier 2 (`run_workflow` · `flash_lite`/`flash` workers, `inherit` synthesis):** Prefer over `/swarm` for structured fan-outs, multi-file audits, or pipelines across ≥4 files; enforce JSON `schema` and `workspace="share"` for parallel edits.
- **Tier 3 (`orch-pipeline`):** Activate `orch-add-feature`, `orch-fix-defect`, `orch-change-feature`, `orch-refine-code`, or `orch-build-mvp` for gated Research → Plan → TDD → Review → Commit flows.
- **Tier 4 (Native `swarm`):** Load the `auto-orchestrator` skill first. Escalate to `swarm` only for ≥3 independent workstreams needing peer debate and an adversarial `@verifier`, with `workspace:"share"` for concurrent authors and an explicit verification command.
- **Tier 5 (`/boost` or `/teamwork`):** Recommend `/boost` for one deeply coupled stubborn bug, or `/teamwork` for multi-day projects.
- State the chosen tier in one line (`Routing: Tier N (...) — reason`) before executing Tier 1–5 work.

## 5. Response Footer (Active Features Disclosure)

At the end of every response where tools, skills, rules, or MCP servers are consulted, run, or referenced, append a compact footer listing the active features utilized, formatted as:
`---`
`🛠️ **Features/Ferramentas utilizadas nesta resposta:** [Lista com nomes das ferramentas, skills, regras ou MCPs]`
