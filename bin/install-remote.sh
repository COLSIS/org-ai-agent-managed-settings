#!/usr/bin/env bash
set -euo pipefail

# ==========================================================================
# org-ai-agent-managed-settings remote installer
#
# curl -sL https://raw.githubusercontent.com/COLSIS/org-ai-agent-managed-settings/main/bin/install-remote.sh | sudo bash
#
# 一時ディレクトリにリポジトリを展開し、install.sh を実行します。
# ==========================================================================

REPO="COLSIS/org-ai-agent-managed-settings"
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
# 依存コマンドチェック
# --------------------------------------------------------------------------
for cmd in curl tar; do
  if ! command -v "$cmd" &> /dev/null; then
    echo "Error: ${cmd} is required but not installed." >&2
    exit 1
  fi
done

# --------------------------------------------------------------------------
# 一時ディレクトリに展開 → install.sh 実行 → クリーンアップ
# --------------------------------------------------------------------------
TMPDIR_WORK="$(mktemp -d)"
trap 'rm -rf "$TMPDIR_WORK"' EXIT

echo "Downloading ${REPO} (${BRANCH}) ..."
curl -fsSL "https://github.com/${REPO}/archive/${BRANCH}.tar.gz" \
  | tar -xz -C "$TMPDIR_WORK" --strip-components=1
echo ""

"$TMPDIR_WORK/bin/install.sh"
