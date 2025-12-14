-- 機種マスタテーブル
-- パチンコ・パチスロ機種の詳細情報を管理

CREATE TABLE IF NOT EXISTS kisyu_master (
  kisyu_id VARCHAR(10) PRIMARY KEY COMMENT '機種ID (P/S + 9桁数字)',
  kisyu_name VARCHAR(200) NOT NULL COMMENT '機種名',
  maker_id VARCHAR(10) NOT NULL COMMENT 'メーカーID',
  delivery_date DATE COMMENT '納品日',
  spec TEXT COMMENT 'スペック情報',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '作成日時',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新日時',
  CONSTRAINT fk_maker FOREIGN KEY (maker_id) REFERENCES maker_master(maker_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='機種マスタ';

-- インデックス
CREATE INDEX idx_kisyu_name ON kisyu_master(kisyu_name);
CREATE INDEX idx_maker_id ON kisyu_master(maker_id);
CREATE INDEX idx_delivery_date ON kisyu_master(delivery_date);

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
