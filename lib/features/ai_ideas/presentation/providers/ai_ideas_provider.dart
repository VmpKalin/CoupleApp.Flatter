import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/features/ai_ideas/data/ai_ideas_api.dart';
import 'package:couples_app/features/ai_ideas/domain/models/date_idea_model.dart';

final aiIdeasApiProvider = Provider<AiIdeasApi>((ref) {
  return AiIdeasApi(ref.watch(dioProvider));
});

class AiIdeasState {
  final DateIdeaModel? currentIdea;
  final List<DateIdeaModel> savedIdeas;
  final bool isLoading;
  final String? error;

  const AiIdeasState({
    this.currentIdea,
    this.savedIdeas = const [],
    this.isLoading = false,
    this.error,
  });

  AiIdeasState copyWith({
    DateIdeaModel? currentIdea,
    List<DateIdeaModel>? savedIdeas,
    bool? isLoading,
    String? error,
    bool clearCurrentIdea = false,
  }) {
    return AiIdeasState(
      currentIdea:
          clearCurrentIdea ? null : (currentIdea ?? this.currentIdea),
      savedIdeas: savedIdeas ?? this.savedIdeas,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AiIdeasNotifier extends StateNotifier<AiIdeasState> {
  final AiIdeasApi _api;

  AiIdeasNotifier(this._api) : super(const AiIdeasState());

  Future<void> generateIdea(DateIdeaRequest request) async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      clearCurrentIdea: true,
    );
    try {
      final idea = await _api.generateIdea(request);
      state = state.copyWith(currentIdea: idea, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void saveCurrentIdea() {
    final idea = state.currentIdea;
    if (idea == null) return;
    if (state.savedIdeas.any((i) => i.title == idea.title)) return;
    state = state.copyWith(savedIdeas: [idea, ...state.savedIdeas]);
  }

  void removeSavedIdea(int index) {
    final updated = List<DateIdeaModel>.from(state.savedIdeas);
    if (index >= 0 && index < updated.length) {
      updated.removeAt(index);
      state = state.copyWith(savedIdeas: updated);
    }
  }
}

final aiIdeasNotifierProvider =
    StateNotifierProvider<AiIdeasNotifier, AiIdeasState>((ref) {
  return AiIdeasNotifier(ref.watch(aiIdeasApiProvider));
});
