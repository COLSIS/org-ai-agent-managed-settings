#!/usr/bin/env bash
set -euo pipefail

# ==========================================================================
# org-ai-agent-configs remote installer
#
# curl -sL https://raw.githubusercontent.com/COLSIS/org-ai-agent-configs/main/bin/install-remote.sh | sudo bash
#
# 一時ディレクトリにリポジトリを clone し、install.sh を実行します。
# ==========================================================================

REPO_URL="https://github.com/COLSIS/org-ai-agent-configs.git"
BRANCH="main"

# --------------------------------------------------------------------------
# root 権限チェック
# --------------------------------------------------------------------------
if [[ "$(id -u)" -ne 0 ]]; then
  echo "Error: This script requires root privileges." >&2
  echo "  curl -sL <URL> | sudo bash" >&2
  exit 1
fi

# --------------------------------------------------------------------------
# git チェック
# --------------------------------------------------------------------------
if ! command -v git &> /dev/null; then
  echo "Error: git is required but not installed." >&2
  exit 1
fi

# --------------------------------------------------------------------------
# 一時ディレクトリに clone → install.sh 実行 → クリーンアップ
# --------------------------------------------------------------------------
TMPDIR_WORK="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_WORK"' EXIT

echo "Cloning ${REPO_URL} (branch: ${BRANCH}) ..."
git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$TMPDIR_WORK/repo" 2>&1 | sed 's/^/  /'
echo ""

bash "$TMPDIR_WORK/repo/bin/install.sh"
