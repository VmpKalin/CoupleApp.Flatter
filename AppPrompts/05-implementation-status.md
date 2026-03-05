# Couples App Flutter — Статус імплементації

> Оновлено: 2026-03-05
> Статус аналізу: **0 errors, 0 warnings** (`flutter analyze`)

---

## Загальна статистика

| Метрика | Значення |
|---------|---------|
| Файлів у `lib/` | 62 |
| Рядків коду (приблизно) | ~10,000 |
| Features | 9 (auth, pairing, home, calendar, event_requests, appreciation, conflicts, reminders, ai_ideas) |
| Screens | 16 |
| Providers (StateNotifier) | 9 |
| API клієнти (Dio) | 7 |
| Domain моделі | 12 |

---

## Легенда статусів

| Статус | Опис |
|--------|------|
| ✅ ГОТОВО | Повна імплементація, структура + логіка + UI |
| 🔧 SCAFFOLD | Структура і UI готові, потрібен backend для тестування |
| ⏳ ПОТРІБНО | Ще не імплементовано |

---

## Структура проекту

```
lib/
├── main.dart                    ✅ Entry point, ProviderScope
├── app.dart                     ✅ MaterialApp.router, теми, роутер
│
├── core/
│   ├── api/
│   │   ├── api_client.dart      ✅ Dio + interceptors, timeout 10s/30s
│   │   ├── api_interceptors.dart ✅ AuthInterceptor + TokenRefreshInterceptor
│   │   └── endpoints.dart       🔧 Всі endpoints, потрібно baseUrl
│   ├── auth/
│   │   └── auth_provider.dart   ✅ UserModel, AuthState (можна видалити — дублює features/auth)
│   ├── router/
│   │   └── app_router.dart      ✅ GoRouter, redirect, StatefulShellRoute
│   ├── theme/
│   │   ├── app_theme.dart       ✅ Light + Dark теми, Material 3
│   │   ├── app_colors.dart      ✅ Рожево-фіолетова палітра
│   │   └── app_text_styles.dart ✅ Nunito шрифт, всі стилі
│   ├── signalr/
│   │   └── signalr_service.dart ✅ SignalR хаб, reconnect, 8 event streams
│   └── utils/
│       ├── date_utils.dart      ✅ Формати дат, timeAgo, українська локаль
│       └── extensions.dart      ✅ String, DateTime, BuildContext extensions
│
└── features/
    ├── auth/                    → див. деталі нижче
    ├── pairing/                 → див. деталі нижче
    ├── home/                    → див. деталі нижче
    ├── calendar/                → див. деталі нижче
    ├── event_requests/          → див. деталі нижче
    ├── appreciation/            → див. деталі нижче
    ├── conflicts/               → див. деталі нижче
    ├── reminders/               → див. деталі нижче
    └── ai_ideas/                → див. деталі нижче
```

---

## Деталі по кожній фічі

### 🔐 Auth (Автентифікація)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/user_model.dart` | ✅ | 73 | UserModel з fromJson/toJson/copyWith |
| `domain/models/auth_response.dart` | ✅ | 30 | AuthResponse (accessToken, refreshToken, user) |
| `domain/models/login_request.dart` | ✅ | 17 | LoginRequest з toJson |
| `domain/models/register_request.dart` | ✅ | 20 | RegisterRequest з toJson |
| `data/auth_api.dart` | ✅ | 50 | Dio API: register, login, refresh, logout, fcmToken |
| `data/auth_local_storage.dart` | ✅ | 54 | FlutterSecureStorage: tokens + user |
| `presentation/providers/auth_provider.dart` | ✅ | 216 | AuthNotifier: login, register, logout, checkAuth, refreshToken |
| `presentation/screens/login_screen.dart` | ✅ | 314 | Email/Password, gradient кнопка, валідація, error snackbar |
| `presentation/screens/register_screen.dart` | ✅ | 377 | DisplayName/Email/Password/Confirm, валідація |

**Що працює:**
- Повний auth flow: login → зберігання токенів → перевірка при запуску
- Redirect логіка в роутері: без токена → `/login`
- Обробка помилок з українськими повідомленнями
- Auto-refresh token через interceptor

**Що потрібно для запуску:**
- Реальний backend з endpoint'ами `/auth/register`, `/auth/login`, `/auth/refresh`
- Встановити `Endpoints.baseUrl` на реальну адресу сервера

---

