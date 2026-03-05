import 'package:dio/dio.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/conflicts/domain/models/conflict_model.dart';

class ConflictsApi {
  final Dio _dio;

  ConflictsApi(this._dio);

  Future<List<ConflictPointModel>> getConflicts() async {
    final response = await _dio.get(Endpoints.conflicts);
    final list = response.data as List<dynamic>;
    return list
        .map((e) => ConflictPointModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ConflictPointModel> createConflict({
    required String trigger,
    String? description,
  }) async {
    final response = await _dio.post(
      Endpoints.conflicts,
      data: {
        'trigger': trigger,
        if (description != null) 'description': description,
      },
    );
    return ConflictPointModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<ConflictPointModel> resolveConflict(String id) async {
    final response = await _dio.post(Endpoints.conflictResolve(id));
    return ConflictPointModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<void> deleteConflict(String id) async {
    await _dio.delete(Endpoints.conflict(id));
  }
}
