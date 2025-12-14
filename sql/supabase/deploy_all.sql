-- ============================================
-- Supabase一括デプロイSQL
-- ============================================
-- このファイル全体をSupabase SQL Editorにコピー＆ペーストして実行してください
-- 
-- 実行手順:
-- 1. https://supabase.com にログイン
-- 2. プロジェクトを選択
-- 3. 左サイドバーの「SQL Editor」をクリック
-- 4. 「New query」をクリック
-- 5. このファイルの内容を全てコピーして貼り付け
-- 6. 「Run」ボタンをクリック（または Ctrl+Enter）
-- 
-- ============================================

-- ============================================
-- ステップ1: メーカーマスタテーブル作成
-- ============================================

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

-- コメント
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

-- ============================================
-- ステップ2: 機種マスタテーブル作成
-- ============================================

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

-- コメント
COMMENT ON TABLE kisyu_master IS '機種マスタ';
COMMENT ON COLUMN kisyu_master.kisyu_id IS '機種ID (P/S + 9桁数字)';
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

-- 機種タイプを判定するビュー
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

-- ============================================
-- ステップ3: サンプルデータ投入
-- ============================================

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
INSERT INTO kisyu_master (kisyu_id, kisyu_name, maker_id, delivery_date, spec) VALUES
('P000000001', 'P桃剣鬼神 AD', 'SOPHIA', '2025-12-13', 'タイプ: AD'),
('P000000001', 'eグリッドマン 159ver. 【デカへそ】', 'SHICHISHO', '2025-12-13', 'タイプ: デカへそ, 159ver'),
('P000000001', 'P防振り極振り129ver FVZ 【ハイデジ】【LT】', 'FUJISHOJI', '2025-12-04', 'タイプ: ハイデジ、LT, 129ver'),
('P000000002', 'eいせれべ FSZ', 'FUJISHOJI', '2025-12-12', 'タイプ: FSZ'),
('P000000001', 'e乃木坂46Ⅱ_SweetVer. KA1 【ハイデジ】', 'KYORAKU', '2025-12-10', 'タイプ: ハイデジ, KA1'),
('P000000002', 'e魔法少女まどか☆マギカ3 LPM1 【LT】', 'KYORAKU', '2025-12-09', 'タイプ: LT, LPM1'),
('P000000001', 'e牙狼トリプルバースト RF 【LT】【デカへそ】', 'SANSEI', '2025-12-08', 'タイプ: LT、デカへそ, RF'),
('P000000001', 'eワンパンマン2～正義執行 LM10 【LT】', 'NEWGIN', '2025-12-02', 'タイプ: LT, LM10'),
('P000000002', 'eようこそ実力主義の教室へ MA 【LT】【デカへそ】', 'NEWGIN', '2025-10-14', 'タイプ: LT、デカへそ, MA'),
('P000000001', 'P/ Re:ゼロから始める異世界生活season2 /A10 【LT】', 'DAIICHI', '2025-12-08', 'タイプ: LT, A10'),
('P000000002', 'P/ Re:ゼロから始める異世界生活season2 /M04', 'DAIICHI', '2025-12-08', 'タイプ: M04'),
('P000000001', 'Pえとたま2 SE 【LT】', 'MESSY', '2025-12-08', 'タイプ: LT, SE'),
('P000000001', 'eフィーバーダンベル何キロ持てる？2 F 【LT】', 'JB', '2025-12-04', 'タイプ: LT, F'),
('P000000001', 'PキングモンスターRUSH AK', 'TAKEUYA', '2025-12-06', 'タイプ: AK'),
('P000000001', 'e甲鉄城のカバネリ2 GFEA', 'GINZA', '2025-12-05', 'タイプ: GFEA'),
('P000000001', 'e北斗の拳11暴凶星 SHEF 【LT】', 'SANYO', '2025-09-18', 'タイプ: LT, SHEF'),
('P000000002', 'e新世紀エヴァンゲリオン17 はじまりの記憶 R', 'SANYO', '2025-09-17', 'タイプ: R'),
('P000000003', 'eアクダマドライブ', 'SANYO', '2025-12-10', 'タイプ: 通常'),
('P000000001', 'PA海物語極ジャパン HBD', 'HEIWA', '2025-09-03', 'タイプ: HBD'),
('P000000002', 'eアズールレーン THE ANIMATION2 K6 【LT】', 'HEIWA', '2025-09-17', 'タイプ: LT, K6')
ON CONFLICT (kisyu_id) DO NOTHING;

-- 機種マスタデータ（パチスロ）
INSERT INTO kisyu_master (kisyu_id, kisyu_name, maker_id, delivery_date, spec) VALUES
('S000000001', 'LB/ スマスロサンダーV /VA', 'ELECO', '2025-12-08', 'タイプ: スマスロ, VA'),
('S000000001', 'LB不二子 M2', 'AMTEX', '2025-10-01', 'タイプ: M2'),
('S000000001', 'L甲鉄城のカバネリ 海門決戦 XX', 'TAIYO', '2025-12-04', 'タイプ: XX'),
('S000000001', 'Lスマスロ化物語 KH', 'SAMMY', '2025-09-19', 'タイプ: スマスロ, KH'),
('S000000002', 'Lスマスロ北斗の拳 転生の章2 MW', 'SAMMY', '2025-10-10', 'タイプ: スマスロ, MW')
ON CONFLICT (kisyu_id) DO NOTHING;

-- ============================================
-- 完了！
-- ============================================
-- 実行が成功したら、左サイドバーの「Table Editor」で確認してください
-- - maker_master (17件)
-- - kisyu_master (30件)
-- が表示されるはずです
