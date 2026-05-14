#!/usr/bin/env bash
set -euo pipefail

# ==========================================================================
# org-ai-agent-managed-settings installer
#
# 各コーディングエージェントの managed 設定ファイルをシステムに配置します。
# sudo 権限が必要です。
# ==========================================================================

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d%H%M%S)"

# --------------------------------------------------------------------------
# OS 判定と配置先パスの定義
# --------------------------------------------------------------------------
case "$(uname -s)" in
  Darwin)
    CLAUDE_CODE_DIR="/Library/Application Support/ClaudeCode"
    CODEX_DIR="/etc/codex"
    GEMINI_DIR="/Library/Application Support/GeminiCli"
    GEMINI_WRAPPER_DIR="/usr/local/bin"
    ;;
  Linux)
    CLAUDE_CODE_DIR="/etc/claude-code"
    CODEX_DIR="/etc/codex"
    GEMINI_DIR="/etc/gemini-cli"
    GEMINI_WRAPPER_DIR="/usr/local/bin"
    ;;
  *)
    echo "Error: Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

# --------------------------------------------------------------------------
# ヘルパー関数
# --------------------------------------------------------------------------
install_file() {
  local src="$1" dest_dir="$2" dest_name="$3" mode="${4:-644}"
  local dest="${dest_dir}/${dest_name}"

  if [[ ! -f "$src" ]]; then
    echo "  SKIP: ${src} (source not found)"
    return
  fi

  if [[ ! -d "$dest_dir" ]]; then
    mkdir -p "$dest_dir"
    echo "  MKDIR: ${dest_dir}"
  fi

  if [[ -f "$dest" ]]; then
    if cmp -s "$src" "$dest"; then
      echo "  UNCHANGED: ${dest}"
      return
    fi
    cp "$dest" "${dest}${BACKUP_SUFFIX}"
    echo "  BACKUP: ${dest} -> ${dest}${BACKUP_SUFFIX}"
  fi

  cp "$src" "$dest"
  chmod "$mode" "$dest"
  echo "  INSTALL: ${dest}"
}

install_gemini_wrapper() {
  local src="$1" dest_dir="$2" dest_name="$3"
  local dest="${dest_dir}/${dest_name}"

  # 既存の非 managed バイナリ（実体の gemini CLI）を誤って上書きしないためのガード。
  # ORG_GEMINI_WRAPPER_ACTIVE は当 wrapper が export している環境変数で、
  # 既設ファイルにこの文字列が含まれていれば「以前の wrapper」とみなして上書きを許可する。
  if [[ -f "$src" && -f "$dest" ]] && ! cmp -s "$src" "$dest" \
       && ! grep -q "ORG_GEMINI_WRAPPER_ACTIVE" "$dest" 2>/dev/null; then
    echo "  SKIP: ${dest} (existing non-managed executable; install wrapper manually earlier in PATH)"
    return
  fi

  install_file "$src" "$dest_dir" "$dest_name" 755
}

# --------------------------------------------------------------------------
# root 権限チェック
# --------------------------------------------------------------------------
if [[ "$(id -u)" -ne 0 ]]; then
  echo "Error: This script requires root privileges. Run with sudo." >&2
  echo "  sudo $0" >&2
  exit 1
fi

# --------------------------------------------------------------------------
# インストール実行
# --------------------------------------------------------------------------
echo "=== org-ai-agent-managed-settings installer ==="
echo

echo "[Claude Code]"
install_file "${REPO_ROOT}/claude-code/managed-settings.json" "$CLAUDE_CODE_DIR" "managed-settings.json"
echo

echo "[Codex]"
install_file "${REPO_ROOT}/codex/requirements.toml" "$CODEX_DIR" "requirements.toml"
install_file "${REPO_ROOT}/codex/managed_config.toml" "$CODEX_DIR" "managed_config.toml"
echo

echo "[Gemini]"
install_file "${REPO_ROOT}/gemini/settings.json" "$GEMINI_DIR" "settings.json"
install_gemini_wrapper "${REPO_ROOT}/gemini/gemini-wrapper.sh" "$GEMINI_WRAPPER_DIR" "gemini"
echo

echo "=== Done ==="
