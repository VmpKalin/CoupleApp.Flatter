import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'uk').format(date.toLocal());
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('dd.MM.yyyy').format(date.toLocal());
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date.toLocal());
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMMM yyyy, HH:mm', 'uk').format(date.toLocal());
  }

  static String formatDateTimeShort(DateTime date) {
    return DateFormat('dd.MM.yyyy HH:mm').format(date.toLocal());
  }

  static String formatDayMonth(DateTime date) {
    return DateFormat('dd MMMM', 'uk').format(date.toLocal());
  }

  static String formatWeekday(DateTime date) {
    return DateFormat('EEEE', 'uk').format(date.toLocal());
  }

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    final diff = local.difference(now);

    if (diff.isNegative) {
      return _timeAgoPast(diff.abs());
    }
    return _timeAgoFuture(diff);
  }

  static String _timeAgoPast(Duration diff) {
    if (diff.inMinutes < 1) return 'щойно';
    if (diff.inMinutes < 60) return '${diff.inMinutes} хв тому';
    if (diff.inHours < 24) return '${diff.inHours} год тому';
    if (diff.inDays == 1) return 'вчора';
    if (diff.inDays < 7) return '${diff.inDays} дн. тому';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} тижн. тому';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} міс. тому';
    return '${(diff.inDays / 365).floor()} р. тому';
  }

  static String _timeAgoFuture(Duration diff) {
    if (diff.inMinutes < 1) return 'зараз';
    if (diff.inMinutes < 60) return 'через ${diff.inMinutes} хв';
    if (diff.inHours < 24) return 'через ${diff.inHours} год';
    if (diff.inDays == 0) return 'сьогодні';
    if (diff.inDays == 1) return 'завтра';
    if (diff.inDays == 2) return 'післязавтра';
    if (diff.inDays < 7) return 'через ${diff.inDays} дн.';
    if (diff.inDays < 30) return 'через ${(diff.inDays / 7).floor()} тижн.';
    if (diff.inDays < 365) return 'через ${(diff.inDays / 30).floor()} міс.';
    return 'через ${(diff.inDays / 365).floor()} р.';
  }

  static String relativeDay(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(local.year, local.month, local.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Сьогодні';
    if (diff == 1) return 'Завтра';
    if (diff == -1) return 'Вчора';
    if (diff == 2) return 'Післязавтра';
    if (diff > 0 && diff < 7) return 'Через $diff дн.';
    return formatDate(date);
  }

  static DateTime toLocal(DateTime utc) {
    return utc.isUtc ? utc.toLocal() : utc;
  }

  static DateTime toUtc(DateTime local) {
    return local.isUtc ? local : local.toUtc();
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final local = date.toLocal();
    return local.year == tomorrow.year &&
        local.month == tomorrow.month &&
        local.day == tomorrow.day;
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    return local.isAfter(startOfWeek) && local.isBefore(endOfWeek);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    final localA = a.toLocal();
    final localB = b.toLocal();
    return localA.year == localB.year &&
        localA.month == localB.month &&
        localA.day == localB.day;
  }

  static bool isThisMonth(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    return local.year == now.year && local.month == now.month;
  }

  static int daysBetween(DateTime from, DateTime to) {
    final fromDate = DateTime(from.year, from.month, from.day);
    final toDate = DateTime(to.year, to.month, to.day);
    return toDate.difference(fromDate).inDays;
  }
}
