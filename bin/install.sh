#!/usr/bin/env bash
set -euo pipefail

# ==========================================================================
# org-ai-agent-configs installer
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
  local src="$1"
  local dest_dir="$2"
  local dest_name="$3"
  local dest="${dest_dir}/${dest_name}"

  if [[ ! -f "$src" ]]; then
    echo "  SKIP: ${src} (source not found)"
    return
  fi

  # ディレクトリ作成
  if [[ ! -d "$dest_dir" ]]; then
    mkdir -p "$dest_dir"
    echo "  MKDIR: ${dest_dir}"
  fi

  # 既存ファイルのバックアップ
  if [[ -f "$dest" ]]; then
    if diff -q "$src" "$dest" > /dev/null 2>&1; then
      echo "  UNCHANGED: ${dest}"
      return
    fi
    cp "$dest" "${dest}${BACKUP_SUFFIX}"
    echo "  BACKUP: ${dest} -> ${dest}${BACKUP_SUFFIX}"
  fi

  cp "$src" "$dest"
  chmod 644 "$dest"
  echo "  INSTALL: ${dest}"
}

install_executable_file() {
  local src="$1"
  local dest_dir="$2"
  local dest_name="$3"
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
    if diff -q "$src" "$dest" > /dev/null 2>&1; then
      echo "  UNCHANGED: ${dest}"
      chmod 755 "$dest"
      return
    fi

    if ! grep -q "ORG_GEMINI_WRAPPER_ACTIVE" "$dest" 2>/dev/null; then
      echo "  SKIP: ${dest} (existing non-managed executable; install wrapper manually earlier in PATH)"
      return
    fi

    cp "$dest" "${dest}${BACKUP_SUFFIX}"
    echo "  BACKUP: ${dest} -> ${dest}${BACKUP_SUFFIX}"
  fi

  cp "$src" "$dest"
  chmod 755 "$dest"
  echo "  INSTALL: ${dest}"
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
echo "=== org-ai-agent-configs installer ==="
echo ""

echo "[Claude Code]"
install_file "${REPO_ROOT}/claude-code/managed-settings.json" "$CLAUDE_CODE_DIR" "managed-settings.json"
echo ""

echo "[Codex]"
install_file "${REPO_ROOT}/codex/requirements.toml" "$CODEX_DIR" "requirements.toml"
install_file "${REPO_ROOT}/codex/managed_config.toml" "$CODEX_DIR" "managed_config.toml"
echo ""

echo "[Gemini]"
install_file "${REPO_ROOT}/gemini/settings.json" "$GEMINI_DIR" "settings.json"
install_executable_file "${REPO_ROOT}/gemini/gemini-wrapper.sh" "$GEMINI_WRAPPER_DIR" "gemini"
echo ""

echo "=== Done ==="
