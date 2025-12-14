-- 機種マスタデータベース セットアップスクリプト
-- このスクリプトを実行すると、テーブル作成とサンプルデータ投入が完了します

-- データベース作成（必要に応じて）
-- CREATE DATABASE IF NOT EXISTS kisyu_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE kisyu_db;

-- 既存のテーブルを削除（再セットアップ時）
DROP TABLE IF EXISTS kisyu_master;
DROP TABLE IF EXISTS maker_master;
DROP VIEW IF EXISTS v_kisyu_with_type;

-- 1. メーカーマスタテーブル作成
SOURCE maker_master.sql;

-- 2. 機種マスタテーブル作成
SOURCE kisyu_master.sql;

-- 3. サンプルデータ投入
SOURCE create_sample_data.sql;

-- 確認用クエリ
SELECT '=== メーカーマスタ ===' AS '';
SELECT * FROM maker_master;

SELECT '=== 機種マスタ（パチンコ） ===' AS '';
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'P%' ORDER BY delivery_date DESC LIMIT 10;

SELECT '=== 機種マスタ（パチスロ） ===' AS '';
SELECT * FROM kisyu_master WHERE kisyu_id LIKE 'S%' ORDER BY delivery_date DESC LIMIT 10;

SELECT '=== 機種タイプ別集計 ===' AS '';
SELECT 
  kisyu_type,
  COUNT(*) as count
FROM v_kisyu_with_type
GROUP BY kisyu_type;
