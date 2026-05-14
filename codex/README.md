# Codex CLI Managed Settings

社内配布用 Codex CLI の managed 設定の内容と意図を説明します。

- 配置先（macOS / Linux）:
  - `/etc/codex/requirements.toml`
  - `/etc/codex/managed_config.toml`
- managed 設定の値は、ユーザー設定（`~/.codex/config.toml` 等）、profile、CLI 引数（`--config` 等）のいずれからも上書きされません。
- 公式リファレンス:
  - <https://developers.openai.com/codex/enterprise/managed-configuration>
  - <https://developers.openai.com/codex/config-reference>

## ファイル構成

| ファイル | 役割 |
|---|---|
| `requirements.toml` | 許可範囲の制約（ポリシー・パーミッション・コマンドルール・機能フラグ）。ユーザー設定がこの制約に違反する値を指定した場合、Codex は互換値に fallback してユーザーに通知する |
| `managed_config.toml` | デフォルト値の強制。ユーザーが未設定の項目に適用される既定値を管理側で固定する |

## requirements.toml

設定値の詳細は [requirements.toml](requirements.toml) のインラインコメントを参照してください。

### 強制している主な制約

| 項目 | 内容 |
|---|---|
| `allowed_approval_policies` | `untrusted` / `on-request` のみ許可（`never` を除外して承認スキップを禁止） |
| `allowed_sandbox_modes` | `read-only` / `workspace-write` のみ許可（`danger-full-access` を除外） |
| `allowed_web_search_modes` | `cached` のみ許可（外部送信抑制） |
| `[permissions.filesystem].deny_read` | `.env*` / `credentials*` / `*.pem` / `*.key` / `*secret*` / `~/.ssh` / `~/.aws` / `~/.config/gcloud` / `~/.azure` 系の読み取り禁止 |
| `[rules].prefix_rules` | 危険コマンドの `forbidden` / `prompt` ルール |
| `[features]` | `computer_use` / `browser_use` / `in_app_browser` / `unified_exec` を `false` 固定 |

### コマンドルール（`[rules].prefix_rules`）

#### `forbidden`（完全ブロック）

| カテゴリ | 対象 |
|---|---|
| 破壊的なシェル操作 | `sudo`, `rm -rf` / `-fr` / `-r`, `dd`, `mkfs` |
| 任意コード実行 | `eval` |
| ネットワーク接続 | `nc`, `telnet` |
| Git 事故防止 | `git push --force` / `-f`, `git reset --hard`, `git commit --no-verify` / `-n` |

#### `prompt`（都度確認）

| カテゴリ | 対象 |
|---|---|
| 権限変更 | `chmod`, `chown` |
| ネットワーク取得 | `curl`, `wget` |
| パッケージ公開 | `npm publish`, `twine upload` |
| クラウド／IaC 操作 | `aws`, `gcloud`, `kubectl delete`, `helm uninstall`, `terraform destroy` |

## managed_config.toml

| キー | 値 | 効果 |
|---|---|---|
| `approval_policy` | `on-request` | コマンド実行前に都度承認を要求（デフォルト値として強制） |
| `sandbox_mode` | `workspace-write` | ワークスペース内への書き込みのみ許可 |
| `web_search` | `cached` | キャッシュ済み検索結果のみ使用 |
| `sandbox_workspace_write.network_access` | `false` | workspace-write モードでもネットワークアクセスを遮断 |
| `otel.log_user_prompt` | `false` | OpenTelemetry テレメトリにユーザープロンプトを送信しない |

## 評価順序と上書きについて

- managed requirements は最も強い制約レベルで、ユーザー設定から上書きされません。
- `forbidden` は確認なくブロック、`prompt` は実行前に承認を要求します。
- managed_config はユーザーが未設定の項目に対するデフォルト値を強制します。ユーザーが requirements の許可範囲内で明示的に値を設定した場合は、そちらが優先されます。
