import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/event_requests/domain/models/event_request_model.dart';

class EventRequestsApi {
  final Dio _dio;

  EventRequestsApi(this._dio);

  Future<List<EventRequestModel>> getRequests({String? status}) async {
    final response = await _dio.get(
      Endpoints.eventRequests,
      queryParameters: {
        if (status != null) 'status': status,
      },
    );

    final List<dynamic> data = response.data as List<dynamic>;
    return data
        .map((e) => EventRequestModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<EventRequestModel> createRequest(
    CreateEventRequestRequest request,
  ) async {
    final response = await _dio.post(
      Endpoints.eventRequests,
      data: request.toJson(),
    );

    return EventRequestModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<void> respond(String id, String status) async {
    await _dio.post(
      Endpoints.eventRequestRespond(id),
      data: {'status': status},
    );
  }

  Future<void> deleteRequest(String id) async {
    await _dio.delete(Endpoints.eventRequest(id));
  }
}

final eventRequestsApiProvider = Provider<EventRequestsApi>((ref) {
  return EventRequestsApi(ref.watch(dioProvider));
});
