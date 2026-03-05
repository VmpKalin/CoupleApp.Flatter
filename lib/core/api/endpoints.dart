class Endpoints {
  Endpoints._();

  static const String baseUrl = 'https://your-domain.com/api';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String fcmToken = '/auth/fcm-token';
  static const String me = '/auth/me';

  // Pairing
  static const String pairingCreate = '/pairing/create';
  static const String pairingJoin = '/pairing/join';
  static const String pairingStatus = '/pairing/status';

  // Calendar
  static const String calendarEvents = '/calendar/events';
  static String calendarEvent(String id) => '/calendar/events/$id';

  // Event Requests
  static const String eventRequests = '/event-requests';
  static String eventRequest(String id) => '/event-requests/$id';
  static String eventRequestRespond(String id) => '/event-requests/$id/respond';

  // Appreciation
  static const String appreciation = '/appreciation';
  static String appreciationById(String id) => '/appreciation/$id';

  // Conflicts
  static const String conflicts = '/conflicts';
  static String conflict(String id) => '/conflicts/$id';
  static String conflictResolve(String id) => '/conflicts/$id/resolve';

  // Reminders
  static const String reminders = '/reminders';
  static String reminder(String id) => '/reminders/$id';

  // AI
  static const String aiDateIdea = '/ai/date-idea';

  // SignalR
  static const String signalRHub = '/hubs/couple';
}
