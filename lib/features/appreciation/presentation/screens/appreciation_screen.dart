import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import 'package:couples_app/core/theme/app_colors.dart';
import 'package:couples_app/core/theme/app_text_styles.dart';
import 'package:couples_app/features/appreciation/domain/models/appreciation_model.dart';
import 'package:couples_app/features/appreciation/presentation/providers/appreciation_provider.dart';
import 'package:couples_app/features/appreciation/presentation/screens/add_appreciation_screen.dart';
import 'package:couples_app/features/auth/presentation/providers/auth_provider.dart';

class AppreciationScreen extends ConsumerStatefulWidget {
  const AppreciationScreen({super.key});

  @override
  ConsumerState<AppreciationScreen> createState() =>
      _AppreciationScreenState();
}

class _AppreciationScreenState extends ConsumerState<AppreciationScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appreciationNotifierProvider);
    final filter = ref.watch(appreciationFilterProvider);
    final currentUserId = ref.watch(
      authProvider.select((s) => s.user?.id),
    );

    final filteredNotes = _filterNotes(state.notes, filter, currentUserId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Подяки & компліменти 💛'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.heading3.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      body: Column(
        children: [
          _buildFilterChips(filter),
          Expanded(
            child: state.isLoading
                ? _buildShimmerList()
                : filteredNotes.isEmpty
                    ? _buildEmptyState()
                    : _buildNotesList(filteredNotes),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.favorite),
        label: const Text('Подякувати'),
      ),
    );
  }

  List<AppreciationNoteModel> _filterNotes(
    List<AppreciationNoteModel> notes,
    AppreciationFilter filter,
    String? userId,
  ) {
    if (userId == null) return notes;
    return switch (filter) {
      AppreciationFilter.all => notes,
      AppreciationFilter.received =>
        notes.where((n) => n.toUserId == userId).toList(),
      AppreciationFilter.sent =>
        notes.where((n) => n.fromUserId == userId).toList(),
    };
  }

  Widget _buildFilterChips(AppreciationFilter current) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: AppreciationFilter.values.map((f) {
          final selected = f == current;
          final label = switch (f) {
            AppreciationFilter.all => 'Всі',
            AppreciationFilter.received => 'Отримані',
            AppreciationFilter.sent => 'Надіслані',
          };
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: selected,
              label: Text(label),
              labelStyle: AppTextStyles.labelLarge.copyWith(
                color: selected
                    ? AppColors.onPrimary
                    : AppColors.textPrimary,
              ),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.divider,
                ),
              ),
              onSelected: (_) {
                ref.read(appreciationFilterProvider.notifier).state = f;
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[200]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('💛', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'Тут з\'являться ваші подяки.\nПочни першим! 💛',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesList(List<AppreciationNoteModel> notes) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          ref.read(appreciationNotifierProvider.notifier).loadNotes(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Dismissible(
              key: ValueKey(note.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (_) => _confirmDelete(context),
              onDismissed: (_) {
                ref
                    .read(appreciationNotifierProvider.notifier)
                    .deleteNote(note.id);
              },
              child: _buildNoteCard(note),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNoteCard(AppreciationNoteModel note) {
    final dateStr = DateFormat('d MMM, HH:mm', 'uk').format(note.createdAt);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                note.category.emoji,
                style: const TextStyle(fontSize: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.category.label,
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      '${note.fromUserName} → ${note.toUserName}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                dateStr,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            note.text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Видалити подяку?'),
        content: const Text('Цю дію неможливо скасувати.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddAppreciationBottomSheet(),
    );
  }
}
