import 'package:dio/dio.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/appreciation/domain/models/appreciation_model.dart';

class AppreciationApi {
  final Dio _dio;

  AppreciationApi(this._dio);

  Future<List<AppreciationNoteModel>> getNotes() async {
    final response = await _dio.get(Endpoints.appreciation);
    final list = response.data as List<dynamic>;
    return list
        .map((e) => AppreciationNoteModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<AppreciationNoteModel> createNote({
    required String text,
    required AppreciationCategory category,
  }) async {
    final response = await _dio.post(
      Endpoints.appreciation,
      data: {
        'text': text,
        'category': category.apiValue,
      },
    );
    return AppreciationNoteModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  Future<void> deleteNote(String id) async {
    await _dio.delete(Endpoints.appreciationById(id));
  }
}
