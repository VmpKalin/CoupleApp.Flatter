# Cursor Prompt — Backend Scaffold (.NET 8)

## Задача

Згенеруй повний .NET 8 backend проект для мобільного додатку для пар (couples app).
Використовуй Clean Architecture з чотирма проектами: API, Domain, Application, Infrastructure.

---

## Структура проектів

Створи solution `CouplesApp` з такими проектами:
- `CouplesApp.API` — ASP.NET Core Minimal API + Controllers
- `CouplesApp.Domain` — Entities, Enums, Domain Interfaces
- `CouplesApp.Application` — Use Cases, DTOs, Application Interfaces
- `CouplesApp.Infrastructure` — EF Core, Repositories, External Services

---

## NuGet пакети

**CouplesApp.API:**
- Microsoft.AspNetCore.Authentication.JwtBearer
- Microsoft.AspNetCore.SignalR
- Swashbuckle.AspNetCore

**CouplesApp.Infrastructure:**
- Microsoft.EntityFrameworkCore
- Npgsql.EntityFrameworkCore.PostgreSQL
- Microsoft.EntityFrameworkCore.Design
- FirebaseAdmin (FCM push notifications)
- BCrypt.Net-Next (password hashing)

---

## Domain Entities

Створи такі entities в `CouplesApp.Domain/Entities/`:

```csharp
// BaseEntity.cs — base для всіх entities
public abstract class BaseEntity
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? UpdatedAt { get; set; }
}

// User.cs
public class User : BaseEntity
{
    public string Email { get; set; }
    public string PasswordHash { get; set; }
    public string DisplayName { get; set; }
    public string? AvatarUrl { get; set; }
    public string? FcmToken { get; set; }
    public Guid? CoupleId { get; set; }
    public Couple? Couple { get; set; }
    public ICollection<RefreshToken> RefreshTokens { get; set; }
}

// RefreshToken.cs
public class RefreshToken : BaseEntity
{
    public Guid UserId { get; set; }
    public User User { get; set; }
    public string Token { get; set; }
    public DateTime ExpiresAt { get; set; }
    public bool IsRevoked { get; set; }
}

// Couple.cs
public class Couple : BaseEntity
{
    public string? InviteCode { get; set; }
    public DateTime? InviteExpiresAt { get; set; }
    public ICollection<User> Members { get; set; }
    public ICollection<CalendarEvent> CalendarEvents { get; set; }
    public ICollection<EventRequest> EventRequests { get; set; }
    public ICollection<AppreciationNote> AppreciationNotes { get; set; }
    public ICollection<ConflictPoint> ConflictPoints { get; set; }
    public ICollection<Reminder> Reminders { get; set; }
}

// CalendarEvent.cs
public class CalendarEvent : BaseEntity
{
    public Guid CoupleId { get; set; }
    public Couple Couple { get; set; }
    public Guid CreatedByUserId { get; set; }
    public User CreatedBy { get; set; }
    public string Title { get; set; }
    public string? Description { get; set; }
    public DateTime StartAt { get; set; }
    public DateTime? EndAt { get; set; }
    public bool IsAllDay { get; set; }
    public string? Color { get; set; }
}

// EventRequest.cs
public class EventRequest : BaseEntity
{
    public Guid CoupleId { get; set; }
    public Couple Couple { get; set; }
    public Guid ProposedByUserId { get; set; }
    public User ProposedBy { get; set; }
    public string Title { get; set; }
    public string? Description { get; set; }
    public DateTime? ProposedDate { get; set; }
    public EventRequestStatus Status { get; set; } = EventRequestStatus.Pending;
    public DateTime? RespondedAt { get; set; }
}

// AppreciationNote.cs
public class AppreciationNote : BaseEntity
{
    public Guid CoupleId { get; set; }
    public Couple Couple { get; set; }
    public Guid FromUserId { get; set; }
    public User FromUser { get; set; }
    public Guid ToUserId { get; set; }
    public User ToUser { get; set; }
    public string Text { get; set; }
    public AppreciationCategory Category { get; set; }
}

// ConflictPoint.cs
public class ConflictPoint : BaseEntity
{
    public Guid CoupleId { get; set; }
    public Couple Couple { get; set; }
    public Guid ReportedByUserId { get; set; }
    public User ReportedBy { get; set; }
    public string Trigger { get; set; }
    public string? Description { get; set; }
    public DateTime? ResolvedAt { get; set; }
}

// Reminder.cs
public class Reminder : BaseEntity
{
    public Guid CoupleId { get; set; }
    public Couple Couple { get; set; }
    public Guid CreatedByUserId { get; set; }
    public User CreatedBy { get; set; }
    public ReminderType Type { get; set; }
    public string Title { get; set; }
    public DateTime RemindAt { get; set; }
    public bool IsRecurring { get; set; }
    public string? RecurrenceRule { get; set; }
    public bool IsSent { get; set; }
}
```

