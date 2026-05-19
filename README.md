# Orders Demo

Тестовый проект: заказы пользователей, счета с балансом, списание и сторнирование средств.

## Стек

- Ruby on Rails 8.1 API
- PostgreSQL
- Redis
- Sidekiq
- React + Vite
- RSpec
- Docker Compose

---

# Архитектура

## Основные сущности

| Сущность | Описание |
|---|---|
| User | Пользователь |
| Account | Счёт пользователя (1:1) |
| Order | Заказ |
| AccountTransaction | Immutable ledger операций по счёту |

---

## Статусы заказов

```text
created -> successful
created -> cancelled
successful -> cancelled
```

---

## Финансовая логика

### Успешный заказ

При переходе:

```text
created -> successful
```

система:

1. Блокирует счёт пользователя (`SELECT ... FOR UPDATE`)
2. Проверяет достаточность баланса
3. Создаёт `AccountTransaction(kind: "debit")`
4. Уменьшает баланс
5. Меняет статус заказа

---

### Отмена успешного заказа

При переходе:

```text
successful -> cancelled
```

система:

1. Находит исходную debit-транзакцию
2. Блокирует счёт пользователя
3. Создаёт `AccountTransaction(kind: "reversal")`
4. Возвращает деньги на баланс
5. Меняет статус заказа

---

# Консистентность и безопасность

## SQL Transactions

Все изменения выполняются внутри:

```ruby
Order.transaction do
  ...
end
```

Это гарантирует атомарность:
- либо выполняются все изменения
- либо откатывается всё

---

## Row-level locking

Используется pessimistic locking:

```ruby
order.lock!
account.lock!
```

PostgreSQL делает:

```sql
SELECT ... FOR UPDATE
```

Блокировка действует до конца SQL transaction.

Это защищает от race conditions:
- двойного списания
- потери обновлений
- неконсистентного баланса

---

## Immutable accounting

`AccountTransaction` никогда не изменяются и не удаляются.

Коррекция выполняется только через compensating transaction:

```text
debit -> reversal
```

Это даёт:
- audit trail
- историю операций
- воспроизводимость состояния

---

## DB Constraints

Используются:
- foreign keys
- unique indexes
- check constraints

Примеры:
- баланс не может быть отрицательным
- сумма операции должна быть > 0
- допустимые статусы заказа ограничены
- допустимые виды транзакций ограничены

---

# API

## Users

| Method | Endpoint | Описание |
|---|---|---|
| GET | `/api/users` | Список пользователей |
| GET | `/api/users/:id` | Детальная информация |

---

## Orders

| Method | Endpoint | Описание |
|---|---|---|
| POST | `/api/orders/:id/transition` | Перевод заказа в другой статус |

Пример:

```json
{
  "to": "successful"
}
```

---

# Sidekiq

Переходы статусов выполняются через:

```ruby
Orders::TransitionJob
```

Сейчас API использует:

```ruby
perform_now
```

чтобы клиент сразу получил обновлённое состояние.

Архитектура позволяет легко перейти на полноценный async execution через:

```ruby
perform_async
```

---

# Frontend

React + Vite.

Особенности:
- без Redux
- локальный state через hooks
- optimistic UI не используется
- pending state для кнопок transition
- повторная загрузка данных после mutation

---

# Запуск

## Docker Compose

```bash
docker compose up --build
```

После старта выполнить сиды:

```bash
docker compose exec web bin/rails db:seed
```

---

## Доступ

| Сервис | URL |
|---|---|
| API | http://localhost:3000 |
| Frontend | http://localhost:5173 |
| PostgreSQL | localhost:5433 |
| Redis | localhost:6380 |

---

# Тесты

## Docker

```bash
docker compose --profile test run --rm test
```

---

## Локально

Нужны поднятые PostgreSQL и Redis:

```bash
bundle exec rspec
```

---

# Seeds

Сиды сделаны идемпотентными:
- повторный запуск не создаёт дубликаты
- transitions не применяются повторно

Запуск:

```bash
docker compose exec web bin/rails db:seed
```

---

# Что можно улучшить дальше

- async transitions через Sidekiq
- optimistic locking
- event sourcing
- ledger snapshots
- idempotency keys
- OpenAPI / Swagger
- authentication / authorization
- pagination
- metrics / tracing
- background reconciliation jobs