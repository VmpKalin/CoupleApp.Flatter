import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import 'package:couples_app/core/theme/app_colors.dart';
import 'package:couples_app/core/theme/app_text_styles.dart';
import 'package:couples_app/features/ai_ideas/domain/models/date_idea_model.dart';
import 'package:couples_app/features/ai_ideas/presentation/providers/ai_ideas_provider.dart';

class DateIdeasScreen extends ConsumerStatefulWidget {
  const DateIdeasScreen({super.key});

  @override
  ConsumerState<DateIdeasScreen> createState() => _DateIdeasScreenState();
}

class _DateIdeasScreenState extends ConsumerState<DateIdeasScreen> {
  String? _budget;
  String? _season;
  String? _duration;
  final _preferencesController = TextEditingController();

  static const _budgetOptions = [
    ('💰', 'Бюджетно', 'low'),
    ('💸', 'Середнє', 'medium'),
    ('💎', 'Преміум', 'high'),
  ];

  static const _seasonOptions = [
    ('🌸', 'Весна', 'spring'),
    ('☀️', 'Літо', 'summer'),
    ('🍂', 'Осінь', 'autumn'),
    ('❄️', 'Зима', 'winter'),
  ];

  static const _durationOptions = [
    ('⏰', '1-2 год', 'short'),
    ('🌅', 'Пів дня', 'half_day'),
    ('📅', 'Весь день', 'full_day'),
    ('🏕️', 'Вікенд', 'weekend'),
  ];

  @override
  void dispose() {
    _preferencesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiIdeasNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ідеї для побачень ✨'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: AppTextStyles.heading3.copyWith(
          color: AppColors.textPrimary,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFilterSection(
              'Бюджет',
              _budgetOptions,
              _budget,
              (v) => setState(
                  () => _budget = _budget == v ? null : v),
            ),
            const SizedBox(height: 12),
            _buildFilterSection(
              'Сезон',
              _seasonOptions,
              _season,
              (v) => setState(
                  () => _season = _season == v ? null : v),
            ),
            const SizedBox(height: 12),
            _buildFilterSection(
              'Тривалість',
              _durationOptions,
              _duration,
              (v) => setState(
                  () => _duration = _duration == v ? null : v),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _preferencesController,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Побажання (за бажанням)',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildGenerateButton(state.isLoading),
            const SizedBox(height: 20),
            if (state.isLoading) _buildLoadingState(),
            if (state.currentIdea != null && !state.isLoading)
              _buildIdeaCard(state.currentIdea!),
            if (state.error != null && !state.isLoading)
              _buildErrorState(),
            if (state.savedIdeas.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Збережені ідеї',
                style: AppTextStyles.heading3.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 140,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.savedIdeas.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) =>
                      _buildSavedIdeaCard(state.savedIdeas[index], index),
                ),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(
    String title,
    List<(String, String, String)> options,
    String? selected,
    ValueChanged<String> onSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: options.map((opt) {
            final isSelected = selected == opt.$3;
            return ChoiceChip(
              selected: isSelected,
              label: Text('${opt.$1} ${opt.$2}'),
              labelStyle: AppTextStyles.labelMedium.copyWith(
                color: isSelected
                    ? AppColors.onPrimary
                    : AppColors.textPrimary,
              ),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              onSelected: (_) => onSelected(opt.$3),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildGenerateButton(bool isLoading) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: isLoading ? null : AppColors.primaryGradient,
        color: isLoading ? AppColors.divider : null,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isLoading
            ? []
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : _generate,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTextStyles.button,
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textSecondary,
                ),
              )
            : const Text('✨ Згенерувати ідею'),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey[200]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Думаємо над ідеєю... 💭',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Щось пішло не так. Спробуйте ще раз.',
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.error,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildIdeaCard(DateIdeaModel idea) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            idea.title,
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          if (idea.tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: idea.tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    tag,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 12),
          MarkdownBody(
            data: idea.idea,
            styleSheet: MarkdownStyleSheet(
              p: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _generate,
                  icon: const Text('🔄'),
                  label: const Text('Ще ідея'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(aiIdeasNotifierProvider.notifier)
                        .saveCurrentIdea();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ідею збережено! 💾'),
                      ),
                    );
                  },
                  icon: const Text('💾'),
                  label: const Text('Зберегти'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () {
                Share.share(
                  '${idea.title}\n\n${idea.idea}\n\n#CouplesApp',
                );
              },
              icon: const Icon(Icons.share, size: 18),
              label: const Text('Поділитися'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedIdeaCard(DateIdeaModel idea, int index) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            idea.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          if (idea.tags.isNotEmpty)
            Text(
              idea.tags.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.secondary,
              ),
            ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomRight,
            child: GestureDetector(
              onTap: () {
                ref
                    .read(aiIdeasNotifierProvider.notifier)
                    .removeSavedIdea(index);
              },
              child: const Icon(
                Icons.delete_outline,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _generate() {
    final request = DateIdeaRequest(
      preferences: _preferencesController.text.trim().isEmpty
          ? null
          : _preferencesController.text.trim(),
      budget: _budget,
      season: _season,
      duration: _duration,
    );
    ref.read(aiIdeasNotifierProvider.notifier).generateIdea(request);
  }
}