Enums в `CouplesApp.Domain/Enums/`:
```csharp
public enum EventRequestStatus { Pending, Accepted, Declined }
public enum AppreciationCategory { Words, Actions, Gifts, Time, Touch }
public enum ReminderType { Flowers, Date, Anniversary, Custom }
```

---

## AppDbContext

В `CouplesApp.Infrastructure/Data/AppDbContext.cs`:
- DbSet для всіх entities
- Fluent configuration через окремі `IEntityTypeConfiguration<T>` класи в папці `Configurations/`
- В кожній конфігурації: індекси, обмеження довжини, foreign keys, cascade rules

---

## Result Pattern

В `CouplesApp.Application/Common/Models/Result.cs`:
```csharp
public class Result<T>
{
    public bool IsSuccess { get; }
    public T? Value { get; }
    public string? Error { get; }
    public int StatusCode { get; }

    private Result(T value) { IsSuccess = true; Value = value; StatusCode = 200; }
    private Result(string error, int statusCode) { IsSuccess = false; Error = error; StatusCode = statusCode; }

    public static Result<T> Success(T value) => new(value);
    public static Result<T> Failure(string error, int statusCode = 400) => new(error, statusCode);
    public static Result<T> NotFound(string message = "Not found") => new(message, 404);
    public static Result<T> Unauthorized(string message = "Unauthorized") => new(message, 401);
}
```

---

## Auth

### AuthController endpoints:
- `POST /api/auth/register` — реєстрація
- `POST /api/auth/login` — логін
- `POST /api/auth/refresh` — refresh access token
- `POST /api/auth/logout` — revoke refresh token
- `PUT /api/auth/fcm-token` — оновити FCM токен

### JWT налаштування:
- Access token TTL: 15 хвилин
- Refresh token TTL: 30 днів
- Зберігати в `appsettings.json`: `Jwt:Secret`, `Jwt:Issuer`, `Jwt:Audience`
- Refresh tokens зберігаються в БД, при logout — revoke

---

## SignalR Hub

В `CouplesApp.API/Hubs/CoupleHub.cs`:
```csharp
[Authorize]
public class CoupleHub : Hub
{
    public async Task JoinCoupleGroup(string coupleId)
    public async Task LeaveCoupleGroup(string coupleId)
}
```

Events для надсилання партнеру:
- `EventRequestCreated`
- `EventRequestUpdated`
- `CalendarEventCreated`
- `CalendarEventUpdated`
- `AppreciationCreated`
- `ConflictCreated`
- `ReminderTriggered`

---

## Interfaces

В `CouplesApp.Application/Common/Interfaces/`:

```csharp
// IRepository.cs — generic repository
public interface IRepository<T> where T : BaseEntity
{
    Task<T?> GetByIdAsync(Guid id);
    Task<IEnumerable<T>> GetAllAsync();
    Task<T> AddAsync(T entity);
    Task UpdateAsync(T entity);
    Task DeleteAsync(T entity);
}

// INotificationService.cs
public interface INotificationService
{
    Task SendPushAsync(string fcmToken, string title, string body, object? data = null);
    Task SendToPartnerAsync(Guid coupleId, Guid senderUserId, string title, string body, object? data = null);
}

// IAiService.cs
public interface IAiService
{
    Task<string> GenerateDateIdeaAsync(string? preferences = null);
}
```

---

## Program.cs

Налаштуй:
- JWT Bearer authentication
- SignalR (`/hubs/couple`)
- Swagger з JWT support
- CORS для Flutter dev (будь-який origin)
- Exception handling middleware
- Health check endpoint `GET /health`
- `app.MapControllers()`

---

## appsettings.json структура

```json
{
  "ConnectionStrings": {
    "Default": "Host=localhost;Database=couples_db;Username=couples;Password=yourpassword"
  },
  "Jwt": {
    "Secret": "your-super-secret-key-min-32-chars",
    "Issuer": "CouplesApp",
    "Audience": "CouplesApp"
  },
  "Firebase": {
    "ServiceAccountPath": "firebase-service-account.json"
  },
  "Anthropic": {
    "ApiKey": "your-claude-api-key"
  }
}
```

---

## Вимоги до коду

- Всі публічні методи — async
- Validation через DataAnnotations або FluentValidation на DTOs
- Логування через `ILogger<T>` — в кожному сервісі
- Всі контролери повертають `IActionResult` з правильними HTTP статусами
- XML-коментарі на всіх публічних endpoints (для Swagger)
