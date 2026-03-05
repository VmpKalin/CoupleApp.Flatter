import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:couples_app/features/event_requests/data/event_requests_api.dart';
import 'package:couples_app/features/event_requests/domain/models/event_request_model.dart';

@immutable
class EventRequestsState {
  final List<EventRequestModel> requests;
  final bool isLoading;
  final String? error;

  const EventRequestsState({
    this.requests = const [],
    this.isLoading = false,
    this.error,
  });

  EventRequestsState copyWith({
    List<EventRequestModel>? requests,
    bool? isLoading,
    String? error,
  }) {
    return EventRequestsState(
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class EventRequestsNotifier extends StateNotifier<EventRequestsState> {
  final EventRequestsApi _api;

  EventRequestsNotifier(this._api) : super(const EventRequestsState());

  Future<void> loadRequests({String? status}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final requests = await _api.getRequests(status: status);
      state = state.copyWith(requests: requests, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createRequest(CreateEventRequestRequest request) async {
    try {
      final created = await _api.createRequest(request);
      state = state.copyWith(requests: [...state.requests, created]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> respond(String id, String status) async {
    try {
      await _api.respond(id, status);
      final updated = state.requests.map((r) {
        if (r.id == id) {
          return EventRequestModel(
            id: r.id,
            title: r.title,
            description: r.description,
            proposedDate: r.proposedDate,
            status: status,
            proposedByUserId: r.proposedByUserId,
            proposedByName: r.proposedByName,
            createdAt: r.createdAt,
            respondedAt: DateTime.now(),
          );
        }
        return r;
      }).toList();
      state = state.copyWith(requests: updated);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> deleteRequest(String id) async {
    try {
      await _api.deleteRequest(id);
      state = state.copyWith(
        requests: state.requests.where((r) => r.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Called from SignalR hub when a new request arrives
  void onRequestCreated(EventRequestModel request) {
    final exists = state.requests.any((r) => r.id == request.id);
    if (!exists) {
      state = state.copyWith(requests: [...state.requests, request]);
    }
  }

  /// Called from SignalR hub when a request is responded to
  void onRequestUpdated(EventRequestModel request) {
    final updated = state.requests.map((r) {
      return r.id == request.id ? request : r;
    }).toList();
    state = state.copyWith(requests: updated);
  }

  /// Called from SignalR hub when a request is deleted
  void onRequestDeleted(String requestId) {
    state = state.copyWith(
      requests: state.requests.where((r) => r.id != requestId).toList(),
    );
  }
}

final eventRequestsProvider =
    StateNotifierProvider<EventRequestsNotifier, EventRequestsState>((ref) {
  return EventRequestsNotifier(ref.watch(eventRequestsApiProvider));
});
