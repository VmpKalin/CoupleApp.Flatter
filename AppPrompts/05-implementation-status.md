# Couples App Flutter — Implementation Status

> Updated: 2026-03-05
> Analysis status: **0 errors, 0 warnings** (`flutter analyze`)

---

## Overall statistics

| Metric | Value |
|---------|---------|
| Files in `lib/` | 62 |
| Lines of code (approx.) | ~10,000 |
| Features | 9 (auth, pairing, home, calendar, event_requests, appreciation, conflicts, reminders, ai_ideas) |
| Screens | 16 |
| Providers (StateNotifier) | 9 |
| API clients (Dio) | 7 |
| Domain models | 12 |

---

## Status legend

| Status | Description |
|--------|------|
| ✅ DONE | Full implementation, structure + logic + UI |
| 🔧 SCAFFOLD | Structure and UI are ready, backend needed for testing |
| ⏳ NEEDED | Not implemented yet |

---

## Project structure

```
lib/
├── main.dart                    ✅ Entry point, ProviderScope
├── app.dart                     ✅ MaterialApp.router, themes, router
│
├── core/
│   ├── api/
│   │   ├── api_client.dart      ✅ Dio + interceptors, timeout 10s/30s
│   │   ├── api_interceptors.dart ✅ AuthInterceptor + TokenRefreshInterceptor
│   │   └── endpoints.dart       🔧 All endpoints, baseUrl needed
│   ├── auth/
│   │   └── auth_provider.dart   ✅ UserModel, AuthState (can be deleted — duplicates features/auth)
│   ├── router/
│   │   └── app_router.dart      ✅ GoRouter, redirect, StatefulShellRoute
│   ├── theme/
│   │   ├── app_theme.dart       ✅ Light + Dark themes, Material 3
│   │   ├── app_colors.dart      ✅ Pink-purple palette
│   │   └── app_text_styles.dart ✅ Nunito font, all styles
│   ├── signalr/
│   │   └── signalr_service.dart ✅ SignalR hub, reconnect, 8 event streams
│   └── utils/
│       ├── date_utils.dart      ✅ Date formats, timeAgo, Ukrainian locale
│       └── extensions.dart      ✅ String, DateTime, BuildContext extensions
│
└── features/
    ├── auth/                    → see details below
    ├── pairing/                 → see details below
    ├── home/                    → see details below
    ├── calendar/                → see details below
    ├── event_requests/          → see details below
    ├── appreciation/            → see details below
    ├── conflicts/               → see details below
    ├── reminders/               → see details below
    └── ai_ideas/                → see details below
```

---

## Details per feature

### 🔐 Auth (Authentication)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/user_model.dart` | ✅ | 73 | UserModel with fromJson/toJson/copyWith |
| `domain/models/auth_response.dart` | ✅ | 30 | AuthResponse (accessToken, refreshToken, user) |
| `domain/models/login_request.dart` | ✅ | 17 | LoginRequest with toJson |
| `domain/models/register_request.dart` | ✅ | 20 | RegisterRequest with toJson |
| `data/auth_api.dart` | ✅ | 50 | Dio API: register, login, refresh, logout, fcmToken |
| `data/auth_local_storage.dart` | ✅ | 54 | FlutterSecureStorage: tokens + user |
| `presentation/providers/auth_provider.dart` | ✅ | 216 | AuthNotifier: login, register, logout, checkAuth, refreshToken |
| `presentation/screens/login_screen.dart` | ✅ | 314 | Email/Password, gradient button, validation, error snackbar |
| `presentation/screens/register_screen.dart` | ✅ | 377 | DisplayName/Email/Password/Confirm, validation |

**What works:**
- Full auth flow: login → storing tokens → check at startup
- Redirect logic in the router: without a token → `/login`
- Error handling with Ukrainian messages
- Auto-refresh token via interceptor

**What is needed to run:**
- A real backend with endpoints `/auth/register`, `/auth/login`, `/auth/refresh`
- Set `Endpoints.baseUrl` to the real server address

---

