# Supabaseデプロイ手順

このディレクトリにはSupabase（PostgreSQL）用のSQLスクリプトが含まれています。

## ファイル一覧

1. `01_maker_master.sql` - メーカーマスタテーブル作成
2. `02_kisyu_master.sql` - 機種マスタテーブル作成  
3. `03_sample_data.sql` - サンプルデータ投入

## Supabaseへのデプロイ手順

### 方法1: Supabase SQL Editorを使用（推奨）

1. **Supabaseにログイン**
   - https://supabase.com にアクセス
   - プロジェクトを選択

2. **SQL Editorを開く**
   - 左サイドバーから「SQL Editor」を選択
   - 「New query」をクリック

3. **SQLスクリプトを順番に実行**
   
   **ステップ1:** `01_maker_master.sql` の内容をコピー＆ペーストして実行
   - メーカーマスタテーブルと更新トリガーが作成されます
   
   **ステップ2:** `02_kisyu_master.sql` の内容をコピー＆ペーストして実行
   - 機種マスタテーブルとビューが作成されます
   
   **ステップ3:** `03_sample_data.sql` の内容をコピー＆ペーストして実行
   - サンプルデータが投入されます

4. **確認**
   - 左サイドバーの「Table Editor」でテーブルが作成されたことを確認
   - `maker_master` と `kisyu_master` テーブルが表示されるはずです

### 方法2: Supabase CLIを使用

```bash
# Supabase CLIがインストールされている場合
cd c:\cursor_apl\kisyu_master\sql\supabase

# ログイン
supabase login

# プロジェクトにリンク
supabase link --project-ref your-project-ref

# マイグレーション実行
supabase db push
```

## 確認用クエリ

テーブル作成後、以下のクエリで確認できます:

```sql
-- メーカー一覧
SELECT * FROM maker_master ORDER BY maker_name;

-- 機種一覧（パチンコ）
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'P%' ORDER BY delivery_date DESC;

-- 機種一覧（パチスロ）
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'S%' ORDER BY delivery_date DESC;

-- 機種タイプ別集計
SELECT kisyu_type, COUNT(*) as count 
FROM v_kisyu_with_type 
GROUP BY kisyu_type;
```

## Row Level Security (RLS) 設定

Supabaseではセキュリティのため、RLSポリシーの設定を推奨します:

```sql
-- メーカーマスタのRLS有効化
ALTER TABLE maker_master ENABLE ROW LEVEL SECURITY;

-- 機種マスタのRLS有効化
ALTER TABLE kisyu_master ENABLE ROW LEVEL SECURITY;

-- 全員が読み取り可能にする（例）
CREATE POLICY "Enable read access for all users" ON maker_master
  FOR SELECT USING (true);

CREATE POLICY "Enable read access for all users" ON kisyu_master
  FOR SELECT USING (true);
```

## トラブルシューティング

### エラー: relation "maker_master" already exists
- テーブルが既に存在する場合は、先に削除してから実行してください:
  ```sql
  DROP TABLE IF EXISTS kisyu_master CASCADE;
  DROP TABLE IF EXISTS maker_master CASCADE;
  ```

### エラー: function update_updated_at_column already exists
- 関数が既に存在する場合は問題ありません。`CREATE OR REPLACE FUNCTION` を使用しているため、上書きされます。

## PostgreSQL vs MySQL の主な違い

このSupabase版では以下の変更を加えています:

- `TIMESTAMP` → `TIMESTAMPTZ` (タイムゾーン対応)
- `ON UPDATE CURRENT_TIMESTAMP` → トリガー関数で実装
- `COMMENT` 構文をPostgreSQL形式に変更
- `ON CONFLICT DO NOTHING` で重複エラーを回避
