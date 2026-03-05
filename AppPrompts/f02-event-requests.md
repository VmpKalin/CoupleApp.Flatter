# Feature Prompt — Event Requests

## Контекст

Couples App. .NET 8 + Flutter + Riverpod + SignalR.
Базова структура вже є. Реалізуй фічу **Event Requests** — можливість запропонувати ідею події партнеру, який може прийняти або відхилити.

---

## Backend (.NET)

### Endpoints
```
GET    /api/event-requests?status=Pending|Accepted|Declined|All
POST   /api/event-requests
PATCH  /api/event-requests/{id}/respond
DELETE /api/event-requests/{id}
```

### Commands / Queries

**CreateEventRequestCommand:**
- Зберегти request зі статусом `Pending`
- Push партнеру: "💌 {userName} пропонує: {title}"
- SignalR: `EventRequestCreated`

**RespondToEventRequestCommand:**
- Приймає `id` та `status` (Accepted | Declined)
- Валідація: не можна відповідати на свій власний request (403)
- Встановити `RespondedAt = DateTime.UtcNow`
- Якщо `Accepted`:
  - Push автору: "✅ {partnerName} прийняв: {title}"
  - Опціонально: автоматично створити CalendarEvent з `ProposedDate` якщо вона є
- Якщо `Declined`:
  - Push автору: "❌ {partnerName} відхилив: {title}"
- SignalR: `EventRequestUpdated`

**DeleteEventRequestCommand:**
- Тільки автор може видалити
- Тільки якщо статус `Pending`

**GetEventRequestsQuery:**
- Фільтрація за status (опціонально)
- Відсортовані: Pending першими, потім за `CreatedAt` DESC

### DTOs
```csharp
public record EventRequestDto(
    Guid Id,
    string Title,
    string? Description,
    DateTime? ProposedDate,
    string Status,           // "Pending" | "Accepted" | "Declined"
    Guid ProposedByUserId,
    string ProposedByName,
    DateTime CreatedAt,
    DateTime? RespondedAt
);

public record CreateEventRequestRequest(
    string Title,
    string? Description,
    DateTime? ProposedDate
);

public record RespondToEventRequestRequest(
    string Status  // "Accepted" або "Declined"
);
```

---

## Flutter

### Модель
```dart
@freezed
class EventRequestModel with _$EventRequestModel {
  const factory EventRequestModel({
    required String id,
    required String title,
    String? description,
    DateTime? proposedDate,
    required String status,  // pending | accepted | declined
    required String proposedByUserId,
    required String proposedByName,
    required DateTime createdAt,
    DateTime? respondedAt,
  }) = _EventRequestModel;

  factory EventRequestModel.fromJson(Map<String, dynamic> json) =>
      _$EventRequestModelFromJson(json);
}

extension EventRequestStatusX on EventRequestModel {
  bool get isPending => status == 'Pending';
  bool get isAccepted => status == 'Accepted';
  bool get isDeclined => status == 'Declined';
}
```

### Provider
```dart
@riverpod
class EventRequestsNotifier extends _$EventRequestsNotifier {
  // state: AsyncValue<List<EventRequestModel>>
  // loadRequests({String? status})
  // createRequest(String title, String? description, DateTime? proposedDate)
  // respond(String id, String status)
  // deleteRequest(String id)
  // Слухати SignalR: onEventRequestCreated, onEventRequestUpdated
}
```

### UI — RequestsScreen

**Layout:**
- TabBar з двома вкладками: "Вхідні" (від партнера, pending) | "Мої" (надіслані мною)
- FAB → `CreateRequestBottomSheet`

**RequestCard (Вхідні — Pending):**
- Заголовок + опис
- Запропонована дата (якщо є)
- Від кого (аватар + ім'я)
- Дві кнопки внизу: ✅ Прийняти | ❌ Відхилити
- При натисканні — confirmation dialog

**RequestCard (Мої — будь-який статус):**
- Заголовок + опис
- Status badge: 🟡 Очікує / 🟢 Прийнято / 🔴 Відхилено
- Swipe to delete (тільки Pending)

**CreateRequestBottomSheet:**
- Title (required)
- Description (optional)
- Date/Time picker (optional, "Запропонована дата")
- Кнопка "Запропонувати 💌"

---

## Поведінка

- При прийнятті з датою — запитати юзера: "Додати в календар?"
- Empty state для Вхідних: "Від партнера поки немає пропозицій 💌"
- Empty state для Моїх: "Запропонуй щось цікаве партнеру!"
- Real-time: нові incoming requests з'являються одразу через SignalR
- При відповіді — оновити картку без перезавантаження списку
