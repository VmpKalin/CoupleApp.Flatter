# Feature Prompt — Shared Calendar

## Контекст

Ми розробляємо додаток для пар (Couples App).
Стек: .NET 8 Minimal API (Clean Architecture) + Flutter (Riverpod, GoRouter, Freezed).
База: PostgreSQL + EF Core. Real-time: SignalR.

Базова структура проекту вже згенерована. Реалізуй фічу **Shared Calendar**.

---

## Backend (.NET)

### Endpoint'и
```
GET    /api/calendar/events?from=ISO8601&to=ISO8601
POST   /api/calendar/events
PUT    /api/calendar/events/{id}
DELETE /api/calendar/events/{id}
```

### Application Layer

Створи в `CouplesApp.Application/Features/Calendar/`:

**Commands:**
- `CreateCalendarEventCommand` + `CreateCalendarEventHandler`
  - Перевіряє що user belongs to a couple
  - Зберігає подію
  - Через `INotificationService` надсилає push партнеру: "📅 {userName} додав подію: {title}"
  - Через `ICoupleHubNotifier` надсилає SignalR event `CalendarEventCreated`

- `UpdateCalendarEventCommand` + `UpdateCalendarEventHandler`
  - Перевіряє що подія належить парі юзера (403 якщо ні)
  - SignalR: `CalendarEventUpdated`

- `DeleteCalendarEventCommand` + `DeleteCalendarEventHandler`
  - Тільки автор може видалити

**Queries:**
- `GetCalendarEventsQuery` + `GetCalendarEventsHandler`
  - Фільтрація за `from` і `to` датами
  - Повертає події відсортовані за `StartAt`

### DTOs
```csharp
public record CalendarEventDto(
    Guid Id,
    string Title,
    string? Description,
    DateTime StartAt,
    DateTime? EndAt,
    bool IsAllDay,
    string? Color,
    Guid CreatedByUserId,
    string CreatedByName,
    DateTime CreatedAt
);

public record CreateCalendarEventRequest(
    string Title,
    string? Description,
    DateTime StartAt,
    DateTime? EndAt,
    bool IsAllDay,
    string? Color
);
```

---

## Flutter

### Модель (Freezed)
```dart
@freezed
class CalendarEventModel with _$CalendarEventModel {
  const factory CalendarEventModel({
    required String id,
    required String title,
    String? description,
    required DateTime startAt,
    DateTime? endAt,
    required bool isAllDay,
    String? color,
    required String createdByUserId,
    required String createdByName,
    required DateTime createdAt,
  }) = _CalendarEventModel;

  factory CalendarEventModel.fromJson(Map<String, dynamic> json) =>
      _$CalendarEventModelFromJson(json);
}
```

### Provider
```dart
// calendar_provider.dart
@riverpod
class CalendarNotifier extends _$CalendarNotifier {
  // state: AsyncValue<List<CalendarEventModel>>
  // методи:
  //   loadEvents(DateTime from, DateTime to)
  //   createEvent(CreateEventRequest req)
  //   updateEvent(String id, CreateEventRequest req)
  //   deleteEvent(String id)
  //
  // Слухати SignalR events:
  //   onCalendarEventCreated → додати в список
  //   onCalendarEventUpdated → замінити в списку
}
```

### UI — CalendarScreen

Використовуй пакет `table_calendar`.

**Структура екрану:**
1. `TableCalendar` вгорі — показує маркери на датах де є події
2. Список подій нижче для вибраного дня
3. FAB кнопка → відкриває `CreateEventBottomSheet`

**CreateEventBottomSheet:**
- Поля: Title (required), Description, Date/Time picker, IsAllDay toggle, Color picker (6 preset кольорів)
- Кнопка Save → `calendarNotifier.createEvent()`

**EventCard:**
- Ліва кольорова смужка (color поля)
- Title + Description
- Час (або "Весь день")
- Аватар хто створив
- Swipe to delete (тільки якщо createdByUserId == currentUserId)

---

## Поведінка

- При відкритті Calendar screen — завантажувати події поточного місяця
- При зміні місяця — підвантажувати наступний/попередній
- Real-time: якщо партнер додає подію — вона з'являється без refresh (через SignalR)
- Якщо немає подій на день — показати empty state: "Немає подій. Додай щось! 📅"
- Оптимістичне оновлення: показати нову подію одразу, потім синхронізувати
