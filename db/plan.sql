-- プラン種別：STANDARD(通常/時間パック), MORNING(モーニング), NIGHT(ナイト),
-- FREE_TIME(フリータイム固定額), OTHER(特例)
CREATE TABLE pricing_plans (
  plan_id        BIGINT PRIMARY KEY AUTO_INCREMENT,
  store_id       BIGINT NOT NULL,
  plan_name      VARCHAR(150) NOT NULL,          -- 例：9時間パック / 平日フリータイム(8-18) 等
  plan_type      ENUM('STANDARD','MORNING','NIGHT','FREE_TIME','OTHER') NOT NULL,
  description    VARCHAR(500) NULL,              -- 備考説明
  include_tax    TINYINT(1) NOT NULL DEFAULT 1,  -- 価格は税込か
  weekday_only   TINYINT(1) NOT NULL DEFAULT 1,  -- 平日限定（=土日祝除外）
  holiday_treat_as_weekend TINYINT(1) NOT NULL DEFAULT 1, -- 祝日を休日扱いするか
  valid_from     DATE NULL,                      -- 料金適用開始日
  valid_to       DATE NULL,                      -- 料金適用終了日
  min_age        INT NULL,                       -- 例：18 (Hailey等)
  members_only   TINYINT(1) NOT NULL DEFAULT 0,  -- 会員限定
  reservation_required TINYINT(1) NOT NULL DEFAULT 0,
  UNIQUE KEY uk_store_planname (store_id, plan_name),
  FOREIGN KEY (store_id) REFERENCES stores(store_id)
) ENGINE=InnoDB;

-- プランの時間条件（入店可能時間帯・利用可能時間帯・利用時間の三層で管理）
CREATE TABLE plan_time_rules (
  rule_id        BIGINT PRIMARY KEY AUTO_INCREMENT,
  plan_id        BIGINT NOT NULL,
  -- どの種類の時間条件か
  rule_kind      ENUM('ADMISSION_WINDOW','USABLE_WINDOW','USAGE_DURATION') NOT NULL,
  -- 時刻（24h, HH:MM:SS）
  start_time     TIME NULL,   -- ADMISSION_WINDOW/USABLE_WINDOWで使用
  end_time       TIME NULL,   -- 同上（end_time < start_time なら日跨ぎを表現）
  duration_min   INT NULL,    -- USAGE_DURATIONで使用（例：480=8h, 600=10h）
  note           VARCHAR(255) NULL,
  FOREIGN KEY (plan_id) REFERENCES pricing_plans(plan_id)
) ENGINE=InnoDB;

-- 席種ごとの価格（金額）
CREATE TABLE plan_prices (
  plan_price_id  BIGINT PRIMARY KEY AUTO_INCREMENT,
  plan_id        BIGINT NOT NULL,
  seat_type_id   BIGINT NOT NULL,
  price_yen      INT NOT NULL,     -- パック本体価格
  currency       CHAR(3) NOT NULL DEFAULT 'JPY',
  UNIQUE KEY uk_plan_seat (plan_id, seat_type_id),
  FOREIGN KEY (plan_id) REFERENCES pricing_plans(plan_id),
  FOREIGN KEY (seat_type_id) REFERENCES seat_types(seat_type_id)
) ENGINE=InnoDB;

-- 追加料金（週末加算/繁忙期加算 等）
CREATE TABLE plan_surcharges (
  surcharge_id   BIGINT PRIMARY KEY AUTO_INCREMENT,
  plan_id        BIGINT NOT NULL,
  condition_code ENUM('WEEKEND','FRI_EVE_TO_SUN','HOLIDAY','SEAT_UPGRADE','SEASONAL','OTHER') NOT NULL,
  amount_yen     INT NOT NULL,     -- 加算額（定額）
  apply_scope    ENUM('PER_PLAN','PER_HOUR','PER_NIGHT') NOT NULL DEFAULT 'PER_PLAN',
  note           VARCHAR(255) NULL,
  FOREIGN KEY (plan_id) REFERENCES pricing_plans(plan_id)
) ENGINE=InnoDB;

-- 延長料金（任意：10分/30分刻み等）
CREATE TABLE plan_extension_fees (
  extfee_id      BIGINT PRIMARY KEY AUTO_INCREMENT,
  plan_id        BIGINT NOT NULL,
  unit_minutes   INT NOT NULL,   -- 例：10
  fee_yen        INT NOT NULL,   -- 例：100
  note           VARCHAR(255) NULL,
  FOREIGN KEY (plan_id) REFERENCES pricing_plans(plan_id)
) ENGINE=InnoDB;
