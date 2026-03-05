# Feature Prompt — Conflict Points

## Контекст

Couples App. .NET 8 + Flutter + Riverpod + SignalR.
Реалізуй фічу **Conflict Points** — простір де партнери можуть записувати речі, які їх турбують або конфліктні ситуації. Мета — не нагнітати, а фіксувати і вирішувати. Інтерфейс має бути спокійним, не агресивним.

---

## Backend (.NET)

### Endpoints
```
GET    /api/conflicts?resolved=false|true|all
POST   /api/conflicts
PATCH  /api/conflicts/{id}/resolve
DELETE /api/conflicts/{id}
```

### Commands / Queries

**CreateConflictPointCommand:**
- Зберегти `resolvedAt = null`
- Push партнеру (soft tone): "🌿 {fromName} хоче обговорити: {trigger}"
- SignalR: `ConflictCreated`
- **Важливо:** push надсилається, але не агресивно — тон "хоче поговорити"

**ResolveConflictPointCommand:**
- Будь-який член пари може позначити resolved
- Встановити `ResolvedAt = DateTime.UtcNow`
- Push автору (якщо резолвить партнер): "✅ {partnerName} позначив як вирішено"

**DeleteConflictPointCommand:**
- Тільки автор

**GetConflictPointsQuery:**
- `resolved=false` → тільки активні
- `resolved=true` → вирішені
- `all` → всі
- Сортування: нерозвязані перші, потім за CreatedAt DESC

### DTOs
```csharp
public record ConflictPointDto(
    Guid Id,
    string Trigger,
    string? Description,
    Guid ReportedByUserId,
    string ReportedByName,
    bool IsResolved,
    DateTime? ResolvedAt,
    DateTime CreatedAt
);

public record CreateConflictPointRequest(
    string Trigger,
    string? Description
);
```

---

## Flutter

### Модель
```dart
@freezed
class ConflictPointModel with _$ConflictPointModel {
  const factory ConflictPointModel({
    required String id,
    required String trigger,
    String? description,
    required String reportedByUserId,
    required String reportedByName,
    DateTime? resolvedAt,
    required DateTime createdAt,
  }) = _ConflictPointModel;

  bool get isResolved => resolvedAt != null;

  factory ConflictPointModel.fromJson(Map<String, dynamic> json) =>
      _$ConflictPointModelFromJson(json);
}
```

### Provider
```dart
@riverpod
class ConflictsNotifier extends _$ConflictsNotifier {
  // state: AsyncValue<List<ConflictPointModel>>
  // load({bool? resolved})
  // create(String trigger, String? description)
  // resolve(String id)
  // delete(String id)
  // Слухати SignalR: onConflictCreated
}
```

### UI — ConflictsScreen

**Layout:**
- Заголовок: "Спільний простір 🌿" (м'який тон, не "Конфлікти")
- TabBar: "Активні" | "Вирішені"
- FAB → `AddConflictBottomSheet`

**ConflictCard (Активний):**
- 🌿 іконка (зелена/м'яка)
- Trigger (жирним) — коротко що трігернуло
- Description — додаткові деталі
- Хто зафіксував (аватар + ім'я)
- Дата
- Кнопка "Позначити вирішеним ✅" (видима обом)
- Swipe to delete (тільки автор)

**ConflictCard (Вирішений):**
- ✅ іконка (зелена)
- Сірий/напівпрозорий стиль
- Дата вирішення

**AddConflictBottomSheet:**
- Заголовок: "Що тебе турбує?"
- Підзаголовок (сірим дрібним): "Запиши спокійно — це допоможе обговорити разом"
- Поле "Тригер" (required, max 200 символів): "Коротко — що сталося або що турбує"
- Поле "Деталі" (optional, multiline): "Розкажи більше якщо хочеш"
- Кнопка "Зафіксувати 🌿"

---

## Tone Guidelines (важливо!)

Ця фіча чутлива. Дотримуйся:
- **Жодних агресивних слів** в UI: не "скарга", не "проблема", не "конфлікт" — краще "турбує", "хочу обговорити", "зафіксувати"
- **Іконки м'які**: 🌿, 💬, 🤍 — не ⚠️, не 💥
- **Push нотифікації** — завжди в тоні "хоче поговорити", не "скаржиться на тебе"
- **Після resolve** — маленька анімація: ✅ + "Разом впорались 🤍"

---

## Поведінка

- По дефолту показувати "Активні"
- Empty state активних: "Все добре! Немає нічого що потребує уваги 🌿"
- Empty state вирішених: "Вирішені питання з'являться тут ✅"
- Confirm dialog перед resolve: "Позначити як вирішено? Це означає що питання закрите."
- При resolve партнером — оновити список без перезавантаження
