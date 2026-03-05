import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/features/conflicts/data/conflicts_api.dart';
import 'package:couples_app/features/conflicts/domain/models/conflict_model.dart';

final conflictsApiProvider = Provider<ConflictsApi>((ref) {
  return ConflictsApi(ref.watch(dioProvider));
});

class ConflictsState {
  final List<ConflictPointModel> conflicts;
  final bool isLoading;
  final String? error;

  const ConflictsState({
    this.conflicts = const [],
    this.isLoading = false,
    this.error,
  });

  List<ConflictPointModel> get active =>
      conflicts.where((c) => !c.isResolved).toList();

  List<ConflictPointModel> get resolved =>
      conflicts.where((c) => c.isResolved).toList();

  ConflictsState copyWith({
    List<ConflictPointModel>? conflicts,
    bool? isLoading,
    String? error,
  }) {
    return ConflictsState(
      conflicts: conflicts ?? this.conflicts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ConflictsNotifier extends StateNotifier<ConflictsState> {
  final ConflictsApi _api;

  ConflictsNotifier(this._api) : super(const ConflictsState());

  Future<void> loadConflicts() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final conflicts = await _api.getConflicts();
      state = state.copyWith(conflicts: conflicts, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addConflict({
    required String trigger,
    String? description,
  }) async {
    try {
      final conflict = await _api.createConflict(
        trigger: trigger,
        description: description,
      );
      state = state.copyWith(conflicts: [conflict, ...state.conflicts]);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<void> resolveConflict(String id) async {
    try {
      final resolved = await _api.resolveConflict(id);
      state = state.copyWith(
        conflicts:
            state.conflicts.map((c) => c.id == id ? resolved : c).toList(),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteConflict(String id) async {
    final original = state.conflicts;
    state = state.copyWith(
      conflicts: state.conflicts.where((c) => c.id != id).toList(),
    );
    try {
      await _api.deleteConflict(id);
    } catch (e) {
      state = state.copyWith(conflicts: original, error: e.toString());
    }
  }
}

final conflictsNotifierProvider =
    StateNotifierProvider<ConflictsNotifier, ConflictsState>((ref) {
  final notifier = ConflictsNotifier(ref.watch(conflictsApiProvider));
  notifier.loadConflicts();
  return notifier;
});
