import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/features/appreciation/data/appreciation_api.dart';
import 'package:couples_app/features/appreciation/domain/models/appreciation_model.dart';

final appreciationApiProvider = Provider<AppreciationApi>((ref) {
  return AppreciationApi(ref.watch(dioProvider));
});

enum AppreciationFilter { all, received, sent }

final appreciationFilterProvider = StateProvider<AppreciationFilter>(
  (ref) => AppreciationFilter.all,
);

class AppreciationState {
  final List<AppreciationNoteModel> notes;
  final bool isLoading;
  final String? error;

  const AppreciationState({
    this.notes = const [],
    this.isLoading = false,
    this.error,
  });

  AppreciationState copyWith({
    List<AppreciationNoteModel>? notes,
    bool? isLoading,
    String? error,
  }) {
    return AppreciationState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AppreciationNotifier extends StateNotifier<AppreciationState> {
  final AppreciationApi _api;

  AppreciationNotifier(this._api) : super(const AppreciationState());

  Future<void> loadNotes() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final notes = await _api.getNotes();
      state = state.copyWith(notes: notes, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addNote({
    required String text,
    required AppreciationCategory category,
  }) async {
    try {
      final note = await _api.createNote(text: text, category: category);
      state = state.copyWith(notes: [note, ...state.notes]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> deleteNote(String id) async {
    final original = state.notes;
    state = state.copyWith(
      notes: state.notes.where((n) => n.id != id).toList(),
    );
    try {
      await _api.deleteNote(id);
    } catch (e) {
      state = state.copyWith(notes: original, error: e.toString());
    }
  }
}

final appreciationNotifierProvider =
    StateNotifierProvider<AppreciationNotifier, AppreciationState>((ref) {
  final notifier = AppreciationNotifier(ref.watch(appreciationApiProvider));
  notifier.loadNotes();
  return notifier;
});
