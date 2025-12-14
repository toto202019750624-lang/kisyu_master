# Supabaseデプロイ手順

## 実行するSQLファイル
`c:\cursor_apl\kisyu_master\sql\supabase\00_deploy_all.sql`

## 手順

### 1. Supabaseにサインイン
1. ブラウザで https://supabase.com にアクセス
2. アカウントでサインイン

### 2. SQL Editorを開く
1. プロジェクト一覧から **pmeshocxacyhughagupo** を選択
2. 左サイドバーから「**SQL Editor**」をクリック
3. 「**New query**」ボタンをクリック

### 3. SQLスクリプトを実行
1. `00_deploy_all.sql` ファイルを開く
2. ファイルの内容を**全て選択してコピー**
3. SQL Editorのクエリ入力エリアに**貼り付け**
4. 「**Run**」ボタンをクリックして実行

### 4. 実行結果の確認
実行が成功すると、以下が表示されます：
- メーカー数: 17
- パチンコ機種数: 25機種
- パチスロ機種数: 5機種
- 「機種マスタデータベースのデプロイが完了しました！」メッセージ

### 作成されるもの
- ✅ `maker_master` テーブル（メーカーマスタ）
- ✅ `kisyu_master` テーブル（機種マスタ）
- ✅ `v_kisyu_with_type` ビュー（機種タイプ付きビュー）
- ✅ `update_updated_at_column()` 関数（更新日時自動更新）

## トラブルシューティング

### エラーが出た場合
既にテーブルが存在する場合は、以下を先に実行してください：
```sql
DROP VIEW IF EXISTS v_kisyu_with_type CASCADE;
DROP TABLE IF EXISTS kisyu_master CASCADE;
DROP TABLE IF EXISTS maker_master CASCADE;
```

その後、再度 `00_deploy_all.sql` を実行してください。

## 完了後の確認クエリ
```sql
-- 全メーカーを表示
SELECT * FROM maker_master ORDER BY maker_name;

-- 全機種を表示（タイプ付き）
SELECT * FROM v_kisyu_with_type ORDER BY delivery_date DESC;

-- パチンコ機種のみ
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'P%';

-- パチスロ機種のみ
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'S%';
```
