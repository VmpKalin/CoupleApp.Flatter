# Cursor Prompt — Flutter Scaffold

## Задача

Створи повний Flutter проект для мобільного додатку для пар (Couples App).
Використовуй feature-first структуру, Riverpod для state management, GoRouter для навігації.

---

## pubspec.yaml залежності

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Navigation
  go_router: ^13.0.0

  # State management
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0

  # HTTP
  dio: ^5.4.0
  retrofit: ^4.1.0

  # Local storage
  flutter_secure_storage: ^9.0.0    # JWT tokens
  isar: ^3.1.0                      # Local cache
  isar_flutter_libs: ^3.1.0

  # Real-time
  signalr_netcore: ^1.3.0

  # Push notifications
  firebase_core: ^2.27.0
  firebase_messaging: ^14.7.0

  # UI
  table_calendar: ^3.0.9
  flutter_local_notifications: ^17.0.0
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0

  # Utils
  intl: ^0.19.0
  uuid: ^4.3.0
  equatable: ^2.0.5
  freezed_annotation: ^2.4.0
  json_annotation: ^4.8.0

dev_dependencies:
  build_runner: ^2.4.0
  freezed: ^2.4.0
  json_serializable: ^6.7.0
  riverpod_generator: ^2.3.0
  retrofit_generator: ^8.1.0
```

---

## Структура проекту

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── api/
│   │   ├── api_client.dart
│   │   ├── api_interceptors.dart
│   │   └── endpoints.dart
│   ├── auth/
│   │   ├── auth_repository.dart
│   │   └── auth_provider.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_text_styles.dart
│   ├── signalr/
│   │   └── signalr_service.dart
│   └── utils/
│       ├── date_utils.dart
│       └── extensions.dart
│
└── features/
    ├── auth/
    │   ├── data/
    │   │   ├── auth_api.dart           # Retrofit API
    │   │   └── auth_local_storage.dart # Secure storage
    │   ├── domain/
    │   │   └── models/
    │   │       ├── login_request.dart
    │   │       ├── register_request.dart
    │   │       └── auth_response.dart
    │   └── presentation/
    │       ├── providers/
    │       │   └── auth_provider.dart
    │       └── screens/
    │           ├── login_screen.dart
    │           └── register_screen.dart
    │
    ├── pairing/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       └── screens/
    │           ├── pairing_screen.dart      # Create або Join
    │           ├── create_pair_screen.dart  # Показує invite code
    │           └── join_pair_screen.dart    # Вводить invite code
    │
    ├── home/
    │   └── presentation/
    │       └── screens/
    │           └── home_screen.dart         # Bottom nav shell
    │
    ├── calendar/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       ├── providers/
    │       └── screens/
    │           ├── calendar_screen.dart
    │           └── event_detail_screen.dart
    │
    ├── event_requests/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       └── screens/
    │           ├── requests_screen.dart
    │           └── create_request_screen.dart
    │
    ├── appreciation/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       └── screens/
    │           ├── appreciation_screen.dart
    │           └── add_appreciation_screen.dart
    │
    ├── conflicts/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       └── screens/
    │           ├── conflicts_screen.dart
    │           └── add_conflict_screen.dart
    │
    ├── reminders/
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    │       └── screens/
    │           ├── reminders_screen.dart
    │           └── create_reminder_screen.dart
    │
    └── ai_ideas/
        └── presentation/
            └── screens/
                └── date_ideas_screen.dart
```

---

## Навігація (GoRouter)

```dart
// app_router.dart
final router = GoRouter(
  redirect: (context, state) {
    // Якщо не авторизований → /login
    // Якщо авторизований але немає пари → /pairing
    // Інакше → /home
  },
  routes: [
    GoRoute(path: '/login', ...),
    GoRoute(path: '/register', ...),
    GoRoute(path: '/pairing', ...),
    ShellRoute(           // Bottom navigation shell
      builder: HomeScreen,
      routes: [
        GoRoute(path: '/calendar', ...),
        GoRoute(path: '/requests', ...),
        GoRoute(path: '/appreciation', ...),
        GoRoute(path: '/conflicts', ...),
        GoRoute(path: '/reminders', ...),
      ],
    ),
  ],
);
```

---

## API Client (Dio)

```dart
// api_client.dart
// Налаштуй Dio з:
// - baseUrl з Environment або const
// - Interceptor для додавання Authorization: Bearer {accessToken}
// - Interceptor для auto-refresh: якщо 401 → refresh token → retry запит
// - Interceptor для логування в debug mode
// - Timeout: connectTimeout 10s, receiveTimeout 30s
```

---

## Auth Provider (Riverpod)

```dart
// Стан автентифікації
@riverpod
class AuthNotifier extends _$AuthNotifier {
  // state: AuthState (unauthenticated / authenticated / loading)
  // методи: login(), register(), logout(), refreshToken()
  // Зберігати токени в FlutterSecureStorage
}
```

---

## SignalR Service

```dart
// signalr_service.dart
class SignalRService {
  // connect(coupleId) — підключитись до хабу, join group
  // disconnect()
  // Стріми (StreamController) для кожного event типу:
  //   onEventRequestCreated
  //   onCalendarEventCreated
  //   onAppreciationCreated
  //   onConflictCreated
  //   onReminderTriggered
}
```

---

## Теми та стилі

Створи `AppTheme` з:
- Основний колір: рожево-фіолетовий градієнт (любов + романтика)
- Dark і Light теми
- Rounded corners скрізь (borderRadius: 16)
- Шрифт: Inter або Nunito
- Кнопки: elevated з градієнтом

---

## Home Screen (Bottom Navigation)

5 вкладок:
1. 📅 Calendar
2. 💌 Requests
3. 🏠 Home (central, більша іконка) — feed останніх подій
4. 💛 Appreciation
5. ⚙️ More (Conflicts, Reminders, AI Ideas, Settings)

---

## Моделі (Freezed)

Для кожної фічі створи freezed модель. Приклад:

```dart
@freezed
class CalendarEvent with _$CalendarEvent {
  const factory CalendarEvent({
    required String id,
    required String title,
    String? description,
    required DateTime startAt,
    DateTime? endAt,
    required bool isAllDay,
    String? color,
    required String createdByUserId,
  }) = _CalendarEvent;

  factory CalendarEvent.fromJson(Map<String, dynamic> json) =>
      _$CalendarEventFromJson(json);
}
```

Аналогічно для: EventRequest, AppreciationNote, ConflictPoint, Reminder, User, Couple.

---

## Вимоги до коду

- Всі screens — StatelessWidget + ConsumerWidget (Riverpod)
- Жодних setState() — тільки Riverpod providers
- Error handling: кожен provider має стан loading/data/error
- Loading states: Shimmer placeholder під час завантаження
- Empty states: гарні ілюстрації коли список порожній
- Всі date/time — в UTC на сервері, конвертувати в local на UI
