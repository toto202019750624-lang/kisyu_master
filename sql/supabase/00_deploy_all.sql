-- ========================================
-- 機種マスタデータベース - Supabase デプロイ用統合スクリプト
-- ========================================
-- このファイルをSupabase SQL Editorで実行してください
-- 実行順序: 1.メーカーマスタ → 2.機種マスタ → 3.サンプルデータ
-- ========================================

-- ========================================
-- 1. メーカーマスタテーブル作成
-- ========================================

-- Supabase用 メーカーマスタテーブル (PostgreSQL)
-- メーカー情報と機種ID採番カウンターを管理

CREATE TABLE IF NOT EXISTS maker_master (
  maker_id VARCHAR(10) PRIMARY KEY,
  maker_name VARCHAR(100) NOT NULL,
  pachinko_counter INT DEFAULT 0,
  pachislot_counter INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_maker_name ON maker_master(maker_name);

-- コメント（PostgreSQL形式）
COMMENT ON TABLE maker_master IS 'メーカーマスタ';
COMMENT ON COLUMN maker_master.maker_id IS 'メーカーID';
COMMENT ON COLUMN maker_master.maker_name IS 'メーカー名';
COMMENT ON COLUMN maker_master.pachinko_counter IS 'パチンコ機種の現在のカウンター値';
COMMENT ON COLUMN maker_master.pachislot_counter IS 'パチスロ機種の現在のカウンター値';
COMMENT ON COLUMN maker_master.created_at IS '作成日時';
COMMENT ON COLUMN maker_master.updated_at IS '更新日時';

-- 更新日時の自動更新用トリガー関数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- トリガー設定
DROP TRIGGER IF EXISTS update_maker_master_updated_at ON maker_master;
CREATE TRIGGER update_maker_master_updated_at
  BEFORE UPDATE ON maker_master
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ========================================
-- 2. 機種マスタテーブル作成
-- ========================================

-- Supabase用 機種マスタテーブル (PostgreSQL)
-- パチンコ・パチスロ機種の詳細情報を管理

CREATE TABLE IF NOT EXISTS kisyu_master (
  kisyu_id VARCHAR(10) PRIMARY KEY,
  kisyu_name VARCHAR(200) NOT NULL,
  maker_id VARCHAR(10) NOT NULL,
  delivery_date DATE,
  spec TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT fk_maker FOREIGN KEY (maker_id) REFERENCES maker_master(maker_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);

-- インデックス
CREATE INDEX IF NOT EXISTS idx_kisyu_name ON kisyu_master(kisyu_name);
CREATE INDEX IF NOT EXISTS idx_maker_id ON kisyu_master(maker_id);
CREATE INDEX IF NOT EXISTS idx_delivery_date ON kisyu_master(delivery_date);

-- コメント（PostgreSQL形式）
COMMENT ON TABLE kisyu_master IS '機種マスタ';
COMMENT ON COLUMN kisyu_master.kisyu_id IS '機種ID (P/S + メーカー4桁 + 機種5桁)';
COMMENT ON COLUMN kisyu_master.kisyu_name IS '機種名';
COMMENT ON COLUMN kisyu_master.maker_id IS 'メーカーID';
COMMENT ON COLUMN kisyu_master.delivery_date IS '納品日';
COMMENT ON COLUMN kisyu_master.spec IS 'スペック情報';
COMMENT ON COLUMN kisyu_master.created_at IS '作成日時';
COMMENT ON COLUMN kisyu_master.updated_at IS '更新日時';

-- 更新日時の自動更新用トリガー
DROP TRIGGER IF EXISTS update_kisyu_master_updated_at ON kisyu_master;
CREATE TRIGGER update_kisyu_master_updated_at
  BEFORE UPDATE ON kisyu_master
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- 機種タイプを判定するビュー（P=パチンコ、S=パチスロ）
CREATE OR REPLACE VIEW v_kisyu_with_type AS
SELECT 
  kisyu_id,
  kisyu_name,
  maker_id,
  delivery_date,
  spec,
  CASE 
    WHEN LEFT(kisyu_id, 1) = 'P' THEN 'パチンコ'
    WHEN LEFT(kisyu_id, 1) = 'S' THEN 'パチスロ'
    ELSE '不明'
  END AS kisyu_type,
  created_at,
  updated_at
FROM kisyu_master;

-- ========================================
-- 3. サンプルデータ投入
-- ========================================

-- Supabase用 サンプルデータ作成スクリプト (PostgreSQL)
-- Re.designサイトから取得した実際の機種情報を基にしたサンプルデータ

-- メーカーマスタデータ
INSERT INTO maker_master (maker_id, maker_name, pachinko_counter, pachislot_counter) VALUES
('SANYO', '三洋物産', 3, 0),
('KYORAKU', '京楽産業.', 2, 0),
('SANSEI', 'サンセイアールアンドディ', 1, 0),
('NEWGIN', 'ニューギン', 2, 0),
('DAIICHI', '大都技研', 2, 0),
('SOPHIA', 'ソフィア', 1, 0),
('SHICHISHO', '七匠', 1, 0),
('FUJISHOJI', '藤商事', 2, 0),
('MESSY', 'メーシー', 1, 0),
('ELECO', 'エレコ', 0, 1),
('JB', 'ジェイビー', 1, 0),
('TAKEUYA', '竹屋', 1, 0),
('GINZA', '銀座', 1, 0),
('AMTEX', 'アムテックス', 0, 1),
('TAIYO', 'タイヨーエレック', 0, 1),
('HEIWA', '平和', 2, 0),
('SAMMY', 'サミー', 1, 2)
ON CONFLICT (maker_id) DO NOTHING;

-- 機種マスタデータ（パチンコ）
-- メーカー番号: SOPHIA=0001, SHICHISHO=0002, FUJISHOJI=0003, KYORAKU=0004, SANSEI=0005
--              NEWGIN=0006, DAIICHI=0007, MESSY=0008, JB=0009, TAKEUYA=0010
--              GINZA=0011, SANYO=0012, HEIWA=0013, SAMMY=0014
INSERT INTO kisyu_master (kisyu_id, kisyu_name, maker_id, delivery_date, spec) VALUES
-- ソフィア (メーカー番号: 0001)
('P000100001', 'P桃剣鬼神 AD', 'SOPHIA', '2025-12-13', 'タイプ: AD'),

-- 七匠 (メーカー番号: 0002)
('P000200001', 'eグリッドマン 159ver. 【デカへそ】', 'SHICHISHO', '2025-12-13', 'タイプ: デカへそ, 159ver'),

-- 藤商事 (メーカー番号: 0003)
('P000300001', 'P防振り極振り129ver FVZ 【ハイデジ】【LT】', 'FUJISHOJI', '2025-12-04', 'タイプ: ハイデジ、LT, 129ver'),
('P000300002', 'eいせれべ FSZ', 'FUJISHOJI', '2025-12-12', 'タイプ: FSZ'),

-- 京楽産業 (メーカー番号: 0004)
('P000400001', 'e乃木坂46Ⅱ_SweetVer. KA1 【ハイデジ】', 'KYORAKU', '2025-12-10', 'タイプ: ハイデジ, KA1'),
('P000400002', 'e魔法少女まどか☆マギカ3 LPM1 【LT】', 'KYORAKU', '2025-12-09', 'タイプ: LT, LPM1'),

-- サンセイアールアンドディ (メーカー番号: 0005)
('P000500001', 'e牙狼トリプルバースト RF 【LT】【デカへそ】', 'SANSEI', '2025-12-08', 'タイプ: LT、デカへそ, RF'),

-- ニューギン (メーカー番号: 0006)
('P000600001', 'eワンパンマン2～正義執行 LM10 【LT】', 'NEWGIN', '2025-12-02', 'タイプ: LT, LM10'),
('P000600002', 'eようこそ実力主義の教室へ MA 【LT】【デカへそ】', 'NEWGIN', '2025-10-14', 'タイプ: LT、デカへそ, MA'),

-- 大都技研 (メーカー番号: 0007)
('P000700001', 'P/ Re:ゼロから始める異世界生活season2 /A10 【LT】', 'DAIICHI', '2025-12-08', 'タイプ: LT, A10'),
('P000700002', 'P/ Re:ゼロから始める異世界生活season2 /M04', 'DAIICHI', '2025-12-08', 'タイプ: M04'),

-- メーシー (メーカー番号: 0008)
('P000800001', 'Pえとたま2 SE 【LT】', 'MESSY', '2025-12-08', 'タイプ: LT, SE'),

-- ジェイビー (メーカー番号: 0009)
('P000900001', 'eフィーバーダンベル何キロ持てる？2 F 【LT】', 'JB', '2025-12-04', 'タイプ: LT, F'),

-- 竹屋 (メーカー番号: 0010)
('P001000001', 'PキングモンスターRUSH AK', 'TAKEUYA', '2025-12-06', 'タイプ: AK'),

-- 銀座 (メーカー番号: 0011)
('P001100001', 'e甲鉄城のカバネリ2 GFEA', 'GINZA', '2025-12-05', 'タイプ: GFEA'),

-- 三洋物産 (メーカー番号: 0012)
('P001200001', 'e北斗の拳11暴凶星 SHEF 【LT】', 'SANYO', '2025-09-18', 'タイプ: LT, SHEF'),
('P001200002', 'e新世紀エヴァンゲリオン17 はじまりの記憶 R', 'SANYO', '2025-09-17', 'タイプ: R'),
('P001200003', 'eアクダマドライブ', 'SANYO', '2025-12-10', 'タイプ: 通常'),

-- 平和 (メーカー番号: 0013)
('P001300001', 'PA海物語極ジャパン HBD', 'HEIWA', '2025-09-03', 'タイプ: HBD'),
('P001300002', 'eアズールレーン THE ANIMATION2 K6 【LT】', 'HEIWA', '2025-09-17', 'タイプ: LT, K6')
ON CONFLICT (kisyu_id) DO NOTHING;

-- 機種マスタデータ（パチスロ）
-- メーカー番号: ELECO=0015, AMTEX=0016, TAIYO=0017, SAMMY=0014
INSERT INTO kisyu_master (kisyu_id, kisyu_name, maker_id, delivery_date, spec) VALUES
-- エレコ (メーカー番号: 0015)
('S001500001', 'LB/ スマスロサンダーV /VA', 'ELECO', '2025-12-08', 'タイプ: スマスロ, VA'),

-- アムテックス (メーカー番号: 0016)
('S001600001', 'LB不二子 M2', 'AMTEX', '2025-10-01', 'タイプ: M2'),

-- タイヨーエレック (メーカー番号: 0017)
('S001700001', 'L甲鉄城のカバネリ 海門決戦 XX', 'TAIYO', '2025-12-04', 'タイプ: XX'),

-- サミー (メーカー番号: 0014)
('S001400001', 'Lスマスロ化物語 KH', 'SAMMY', '2025-09-19', 'タイプ: スマスロ, KH'),
('S001400002', 'Lスマスロ北斗の拳 転生の章2 MW', 'SAMMY', '2025-10-10', 'タイプ: スマスロ, MW')
ON CONFLICT (kisyu_id) DO NOTHING;

-- ========================================
-- デプロイ完了確認用クエリ
-- ========================================

-- メーカー数確認
SELECT 'メーカー数:' AS info, COUNT(*) AS count FROM maker_master;

-- 機種数確認（タイプ別）
SELECT 
  CASE 
    WHEN LEFT(kisyu_id, 1) = 'P' THEN 'パチンコ'
    WHEN LEFT(kisyu_id, 1) = 'S' THEN 'パチスロ'
  END AS kisyu_type,
  COUNT(*) AS count
FROM kisyu_master
GROUP BY LEFT(kisyu_id, 1);

-- デプロイ完了メッセージ
SELECT '機種マスタデータベースのデプロイが完了しました！' AS message;
