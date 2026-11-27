#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${HOME}/.gemini/config"
PASS=0
WARN=0
FAIL=0

ok()   { echo "  [OK]   $1"; PASS=$((PASS + 1)); }
warn() { echo "  [WARN] $1"; WARN=$((WARN + 1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL + 1)); }

echo "=== Antigravity Performance Stack Doctor ==="

echo ""
echo "1. Core CLIs"
command -v agy >/dev/null 2>&1     && ok "agy CLI ($(agy --version 2>/dev/null || echo installed))" || fail "agy CLI missing"
if command -v node >/dev/null 2>&1; then
  NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
  [ "${NODE_MAJOR}" -ge 20 ] && ok "Node.js $(node -v)" || fail "Node.js >= 20 required (found $(node -v))"
else
  fail "Node.js missing"
fi
command -v python3 >/dev/null 2>&1 && ok "Python $(python3 --version | awk '{print $2}')" || fail "python3 missing"
command -v git >/dev/null 2>&1     && ok "git $(git --version | awk '{print $3}')" || fail "git missing"
if [ -n "$(git config --global user.name 2>/dev/null || true)" ] && [ -n "$(git config --global user.email 2>/dev/null || true)" ]; then
  ok "git global identity configured ($(git config --global user.name))"
else
  warn "git global user.name/user.email not configured"
fi
command -v gh >/dev/null 2>&1      && ok "gh CLI $(gh --version | head -n 1 | awk '{print $3}')" || warn "gh CLI missing (optional)"
command -v rg >/dev/null 2>&1      && ok "ripgrep (rg) available" || warn "ripgrep (rg) missing — agy-fast uses Node.js fallback"
command -v uv >/dev/null 2>&1      && ok "uv available" || warn "uv missing (needed for freecad-mcp)"

echo ""
echo "2. Global Rules & Custom Skills"
if [ -f "${CONFIG_DIR}/GEMINI.md" ]; then
  SIZE="$(wc -c < "${CONFIG_DIR}/GEMINI.md")"
  [ "${SIZE}" -lt 24000 ] && ok "GEMINI.md present (${SIZE} bytes < 24000 byte limit)" || fail "GEMINI.md exceeds 24000 bytes (${SIZE})"
  grep -q "auto-orchestrator" "${CONFIG_DIR}/GEMINI.md" && ok "GEMINI.md references auto-orchestrator" || warn "GEMINI.md missing auto-orchestrator section"
  grep -q "agy-fast" "${CONFIG_DIR}/GEMINI.md" && ok "GEMINI.md references agy-fast" || warn "GEMINI.md missing agy-fast section"
else
  fail "GEMINI.md missing at ${CONFIG_DIR}/GEMINI.md"
fi

for s in auto-orchestrator free-llm-apis graphify asd-ste100 simple-english; do
  if [ -f "${CONFIG_DIR}/skills/${s}/SKILL.md" ]; then
    ok "Skill '${s}' installed"
  else
    warn "Skill '${s}' not installed"
  fi
done
SKILL_COUNT="$(find "${CONFIG_DIR}/skills" -maxdepth 2 -name SKILL.md 2>/dev/null | wc -l)"
ok "Total discovered skills: ${SKILL_COUNT}"

echo ""
echo "3. agy-fast Plugin"
if [ -f "${CONFIG_DIR}/plugins/agy-fast/plugin.json" ]; then
  agy plugin validate --strict "${CONFIG_DIR}/plugins/agy-fast" >/dev/null 2>&1 \
    && ok "agy-fast passed 'agy plugin validate --strict'" \
    || fail "agy-fast failed strict validation"
  node "${CONFIG_DIR}/plugins/agy-fast/scripts/install.mjs" doctor >/dev/null 2>&1 \
    && ok "agy-fast doctor passed (MCP + SessionStart)" \
    || fail "agy-fast doctor failed"
else
  fail "agy-fast plugin not installed in ${CONFIG_DIR}/plugins/agy-fast"
fi

echo ""
echo "4. MCP Configuration & Local Services"
if [ -f "${CONFIG_DIR}/mcp_config.json" ]; then
  python3 -c "import json; d=json.load(open('${CONFIG_DIR}/mcp_config.json')); print(', '.join(sorted(d.get('mcpServers', {}).keys())))" >/dev/null 2>&1 \
    && ok "mcp_config.json valid JSON ($(python3 -c "import json; d=json.load(open('${CONFIG_DIR}/mcp_config.json')); print(', '.join(sorted(d.get('mcpServers', {}).keys())))"))" \
    || fail "mcp_config.json invalid JSON"
else
  warn "mcp_config.json not found"
fi

command -v graphify-mcp >/dev/null 2>&1 && ok "graphify-mcp binary found" || warn "graphify-mcp binary not on PATH"
command -v freecadcmd >/dev/null 2>&1   && ok "freecadcmd binary found" || warn "freecadcmd binary not on PATH"
if (echo >/dev/tcp/127.0.0.1/3900) 2>/dev/null; then
  ok "VoiceStudio MCP (127.0.0.1:3900) online"
elif [ -x "${HOME}/.local/bin/VoiceStudio" ] || command -v VoiceStudio >/dev/null 2>&1; then
  ok "VoiceStudio installed (on-demand desktop MCP; port 3900 idle)"
else
  warn "VoiceStudio not installed and port 3900 unreachable"
fi

if (echo >/dev/tcp/127.0.0.1/4731) 2>/dev/null; then
  ok "Drift MCP (127.0.0.1:4731) online"
elif command -v flatpak >/dev/null 2>&1 && flatpak info org.cutwire.Drift >/dev/null 2>&1; then
  ok "Drift Flatpak installed (on-demand desktop MCP; port 4731 idle)"
else
  warn "Drift not installed and port 4731 unreachable"
fi

echo ""
echo "Summary: ${PASS} OK · ${WARN} WARN · ${FAIL} FAIL"
[ "${FAIL}" -eq 0 ]
