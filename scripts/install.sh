#!/usr/bin/env sh
# Install project-blueprint into agent skill directories (macOS / Linux / WSL).
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/calci07/project-blueprint/main/scripts/install.sh | sh
#   curl -fsSL ... | sh -s -- --target antigravity --scope global
#   ./scripts/install.sh --target workspace --scope project
#
# Requires: git

set -eu

REPO_URL="${PROJECT_BLUEPRINT_REPO:-https://github.com/calci07/project-blueprint.git}"
BRANCH="${PROJECT_BLUEPRINT_BRANCH:-main}"
SKILL_NAME="project-blueprint"

TARGET=""
SCOPE=""
PROJECT_DIR=""

usage() {
  cat <<'EOF'
project-blueprint installer (macOS / Linux / WSL)

Options:
  --target <name>     antigravity | claude | cursor | codex | workspace | all-global
  --scope <name>      global | project   (default: global; project = current repo)
  --project-dir <path>  Repo root for --scope project (default: pwd)

Examples:
  sh install.sh --target antigravity --scope global
  sh install.sh --target workspace --scope project
  sh install.sh --target all-global

Skill paths:
  antigravity (global)  ~/.gemini/config/skills/project-blueprint
  claude (global)       ~/.claude/skills/project-blueprint
  cursor (global)       ~/.cursor/skills/project-blueprint
  codex (global)        ~/.codex/skills/project-blueprint
  workspace (project)   <repo>/.agents/skills/project-blueprint
  antigravity (project) <repo>/.agents/skills/project-blueprint
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --scope) SCOPE="$2"; shift 2 ;;
    --project-dir) PROJECT_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [ -z "$TARGET" ]; then
  echo "Select install target:"
  echo "  1) antigravity (global)"
  echo "  2) claude (global)"
  echo "  3) cursor (global)"
  echo "  4) codex (global)"
  echo "  5) this repo only (.agents/skills — Cursor / Codex / Antigravity workspace)"
  echo "  6) all global targets (2–4 + antigravity)"
  printf "Choice [1-6]: "
  read -r choice
  case "$choice" in
    1) TARGET="antigravity" ;;
    2) TARGET="claude" ;;
    3) TARGET="cursor" ;;
    4) TARGET="codex" ;;
    5) TARGET="workspace" ;;
    6) TARGET="all-global" ;;
    *) echo "Invalid choice." >&2; exit 1 ;;
  esac
fi

if [ -z "$SCOPE" ]; then
  if [ "$TARGET" = "workspace" ]; then
    SCOPE="project"
  else
    SCOPE="global"
  fi
fi

if ! command -v git >/dev/null 2>&1; then
  echo "git is required. Install git and retry." >&2
  exit 1
fi

clone_or_update() {
  dest="$1"
  parent=$(dirname "$dest")
  mkdir -p "$parent"
  if [ -d "$dest/.git" ]; then
    echo "Updating $dest ..."
    git -C "$dest" fetch origin
    git -C "$dest" checkout "$BRANCH" 2>/dev/null || true
    git -C "$dest" pull --ff-only origin "$BRANCH" 2>/dev/null || git -C "$dest" pull --ff-only
  else
    echo "Cloning into $dest ..."
    git clone --branch "$BRANCH" --depth 1 "$REPO_URL" "$dest"
  fi
}

install_one() {
  t="$1"
  case "$t" in
    antigravity)
      if [ "$SCOPE" = "project" ]; then
        base="${PROJECT_DIR:-$(pwd)}"
        clone_or_update "$base/.agents/skills/$SKILL_NAME"
      else
        clone_or_update "$HOME/.gemini/config/skills/$SKILL_NAME"
      fi
      ;;
    claude)
      clone_or_update "$HOME/.claude/skills/$SKILL_NAME"
      ;;
    cursor)
      clone_or_update "$HOME/.cursor/skills/$SKILL_NAME"
      ;;
    codex)
      clone_or_update "$HOME/.codex/skills/$SKILL_NAME"
      ;;
    workspace)
      base="${PROJECT_DIR:-$(pwd)}"
      clone_or_update "$base/.agents/skills/$SKILL_NAME"
      ;;
    *)
      echo "Unknown target: $t" >&2
      exit 1
      ;;
  esac
  echo "OK: $t → installed"
}

case "$TARGET" in
  all-global)
    install_one antigravity
    install_one claude
    install_one cursor
    install_one codex
    ;;
  *)
    install_one "$TARGET"
    ;;
esac

echo ""
echo "Done. In your project, prompt: Use the project-blueprint skill to plan this repo."