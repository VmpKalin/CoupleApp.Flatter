import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/features/reminders/data/reminders_api.dart';
import 'package:couples_app/features/reminders/domain/models/reminder_model.dart';

final remindersApiProvider = Provider<RemindersApi>((ref) {
  return RemindersApi(ref.watch(dioProvider));
});

class RemindersState {
  final List<ReminderModel> reminders;
  final bool isLoading;
  final String? error;

  const RemindersState({
    this.reminders = const [],
    this.isLoading = false,
    this.error,
  });

  List<ReminderModel> get upcoming =>
      reminders.where((r) => !r.isSent).toList()
        ..sort((a, b) => a.remindAt.compareTo(b.remindAt));

  List<ReminderModel> get sent =>
      reminders.where((r) => r.isSent).toList()
        ..sort((a, b) => b.remindAt.compareTo(a.remindAt));

  RemindersState copyWith({
    List<ReminderModel>? reminders,
    bool? isLoading,
    String? error,
  }) {
    return RemindersState(
      reminders: reminders ?? this.reminders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class RemindersNotifier extends StateNotifier<RemindersState> {
  final RemindersApi _api;

  RemindersNotifier(this._api) : super(const RemindersState());

  Future<void> loadReminders() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final reminders = await _api.getReminders();
      state = state.copyWith(reminders: reminders, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addReminder({
    required ReminderType type,
    required String title,
    required DateTime remindAt,
    bool isRecurring = false,
  }) async {
    try {
      final reminder = await _api.createReminder(
        type: type,
        title: title,
        remindAt: remindAt,
        isRecurring: isRecurring,
        recurrenceRule: isRecurring ? 'YEARLY' : null,
      );
      state = state.copyWith(reminders: [reminder, ...state.reminders]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> deleteReminder(String id) async {
    final original = state.reminders;
    state = state.copyWith(
      reminders: state.reminders.where((r) => r.id != id).toList(),
    );
    try {
      await _api.deleteReminder(id);
    } catch (e) {
      state = state.copyWith(reminders: original, error: e.toString());
    }
  }
}

final remindersNotifierProvider =
    StateNotifierProvider<RemindersNotifier, RemindersState>((ref) {
  final notifier = RemindersNotifier(ref.watch(remindersApiProvider));
  notifier.loadReminders();
  return notifier;
});
