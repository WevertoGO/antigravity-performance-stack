#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="${HOME}/.gemini/config"
SKILLS_DIR="${CONFIG_DIR}/skills"
PLUGINS_DIR="${CONFIG_DIR}/plugins"
TOOLS_DIR="${HOME}/.local/share/agy-tools"
FULL_MODE=0

for arg in "$@"; do
  case "$arg" in
    --full) FULL_MODE=1 ;;
    -h|--help)
      echo "Usage: ./scripts/install.sh [--full]"
      echo "  (default)  Install GEMINI.md, custom skills, and agy-fast plugin"
      echo "  --full     Also clone/update upstream repos into ~/.local/share/agy-tools"
      exit 0
      ;;
  esac
done

mkdir -p "${CONFIG_DIR}" "${SKILLS_DIR}" "${PLUGINS_DIR}" "${TOOLS_DIR}"

echo "[1/4] Installing global GEMINI.md..."
if [ -f "${CONFIG_DIR}/GEMINI.md" ]; then
  cp "${CONFIG_DIR}/GEMINI.md" "${CONFIG_DIR}/GEMINI.md.bak.$(date +%Y%m%d%H%M%S)"
fi
cp "${ROOT_DIR}/config/GEMINI.md" "${CONFIG_DIR}/GEMINI.md"

echo "[2/4] Installing custom skills..."
for skill_dir in "${ROOT_DIR}"/skills/*; do
  [ -d "${skill_dir}" ] || continue
  skill_name="$(basename "${skill_dir}")"
  mkdir -p "${SKILLS_DIR}/${skill_name}"
  cp -R "${skill_dir}/." "${SKILLS_DIR}/${skill_name}/"
  echo "  - Installed skill: ${skill_name}"
done

echo "[3/4] Installing/updating agy-fast plugin..."
if [ -f "${PLUGINS_DIR}/agy-fast/scripts/install.mjs" ]; then
  node "${PLUGINS_DIR}/agy-fast/scripts/install.mjs" update || true
else
  TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/agy-fast-src.XXXXXX")"
  trap 'rm -rf "${TMP_DIR}"' EXIT
  git clone --depth 1 https://github.com/INK-Q/agy-fast.git "${TMP_DIR}"
  node "${TMP_DIR}/scripts/install.mjs" install
fi

if [ "${FULL_MODE}" -eq 1 ]; then
  echo "[4/4] Syncing upstream repositories into ${TOOLS_DIR}..."
  clone_or_pull() {
    local name="$1"
    local url="$2"
    if [ -d "${TOOLS_DIR}/${name}/.git" ]; then
      echo "  - Updating ${name}..."
      git -C "${TOOLS_DIR}/${name}" pull --ff-only || true
    else
      echo "  - Cloning ${name}..."
      git clone --depth 1 "${url}" "${TOOLS_DIR}/${name}"
    fi
  }
  clone_or_pull "everything-claude-code" "https://github.com/affaan-m/everything-claude-code.git"
  clone_or_pull "agency-agents" "https://github.com/msitarzewski/agency-agents.git"
  clone_or_pull "graphify" "https://github.com/safishamsi/graphify.git"
  clone_or_pull "awesome-freellm-apis" "https://github.com/open-free-llm-api/awesome-freellm-apis.git"
  clone_or_pull "asd-ste100-skill" "https://github.com/danyuchn/asd-ste100-skill.git"
  clone_or_pull "SimpleEnglish" "https://github.com/AminBlg/SimpleEnglish.git"
else
  echo "[4/4] Skipping upstream repo clones (pass --full to sync all upstream repos)."
fi

echo ""
echo "Running health check..."
"${ROOT_DIR}/scripts/doctor.sh"
