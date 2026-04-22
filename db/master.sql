-- チェーン（快活CLUB、DiCE、等）
CREATE TABLE chains (
  chain_id       BIGINT PRIMARY KEY AUTO_INCREMENT,
  chain_name     VARCHAR(100) NOT NULL,
  official_site  VARCHAR(255) NULL
) ENGINE=InnoDB;

-- 店舗
CREATE TABLE stores (
  store_id        BIGINT PRIMARY KEY AUTO_INCREMENT,
  chain_id        BIGINT NULL,
  store_name      VARCHAR(150) NOT NULL,
  address         VARCHAR(255) NULL,
  nearest_station VARCHAR(150) NULL,
  access_note     VARCHAR(255) NULL,
  latitude        DECIMAL(10,7) NULL,
  longitude       DECIMAL(10,7) NULL,
  is_ikebukuro    TINYINT(1) NOT NULL DEFAULT 1,  -- 池袋内フラグ
  FOREIGN KEY (chain_id) REFERENCES chains(chain_id)
) ENGINE=InnoDB;

-- 席種（オープン以外を主に利用）
CREATE TABLE seat_types (
  seat_type_id  BIGINT PRIMARY KEY AUTO_INCREMENT,
  seat_name     VARCHAR(100) NOT NULL,     -- リクライニング/フラット/鍵付個室/VIP等
  is_open_seat  TINYINT(1) NOT NULL DEFAULT 0,  -- オープン席フラグ
  is_private    TINYINT(1) NOT NULL DEFAULT 1,  -- 個室/半個室判定
  note          VARCHAR(255) NULL
) ENGINE=InnoDB;

-- 付帯設備（任意）
CREATE TABLE amenities (
  amenity_id   BIGINT PRIMARY KEY AUTO_INCREMENT,
  amenity_name VARCHAR(100) NOT NULL  -- ドリンクバー/シャワー/ランドリー 等
) ENGINE=InnoDB;

-- 店舗ごとの設備有無と料金（ある場合）
CREATE TABLE store_amenities (
  store_id     BIGINT NOT NULL,
  amenity_id   BIGINT NOT NULL,
  available    TINYINT(1) NOT NULL DEFAULT 1,
  fee_yen      INT NULL,             -- 例：シャワー30分 300円 等（細則はnote）
  fee_unit     VARCHAR(50) NULL,     -- '30min','per_use' 等
  note         VARCHAR(255) NULL,
  PRIMARY KEY (store_id, amenity_id),
  FOREIGN KEY (store_id) REFERENCES stores(store_id),
  FOREIGN KEY (amenity_id) REFERENCES amenities(amenity_id)
) ENGINE=InnoDB;
