-- =============================================================================
-- База данных «Туризм»
-- СУБД: MySQL 8.0+
-- Структура: 4 таблицы-справочника + 1 таблица переменной информации
-- =============================================================================

DROP DATABASE IF EXISTS tourism;
CREATE DATABASE tourism
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE tourism;

-- -----------------------------------------------------------------------------
-- Справочник 1: Направления (страна и город)
-- -----------------------------------------------------------------------------
CREATE TABLE destinations (
  destination_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  country          VARCHAR(100) NOT NULL,
  city             VARCHAR(100) NOT NULL,
  description      TEXT,
  PRIMARY KEY (destination_id),
  UNIQUE KEY uq_destinations_country_city (country, city)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- Справочник 2: Отели
-- -----------------------------------------------------------------------------
CREATE TABLE hotels (
  hotel_id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  destination_id   INT UNSIGNED NOT NULL,
  hotel_name       VARCHAR(150) NOT NULL,
  star_rating      TINYINT UNSIGNED NOT NULL,
  address          VARCHAR(255) NOT NULL,
  phone            VARCHAR(30),
  PRIMARY KEY (hotel_id),
  CONSTRAINT fk_hotels_destination
    FOREIGN KEY (destination_id)
    REFERENCES destinations (destination_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_hotels_star_rating
    CHECK (star_rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- Справочник 3: Клиенты
-- -----------------------------------------------------------------------------
CREATE TABLE clients (
  client_id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name        VARCHAR(150) NOT NULL,
  phone            VARCHAR(30) NOT NULL,
  email            VARCHAR(100),
  passport_number  VARCHAR(20) NOT NULL,
  PRIMARY KEY (client_id),
  UNIQUE KEY uq_clients_passport (passport_number),
  UNIQUE KEY uq_clients_email (email)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- Справочник 4: Услуги (перечень предоставляемых услуг)
-- -----------------------------------------------------------------------------
CREATE TABLE services (
  service_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  service_name     VARCHAR(150) NOT NULL,
  description      TEXT,
  unit_price       DECIMAL(12, 2) NOT NULL,
  PRIMARY KEY (service_id),
  UNIQUE KEY uq_services_name (service_name),
  CONSTRAINT chk_services_unit_price
    CHECK (unit_price >= 0)
) ENGINE=InnoDB;

-- -----------------------------------------------------------------------------
-- Таблица переменной информации: Заказы туров
-- -----------------------------------------------------------------------------
CREATE TABLE tour_orders (
  order_id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  client_id        INT UNSIGNED NOT NULL,
  hotel_id         INT UNSIGNED NOT NULL,
  service_id       INT UNSIGNED NOT NULL,
  order_date       DATE NOT NULL,
  start_date       DATE NOT NULL,
  end_date         DATE NOT NULL,
  persons_count    TINYINT UNSIGNED NOT NULL,
  total_price      DECIMAL(12, 2) NOT NULL,
  status           ENUM('новый', 'подтверждён', 'оплачен', 'отменён') NOT NULL DEFAULT 'новый',
  notes            TEXT,
  PRIMARY KEY (order_id),
  CONSTRAINT fk_orders_client
    FOREIGN KEY (client_id)
    REFERENCES clients (client_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_orders_hotel
    FOREIGN KEY (hotel_id)
    REFERENCES hotels (hotel_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_orders_service
    FOREIGN KEY (service_id)
    REFERENCES services (service_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT chk_orders_dates
    CHECK (end_date >= start_date),
  CONSTRAINT chk_orders_persons
    CHECK (persons_count >= 1),
  CONSTRAINT chk_orders_total_price
    CHECK (total_price >= 0)
) ENGINE=InnoDB;

CREATE INDEX idx_orders_order_date ON tour_orders (order_date);
CREATE INDEX idx_orders_status ON tour_orders (status);

-- -----------------------------------------------------------------------------
-- Тестовые данные (опционально)
-- -----------------------------------------------------------------------------
INSERT INTO destinations (country, city, description) VALUES
  ('Турция', 'Анталья', 'Курорт на Средиземном море'),
  ('ОАЭ', 'Дубай', 'Город небоскрёбов и пляжного отдыха'),
  ('Россия', 'Сочи', 'Черноморский курорт');

INSERT INTO hotels (destination_id, hotel_name, star_rating, address, phone) VALUES
  (1, 'Sunrise Resort', 5, 'ул. Кемер, 12, Анталья', '+90 242 000 00 01'),
  (2, 'Marina Bay Hotel', 4, 'Sheikh Zayed Rd, Dubai', '+971 4 000 00 02'),
  (3, 'Горный Ветер', 3, 'ул. Курортная, 5, Сочи', '+7 862 000 00 03');

INSERT INTO clients (full_name, phone, email, passport_number) VALUES
  ('Иванов Иван Иванович', '+7 900 111-22-33', 'ivanov@mail.ru', '4500 123456'),
  ('Петрова Анна Сергеевна', '+7 900 444-55-66', 'petrova@mail.ru', '4600 654321');

INSERT INTO services (service_name, description, unit_price) VALUES
  ('Проживание', 'Размещение в отеле, ночь на человека', 5000.00),
  ('Трансфер', 'Встреча в аэропорту и доставка в отель', 2500.00),
  ('Экскурсия', 'Обзорная экскурсия по городу', 1800.00),
  ('Страховка', 'Медицинская страховка на период поездки', 900.00);

INSERT INTO tour_orders (
  client_id, hotel_id, service_id,
  order_date, start_date, end_date,
  persons_count, total_price, status, notes
) VALUES
  (1, 1, 1, '2026-06-01', '2026-07-10', '2026-07-17', 2, 70000.00, 'оплачен', 'Семейный отдых'),
  (2, 2, 3, '2026-06-15', '2026-08-05', '2026-08-12', 1, 12600.00, 'подтверждён', 'Экскурсионный тур');
