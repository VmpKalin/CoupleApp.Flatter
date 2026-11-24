# Couples App — Architecture

## Overview

A mobile app for couples that lets two people synchronize their life together:
shared calendar, event requests, appreciation notes, conflict tracker, reminders with AI ideas.

---

## Stack

| Layer | Technology | Reason for choice |
|-----|-----------|---------------|
| Mobile | Flutter 3.x | iOS + Android from one codebase |
| Backend | .NET 8 Minimal API | Familiar stack, quick start |
| Database | PostgreSQL 16 | Reliable, works well with EF Core |
| Real-time | SignalR | Built into .NET, WebSockets |
| Push | Firebase Cloud Messaging | Cross-platform, free |
| AI | Anthropic Claude API | Date idea generation |
| Auth | JWT + Refresh Tokens | Stateless, convenient for mobile |
| Hosting | Raspberry Pi (Docker) | Already available, zero cost |
| Tunnel | Cloudflare Tunnel | Public HTTPS without a static IP |

---

## Project structure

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
│   │   └── CoupleHub.cs             # SignalR for real-time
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
└── Dockerfile                       # Optional, for CI
```

---

## Data model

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
├── Trigger (what triggered it)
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

All events are sent to the group `couple-{coupleId}`:

```
event_request_created    → new request from partner
event_request_updated    → partner accepted/declined
calendar_event_created   → new event in the calendar
appreciation_created     → partner left an appreciation
conflict_created         → partner added a conflict
reminder_triggered       → reminder time
```

---

## Auth Flow

```
1. Register → POST /auth/register → { accessToken, refreshToken }
2. Login    → POST /auth/login    → { accessToken, refreshToken }
3. Refresh  → POST /auth/refresh  → { accessToken, refreshToken }
4. Logout   → POST /auth/logout   → revoke refreshToken

Access Token:  JWT, TTL 15 minutes
Refresh Token: opaque, TTL 30 days, stored in the DB
```

---

## Pairing Flow

```
1. Partner A → POST /pairing/create  → { inviteCode: "AB3X7K", expiresAt }
2. Partner B → POST /pairing/join    → { inviteCode: "AB3X7K" } → { coupleId }
3. Both connect to the SignalR group couple-{coupleId}
```

---

## Development principles

- **Clean Architecture**: Domain does not depend on Infrastructure
- **Result pattern**: all use cases return `Result<T>`, no exceptions through business logic
- **Repository pattern**: `IRepository<T>` + concrete repositories
- **CQRS-light**: separate command/query handlers (without MediatR for simplicity)
- **Optimistic UI**: Flutter updates the UI immediately, then syncs with the server
- **Offline-first**: basic data is cached locally (Hive or Isar)