### 🤝 Pairing (З'єднання пар)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/pairing_status.dart` | ✅ | 33 | PairingStatus (isPaired, coupleId, partner) |
| `domain/models/invite_code_response.dart` | ✅ | 24 | InviteCodeResponse (inviteCode, expiresAt) |
| `domain/models/pairing_join_response.dart` | ✅ | 19 | PairingJoinResponse (coupleId, partner) |
| `data/pairing_api.dart` | ✅ | 30 | API: createInviteCode, joinWithCode, getStatus |
| `presentation/providers/pairing_provider.dart` | ✅ | 161 | PairingNotifier: create, join, checkStatus |
| `presentation/screens/pairing_screen.dart` | ✅ | 204 | Дві картки: "Запросити"/"Ввести код" |
| `presentation/screens/create_pair_screen.dart` | ✅ | 405 | Invite code з пробілом, countdown, share |
| `presentation/screens/join_pair_screen.dart` | ✅ | 298 | Поле вводу коду, кнопка Join |

**Що працює:**
- UI повністю реалізований з анімаціями
- Генерація коду, відображення з countdown (24 год)
- Копіювання та Share коду через share_plus
- Redirect: без пари → `/pairing`, з парою → `/calendar`

**Що потрібно:**
- Backend endpoint'и `/pairing/create`, `/pairing/join`, `/pairing/status`
- Після join — оновлення user.coupleId через auth provider

---

### 🏠 Home (Головна + Навігація)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `presentation/screens/home_screen.dart` | ✅ | ~490 | Bottom nav (5 tabs) + HomeFeedScreen |
| `presentation/screens/more_screen.dart` | ✅ | 136 | Grid: Конфлікти, Нагадування, AI Ідеї, Налаштування |
| `presentation/screens/settings_screen.dart` | ✅ | 192 | Профіль, тема, сповіщення, logout |

**Що працює:**
- 5-tab bottom navigation з floating дизайном
- Центральна кнопка 🏠 з градієнтом (збільшена)
- HomeFeed: привітання, quick stats, preview карток
- More: grid з навігацією на підсторінки
- Settings: профіль, logout з confirmation

**Bottom Navigation tabs:**
1. 📅 Календар → `/calendar`
2. 💌 Запити → `/requests`
3. 🏠 Home (центр, більша) → `/home-feed`
4. 💛 Подяки → `/appreciation`
5. ⚙️ Більше → `/more`

---

### 📅 Calendar (Спільний календар)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/calendar_event_model.dart` | ✅ | 115 | CalendarEventModel + CreateCalendarEventRequest |
| `data/calendar_api.dart` | ✅ | 66 | getEvents, createEvent, updateEvent, deleteEvent |
| `presentation/providers/calendar_provider.dart` | ✅ | 156 | CalendarNotifier + SignalR hooks |
| `presentation/screens/calendar_screen.dart` | ✅ | 355 | TableCalendar + event list + FAB |
| `presentation/screens/event_detail_screen.dart` | ✅ | 399 | CreateEventBottomSheet: title, date, time, color picker |

**Що працює:**
- TableCalendar з маркерами подій
- Вибір дня → список подій
- FAB → bottom sheet створення події
- 6 preset кольорів з анімованим вибором
- All-day toggle, date/time pickers
- Swipe-to-delete (тільки автор)
- SignalR hooks для real-time оновлень

---

### 💌 Event Requests (Пропозиції подій)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/event_request_model.dart` | ✅ | 79 | EventRequestModel + status helpers |
| `data/event_requests_api.dart` | ✅ | 56 | getRequests, createRequest, respond, deleteRequest |
| `presentation/providers/event_requests_provider.dart` | ✅ | 126 | EventRequestsNotifier + SignalR |
| `presentation/screens/requests_screen.dart` | ✅ | 439 | TabBar: Вхідні/Мої, Accept/Decline кнопки |
| `presentation/screens/create_request_screen.dart` | ✅ | 324 | Title, Description, Date picker |

**Що працює:**
- TabBar: "Вхідні" (від партнера) / "Мої" (надіслані)
- Вхідні: ✅ Прийняти / ❌ Відхилити кнопки з градієнтом
- Мої: status badges (🟡 Очікує / 🟢 Прийнято / 🔴 Відхилено)
- Swipe to delete (тільки pending власні)
- Confirmation dialog
- Empty states з українським текстом

---

### 💛 Appreciation (Подяки)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/appreciation_model.dart` | ✅ | 94 | AppreciationCategory enum + AppreciationNoteModel |
| `data/appreciation_api.dart` | ✅ | 38 | getNotes, createNote, deleteNote |
| `presentation/providers/appreciation_provider.dart` | ✅ | 89 | AppreciationNotifier |
| `presentation/screens/appreciation_screen.dart` | ✅ | 295 | Filter chips + карточки + FAB |
| `presentation/screens/add_appreciation_screen.dart` | ✅ | 177 | 5 категорій + текст + лічильник (500 символів) |