### 🤝 Pairing (Connecting couples)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/pairing_status.dart` | ✅ | 33 | PairingStatus (isPaired, coupleId, partner) |
| `domain/models/invite_code_response.dart` | ✅ | 24 | InviteCodeResponse (inviteCode, expiresAt) |
| `domain/models/pairing_join_response.dart` | ✅ | 19 | PairingJoinResponse (coupleId, partner) |
| `data/pairing_api.dart` | ✅ | 30 | API: createInviteCode, joinWithCode, getStatus |
| `presentation/providers/pairing_provider.dart` | ✅ | 161 | PairingNotifier: create, join, checkStatus |
| `presentation/screens/pairing_screen.dart` | ✅ | 204 | Two cards: "Запросити"/"Ввести код" (Invite / Enter code) |
| `presentation/screens/create_pair_screen.dart` | ✅ | 405 | Invite code with a space, countdown, share |
| `presentation/screens/join_pair_screen.dart` | ✅ | 298 | Code input field, Join button |

**What works:**
- UI fully implemented with animations
- Code generation, display with countdown (24 h)
- Copy and Share code via share_plus
- Redirect: without a couple → `/pairing`, with a couple → `/calendar`

**What is needed:**
- Backend endpoints `/pairing/create`, `/pairing/join`, `/pairing/status`
- After join — update user.coupleId via the auth provider

---

### 🏠 Home (Home + Navigation)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `presentation/screens/home_screen.dart` | ✅ | ~490 | Bottom nav (5 tabs) + HomeFeedScreen |
| `presentation/screens/more_screen.dart` | ✅ | 136 | Grid: Конфлікти, Нагадування, AI Ідеї, Налаштування (Conflicts, Reminders, AI Ideas, Settings) |
| `presentation/screens/settings_screen.dart` | ✅ | 192 | Profile, theme, notifications, logout |

**What works:**
- 5-tab bottom navigation with floating design
- Central 🏠 button with gradient (enlarged)
- HomeFeed: greeting, quick stats, card previews
- More: grid with navigation to subpages
- Settings: profile, logout with confirmation

**Bottom Navigation tabs:**
1. 📅 Календар (Calendar) → `/calendar`
2. 💌 Запити (Requests) → `/requests`
3. 🏠 Home (center, larger) → `/home-feed`
4. 💛 Подяки (Appreciation) → `/appreciation`
5. ⚙️ Більше (More) → `/more`

---

### 📅 Calendar (Shared calendar)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/calendar_event_model.dart` | ✅ | 115 | CalendarEventModel + CreateCalendarEventRequest |
| `data/calendar_api.dart` | ✅ | 66 | getEvents, createEvent, updateEvent, deleteEvent |
| `presentation/providers/calendar_provider.dart` | ✅ | 156 | CalendarNotifier + SignalR hooks |
| `presentation/screens/calendar_screen.dart` | ✅ | 355 | TableCalendar + event list + FAB |
| `presentation/screens/event_detail_screen.dart` | ✅ | 399 | CreateEventBottomSheet: title, date, time, color picker |

**What works:**
- TableCalendar with event markers
- Day selection → event list
- FAB → event creation bottom sheet
- 6 preset colors with animated selection
- All-day toggle, date/time pickers
- Swipe-to-delete (author only)
- SignalR hooks for real-time updates

---

### 💌 Event Requests (Event proposals)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/event_request_model.dart` | ✅ | 79 | EventRequestModel + status helpers |
| `data/event_requests_api.dart` | ✅ | 56 | getRequests, createRequest, respond, deleteRequest |
| `presentation/providers/event_requests_provider.dart` | ✅ | 126 | EventRequestsNotifier + SignalR |
| `presentation/screens/requests_screen.dart` | ✅ | 439 | TabBar: Вхідні/Мої (Incoming/Mine), Accept/Decline buttons |
| `presentation/screens/create_request_screen.dart` | ✅ | 324 | Title, Description, Date picker |

**What works:**
- TabBar: "Вхідні" (from partner) / "Мої" (sent)
- Вхідні (Incoming): ✅ Прийняти (Accept) / ❌ Відхилити (Decline) buttons with gradient
- Мої (Mine): status badges (🟡 Очікує (Pending) / 🟢 Прийнято (Accepted) / 🔴 Відхилено (Declined))
- Swipe to delete (only own pending)
- Confirmation dialog
- Empty states with Ukrainian text

---

### 💛 Appreciation (Thanks)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/appreciation_model.dart` | ✅ | 94 | AppreciationCategory enum + AppreciationNoteModel |
| `data/appreciation_api.dart` | ✅ | 38 | getNotes, createNote, deleteNote |
| `presentation/providers/appreciation_provider.dart` | ✅ | 89 | AppreciationNotifier |
| `presentation/screens/appreciation_screen.dart` | ✅ | 295 | Filter chips + cards + FAB |
| `presentation/screens/add_appreciation_screen.dart` | ✅ | 177 | 5 categories + text + counter (500 characters) |

