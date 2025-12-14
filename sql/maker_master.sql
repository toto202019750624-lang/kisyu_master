-- メーカーマスタテーブル
-- メーカー情報と機種ID採番カウンターを管理

CREATE TABLE IF NOT EXISTS maker_master (
  maker_id VARCHAR(10) PRIMARY KEY COMMENT 'メーカーID',
  maker_name VARCHAR(100) NOT NULL COMMENT 'メーカー名',
  pachinko_counter INT DEFAULT 0 COMMENT 'パチンコ機種の現在のカウンター値',
  pachislot_counter INT DEFAULT 0 COMMENT 'パチスロ機種の現在のカウンター値',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '作成日時',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新日時'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='メーカーマスタ';

-- インデックス
CREATE INDEX idx_maker_name ON maker_master(maker_name);
