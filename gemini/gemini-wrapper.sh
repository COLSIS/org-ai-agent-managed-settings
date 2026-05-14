#!/usr/bin/env bash
set -euo pipefail

# 本 wrapper は、会社管理の Gemini CLI system settings を必ず指定してから
# 実体の Gemini CLI バイナリへ処理を引き渡します。
case "$(uname -s)" in
  Darwin)
    export GEMINI_CLI_SYSTEM_SETTINGS_PATH="/Library/Application Support/GeminiCli/settings.json"
    ;;
  Linux)
    export GEMINI_CLI_SYSTEM_SETTINGS_PATH="/etc/gemini-cli/settings.json"
    ;;
  *)
    echo "Error: Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

resolve_path() {
  local path="$1"
  local dir
  local base

  dir="$(cd "$(dirname "$path")" && pwd -P)"
  base="$(basename "$path")"
  printf '%s/%s\n' "$dir" "$base"
}

SELF_PATH="$(resolve_path "$0")"

# wrapper が誤って自分自身を再実行し続けないようにするためのガードです。
if [[ "${ORG_GEMINI_WRAPPER_ACTIVE:-}" == "1" ]]; then
  echo "Error: Gemini wrapper recursion detected." >&2
  exit 1
fi
export ORG_GEMINI_WRAPPER_ACTIVE=1

# 環境によって実体の Gemini CLI が PATH 上にない場合は、
# 管理側で ORG_GEMINI_REAL_BINARY に明示パスを指定できます。
if [[ -n "${ORG_GEMINI_REAL_BINARY:-}" ]]; then
  REAL_GEMINI="$(resolve_path "$ORG_GEMINI_REAL_BINARY")"
  if [[ ! -x "$REAL_GEMINI" ]]; then
    echo "Error: ORG_GEMINI_REAL_BINARY is not executable: $ORG_GEMINI_REAL_BINARY" >&2
    exit 1
  fi
  if [[ "$REAL_GEMINI" == "$SELF_PATH" ]]; then
    echo "Error: ORG_GEMINI_REAL_BINARY points to this wrapper." >&2
    exit 1
  fi
  exec "$REAL_GEMINI" "$@"
fi

# PATH 上から、この wrapper 自身以外の gemini 実体を探して起動します。
while IFS= read -r candidate; do
  candidate="$(resolve_path "$candidate")"
  if [[ "$candidate" != "$SELF_PATH" && -x "$candidate" ]]; then
    exec "$candidate" "$@"
  fi
done < <(type -aP gemini 2>/dev/null)

echo "Error: Could not find the real Gemini CLI binary after this wrapper." >&2
echo "Set ORG_GEMINI_REAL_BINARY to the real gemini executable path, or place this wrapper earlier in PATH than the real binary." >&2
exit 1
