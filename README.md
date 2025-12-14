# 機種マスタデータベース

パチンコ・パチスロの機種情報を管理するマスタデータベースシステムです。  
[Re.design](https://www.redesign777.tokyo/) サイトの情報を基にした機種マスタを構築します。

> **🚀 週次自動更新機能搭載**  
> GitHub Actionsで毎週日曜日に自動更新されます。詳細は[AUTO_UPDATE_SETUP.md](docs/AUTO_UPDATE_SETUP.md)を参照してください。

## 概要

このシステムは以下の2つのマスタテーブルで構成されています:

1. **メーカーマスタ** (`maker_master`) - メーカー情報と機種ID採番カウンターを管理
2. **機種マスタ** (`kisyu_master`) - パチンコ・パチスロ機種の詳細情報を管理

## データベース構造

### メーカーマスタ (`maker_master`)

| カラム名 | 型 | 説明 |
|---------|-----|------|
| maker_id | VARCHAR(10) | メーカーID（主キー） |
| maker_name | VARCHAR(100) | メーカー名 |
| pachinko_counter | INT | パチンコ機種の現在のカウンター値 |
| pachislot_counter | INT | パチスロ機種の現在のカウンター値 |
| created_at | TIMESTAMP | 作成日時 |
| updated_at | TIMESTAMP | 更新日時 |

### 機種マスタ (`kisyu_master`)

| カラム名 | 型 | 説明 |
|---------|-----|------|
| kisyu_id | VARCHAR(10) | 機種ID（主キー、P/S + 9桁数字） |
| kisyu_name | VARCHAR(200) | 機種名 |
| maker_id | VARCHAR(10) | メーカーID（外部キー） |
| delivery_date | DATE | 納品日 |
| spec | TEXT | スペック情報 |
| created_at | TIMESTAMP | 作成日時 |
| updated_at | TIMESTAMP | 更新日時 |

## 機種ID採番ルール

機種IDは10文字の文字列で構成されます:

- **形式**: `P000100001` または `S001500001`
- **1文字目**: 
  - `P` = パチンコ
  - `S` = パチスロ
- **2-5文字目**: メーカー番号（4桁の数字、メーカー毎にユニーク）
- **6-10文字目**: 機種番号（5桁の数字、メーカー内で順番採番）

### 例
- `P001200001`: 三洋物産（メーカー番号0012）の1番目のパチンコ機種
- `S001400001`: サミー（メーカー番号0014）の1番目のパチスロ機種

### 機種タイプの判定

機種名の先頭文字でもタイプを判別できます:
- パチンコ: `P` または `e` で始まる（例: `P桃剣鬼神`, `eグリッドマン`）
- パチスロ: `S` または `L` で始まる（例: `Sスマスロ化物語`, `LB不二子`）

## セットアップ手順

### 1. データベース準備

```bash
# MySQLにログイン
mysql -u root -p

# データベース作成（必要に応じて）
CREATE DATABASE kisyu_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kisyu_db;
```

### 2. テーブル作成とデータ投入

```bash
# セットアップスクリプトを実行
cd c:\cursor_apl\kisyu_master\sql
mysql -u root -p kisyu_db < setup.sql
```

または、個別に実行する場合:

```bash
# 1. メーカーマスタ作成
mysql -u root -p kisyu_db < maker_master.sql

# 2. 機種マスタ作成
mysql -u root -p kisyu_db < kisyu_master.sql

# 3. サンプルデータ投入
mysql -u root -p kisyu_db < create_sample_data.sql
```

## 使用例

### 全機種の取得

```sql
SELECT * FROM kisyu_master ORDER BY delivery_date DESC;
```

### パチンコ機種のみ取得

```sql
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'P%' ORDER BY delivery_date DESC;
```

### パチスロ機種のみ取得

```sql
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'S%' ORDER BY delivery_date DESC;
```

### メーカー別機種一覧

```sql
SELECT 
  m.maker_name,
  k.kisyu_name,
  k.delivery_date,
  CASE 
    WHEN LEFT(k.kisyu_id, 1) = 'P' THEN 'パチンコ'
    WHEN LEFT(k.kisyu_id, 1) = 'S' THEN 'パチスロ'
  END AS kisyu_type
FROM kisyu_master k
JOIN maker_master m ON k.maker_id = m.maker_id
ORDER BY m.maker_name, k.delivery_date DESC;
```

### 機種タイプ別集計（ビュー使用）

```sql
SELECT 
  kisyu_type,
  COUNT(*) as count
FROM v_kisyu_with_type
GROUP BY kisyu_type;
```

## ディレクトリ構成

```
c:\cursor_apl\kisyu_master\
├── README.md                    # このファイル
└── sql\
    ├── maker_master.sql         # メーカーマスタテーブル定義
    ├── kisyu_master.sql         # 機種マスタテーブル定義
    ├── create_sample_data.sql   # サンプルデータ
    └── setup.sql                # 一括セットアップスクリプト
```

## サンプルデータについて

サンプルデータには、Re.designサイトから取得した2025年12月時点の実際の機種情報が含まれています:

- **メーカー数**: 17社
- **パチンコ機種**: 約25機種
- **パチスロ機種**: 約5機種

### 含まれる主なメーカー

- 三洋物産
- 京楽産業
- サンセイアールアンドディ
- ニューギン
- 大都技研
- サミー
- エレコ
- など

## 新規機種の追加方法

### 1. メーカーが既に存在する場合

```sql
-- カウンターを確認
SELECT maker_id, maker_name, pachinko_counter, pachislot_counter 
FROM maker_master 
WHERE maker_id = 'SANYO';

-- パチンコ機種を追加（例: 三洋物産（メーカー番号0012）の4番目のパチンコ機種）
INSERT INTO kisyu_master (kisyu_id, kisyu_name, maker_id, delivery_date, spec) 
VALUES ('P001200004', '新機種名', 'SANYO', '2025-12-15', 'スペック情報');

-- カウンターを更新
UPDATE maker_master 
SET pachinko_counter = pachinko_counter + 1 
WHERE maker_id = 'SANYO';
```

### 2. 新規メーカーの場合

```sql
-- 新しいメーカー番号を決定（例: 0018）
-- メーカーを追加
INSERT INTO maker_master (maker_id, maker_name) 
VALUES ('NEWMAKER', '新メーカー名');

-- 機種を追加（メーカー番号0018の最初の機種）
INSERT INTO kisyu_master (kisyu_id, kisyu_name, maker_id, delivery_date, spec) 
VALUES ('P001800001', '新機種名', 'NEWMAKER', '2025-12-15', 'スペック情報');

-- カウンターを更新
UPDATE maker_master 
SET pachinko_counter = 1 
WHERE maker_id = 'NEWMAKER';
```

## 注意事項

- 機種IDは必ず10文字（1文字 + 9桁数字）で統一してください
- 同じメーカーでパチンコとパチスロは別々にカウンターを管理します
- 納品日は分かる範囲で設定してください（NULLも許容）
- スペック情報はテキスト形式で自由に記述できます

## ライセンス

このプロジェクトは機種マスタ管理のためのサンプル実装です。
