import 'package:dio/dio.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/reminders/domain/models/reminder_model.dart';

class RemindersApi {
  final Dio _dio;

  RemindersApi(this._dio);

  Future<List<ReminderModel>> getReminders() async {
    final response = await _dio.get(Endpoints.reminders);
    final list = response.data as List<dynamic>;
    return list
        .map((e) => ReminderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ReminderModel> createReminder({
    required ReminderType type,
    required String title,
    required DateTime remindAt,
    bool isRecurring = false,
    String? recurrenceRule,
  }) async {
    final response = await _dio.post(
      Endpoints.reminders,
      data: {
        'type': type.apiValue,
        'title': title,
        'remindAt': remindAt.toIso8601String(),
        'isRecurring': isRecurring,
        if (recurrenceRule != null) 'recurrenceRule': recurrenceRule,
      },
    );
    return ReminderModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteReminder(String id) async {
    await _dio.delete(Endpoints.reminder(id));
  }
}
