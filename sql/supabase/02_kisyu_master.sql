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