**What works:**
- 5 categories (love languages): 🗣️ Слова (Words), 🤝 Вчинки (Actions), 🎁 Подарунки (Gifts), ⏰ Час (Time), 🤗 Близькість (Closeness)
- Filter chips: Всі / Отримані / Надіслані (All / Received / Sent)
- Cards with category emoji, text, from→to
- Bottom sheet with horizontal category scroll
- Character counter (max 500)
- Swipe to delete (author only)

---

### 🌿 Conflicts (Shared space)

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/conflict_model.dart` | ✅ | 75 | ConflictPointModel |
| `data/conflicts_api.dart` | ✅ | 45 | getConflicts, createConflict, resolveConflict, deleteConflict |
| `presentation/providers/conflicts_provider.dart` | ✅ | 104 | ConflictsNotifier |
| `presentation/screens/conflicts_screen.dart` | ✅ | 303 | TabBar: Активні/Вирішені (Active/Resolved) |
| `presentation/screens/add_conflict_screen.dart` | ✅ | 190 | Trigger + description, soft tone |

**What works:**
- Soft tone: "Спільний простір 🌿" (Shared space), not "Конфлікти" (Conflicts)
- TabBar: "Активні" / "Вирішені"
- Button "Позначити вирішеним ✅" (Mark as resolved)
- Resolved — gray/faded style
- Confirmation dialog before resolve
- Bottom sheet with a soft title: "Що тебе турбує?" (What is bothering you?)
- Empty state: "Все добре! Немає нічого що потребує уваги 🌿" (All good! Nothing needs attention)

---

### 🔔 Reminders

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/reminder_model.dart` | ✅ | 135 | ReminderType enum + ReminderModel + countdown |
| `data/reminders_api.dart` | ✅ | 43 | getReminders, createReminder, updateReminder, deleteReminder |
| `presentation/providers/reminders_provider.dart` | ✅ | 98 | RemindersNotifier |
| `presentation/screens/reminders_screen.dart` | ✅ | 313 | Sections: Майбутні + Надіслані (Upcoming + Sent) (collapsible) |
| `presentation/screens/create_reminder_screen.dart` | ✅ | 308 | 2x2 type grid, DateTime picker, recurring toggle |

**What works:**
- 4 types: 💐 Квіти (Flowers), 💑 Побачення (Date), 🎉 Річниця (Anniversary), 🔔 Інше (Other)
- Countdown: "через 3 дні" (in 3 days), "завтра" (tomorrow), "сьогодні!" (today!)
- Badge "🔄 Повторюється" (Repeats)
- Collapsed section "Надіслані" (Sent)
- Pre-filled names for types (Квіти: "Купити квіти" (Buy flowers))
- Toggle "Повторювати щороку" (Repeat every year)

---

### ✨ AI Date Ideas

| File | Status | Lines | Description |
|------|--------|--------|------|
| `domain/models/date_idea_model.dart` | ✅ | 60 | DateIdeaModel + DateIdeaRequest |
| `data/ai_ideas_api.dart` | ✅ | 18 | generateIdea (POST) |
| `presentation/providers/ai_ideas_provider.dart` | ✅ | 78 | AiIdeasNotifier + savedIdeas |
| `presentation/screens/date_ideas_screen.dart` | ✅ | 367 | Filters + generation + saved |

**What works:**
- Filters: Бюджет (Budget) (💰💸💎), Сезон (Season) (🌸☀️🍂❄️), Тривалість (Duration) (⏰🌅📅🏕️)
- Preferences text field
- Gradient button "✨ Згенерувати ідею" (Generate idea)
- Shimmer loading: "Думаємо над ідеєю... 💭" (Thinking about an idea...)
- Result card: title, tags chips, idea (markdown)
- Buttons: "🔄 Ще ідея" (Another idea), "💾 Зберегти" (Save), "Поділитися" (Share)
- Saved ideas — horizontal scroll

---

## Navigation (GoRouter)

```
/login          → LoginScreen
/register       → RegisterScreen
/pairing        → PairingScreen
/pairing/create → CreatePairScreen
/pairing/join   → JoinPairScreen
/conflicts      → ConflictsScreen       (full-screen from More)
/reminders      → RemindersScreen       (full-screen from More)
/ai-ideas       → DateIdeasScreen       (full-screen from More)
/settings       → SettingsScreen        (full-screen from More)

StatefulShellRoute (HomeScreen bottom nav):
  /calendar     → CalendarScreen         (tab 0: 📅)
  /requests     → RequestsScreen         (tab 1: 💌)
  /home-feed    → HomeFeedScreen         (tab 2: 🏠)
  /appreciation → AppreciationScreen     (tab 3: 💛)
  /more         → MoreScreen             (tab 4: ⚙️)
```