**Що працює:**
- 5 категорій (мови кохання): 🗣️ Слова, 🤝 Вчинки, 🎁 Подарунки, ⏰ Час, 🤗 Близькість
- Filter chips: Всі / Отримані / Надіслані
- Карточки з emoji категорії, текст, від→кому
- Bottom sheet з горизонтальним скролом категорій
- Лічильник символів (max 500)
- Swipe to delete (тільки автор)

---

### 🌿 Conflicts (Спільний простір)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/conflict_model.dart` | ✅ | 75 | ConflictPointModel |
| `data/conflicts_api.dart` | ✅ | 45 | getConflicts, createConflict, resolveConflict, deleteConflict |
| `presentation/providers/conflicts_provider.dart` | ✅ | 104 | ConflictsNotifier |
| `presentation/screens/conflicts_screen.dart` | ✅ | 303 | TabBar: Активні/Вирішені |
| `presentation/screens/add_conflict_screen.dart` | ✅ | 190 | Тригер + опис, м'який тон |

**Що працює:**
- М'який тон: "Спільний простір 🌿", не "Конфлікти"
- TabBar: "Активні" / "Вирішені"
- Кнопка "Позначити вирішеним ✅"
- Вирішені — сірий/faded стиль
- Confirmation dialog перед resolve
- Bottom sheet з м'яким заголовком: "Що тебе турбує?"
- Empty state: "Все добре! Немає нічого що потребує уваги 🌿"

---

### 🔔 Reminders (Нагадування)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/reminder_model.dart` | ✅ | 135 | ReminderType enum + ReminderModel + countdown |
| `data/reminders_api.dart` | ✅ | 43 | getReminders, createReminder, updateReminder, deleteReminder |
| `presentation/providers/reminders_provider.dart` | ✅ | 98 | RemindersNotifier |
| `presentation/screens/reminders_screen.dart` | ✅ | 313 | Секції: Майбутні + Надіслані (collapsible) |
| `presentation/screens/create_reminder_screen.dart` | ✅ | 308 | 2x2 grid типів, DateTime picker, recurring toggle |

**Що працює:**
- 4 типи: 💐 Квіти, 💑 Побачення, 🎉 Річниця, 🔔 Інше
- Countdown: "через 3 дні", "завтра", "сьогодні!"
- Badge "🔄 Повторюється"
- Collapsed секція "Надіслані"
- Pre-filled назви для типів (Квіти: "Купити квіти")
- Toggle "Повторювати щороку"

---

### ✨ AI Date Ideas (Ідеї побачень)

| Файл | Статус | Рядків | Опис |
|------|--------|--------|------|
| `domain/models/date_idea_model.dart` | ✅ | 60 | DateIdeaModel + DateIdeaRequest |
| `data/ai_ideas_api.dart` | ✅ | 18 | generateIdea (POST) |
| `presentation/providers/ai_ideas_provider.dart` | ✅ | 78 | AiIdeasNotifier + savedIdeas |
| `presentation/screens/date_ideas_screen.dart` | ✅ | 367 | Фільтри + генерація + збережені |

**Що працює:**
- Фільтри: Бюджет (💰💸💎), Сезон (🌸☀️🍂❄️), Тривалість (⏰🌅📅🏕️)
- Текстове поле вподобань
- Gradient кнопка "✨ Згенерувати ідею"
- Shimmer loading: "Думаємо над ідеєю... 💭"
- Картка результату: title, tags chips, idea (markdown)
- Кнопки: "🔄 Ще ідея", "💾 Зберегти", "Поділитися"
- Збережені ідеї — горизонтальний скролл

---

## Навігація (GoRouter)

```
/login          → LoginScreen
/register       → RegisterScreen
/pairing        → PairingScreen
/pairing/create → CreatePairScreen
/pairing/join   → JoinPairScreen
/conflicts      → ConflictsScreen       (full-screen з More)
/reminders      → RemindersScreen       (full-screen з More)
/ai-ideas       → DateIdeasScreen       (full-screen з More)
/settings       → SettingsScreen        (full-screen з More)

StatefulShellRoute (HomeScreen bottom nav):
  /calendar     → CalendarScreen         (tab 0: 📅)
  /requests     → RequestsScreen         (tab 1: 💌)
  /home-feed    → HomeFeedScreen         (tab 2: 🏠)
  /appreciation → AppreciationScreen     (tab 3: 💛)
  /more         → MoreScreen             (tab 4: ⚙️)
```

**Redirect logic:**
- `AuthStatus.initial/loading` → нічого (чекаємо)
- Не авторизований → `/login`
- Авторизований, на auth-сторінці → redirect до `/calendar` або `/pairing`
- Авторизований, без пари → `/pairing`
- Авторизований, з парою, на `/pairing` → `/calendar`

---

## Що НЕ імплементовано / потрібно зробити

