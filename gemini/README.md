# Gemini CLI Managed Settings

社内配布用 Gemini CLI の `settings.json`（system-level settings）の内容と意図を説明します。

- 配置先（macOS）: `/Library/Application Support/GeminiCli/settings.json`
- 配置先（Linux）: `/etc/gemini-cli/settings.json`
- wrapper script 配置先: `/usr/local/bin/gemini`
- system-level settings は、ユーザー設定（`~/.gemini/settings.json`）やプロジェクト設定（`.gemini/settings.json`）より優先されます。
- 環境変数やコマンドライン引数は system-level settings より高い優先度を持つため、wrapper script で `GEMINI_CLI_SYSTEM_SETTINGS_PATH` を管理対象パスに固定します。
- 公式リファレンス:
  - <https://www.geminicli.com/docs/cli/enterprise>
  - <https://www.geminicli.com/docs/reference/configuration>

## wrapper script

[gemini-wrapper.sh](gemini-wrapper.sh) は、会社管理の system settings path を環境変数で指定したうえで、本物の Gemini CLI を起動するための薄い wrapper です。

インストーラはこの wrapper を `/usr/local/bin/gemini` に配置します。既に同パスに非管理の `gemini` が存在する場合は、パッケージマネージャで導入された実体を壊さないよう上書きせずスキップします。

wrapper の動作:

1. OS に応じて `GEMINI_CLI_SYSTEM_SETTINGS_PATH` を設定
2. `PATH` 上から wrapper 自身以外の `gemini` 実体を探索
3. 見つかった実体に `exec` で処理を引き渡し

本物の Gemini CLI が `PATH` 上に見つからない環境では、`ORG_GEMINI_REAL_BINARY` に実体パスを指定できます。

```bash
ORG_GEMINI_REAL_BINARY=/opt/homebrew/bin/gemini /usr/local/bin/gemini
```

> 注意: `/usr/local/bin` が本物の `gemini` より前に `PATH` 上で解決される必要があります。MDM や shell profile 配布で PATH を管理してください。

## 設定構成

### `security` — セキュリティ設定

| キー | 値 | 効果 |
|---|---|---|
| `disableYoloMode` | `true` | YOLO モード（全ツール自動承認）を禁止 |
| `disableAlwaysAllow` | `true` | 「常に許可」による永続的なツール承認を禁止 |
| `toolSandboxing` | `true` | ツール実行のサンドボックスを有効化 |
| `blockGitExtensions` | `true` | Git 経由の拡張機能インストールをブロック |
| `folderTrust.enabled` | `true` | フォルダ信頼メカニズムを有効化 |
| `environmentVariableRedaction` | 有効 + ブロックリスト | 機密性の高い環境変数（クラウド認証キー、APIキー等）をモデルから秘匿 |

### `tools` — ツール実行制御

#### `sandbox` / `sandboxNetworkAccess`

Docker コンテナ内でのサンドボックス実行を強制し、ネットワークアクセスを遮断します。

#### `exclude`（完全ブロック）

| カテゴリ | 対象 |
|---|---|
| 破壊的なシェル操作 | `rm -rf`, `rm -fr`, `sudo`, `dd`, `mkfs` |
| 任意コード実行 | `eval` |
| ネットワーク接続 | `nc`, `telnet` |
| Git 事故防止 | `git push --force` / `-f`, `git reset --hard`, `git commit --no-verify` / `-n` |

#### `confirmationRequired`（都度確認）

| カテゴリ | 対象 |
|---|---|
| 権限変更 | `chmod`, `chown` |
| ネットワーク取得 | `curl`, `wget` |
| パッケージ公開 | `npm publish`, `twine upload` |
| クラウド／IaC 操作 | `aws`, `gcloud`, `terraform destroy`, `kubectl delete`, `helm uninstall` |

### `admin` — 管理者制御

| キー | 値 | 効果 |
|---|---|---|
| `secureModeEnabled` | `true` | セキュアモードを有効化（YOLO モード・Always Allow を強制的に無効化） |
| `extensions.enabled` | `false` | 拡張機能のインストール・使用を禁止 |
| `mcp.enabled` | `false` | MCP サーバの使用を禁止 |
| `skills.enabled` | `false` | Agent Skills を無効化 |

### `telemetry` — テレメトリ

| キー | 値 | 効果 |
|---|---|---|
| `logPrompts` | `false` | テレメトリにユーザープロンプトを送信しない |

## 設定階層（優先度順）

1. Default values（最低）
2. System defaults（`/etc/gemini-cli/system-defaults.json`）
3. User settings（`~/.gemini/settings.json`）
4. Project settings（`.gemini/settings.json`）
5. **System settings**（本ファイルの配置先）
6. 環境変数
7. コマンドライン引数

本ファイルは「System settings」として配置するため、ユーザー設定・プロジェクト設定より優先されます。環境変数による system settings path の差し替えを抑止するため、通常利用では wrapper script 経由で Gemini CLI を起動してください。
