# org-ai-agent-managed-settings

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

社内で利用する各種コーディングエージェントについて、最低限のセキュリティ設定を強制するManagedファイルを管理します。

- 主に、セキュリティを重視した設定となります。
- 本リポジトリの設定に加えて、必要であれば、各ユーザー独自の設定（`~/.claude/settings.json` 等）を行って下さい。
- 実務上で利用時に支障があり、設定の更新が必要な際は、Issueを立てるか、Pull Request経由でリクエストをしてください。

## 対応するコーディングエージェント / ツール

- Claude Code
- Codex（検証フェーズ）
- Gemini（検証フェーズ）
- cursor (TBD)
- copilot (TBD)

### 対応 OS

- macOS
- Linux

> 現時点では、Windows は未対応です。

## インストール

### 方法 1: リモート実行（推奨） ※Publicリポジトリ化の後に動作可能

```bash
curl -sL https://raw.githubusercontent.com/COLSIS/org-ai-agent-managed-settings/main/bin/install-remote.sh | sudo bash
```

### 方法 2: clone してから実行

```bash
git clone https://github.com/COLSIS/org-ai-agent-managed-settings.git
cd org-ai-agent-managed-settings
sudo ./bin/install.sh
```

### スクリプトの動作

- 各 Managed 設定ファイルを所定のパスにコピー
- 配置先ディレクトリが存在しない場合は自動作成
- 既存ファイルがある場合、内容が異なればバックアップ（`.bak.<timestamp>`）を作成してから上書き
- 内容が同一であればスキップ

## 利用シチュエーション

### 開発用PCにインストール

社内メンバーは、開発要PCにManaged設定をインストールして下さい。

- すでにCloud Managed設定がされているエージェントについては、そちらの設定が優先されます。（本リポジトリと同様の設定）

### DevContainerにインストール

DevContainer等のコンテナ環境は別OS扱いとなり、コンテナ内で実行するエージェントにはhost OS側の設定が引き継がれません。
そのため、`postCreateCommand` 等でコンテナ環境にManaged設定をインストールして下さい。

コンテナ環境はhost OSと一定の隔離がされています。そのため、セキュリティ担保や影響が把握できている場合に限り、コンテナ環境のManaged設定ファイルを編集し、権限を緩めてエージェントを自走させる等を許可します。

### 参考：Managed設定配布表

| 配布方法 | 社内PC適用 | 社外PC適用 | DevContainer（社内PC）適用 | DevContainer（社外PC）適用 | 備考 |
|---|---|---|---|---|---|
| Cloud Managed配布 | ✅️ | - | ✅️ | - | 社外メンバーを社内AIサブスクリプション契約に含めることは難しい |
| MDM配布 | ✅️ | - | ⚠️（host OSファイルを連携） | - | 社外メンバーPCにMDMツールをインストールすることは難しい |
| インストーラー配布（本リポジトリ） | ✅️ | ⚠️（要確認）  | ✅️ | ✅️ | 社外メンバーPC適用は要確認。独自の社外ルールがあり協業の必要がある場合は、コンテナ開発を推奨。 |
