import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:couples_app/features/calendar/data/calendar_api.dart';
import 'package:couples_app/features/calendar/domain/models/calendar_event_model.dart';

@immutable
class CalendarState {
  final List<CalendarEventModel> events;
  final DateTime selectedDay;
  final DateTime focusedDay;
  final bool isLoading;
  final String? error;

  const CalendarState({
    this.events = const [],
    required this.selectedDay,
    required this.focusedDay,
    this.isLoading = false,
    this.error,
  });

  List<CalendarEventModel> get eventsForSelectedDay {
    return events.where((e) {
      final eventDate = DateTime(e.startAt.year, e.startAt.month, e.startAt.day);
      final selected = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
      return eventDate == selected;
    }).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
  }

  List<CalendarEventModel> eventsForDay(DateTime day) {
    return events.where((e) {
      final eventDate = DateTime(e.startAt.year, e.startAt.month, e.startAt.day);
      final target = DateTime(day.year, day.month, day.day);
      return eventDate == target;
    }).toList();
  }

  CalendarState copyWith({
    List<CalendarEventModel>? events,
    DateTime? selectedDay,
    DateTime? focusedDay,
    bool? isLoading,
    String? error,
  }) {
    return CalendarState(
      events: events ?? this.events,
      selectedDay: selectedDay ?? this.selectedDay,
      focusedDay: focusedDay ?? this.focusedDay,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  final CalendarApi _api;

  CalendarNotifier(this._api)
      : super(CalendarState(
          selectedDay: DateTime.now(),
          focusedDay: DateTime.now(),
        ));

  Future<void> loadEvents(DateTime from, DateTime to) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final events = await _api.getEvents(from, to);
      state = state.copyWith(events: events, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadEventsForMonth(DateTime month) async {
    final from = DateTime(month.year, month.month, 1);
    final to = DateTime(month.year, month.month + 1, 0, 23, 59, 59);
    await loadEvents(from, to);
  }

  void selectDay(DateTime day, DateTime focusedDay) {
    state = state.copyWith(selectedDay: day, focusedDay: focusedDay);
  }

  void changeFocusedDay(DateTime focusedDay) {
    state = state.copyWith(focusedDay: focusedDay);
  }

  Future<bool> createEvent(CreateCalendarEventRequest request) async {
    try {
      final event = await _api.createEvent(request);
      state = state.copyWith(events: [...state.events, event]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> updateEvent(String id, CreateCalendarEventRequest request) async {
    try {
      final updated = await _api.updateEvent(id, request);
      final updatedEvents = state.events.map((e) {
        return e.id == id ? updated : e;
      }).toList();
      state = state.copyWith(events: updatedEvents);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> deleteEvent(String id) async {
    try {
      await _api.deleteEvent(id);
      state = state.copyWith(
        events: state.events.where((e) => e.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Called from SignalR hub when a new event is created by partner
  void onEventCreated(CalendarEventModel event) {
    final exists = state.events.any((e) => e.id == event.id);
    if (!exists) {
      state = state.copyWith(events: [...state.events, event]);
    }
  }

  /// Called from SignalR hub when an event is updated by partner
  void onEventUpdated(CalendarEventModel event) {
    final updatedEvents = state.events.map((e) {
      return e.id == event.id ? event : e;
    }).toList();
    state = state.copyWith(events: updatedEvents);
  }

  /// Called from SignalR hub when an event is deleted by partner
  void onEventDeleted(String eventId) {
    state = state.copyWith(
      events: state.events.where((e) => e.id != eventId).toList(),
    );
  }
}

final calendarProvider =
    StateNotifierProvider<CalendarNotifier, CalendarState>((ref) {
  return CalendarNotifier(ref.watch(calendarApiProvider));
});
