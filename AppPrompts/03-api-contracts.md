# API Contracts

Base URL: `https://your-domain.com/api`
Auth: `Authorization: Bearer {accessToken}` (крім /auth/*)

---

## Auth

### POST /auth/register
```json
// Request
{ "email": "user@example.com", "password": "string", "displayName": "Anna" }

// Response 201
{ "accessToken": "jwt...", "refreshToken": "opaque...", "user": { "id": "uuid", "email": "...", "displayName": "Anna", "avatarUrl": null, "coupleId": null } }
```

### POST /auth/login
```json
// Request
{ "email": "user@example.com", "password": "string" }

// Response 200 — same as register
// Response 401 — { "error": "Invalid credentials" }
```

### POST /auth/refresh
```json
// Request
{ "refreshToken": "opaque..." }

// Response 200
{ "accessToken": "jwt...", "refreshToken": "opaque..." }
// Response 401 — expired or revoked
```

### POST /auth/logout
```json
// Request
{ "refreshToken": "opaque..." }
// Response 204
```

### PUT /auth/fcm-token
```json
// Request
{ "fcmToken": "firebase-token..." }
// Response 204
```

---

## Pairing

### POST /pairing/create
```json
// Response 200
{ "inviteCode": "AB3X7K", "expiresAt": "2024-01-15T12:00:00Z" }
// Response 400 — вже є пара
```

### POST /pairing/join
```json
// Request
{ "inviteCode": "AB3X7K" }

// Response 200
{ "coupleId": "uuid", "partner": { "id": "uuid", "displayName": "Mykola", "avatarUrl": null } }
// Response 400 — invalid or expired code
// Response 409 — code belongs to your own account
```

### GET /pairing/status
```json
// Response 200
{ "isPaired": true, "coupleId": "uuid", "partner": { "id": "uuid", "displayName": "...", "avatarUrl": "..." } }
// або
{ "isPaired": false }
```

---

## Calendar

### GET /calendar/events?from=2024-01-01&to=2024-01-31
```json
// Response 200
[
  {
    "id": "uuid",
    "title": "Ресторан",
    "description": "Бронь о 19:00",
    "startAt": "2024-01-15T19:00:00Z",
    "endAt": "2024-01-15T21:00:00Z",
    "isAllDay": false,
    "color": "#FF6B9D",
    "createdByUserId": "uuid"
  }
]
```

### POST /calendar/events
```json
// Request
{ "title": "string", "description": "string?", "startAt": "ISO8601", "endAt": "ISO8601?", "isAllDay": false, "color": "#hex?" }

// Response 201 — повний об'єкт події
// SignalR: CalendarEventCreated → партнеру
```

### PUT /calendar/events/{id}
```json
// Request — ті ж поля, часткове оновлення
// Response 200 — оновлений об'єкт
// Response 403 — не твоя подія і не твоя пара
// SignalR: CalendarEventUpdated → партнеру
```

### DELETE /calendar/events/{id}
```json
// Response 204
// Response 403
```

---

## Event Requests

### GET /event-requests?status=Pending
```json
// Query params: status (Pending|Accepted|Declined|All), default All
// Response 200
[
  {
    "id": "uuid",
    "title": "Кіно в суботу",
    "description": "Хочу подивитись новий Marvel",
    "proposedDate": "2024-01-20T15:00:00Z",
    "status": "Pending",
    "proposedByUserId": "uuid",
    "proposedByName": "Anna",
    "createdAt": "ISO8601",
    "respondedAt": null
  }
]
```

### POST /event-requests
```json
// Request
{ "title": "string", "description": "string?", "proposedDate": "ISO8601?" }

// Response 201
// SignalR: EventRequestCreated → партнеру
```

### PATCH /event-requests/{id}/respond
```json
// Request
{ "status": "Accepted" }   // або "Declined"

// Response 200
{ ...повний об'єкт зі статусом... }
// Response 403 — це твій власний request, не можна відповідати на свій
// SignalR: EventRequestUpdated → партнеру
```

### DELETE /event-requests/{id}
```json
// Response 204 — тільки автор може видалити
```

---

## Appreciation Notes

### GET /appreciation
```json
// Query: direction=received|sent|all (default all)
// Response 200
[
  {
    "id": "uuid",
    "text": "Дякую що зварив каву вранці 🥰",
    "category": "Actions",
    "fromUserId": "uuid",
    "fromUserName": "Mykola",
    "toUserId": "uuid",
    "createdAt": "ISO8601"
  }
]
```

### POST /appreciation
```json
// Request
{ "text": "string", "category": "Words|Actions|Gifts|Time|Touch" }

// Response 201
// SignalR: AppreciationCreated → партнеру
```

### DELETE /appreciation/{id}
```json
// Response 204
```

---

## Conflict Points

### GET /conflicts?resolved=false
```json
// Query: resolved=true|false, default false (тільки активні)
// Response 200
[
  {
    "id": "uuid",
    "trigger": "Пізній прихід без попередження",
    "description": "Коли ти не кажеш що затримуєшся, я починаю хвилюватись",
    "reportedByUserId": "uuid",
    "reportedByName": "Anna",
    "resolvedAt": null,
    "createdAt": "ISO8601"
  }
]
```

### POST /conflicts
```json
// Request
{ "trigger": "string", "description": "string?" }

// Response 201
// SignalR: ConflictCreated → партнеру
```

### PATCH /conflicts/{id}/resolve
```json
// Response 200 — resolvedAt встановлено
```

### DELETE /conflicts/{id}
```json
// Response 204 — тільки автор
```

---

## Reminders

### GET /reminders
```json
// Response 200
[
  {
    "id": "uuid",
    "type": "Flowers|Date|Anniversary|Custom",
    "title": "Купити квіти",
    "remindAt": "2024-02-14T09:00:00Z",
    "isRecurring": true,
    "recurrenceRule": "FREQ=YEARLY",
    "isSent": false,
    "createdByUserId": "uuid"
  }
]
```

### POST /reminders
```json
// Request
{ "type": "Custom", "title": "string", "remindAt": "ISO8601", "isRecurring": false, "recurrenceRule": "string?" }

// Response 201
```

### PUT /reminders/{id}
```json
// Request — ті ж поля
// Response 200
```

### DELETE /reminders/{id}
```json
// Response 204
```

---

## AI Date Ideas

### POST /ai/date-idea
```json
// Request
{ "preferences": "Любимо природу, не дуже дорого, є авто" }
// або
{}  // без вподобань → загальна ідея

// Response 200
{
  "idea": "🌿 Пікнік у лісі з саморобним кошиком\n\nВізьміть...",
  "tags": ["outdoor", "budget-friendly", "romantic"]
}
```

---

## Загальні відповіді помилок

```json
// 400 Bad Request
{ "error": "Validation failed", "details": { "field": "error message" } }

// 401 Unauthorized
{ "error": "Token expired" }

// 403 Forbidden
{ "error": "Access denied" }

// 404 Not Found
{ "error": "Resource not found" }

// 500 Internal Server Error
{ "error": "Internal server error", "traceId": "abc123" }
```

---

## SignalR

Hub URL: `/hubs/couple`
Auth: передавати JWT в query string `?access_token=...` (SignalR стандарт)

### Підключення
```js
// Після логіну та отримання coupleId:
await hubConnection.invoke("JoinCoupleGroup", coupleId);
```

### Events (слухати на клієнті)
```
on("EventRequestCreated", (eventRequest) => ...)
on("EventRequestUpdated", (eventRequest) => ...)
on("CalendarEventCreated", (calendarEvent) => ...)
on("CalendarEventUpdated", (calendarEvent) => ...)
on("AppreciationCreated", (note) => ...)
on("ConflictCreated", (conflict) => ...)
on("ReminderTriggered", (reminder) => ...)
```
Payload кожного event — відповідний об'єкт з тих самих GET ендпоінтів.
