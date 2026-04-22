-- 会員入会金など
CREATE TABLE store_membership_fees (
  store_id    BIGINT NOT NULL,
  fee_yen     INT NOT NULL,
  note        VARCHAR(255) NULL,
  PRIMARY KEY (store_id),
  FOREIGN KEY (store_id) REFERENCES stores(store_id)
) ENGINE=InnoDB;

-- シャワー等のオプション料金（プランに紐づけても、店舗共通としても運用可）
CREATE TABLE option_fees (
  option_id    BIGINT PRIMARY KEY AUTO_INCREMENT,
  store_id     BIGINT NOT NULL,
  option_name  VARCHAR(100) NOT NULL,  -- 'shower','laundry'等
  base_fee_yen INT NOT NULL,           -- 基本料金
  unit_label   VARCHAR(50) NULL,       -- '20min','30min','per_use'
  free_with_plan TINYINT(1) NOT NULL DEFAULT 0,  -- 指定プランで無料になる運用に対応
  note         VARCHAR(255) NULL,
  FOREIGN KEY (store_id) REFERENCES stores(store_id)
) ENGINE=InnoDB;

-- どのプランで無料(割引)かを結ぶ（任意）
CREATE TABLE option_fee_overrides (
  option_id    BIGINT NOT NULL,
  plan_id      BIGINT NOT NULL,
  override_fee_yen INT NOT NULL,       -- 0なら無料
  note         VARCHAR(255) NULL,
  PRIMARY KEY (option_id, plan_id),
  FOREIGN KEY (option_id) REFERENCES option_fees(option_id),
  FOREIGN KEY (plan_id) REFERENCES pricing_plans(plan_id)
) ENGINE=InnoDB;
