# Feature Prompt — Appreciation Notes

## Контекст

Couples App. .NET 8 + Flutter + Riverpod + SignalR.
Реалізуй фічу **Appreciation Notes** — простір де партнери можуть залишати позитивні нотатки один одному: подяки, компліменти, відмітки приємних речей що партнер зробив.

---

## Backend (.NET)

### Endpoints
```
GET    /api/appreciation?direction=received|sent|all
POST   /api/appreciation
DELETE /api/appreciation/{id}
```

### Commands / Queries

**CreateAppreciationNoteCommand:**
- `fromUserId` = current user
- `toUserId` = partner (отримати з couple)
- Push партнеру: "💛 {fromName}: {text перші 50 символів}"
- SignalR: `AppreciationCreated`

**DeleteAppreciationNoteCommand:**
- Тільки автор може видалити

**GetAppreciationNotesQuery:**
- `direction`:
  - `received` → notes де `toUserId == currentUser`
  - `sent` → notes де `fromUserId == currentUser`
  - `all` → всі записи пари
- Відсортовані за `CreatedAt DESC`

### DTOs
```csharp
public record AppreciationNoteDto(
    Guid Id,
    string Text,
    string Category,         // "Words" | "Actions" | "Gifts" | "Time" | "Touch"
    Guid FromUserId,
    string FromUserName,
    string? FromUserAvatarUrl,
    Guid ToUserId,
    string ToUserName,
    DateTime CreatedAt
);

public record CreateAppreciationNoteRequest(
    string Text,
    string Category
);
```

---

## Flutter

### Модель
```dart
enum AppreciationCategory {
  words,    // Слова підтримки
  actions,  // Вчинки
  gifts,    // Подарунки
  time,     // Спільний час
  touch,    // Дотик / фізична близькість
}

@freezed
class AppreciationNoteModel with _$AppreciationNoteModel {
  const factory AppreciationNoteModel({
    required String id,
    required String text,
    required AppreciationCategory category,
    required String fromUserId,
    required String fromUserName,
    String? fromUserAvatarUrl,
    required String toUserId,
    required String toUserName,
    required DateTime createdAt,
  }) = _AppreciationNoteModel;

  factory AppreciationNoteModel.fromJson(Map<String, dynamic> json) =>
      _$AppreciationNoteModelFromJson(json);
}
```

### Provider
```dart
@riverpod
class AppreciationNotifier extends _$AppreciationNotifier {
  // state: AsyncValue<List<AppreciationNoteModel>>
  // load({AppreciationDirection direction = AppreciationDirection.all})
  // create(String text, AppreciationCategory category)
  // delete(String id)
  // Слухати SignalR: onAppreciationCreated
}
```

### UI — AppreciationScreen

**Layout:**
- Заголовок: "Подяки & компліменти 💛"
- Filter chips вгорі: Всі | Отримані | Надіслані
- Стрічка карток (masonry або simple list)
- FAB → `AddAppreciationBottomSheet`

**AppreciationCard:**
- Category icon + назва (наприклад 🗣️ Слова, 🤝 Вчинки, 🎁 Подарунки, ⏰ Час, 🤗 Дотик)
- Текст нотатки
- Від кого → кому (аватари)
- Дата
- Якщо це "received" — легка анімація ❤️ при появі
- Swipe to delete тільки якщо fromUserId == currentUserId

**AddAppreciationBottomSheet:**
- Категорія: горизонтальний скролл з 5 chip-кнопками (з іконками та назвами)
- Текстове поле: "Що хочеш відзначити?" (multiline, max 500 символів)
- Лічильник символів
- Кнопка "Надіслати 💛"

---

## Категорії (5 мов кохання)

| Key | Emoji | UA назва | Підказка |
|-----|-------|---------|---------|
| Words | 🗣️ | Слова | Компліменти, подяки, підтримка |
| Actions | 🤝 | Вчинки | Зробив щось приємне |
| Gifts | 🎁 | Подарунки | Приніс/купив щось |
| Time | ⏰ | Час | Провели час разом |
| Touch | 🤗 | Близькість | Обійми, ніжність |

---

## Поведінка

- Empty state: "Тут з'являться ваші подяки. Почни першим! 💛"
- Нові отримані нотатки — з'являються з анімацією зверху (через SignalR)
- Після відправки — показати success toast: "Надіслано партнеру 💛"
- Якщо текст > 500 символів — заблокувати відправку
