# syn_case3 — База данных «Туризм»

Проектирование реляционной базы данных предметной области туризма: перечень услуг, заказ туров, клиенты, направления и отели.

## Структура базы данных

Всего **5 таблиц**: 4 справочника и 1 таблица переменной информации.

### Таблицы-справочники

| Таблица | Назначение | Первичный ключ |
|---------|------------|----------------|
| `destinations` | Направления (страна, город) | `destination_id` |
| `hotels` | Отели | `hotel_id` |
| `clients` | Клиенты турагентства | `client_id` |
| `services` | Перечень предоставляемых услуг | `service_id` |

### Таблица переменной информации

| Таблица | Назначение | Первичный ключ |
|---------|------------|----------------|
| `tour_orders` | Заказы туров (даты, сумма, статус) | `order_id` |

### Связи (внешние ключи)

```
destinations (1) ──< hotels (N)
clients      (1) ──< tour_orders (N)
hotels       (1) ──< tour_orders (N)
services     (1) ──< tour_orders (N)
```

Таблица `tour_orders` ссылается на справочники:

- `client_id` → `clients.client_id`
- `hotel_id` → `hotels.hotel_id`
- `service_id` → `services.service_id`

Справочник `hotels` дополнительно ссылается на `destinations.destination_id`.

## Схема (ER-диаграмма)

```mermaid
erDiagram
    destinations ||--o{ hotels : "расположен в"
    clients ||--o{ tour_orders : "оформляет"
    hotels ||--o{ tour_orders : "размещение"
    services ||--o{ tour_orders : "включает"

    destinations {
        int destination_id PK
        string country
        string city
        text description
    }

    hotels {
        int hotel_id PK
        int destination_id FK
        string hotel_name
        tinyint star_rating
        string address
    }

    clients {
        int client_id PK
        string full_name
        string phone
        string email
        string passport_number
    }

    services {
        int service_id PK
        string service_name
        text description
        decimal unit_price
    }

    tour_orders {
        int order_id PK
        int client_id FK
        int hotel_id FK
        int service_id FK
        date order_date
        date start_date
        date end_date
        int persons_count
        decimal total_price
        enum status
    }
```

## Установка

Требуется MySQL 8.0 или новее.

### Через командную строку

```bash
mysql -u root -p < tourism.sql
```

### Через MySQL Workbench

1. Откройте **File → Open SQL Script** и выберите `tourism.sql`.
2. Выполните скрипт (**Execute**, молния).
3. Для экспорта уже созданной схемы: **Database → Reverse Engineer** или **Server → Data Export**.

## Проверка

```sql
USE tourism;

SHOW TABLES;

SELECT o.order_id, c.full_name, h.hotel_name, s.service_name,
       o.start_date, o.end_date, o.total_price, o.status
FROM tour_orders o
JOIN clients c ON c.client_id = o.client_id
JOIN hotels h ON h.hotel_id = o.hotel_id
JOIN services s ON s.service_id = o.service_id;
```

## Файлы проекта

| Файл | Описание |
|------|----------|
| `tourism.sql` | SQL-скрипт создания БД, таблиц, связей и тестовых данных |
| `README.md` | Описание структуры и инструкция по развёртыванию |
