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
