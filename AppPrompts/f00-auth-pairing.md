# Feature Prompt — Auth & Pairing

## Контекст

Couples App. .NET 8 + Flutter + Riverpod.
Це перша фіча яку потрібно реалізувати — без неї нічого не працює.
Реалізуй **Auth** (JWT + Refresh tokens) та **Pairing** (invite code для зв'язки двох акаунтів).

---

## Backend (.NET)

### Auth Endpoints
```
POST /api/auth/register
POST /api/auth/login
POST /api/auth/refresh
POST /api/auth/logout
PUT  /api/auth/fcm-token
GET  /api/auth/me
```

### Pairing Endpoints
```
POST /api/pairing/create
POST /api/pairing/join
GET  /api/pairing/status
DELETE /api/pairing/leave   // розірвати пару (опціонально)
```

### TokenService

В `CouplesApp.Infrastructure/Services/TokenService.cs`:

```csharp
public class TokenService : ITokenService
{
    // GenerateAccessToken(User user) → string JWT
    //   Claims: sub (userId), email, displayName, coupleId (якщо є)
    //   Expiry: 15 хвилин
    //   Sign: HS256 з JWT:Secret

    // GenerateRefreshToken() → string
    //   Opaque random string (Convert.ToBase64String(RandomNumberGenerator.GetBytes(64)))

    // ValidateAccessToken(string token) → ClaimsPrincipal?
}
```

### Auth Commands/Queries

**RegisterCommand:**
1. Перевірити що email не зайнятий → 409 Conflict
2. BCrypt.HashPassword(password)
3. Створити User
4. Генерувати access + refresh token
5. Зберегти RefreshToken в БД
6. Повернути AuthResponse

**LoginCommand:**
1. Знайти user по email → 401 якщо не знайдено
2. BCrypt.Verify(password, hash) → 401 якщо невірний
3. Генерувати нові токени
4. Revoke старі refresh tokens юзера (або тільки поточний пристрій)
5. Повернути AuthResponse

**RefreshTokenCommand:**
1. Знайти RefreshToken в БД
2. Перевірити IsRevoked == false && ExpiresAt > now → 401
3. Revoke старий
4. Генерувати нові токени
5. Повернути AuthResponse

**LogoutCommand:**
1. Знайти і revoke refresh token

### DTOs
```csharp
public record AuthResponse(
    string AccessToken,
    string RefreshToken,
    UserDto User
);

public record UserDto(
    Guid Id,
    string Email,
    string DisplayName,
    string? AvatarUrl,
    Guid? CoupleId
);

public record RegisterRequest(
    string Email,
    string Password,      // мін 8 символів
    string DisplayName
);

public record LoginRequest(
    string Email,
    string Password
);
```

### Pairing Commands

**CreateInviteCodeCommand:**
- Перевірити що user вже не в парі → 400
- Згенерувати 6-значний код: `Random.Shared.Next(100000, 999999).ToString()`
- Або буквено-цифровий: random 6 chars A-Z + 0-9
- Зберегти в Couple (новий запис) з `InviteExpiresAt = DateTime.UtcNow.AddHours(24)`
- Прив'язати user до Couple
- Повернути `{ inviteCode, expiresAt }`

**JoinCoupleCommand:**
1. Знайти Couple де `InviteCode == code && InviteExpiresAt > now` → 400 якщо не знайдено
2. Перевірити що user не є вже членом цієї пари → 409
3. Перевірити що в парі ще тільки 1 член
4. Додати user до Couple.Members
5. Очистити InviteCode (встановити null)
6. Оновити access token (тепер містить coupleId)
7. Повернути `{ coupleId, partner: UserDto }`

---

## Flutter

### Secure Storage (auth_local_storage.dart)
```dart
class AuthLocalStorage {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userKey = 'user';

  // saveTokens(String accessToken, String refreshToken)
  // getAccessToken() → String?
  // getRefreshToken() → String?
  // saveUser(UserModel user)
  // getUser() → UserModel?
  // clear() → logout
}
```

### Auth Provider
```dart
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated({required UserModel user}) = _Authenticated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error({required String message}) = _Error;
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  // При ініціалізації → перевірити токен в storage
  // login(String email, String password)
  // register(String email, String password, String displayName)
  // logout()
  // refreshToken() → bool (успішно чи ні)
}
```

### Dio Interceptor (auth)
```dart
class AuthInterceptor extends Interceptor {
  // onRequest: додати Authorization: Bearer {accessToken}
  // onError:
  //   якщо 401 → спробувати refresh token
  //   якщо refresh вдався → retry оригінальний запит
  //   якщо refresh провалився → logout + redirect to login
}
```

### Pairing Provider
```dart
@riverpod
class PairingNotifier extends _$PairingNotifier {
  // state: AsyncValue<PairingStatus>
  // checkStatus()
  // createInviteCode() → String (код)
  // joinWithCode(String code)
}

@freezed
class PairingStatus with _$PairingStatus {
  const factory PairingStatus.unpaired() = _Unpaired;
  const factory PairingStatus.paired({
    required String coupleId,
    required UserModel partner,
  }) = _Paired;
}
```

### UI — Login Screen
- Email + Password поля
- Кнопка "Увійти"
- Посилання "Немає акаунту? Зареєструватись"
- Loading state на кнопці
- Error toast при невірних даних

### UI — Register Screen
- DisplayName + Email + Password + Confirm Password
- Валідація: email формат, пароль мін 8 символів, паролі співпадають
- Кнопка "Створити акаунт"

### UI — Pairing Screen
- Заголовок: "Зв'яжи свій акаунт з партнером 💑"
- Дві великі кнопки:
  - "Запросити партнера" → показує invite code (великий, легко копіювати)
  - "Ввести код партнера" → text field + кнопка Join
- Invite code картка:
  - Великий код по центру (наприклад "AB3X7K")
  - Countdown до закінчення (24 год)
  - Кнопка "Копіювати код"
  - Кнопка "Поділитись" (share sheet з текстом)

### GoRouter redirect logic
```dart
redirect: (context, state) {
  final authState = ref.read(authNotifierProvider);
  final isLoggedIn = authState is _Authenticated;
  final hasPair = authState.maybeWhen(
    authenticated: (user) => user.coupleId != null,
    orElse: () => false,
  );

  if (!isLoggedIn) return '/login';
  if (!hasPair) return '/pairing';
  return null; // дозволити навігацію
}
```

---

## Поведінка

- FCM token оновлювати при кожному запуску додатку (після логіну)
- Refresh token логіку робити transparently — юзер не бачить
- Якщо refresh провалився (токен прострочений за 30 днів) → показати "Сесія закінчилась. Увійдіть знову"
- Invite code — зробити великим шрифтом, з пробілом посередині: "AB3 X7K"
- Поки очікуєш партнера — показати animated пульсуючий стан "Очікування партнера..."
- Після з'єднання → автоматично перейти на /home з анімацією 🎉
