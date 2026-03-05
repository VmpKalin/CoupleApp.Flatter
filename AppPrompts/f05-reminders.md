# Feature Prompt — Reminders

## Контекст

Couples App. .NET 8 + Flutter + Riverpod.
Реалізуй фічу **Reminders** — нагадування типу "купи квіти", "запланувати побачення", "річниця". З підтримкою рекурентних нагадувань і push-нотифікацій.

---

## Backend (.NET)

### Endpoints
```
GET    /api/reminders
POST   /api/reminders
PUT    /api/reminders/{id}
DELETE /api/reminders/{id}
```

### Background Service — ReminderWorker

Створи `IHostedService` в `CouplesApp.Infrastructure/Services/ReminderWorker.cs`:

```csharp
// Запускати кожну хвилину
// 1. Знайти Reminders де RemindAt <= DateTime.UtcNow && IsSent == false
// 2. Для кожного:
//    a. Відправити push обом партнерам пари
//    b. SignalR: ReminderTriggered
//    c. Встановити IsSent = true
//    d. Якщо IsRecurring — обчислити наступну дату через RecurrenceRule і створити новий Reminder
// 3. Логувати кількість оброблених
```

Для розбору RecurrenceRule (RRULE) використовуй NuGet пакет `Ical.Net`.

### Commands / Queries

**CreateReminderCommand:**
- Валідація: `RemindAt` > `DateTime.UtcNow`
- Для `Anniversary` type — автоматично встановити `IsRecurring = true`, `RecurrenceRule = "FREQ=YEARLY"`

**UpdateReminderCommand:**
- Якщо змінили `RemindAt` або `RecurrenceRule` → скинути `IsSent = false`

**GetRemindersQuery:**
- Повернути майбутні нагадування (RemindAt > now) відсортовані за RemindAt ASC
- + останні 5 надісланих (IsSent = true) для history

### DTOs
```csharp
public record ReminderDto(
    Guid Id,
    string Type,              // "Flowers" | "Date" | "Anniversary" | "Custom"
    string Title,
    DateTime RemindAt,
    bool IsRecurring,
    string? RecurrenceRule,
    bool IsSent,
    Guid CreatedByUserId,
    string CreatedByName,
    DateTime CreatedAt
);

public record CreateReminderRequest(
    string Type,
    string Title,
    DateTime RemindAt,
    bool IsRecurring,
    string? RecurrenceRule
);
```

### Push тексти
- Flowers: "💐 Час купити квіти!"
- Date: "💑 Нагадування: {title}"
- Anniversary: "🎉 Особлива дата: {title}"
- Custom: "🔔 {title}"

---

## Flutter

### Модель
```dart
enum ReminderType { flowers, date, anniversary, custom }

extension ReminderTypeX on ReminderType {
  String get emoji => switch (this) {
    ReminderType.flowers => '💐',
    ReminderType.date => '💑',
    ReminderType.anniversary => '🎉',
    ReminderType.custom => '🔔',
  };

  String get label => switch (this) {
    ReminderType.flowers => 'Квіти',
    ReminderType.date => 'Побачення',
    ReminderType.anniversary => 'Річниця',
    ReminderType.custom => 'Інше',
  };
}

@freezed
class ReminderModel with _$ReminderModel {
  const factory ReminderModel({
    required String id,
    required ReminderType type,
    required String title,
    required DateTime remindAt,
    required bool isRecurring,
    String? recurrenceRule,
    required bool isSent,
    required String createdByUserId,
    required String createdByName,
    required DateTime createdAt,
  }) = _ReminderModel;

  factory ReminderModel.fromJson(Map<String, dynamic> json) =>
      _$ReminderModelFromJson(json);
}
```

### Provider
```dart
@riverpod
class RemindersNotifier extends _$RemindersNotifier {
  // state: AsyncValue<List<ReminderModel>>
  // load()
  // create(CreateReminderRequest req)
  // update(String id, CreateReminderRequest req)
  // delete(String id)
}
```

### UI — RemindersScreen

**Layout:**
- Заголовок: "Нагадування 🔔"
- Секція "Майбутні" — список активних нагадувань
- Секція "Надіслані" — останні 5 (collapsed по дефолту)
- FAB → `CreateReminderBottomSheet`

**ReminderCard:**
- Велика іконка типу (emoji)
- Title
- Дата і час нагадування
- Якщо recurring — бейдж "🔄 Повторюється"
- До якої дати залишилось: "через 3 дні" або "завтра" або "сьогодні!"
- Swipe to delete

**CreateReminderBottomSheet:**
- 4 type кнопки (grid 2x2) з emoji + назвою
- Поле Title (pre-filled для Flowers: "Купити квіти", для Date: "Побачення")
- DateTime picker — дата + час
- Toggle "Повторювати щороку" (для Anniversary вмикається автоматично і блокується)
- Кнопка "Додати 🔔"

---

## Recurrence Rules

Підтримай три варіанти в UI:
- `FREQ=YEARLY` — щороку (для Anniversary та Flowers)
- `FREQ=MONTHLY` — щомісяця
- Без повторення

---

## Local Notifications (Flutter)

Додатково до push (FCM), налаштуй локальні нотифікації через `flutter_local_notifications`:
- При створенні reminder → запланувати локальну нотифікацію на `RemindAt`
- При видаленні → скасувати локальну нотифікацію
- Локальна нотифікація — fallback якщо немає інтернету

---

## Поведінка

- "Сьогодні" нагадування — виділяти червоним або спеціальним бейджем
- Empty state: "Немає нагадувань. Додай щось важливе! 🔔"
- Після тригеру нагадування (SignalR) — показати in-app banner з title
