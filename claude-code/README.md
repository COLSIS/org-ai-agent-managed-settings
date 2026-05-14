# Claude Code Managed Settings

社内配布用 Claude Code の `managed-settings.json` の内容と意図を説明します。

- 配置先: `/Library/Application Support/ClaudeCode/managed-settings.json`（macOS）
- 本ファイル（managed 設定）の値は、ユーザー設定（`~/.claude/settings.json` 等）から上書きできません。
- 公式リファレンス: <https://code.claude.com/docs/ja/settings>

## 設定構成

### `permissions.disableBypassPermissionsMode: "disable"`

`--dangerously-skip-permissions` フラグおよび `bypassPermissions` モードを禁止します。これにより、本ファイルで定義した `deny` / `ask` ルールを常時有効化します。

### `permissions.deny`

マッチした操作を**完全にブロック**します。確認プロンプトは表示されず、ユーザー側設定で上書きもできません。

| カテゴリ | 対象 |
|---|---|
| 秘匿ファイルの読み書き（Read/Edit） | `.env*`, `credentials*`, `*.pem`, `*.key`, `*secret*`, `~/.ssh/**`, `~/.aws/**`, `~/.config/gcloud/**`, `~/.azure/**` |
| 秘匿ファイルの `cat` 経由読み出し | `cat .env*`, `cat credentials*`, `cat *.pem`, `cat *.key`, `cat *secret*`, `cat ~/.ssh/*`, `cat ~/.aws/*`, `cat ~/.config/gcloud/*`, `cat ~/.azure/*` |
| 破壊的なシェル操作 | `rm -rf *`, `rm -rf /`, `sudo *`, `dd *`, `mkfs*` |
| 任意コード実行 | `eval *` |
| ネットワーク接続／リモート実行 | `nc *`, `telnet *`, `curl`/`wget` からの ` \| bash` / ` \| sh` |
| Git 事故防止 | `git push --force*`, `git push -f*`, `git reset --hard*` |

### `permissions.ask`

マッチした操作の実行前に**確認プロンプトを表示**します。業務上必要となる場面はあるが、誤操作時の影響が大きいコマンドが対象です。

| カテゴリ | 対象 |
|---|---|
| 権限変更 | `chmod *`, `chown *` |
| ネットワーク取得 | `curl *`, `wget *` |
| Git フック迂回 | `git commit --no-verify` |
| パッケージ公開 | `npm publish`, `twine upload`, `pip * upload*` |
| クラウド／IaC 削除 | `aws * delete*`, `terraform destroy*`, `gcloud * delete*`, `kubectl delete*`, `helm uninstall*` |

### `sandbox`

Claude Code のサンドボックスを有効化し、エージェントによる任意操作の影響範囲を制限します。

| キー | 値 | 効果 |
|---|---|---|
| `enabled` | `true` | サンドボックスを有効化 |
| `allowUnsandboxedCommands` | `false` | サンドボックス外でのコマンド実行を不許可 |
| `enableWeakerNestedSandbox` | `false` | 弱いネストサンドボックスを許可しない |
| `filesystem.denyRead` | `["~/"]` | ホーム配下の読み取りを既定で禁止 |
| `filesystem.allowRead` | `["."]` | 作業ディレクトリ配下は読み取り許可 |

### `enableAllProjectMcpServers: false`

プロジェクトリポジトリの `.mcp.json` に定義された MCP サーバを**自動承認しない**設定です。デフォルト値と同じですが、ユーザーが `true` に変更することを禁止する目的で managed 側に明示しています。

## 評価順序

Claude Code の permission ルールは `deny → ask → allow` の順で評価され、最初にマッチしたルールが採用されます。`deny` は他のレベル（ユーザー／プロジェクト）の `allow` で上書きされません。
