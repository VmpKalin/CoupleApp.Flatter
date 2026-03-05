import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/calendar/domain/models/calendar_event_model.dart';

class CalendarApi {
  final Dio _dio;

  CalendarApi(this._dio);

  Future<List<CalendarEventModel>> getEvents(
    DateTime from,
    DateTime to,
  ) async {
    final response = await _dio.get(
      Endpoints.calendarEvents,
      queryParameters: {
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
      },
    );

    final List<dynamic> data = response.data as List<dynamic>;
    return data
        .map((e) => CalendarEventModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CalendarEventModel> createEvent(
    CreateCalendarEventRequest request,
  ) async {
    final response = await _dio.post(
      Endpoints.calendarEvents,
      data: request.toJson(),
    );

    return CalendarEventModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<CalendarEventModel> updateEvent(
    String id,
    CreateCalendarEventRequest request,
  ) async {
    final response = await _dio.put(
      Endpoints.calendarEvent(id),
      data: request.toJson(),
    );

    return CalendarEventModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<void> deleteEvent(String id) async {
    await _dio.delete(Endpoints.calendarEvent(id));
  }
}

final calendarApiProvider = Provider<CalendarApi>((ref) {
  return CalendarApi(ref.watch(dioProvider));
});
