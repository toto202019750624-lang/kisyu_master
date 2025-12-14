# 週次自動更新システム セットアップガイド

## 前提条件

- GitHubアカウント
- Supabaseプロジェクト
- Node.js 20以上

## セットアップ手順

### 1. リポジトリの準備

```bash
cd c:\cursor_apl\kisyu_master

# Gitリポジトリ初期化（まだの場合）
git init

# ファイルをステージング
git add .

# 初回コミット
git commit -m "feat: 週次自動更新システムを追加"

# GitHubリポジトリに接続（リポジトリURLを置き換え）
git remote add origin https://github.com/YOUR_USERNAME/kisyu-master.git
git branch -M main
git push -u origin main
```

### 2. Supabase認証情報の取得

#### Service Keyの取得
1. Supabaseダッシュボードにアクセス: https://supabase.com/dashboard
2. プロジェクト `pmeshocxacyhughagupo` を選択
3. 左サイドバーから「Settings」→「API」をクリック
4. 「Project API keys」セクションで以下をコピー:
   - `URL`: `https://pmeshocxacyhughagupo.supabase.co`
   - `service_role key`: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` (長いキー)

> [!WARNING]
> `service_role key`は非常に強力な権限を持つため、**絶対に公開しないでください**

### 3. GitHub Secretsの設定

1. GitHubリポジトリページを開く
2. 「Settings」タブをクリック
3. 左サイドバーから「Secrets and variables」→「Actions」を選択
4. 「New repository secret」をクリック
5. 以下の2つのSecretを追加:

**Secret 1:**
- Name: `SUPABASE_URL`
- Value: `https://pmeshocxacyhughagupo.supabase.co`

**Secret 2:**
- Name: `SUPABASE_SERVICE_KEY`
- Value: (上記で取得したservice_role keyを貼り付け)

### 4. ローカルテスト（オプション）

GitHub Actionsで実行する前に、ローカルでテストすることを推奨します。

```bash
# .envファイルを作成
cp .env.example .env

# .envファイルを編集してSupabase認証情報を設定
notepad .env
```

`.env`の内容:
```
SUPABASE_URL=https://pmeshocxacyhughagupo.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
SUPABASE_SERVICE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

```bash
# 依存関係インストール
npm install

# Playwrightブラウザインストール
npx playwright install chromium

# スクレイピングテスト
npm run scrape

# Supabase同期テスト
npm run sync

# または一括実行
npm run update
```

### 5. GitHub Actionsで手動実行

1. GitHubリポジトリページを開く
2. 「Actions」タブをクリック
3. 左サイドバーから「Weekly Machine Master Update」を選択
4. 「Run workflow」ボタンをクリック
5. 「Run workflow」を確認

実行ログで結果を確認してください。

### 6. 週次自動実行の確認

ワークフローは毎週日曜日 2:00 JST に自動実行されます。

確認方法:
1. 「Actions」タブで実行履歴を確認
2. Supabaseダッシュボードでデータが更新されているか確認

## トラブルシューティング

### エラー: `SUPABASE_URL is not defined`
- GitHub Secretsが正しく設定されているか確認
- Secret名が`SUPABASE_URL`と完全一致しているか確認

### スクレイピングで0件取得される
- Re.designサイトのHTML構造が変更された可能性
- `scripts/scraper.ts`のセレクタを更新する必要があります

### 既存データが重複登録される
- `scripts/supabase-sync.ts`の重複チェックロジックを確認
- Supabaseで手動で重複データを削除

## メンテナンス

### セレクタの更新
Re.designサイトのHTML構造が変更された場合:

1. `scripts/scraper.ts`を開く
2. セレクタ（`.machine-item`など）を最新のHTML構造に合わせて修正
3. コミット＆プッシュ

### スケジュールの変更
実行頻度を変更する場合:

1. `.github/workflows/weekly-update.yml`を開く
2. `cron`式を編集（例: 毎日実行は`'0 17 * * *'`）
3. コミット＆プッシュ

## セキュリティ

- `.env`ファイルは`.gitignore`に含まれており、Gitにコミットされません
- Supabase Service Keyは必ずGitHub Secretsで管理してください
- ローカルの`.env`ファイルは絶対に公開しないでください
