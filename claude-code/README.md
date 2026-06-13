# Claude Code Managed Settings

社内配布用 Claude Code の `managed-settings.json` の内容と意図を説明します。

- 配置先: `/Library/Application Support/ClaudeCode/managed-settings.json`（macOS）
- 本ファイル（managed 設定）の値は、ユーザー設定（`~/.claude/settings.json` 等）から上書きできません。
  - 配列形式の設定は、上書きはできませんが、追加は可能です。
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
| `filesystem.allowRead` | `[".", "git関連"]` | 作業ディレクトリ配下は読み取り許可。git関連の指定 |
| `filesystem.allowWrite` | `["."]` | 作業ディレクトリ配下は書き込み許可 |

#### `filesystem.allowRead` のgit関連の読み取り設定

| 読み取り許可ファイル | 説明 |
|---|---|
| `~/.gitconfig` | 従来のグローバルconfigファイル |
| `~/.gitignore_global` | 従来のグローバルignoreとして慣習的に使われるファイル |
| `~/.config/git/` | XDG Base Directory 準拠の設定ディレクトリ。`ignore` / `attributes` は Git v1.7.12（2012）から、`config` ファイルは v2.4.3（2015）からサポート |

### `enableAllProjectMcpServers: false`

プロジェクトリポジトリの `.mcp.json` に定義された MCP サーバを**自動承認しない**設定です。デフォルト値と同じですが、ユーザーが `true` に変更することを禁止する目的で managed 側に明示しています。

## 評価順序

Claude Code の permission ルールは `deny → ask → allow` の順で評価され、最初にマッチしたルールが採用されます。`deny` は他のレベル（ユーザー／プロジェクト）の `allow` で上書きされません。

## ユーザー設定（`settings.json`）カスタマイズTips

`sandbox.filesystem.denyRead: ["~/"]` が設定されているため、ホームディレクトリ内の各種ユーザー設定ファイル（`.xxxx` ファイルなど）が読み込まれません。読み取りが必要な場合は、影響範囲を考慮した上で `allowRead` に個別で許可してください。

### Symlink

Symlinkファイルでは、そのファイルと実体ファイルの両方を `allowRead` に指定する必要があります。
例えば、dotfilesでホームディレクトリ内の設定ファイル位置を変更している場合は、両方を許可する必要があります。

```json
// ~/.claude/settings.json
"sandbox": {
  "filesystem": {
    "allowRead": [
      // Managed設定では、デフォルトでgit操作関連ファイルは読み取り許可設定がされています。
      // しかし、dotfiles設定等で "~/.gitconfig" 等がSymlinkされている場合は、その実体ファイルも指定する必要があります。
      "~/dotfiles/.gitconfig"
    ],
  }
}
```
