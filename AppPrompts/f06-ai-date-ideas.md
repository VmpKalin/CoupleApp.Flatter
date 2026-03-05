# Feature Prompt — AI Date Ideas

## Контекст

Couples App. .NET 8 + Flutter + Riverpod.
Реалізуй фічу **AI Date Ideas** — генерація ідей для побачень через Claude API (Anthropic). Підтримує генерацію з уподобаннями або без.

---

## Backend (.NET)

### Endpoint
```
POST /api/ai/date-idea
```

### Request / Response
```csharp
public record DateIdeaRequest(
    string? Preferences,   // необов'язково
    string? Budget,        // "low" | "medium" | "high"
    string? Season,        // "spring" | "summer" | "autumn" | "winter"
    string? Duration       // "2h" | "half-day" | "full-day" | "weekend"
);

public record DateIdeaResponse(
    string Idea,           // Markdown текст з ідеєю
    string Title,          // Короткий заголовок
    List<string> Tags      // ["outdoor", "romantic", "budget-friendly"]
);
```

### ClaudeAiService

В `CouplesApp.Infrastructure/Services/ClaudeAiService.cs`:

```csharp
public class ClaudeAiService : IAiService
{
    // Використовувати HttpClient для POST до https://api.anthropic.com/v1/messages
    // Заголовки:
    //   x-api-key: {AnthropicApiKey}
    //   anthropic-version: 2023-06-01
    //   content-type: application/json
    // Model: claude-opus-4-5
    // Max tokens: 1024
}
```

**System prompt:**
```
Ти — романтичний помічник для пар. Генеруй ідеї для побачень.
Відповідай ТІЛЬКИ у форматі JSON:
{
  "title": "Коротка назва ідеї (до 50 символів)",
  "idea": "Розгорнутий опис з деталями (markdown, 150-300 слів)",
  "tags": ["tag1", "tag2", "tag3"]
}

Правила:
- Ідеї мають бути конкретними і реалістичними
- Враховуй вподобання якщо передані
- Додавай практичні деталі: де, що взяти, як підготуватись
- Використовуй емодзі для атмосфери
- Відповідай українською мовою
```

**User prompt (динамічний):**
```
Придумай ідею для побачення.
{якщо є preferences: Вподобання пари: {preferences}}
{якщо є budget: Бюджет: low=до 500грн / medium=500-2000грн / high=без обмежень}
{якщо є season: Пора року: {season}}
{якщо є duration: Тривалість: {duration}}
```

### Кешування

Додай простий in-memory кеш (IMemoryCache) — кешувати останні 20 ідей на 1 годину щоб не спамити API. Cache key = hash від параметрів запиту.

---

## Flutter

### Модель
```dart
@freezed
class DateIdeaModel with _$DateIdeaModel {
  const factory DateIdeaModel({
    required String title,
    required String idea,
    required List<String> tags,
  }) = _DateIdeaModel;

  factory DateIdeaModel.fromJson(Map<String, dynamic> json) =>
      _$DateIdeaModelFromJson(json);
}

@freezed
class DateIdeaRequest with _$DateIdeaRequest {
  const factory DateIdeaRequest({
    String? preferences,
    String? budget,
    String? season,
    String? duration,
  }) = _DateIdeaRequest;

  Map<String, dynamic> toJson() => _$DateIdeaRequestToJson(this);
}
```

### Provider
```dart
@riverpod
class DateIdeaNotifier extends _$DateIdeaNotifier {
  // state: AsyncValue<DateIdeaModel?>  (null = ще не генерували)
  // generate(DateIdeaRequest request)
  // savedIdeas: список збережених ідей (локально в Isar)
  // saveIdea(DateIdeaModel idea)
  // deleteSavedIdea(String id)
}
```

### UI — DateIdeasScreen

**Layout — три секції:**

#### 1. Генератор (вгорі)
- Заголовок: "Ідеї для побачень ✨"
- Кнопки-фільтри в рядках:
  ```
  Бюджет:    [💰 Скромно] [💸 Середньо] [💎 На широку ногу]
  Сезон:     [🌸 Весна] [☀️ Літо] [🍂 Осінь] [❄️ Зима]
  Час:       [⏰ 2 год] [🌅 Пів дня] [📅 Цілий день] [🏕️ Вікенд]
  ```
- Текстове поле: "Ваші вподобання (опціонально)" — multiline, placeholder: "наприклад: любимо природу, є авто, не любимо гучних місць"
- Велика кнопка з градієнтом: "✨ Згенерувати ідею"

#### 2. Результат (з'являється після генерації)
- Loading state: shimmer + текст "Думаємо над ідеєю... 💭"
- Картка з ідеєю:
  - Title (великий, жирний)
  - Tags (chips)
  - Idea text (markdown rendering)
  - Дві кнопки: "🔄 Ще ідея" | "💾 Зберегти"
  - Кнопка "📅 Додати в календар" (відкрити CreateEventBottomSheet з title)

#### 3. Збережені ідеї (знизу, collapsible)
- Заголовок: "Збережені 💾"
- Горизонтальний скролл карток
- Кожна картка: title + перший тег + кнопка видалення

---

## Поведінка

- Фільтри — всі опціональні, без фільтрів → повністю рандомна ідея
- При генерації — заблокувати кнопку і показати loading
- Error state: "Не вдалось отримати ідею. Спробуй ще раз 🔄"
- Збережені ідеї — зберігати локально (Isar), максимум 50
- При кліку на збережену ідею → показати повний текст в bottom sheet
