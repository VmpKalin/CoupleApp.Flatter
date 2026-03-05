import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import 'package:couples_app/core/theme/app_colors.dart';
import 'package:couples_app/core/theme/app_text_styles.dart';
import 'package:couples_app/features/conflicts/domain/models/conflict_model.dart';
import 'package:couples_app/features/conflicts/presentation/providers/conflicts_provider.dart';
import 'package:couples_app/features/conflicts/presentation/screens/add_conflict_screen.dart';

const _kGreenAccent = Color(0xFF4CAF50);

class ConflictsScreen extends ConsumerStatefulWidget {
  const ConflictsScreen({super.key});

  @override
  ConsumerState<ConflictsScreen> createState() => _ConflictsScreenState();
}

class _ConflictsScreenState extends ConsumerState<ConflictsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(conflictsNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Спільний простір 🌿'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.heading3.copyWith(
          color: AppColors.textPrimary,
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: _kGreenAccent,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: _kGreenAccent,
          labelStyle: AppTextStyles.labelLarge,
          tabs: const [
            Tab(text: 'Активні'),
            Tab(text: 'Вирішені'),
          ],
        ),
      ),
      body: state.isLoading
          ? _buildShimmerList()
          : TabBarView(
              controller: _tabController,
              children: [
                _buildConflictsList(state.active, isResolved: false),
                _buildConflictsList(state.resolved, isResolved: true),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: _kGreenAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.eco),
        label: const Text('Зафіксувати'),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[200]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConflictsList(
    List<ConflictPointModel> conflicts, {
    required bool isResolved,
  }) {
    if (conflicts.isEmpty) {
      return _buildEmptyState(isResolved);
    }
    return RefreshIndicator(
      color: _kGreenAccent,
      onRefresh: () =>
          ref.read(conflictsNotifierProvider.notifier).loadConflicts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: conflicts.length,
        itemBuilder: (context, index) {
          final conflict = conflicts[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Dismissible(
              key: ValueKey(conflict.id),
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
                    .read(conflictsNotifierProvider.notifier)
                    .deleteConflict(conflict.id);
              },
              child: _buildConflictCard(conflict),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isResolved) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌿', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              isResolved
                  ? 'Поки немає вирішених питань'
                  : 'Все добре! Немає нічого що потребує уваги 🌿',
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

  Widget _buildConflictCard(ConflictPointModel conflict) {
    final dateStr =
        DateFormat('d MMM, HH:mm', 'uk').format(conflict.createdAt);
    final isResolved = conflict.isResolved;

    return Opacity(
      opacity: isResolved ? 0.6 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: isResolved ? Colors.grey[50] : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isResolved
              ? []
              : [
                  BoxShadow(
                    color: AppColors.cardShadow,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
          border:
              isResolved ? Border.all(color: AppColors.divider) : null,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  isResolved ? '✅' : '🌿',
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    conflict.trigger,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (conflict.description != null &&
                conflict.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                conflict.description!,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  conflict.reportedByName,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  dateStr,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            if (!isResolved) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref
                        .read(conflictsNotifierProvider.notifier)
                        .resolveConflict(conflict.id);
                  },
                  icon: const Text('✅'),
                  label: const Text('Позначити вирішеним'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kGreenAccent,
                    side: const BorderSide(color: _kGreenAccent),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Видалити запис?'),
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
      builder: (_) => const AddConflictBottomSheet(),
    );
  }
}
