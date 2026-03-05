import 'package:dio/dio.dart';
import 'package:couples_app/core/api/endpoints.dart';
import 'package:couples_app/features/ai_ideas/domain/models/date_idea_model.dart';

class AiIdeasApi {
  final Dio _dio;

  AiIdeasApi(this._dio);

  Future<DateIdeaModel> generateIdea(DateIdeaRequest request) async {
    final response = await _dio.post(
      Endpoints.aiDateIdea,
      data: request.toJson(),
    );
    return DateIdeaModel.fromJson(response.data as Map<String, dynamic>);
  }
}
