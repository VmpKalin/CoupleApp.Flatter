# Couples App — Архітектура

## Огляд

Мобільний додаток для пар, що дозволяє двом людям синхронізувати спільне життя:
спільний календар, event requests, appreciation notes, conflict tracker, reminders з AI-ідеями.

---

## Стек

| Шар | Технологія | Причина вибору |
|-----|-----------|---------------|
| Mobile | Flutter 3.x | iOS + Android з одного коду |
| Backend | .NET 8 Minimal API | Знайомий стек, швидкий старт |
| Database | PostgreSQL 16 | Надійна, добре з EF Core |
| Real-time | SignalR | Вбудований в .NET, WebSockets |
| Push | Firebase Cloud Messaging | Крос-платформа, безкоштовно |
| AI | Anthropic Claude API | Генерація ідей побачень |
| Auth | JWT + Refresh Tokens | Stateless, зручно для мобілки |
| Hosting | Raspberry Pi (Docker) | Вже є, нульова вартість |
| Tunnel | Cloudflare Tunnel | Публічний HTTPS без статичного IP |

---

## Структура проектів

### Backend (.NET)
```
CouplesApp/
├── CouplesApp.API/                  # Entry point, controllers, hubs, middleware
│   ├── Controllers/
│   │   ├── AuthController.cs
│   │   ├── PairingController.cs
│   │   ├── CalendarController.cs
│   │   ├── EventRequestsController.cs
│   │   ├── AppreciationController.cs
│   │   ├── ConflictsController.cs
│   │   ├── RemindersController.cs
│   │   └── AiController.cs
│   ├── Hubs/
│   │   └── CoupleHub.cs             # SignalR для real-time
│   ├── Middleware/
│   │   ├── ExceptionHandlerMiddleware.cs
│   │   └── JwtMiddleware.cs
│   └── Program.cs
│
├── CouplesApp.Domain/               # Entities, enums, domain interfaces
│   ├── Entities/
│   │   ├── User.cs
│   │   ├── Couple.cs
│   │   ├── CalendarEvent.cs
│   │   ├── EventRequest.cs
│   │   ├── AppreciationNote.cs
│   │   ├── ConflictPoint.cs
│   │   └── Reminder.cs
│   └── Enums/
│       ├── EventRequestStatus.cs
│       └── ReminderType.cs
│
├── CouplesApp.Application/          # Use cases, DTOs, interfaces
│   ├── Features/
│   │   ├── Auth/
│   │   ├── Pairing/
│   │   ├── Calendar/
│   │   ├── EventRequests/
│   │   ├── Appreciation/
│   │   ├── Conflicts/
│   │   ├── Reminders/
│   │   └── Ai/
│   └── Common/
│       ├── Interfaces/
│       │   ├── IRepository.cs
│       │   ├── INotificationService.cs
│       │   └── IAiService.cs
│       └── Models/
│           ├── Result.cs
│           └── PagedResult.cs
│
└── CouplesApp.Infrastructure/       # EF Core, repositories, external services
    ├── Data/
    │   ├── AppDbContext.cs
    │   ├── Configurations/          # IEntityTypeConfiguration per entity
    │   └── Migrations/
    ├── Repositories/
    ├── Services/
    │   ├── TokenService.cs
    │   ├── FcmNotificationService.cs
    │   └── ClaudeAiService.cs
    └── DependencyInjection.cs
```

### Mobile (Flutter)
```
couples_app/
├── lib/
│   ├── main.dart
│   ├── app.dart                     # MaterialApp, router setup
│   ├── core/
│   │   ├── api/
│   │   │   ├── api_client.dart      # Dio + interceptors
│   │   │   └── endpoints.dart
│   │   ├── auth/
│   │   │   └── auth_state.dart      # JWT storage, refresh logic
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   ├── router/
│   │   │   └── app_router.dart      # GoRouter
│   │   └── utils/
│   │
│   └── features/
│       ├── auth/
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       ├── pairing/
│       ├── calendar/
│       ├── event_requests/
│       ├── appreciation/
│       ├── conflicts/
│       ├── reminders/
│       └── ai_ideas/
│
├── pubspec.yaml
└── Dockerfile                       # Опційно, для CI
```

---

## Модель даних

### Entities

```
User
├── Id (uuid)
├── Email
├── PasswordHash
├── DisplayName
├── AvatarUrl
├── FcmToken
├── CreatedAt
└── RefreshTokens → RefreshToken[]

Couple
├── Id (uuid)
├── InviteCode (6 chars, TTL 24h)
├── InviteExpiresAt
├── CreatedAt
└── Members → User[] (max 2)

CalendarEvent
├── Id
├── CoupleId
├── CreatedByUserId
├── Title
├── Description
├── StartAt
├── EndAt
├── IsAllDay
└── Color

EventRequest
├── Id
├── CoupleId
├── ProposedByUserId
├── Title
├── Description
├── ProposedDate (nullable)
├── Status (Pending / Accepted / Declined)
└── RespondedAt

AppreciationNote
├── Id
├── CoupleId
├── FromUserId
├── ToUserId
├── Text
├── Category (Words / Actions / Gifts / Time / Touch)
└── CreatedAt

ConflictPoint
├── Id
├── CoupleId
├── ReportedByUserId
├── Trigger (що трігернуло)
├── Description
├── ResolvedAt (nullable)
└── CreatedAt

Reminder
├── Id
├── CoupleId
├── CreatedByUserId
├── Type (Flowers / Date / Anniversary / Custom)
├── Title
├── RemindAt
├── IsRecurring
├── RecurrenceRule (RRULE string, nullable)
└── IsSent
```

---

## Real-time Events (SignalR)

Всі події надсилаються в group `couple-{coupleId}`:

```
event_request_created    → новий ріквест від партнера
event_request_updated    → партнер прийняв/відхилив
calendar_event_created   → нова подія в календарі
appreciation_created     → партнер залишив appreciation
conflict_created         → партнер додав конфлікт
reminder_triggered       → час нагадування
```

---

## Auth Flow

```
1. Register → POST /auth/register → { accessToken, refreshToken }
2. Login    → POST /auth/login    → { accessToken, refreshToken }
3. Refresh  → POST /auth/refresh  → { accessToken, refreshToken }
4. Logout   → POST /auth/logout   → revoke refreshToken

Access Token:  JWT, TTL 15 хвилин
Refresh Token: opaque, TTL 30 днів, зберігається в БД
```

---

## Pairing Flow

```
1. Partner A → POST /pairing/create  → { inviteCode: "AB3X7K", expiresAt }
2. Partner B → POST /pairing/join    → { inviteCode: "AB3X7K" } → { coupleId }
3. Обидва підключаються до SignalR group couple-{coupleId}
```

---

## Принципи розробки

- **Clean Architecture**: Domain не залежить від Infrastructure
- **Result pattern**: всі use case повертають `Result<T>`, ніяких exceptions через бізнес-логіку
- **Repository pattern**: `IRepository<T>` + конкретні репозиторії
- **CQRS-light**: окремі command/query handlers (без MediatR для спрощення)
- **Optimistic UI**: Flutter оновлює UI одразу, потім синхронізує з сервером
- **Offline-first**: базові дані кешуються локально (Hive або Isar)
