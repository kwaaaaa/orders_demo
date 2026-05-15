# Orders Demo

Тестовый проект: заказы пользователей, счета с балансом, списание/сторно через Sidekiq.

## Стек

- Rails 8.1 API + PostgreSQL + Redis + Sidekiq
- React (Vite), без Redux
- RSpec

## Запуск (Docker Compose)

```bash
cd /home/user/projects/orders_demo
docker compose up --build
```

- API: http://localhost:3000
- Frontend: http://localhost:5173
- PostgreSQL: localhost:5433
- Redis: localhost:6380

## Тесты

```bash
docker compose run --rm web bundle exec rspec
```

## Модель

| Сущность | Описание |
|----------|----------|
| User | Пользователь |
| Account | Счёт с балансом (1:1 с User) |
| Order | Заказ: `created` → `successful` / `cancelled` |
| AccountTransaction | `debit` при успехе, `reversal` при отмене успешного |

Переходы статусов и операции по балансу выполняются в `Orders::TransitionJob` (Sidekiq).