**Redirect logic:**
- `AuthStatus.initial/loading` → nothing (waiting)
- Not authorized → `/login`
- Authorized, on an auth page → redirect to `/calendar` or `/pairing`
- Authorized, without a couple → `/pairing`
- Authorized, with a couple, on `/pairing` → `/calendar`

---

## What is NOT implemented / needs to be done

### ⏳ Backend integration
- [ ] Set a real `Endpoints.baseUrl` instead of `https://your-domain.com/api`
- [ ] Connect Firebase (google-services.json / GoogleService-Info.plist)
- [ ] Configure FCM for push notifications
- [ ] Connect SignalR to the real hub

### ⏳ Local storage
- [ ] Isar/Hive for offline caching of events, reminders
- [ ] Local saving of AI ideas (currently only in-memory in the provider)
- [ ] Saving the selected theme (light/dark)

### ⏳ Local notifications
- [ ] flutter_local_notifications — scheduling reminders locally
- [ ] Fallback when there is no internet

### ⏳ Fonts
- [ ] Download Nunito fonts to `assets/fonts/`
- [ ] Or replace with the Google Fonts package

### ⏳ Optimization
- [ ] Optimistic UI for create/delete (partially present)
- [ ] Pagination for large lists
- [ ] Image caching for avatars (cached_network_image is connected)

### ⏳ Testing
- [ ] Unit tests for providers
- [ ] Widget tests for screens
- [ ] Integration tests for auth flow

### ⏳ Small things
- [ ] Splash screen
- [ ] App icon
- [ ] Deeplinks
- [ ] Edit profile / avatar
- [ ] Theme settings (currently system; a toggle exists but does not work)
- [ ] Animation after pairing (🎉)

---

## Dependencies (pubspec.yaml)

| Package | Version | Used for |
|-------|--------|-----------------|
| go_router | ^14.8.1 | ✅ Navigation |
| flutter_riverpod | ^2.6.1 | ✅ State management |
| dio | ^5.7.0 | ✅ HTTP client |
| flutter_secure_storage | ^9.2.4 | ✅ JWT tokens |
| signalr_netcore | ^1.3.7 | ✅ Real-time |
| table_calendar | ^3.2.0 | ✅ Calendar |
| shimmer | ^3.0.0 | ✅ Loading states |
| share_plus | ^10.1.4 | ✅ Share invite code / ideas |
| flutter_markdown | ^0.7.6 | ✅ AI ideas rendering |
| cached_network_image | ^3.4.1 | 🔧 Connected, not used yet |
| firebase_core | ^3.12.1 | 🔧 Connected, needs configuration |
| firebase_messaging | ^15.2.4 | 🔧 Connected, needs configuration |
| flutter_local_notifications | ^18.0.1 | 🔧 Connected, not used yet |
| shared_preferences | ^2.3.4 | 🔧 Connected, not used yet |
| flutter_animate | ^4.5.2 | 🔧 Connected, not used yet |
| freezed_annotation | ^2.4.4 | 🔧 Models as plain classes (can be migrated) |
| json_annotation | ^4.9.0 | 🔧 Connected for future code generation |

### Dev dependencies
| Package | Version | Status |
|-------|--------|--------|
| build_runner | ^2.4.14 | 🔧 For code generation (freezed/json) |
| freezed | ^2.5.7 | 🔧 Not used (plain models) |
| json_serializable | ^6.9.4 | 🔧 Not used (plain models) |
| riverpod_generator | ^2.6.3 | 🔧 Not used (manual providers) |
| retrofit_generator | ^9.1.7 | 🔧 Not used (manual API) |

---

## How to run

```bash
# 1. Install dependencies
flutter pub get

# 2. (Optional) Download Nunito fonts
# Put them in assets/fonts/ or remove the fonts section from pubspec.yaml

# 3. Set baseUrl
# Edit lib/core/api/endpoints.dart → baseUrl

# 4. Run
flutter run

# 5. (Optional) If migrating to Freezed:
dart run build_runner build --delete-conflicting-outputs
```

---

## Architecture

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