### ⏳ Backend інтеграція
- [ ] Встановити реальний `Endpoints.baseUrl` замість `https://your-domain.com/api`
- [ ] Підключити Firebase (google-services.json / GoogleService-Info.plist)
- [ ] Налаштувати FCM для push-нотифікацій
- [ ] Підключити SignalR до реального хабу

### ⏳ Локальне сховище
- [ ] Isar/Hive для offline кешування подій, нагадувань
- [ ] Локальне збереження AI ідей (зараз лише in-memory в provider)
- [ ] Збереження вибраної теми (light/dark)

### ⏳ Локальні нотифікації
- [ ] flutter_local_notifications — планування нагадувань локально
- [ ] Fallback коли немає інтернету

### ⏳ Шрифти
- [ ] Завантажити Nunito шрифти в `assets/fonts/`
- [ ] Або замінити на Google Fonts package

### ⏳ Оптимізація
- [ ] Optimistic UI для створення/видалення (частково є)
- [ ] Pagination для великих списків
- [ ] Image caching для аватарів (cached_network_image підключений)

### ⏳ Тестування
- [ ] Unit тести для providers
- [ ] Widget тести для screens
- [ ] Integration тести для auth flow

### ⏳ Дрібниці
- [ ] Splash screen
- [ ] App icon
- [ ] Deeplinks
- [ ] Edit профілю / аватар
- [ ] Тема settings (зараз системна, перемикач є але не працює)
- [ ] Анімація після з'єднання пари (🎉)

---

## Залежності (pubspec.yaml)

| Пакет | Версія | Використовується |
|-------|--------|-----------------|
| go_router | ^14.8.1 | ✅ Навігація |
| flutter_riverpod | ^2.6.1 | ✅ State management |
| dio | ^5.7.0 | ✅ HTTP клієнт |
| flutter_secure_storage | ^9.2.4 | ✅ JWT токени |
| signalr_netcore | ^1.3.7 | ✅ Real-time |
| table_calendar | ^3.2.0 | ✅ Календар |
| shimmer | ^3.0.0 | ✅ Loading states |
| share_plus | ^10.1.4 | ✅ Share invite code / ideas |
| flutter_markdown | ^0.7.6 | ✅ AI ideas rendering |
| cached_network_image | ^3.4.1 | 🔧 Підключений, ще не використовується |
| firebase_core | ^3.12.1 | 🔧 Підключений, потребує конфігурації |
| firebase_messaging | ^15.2.4 | 🔧 Підключений, потребує конфігурації |
| flutter_local_notifications | ^18.0.1 | 🔧 Підключений, ще не використовується |
| shared_preferences | ^2.3.4 | 🔧 Підключений, ще не використовується |
| flutter_animate | ^4.5.2 | 🔧 Підключений, ще не використовується |
| freezed_annotation | ^2.4.4 | 🔧 Моделі як plain classes (можна мігрувати) |
| json_annotation | ^4.9.0 | 🔧 Підключений для майбутньої кодогенерації |

### Dev dependencies
| Пакет | Версія | Статус |
|-------|--------|--------|
| build_runner | ^2.4.14 | 🔧 Для кодогенерації (freezed/json) |
| freezed | ^2.5.7 | 🔧 Не використовується (моделі plain) |
| json_serializable | ^6.9.4 | 🔧 Не використовується (моделі plain) |
| riverpod_generator | ^2.6.3 | 🔧 Не використовується (providers ручні) |
| retrofit_generator | ^9.1.7 | 🔧 Не використовується (API ручні) |

---

## Як запустити

```bash
# 1. Встановити залежності
flutter pub get

# 2. (Опціонально) Завантажити шрифти Nunito
# Покласти в assets/fonts/ або видалити секцію fonts з pubspec.yaml

# 3. Встановити baseUrl
# Відредагувати lib/core/api/endpoints.dart → baseUrl

# 4. Запустити
flutter run

# 5. (Опціонально) Якщо міграція на Freezed:
dart run build_runner build --delete-conflicting-outputs
```

---

## Архітектура

```
┌─────────────────────────────────────────────────────┐
│                    Presentation                      │
│  Screens (ConsumerWidget/ConsumerStatefulWidget)     │
│  Bottom Sheets                                       │
├─────────────────────────────────────────────────────┤
│                    Providers                         │
│  StateNotifier<State> + Riverpod                     │
├─────────────────────────────────────────────────────┤
│                    Data Layer                        │
│  API (Dio) + LocalStorage (SecureStorage)            │
├─────────────────────────────────────────────────────┤
│                    Domain                            │
│  Models (plain Dart classes, fromJson/toJson)        │
├─────────────────────────────────────────────────────┤
│                    Core                              │
│  Router, Theme, API Client, SignalR, Utils           │
└─────────────────────────────────────────────────────┘
```
