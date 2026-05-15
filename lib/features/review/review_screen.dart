import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/mood_colors.dart';
import '../../core/utils/harusaek_date.dart';
import '../ads/banner_ad_widget.dart';
import '../entry/entry_model.dart';
import '../entry/entry_providers.dart';
import 'month_stats.dart';

const _moodLabels = <Mood, String>{
  Mood.red: '빨강',
  Mood.orange: '주황',
  Mood.yellow: '노랑',
  Mood.green: '초록',
  Mood.blue: '파랑',
  Mood.none: '미선택',
};

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final today = HarusaekDate.today();
    _year = today.year;
    _month = today.month;
  }

  bool get _isCurrentOrFuture {
    final today = HarusaekDate.today();
    return _year > today.year || (_year == today.year && _month >= today.month);
  }

  void _shiftMonth(int delta) {
    var y = _year;
    var m = _month + delta;
    if (m < 1) {
      y -= 1;
      m = 12;
    } else if (m > 12) {
      y += 1;
      m = 1;
    }
    setState(() {
      _year = y;
      _month = m;
    });
  }

  Map<String, Entry> _filterToMonth(Map<String, Entry> yearEntries) {
    final monthStr = _month.toString().padLeft(2, '0');
    final prefix = '$_year-$monthStr-';
    return {
      for (final e in yearEntries.entries)
        if (e.key.startsWith(prefix)) e.key: e.value,
    };
  }

  @override
  Widget build(BuildContext context) {
    final yearAsync = ref.watch(yearEntriesProvider(_year));
    final today = HarusaekDate.today();

    return Scaffold(
      appBar: AppBar(title: const Text('월별 회고')),
      bottomNavigationBar: const BannerAdWidget(),
      body: yearAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류: $e')),
        data: (yearEntries) {
          final monthEntries = _filterToMonth(yearEntries);
          final stats = computeMonthStats(
            monthEntries: monthEntries,
            year: _year,
            month: _month,
            today: today,
          );
          return _ReviewBody(
            year: _year,
            month: _month,
            stats: stats,
            onPrev: () => _shiftMonth(-1),
            onNext: _isCurrentOrFuture ? null : () => _shiftMonth(1),
          );
        },
      ),
    );
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({
    required this.year,
    required this.month,
    required this.stats,
    required this.onPrev,
    required this.onNext,
  });

  final int year;
  final int month;
  final MonthStats stats;
  final VoidCallback onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MonthSelector(
            year: year,
            month: month,
            onPrev: onPrev,
            onNext: onNext,
          ),
          const SizedBox(height: AppSpacing.lg),
          _EntryRateCard(stats: stats),
          const SizedBox(height: AppSpacing.lg),
          if (stats.totalEntries > 0) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: _DominantMoodSection(
                      dominantMood: stats.dominantMood,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    flex: 3,
                    child: _MoodDistribution(stats: stats),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _InsightCard(stats: stats),
          ] else
            _EmptyMonthCard(),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({
    required this.year,
    required this.month,
    required this.onPrev,
    required this.onNext,
  });

  final int year;
  final int month;
  final VoidCallback onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrev,
        ),
        Text(
          '$year년 $month월',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: onNext,
        ),
      ],
    );
  }
}

class _EntryRateCard extends StatelessWidget {
  const _EntryRateCard({required this.stats});

  final MonthStats stats;

  @override
  Widget build(BuildContext context) {
    final ratio = stats.daysInPeriod == 0
        ? 0.0
        : (stats.totalEntries / stats.daysInPeriod).clamp(0.0, 1.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${stats.daysInPeriod}일 중 ${stats.totalEntries}일 기록',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DominantMoodSection extends StatelessWidget {
  const _DominantMoodSection({required this.dominantMood});

  final Mood? dominantMood;

  @override
  Widget build(BuildContext context) {
    if (dominantMood == null) {
      return const SizedBox.shrink();
    }
    final brightness = Theme.of(context).brightness;
    final color = MoodColors.of(dominantMood!, brightness);
    return Column(
      children: [
        Text(
          '가장 많은 색',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          _moodLabels[dominantMood!] ?? '',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _MoodDistribution extends StatelessWidget {
  const _MoodDistribution({required this.stats});

  final MonthStats stats;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final visibleMoods = Mood.values
        .where((m) => (stats.moodCounts[m] ?? 0) > 0)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '감정 분포',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            height: 16,
            child: Row(
              children: [
                for (final mood in visibleMoods)
                  Expanded(
                    flex: stats.moodCounts[mood]!,
                    child: Container(color: MoodColors.of(mood, brightness)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final mood in visibleMoods)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: MoodColors.of(mood, brightness),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(_moodLabels[mood] ?? ''),
                const Spacer(),
                Text('${stats.moodCounts[mood]}일'),
              ],
            ),
          ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.stats});

  final MonthStats stats;

  @override
  Widget build(BuildContext context) {
    final insight = generateMonthInsight(stats);
    if (insight == null) return const SizedBox.shrink();

    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final dominant = stats.dominantMood;
    final dominantColor =
        dominant != null ? MoodColors.of(dominant, brightness) : null;
    final base = brightness == Brightness.dark
        ? scheme.surfaceContainerHighest
        : Colors.white;
    final cardColor = dominantColor != null
        ? Color.lerp(base, dominantColor, 0.25)
        : scheme.surfaceContainerLow;

    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '종합 분석',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              insight,
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMonthCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Center(child: Text('이번 달 기록이 없어요')),
    );
  }
}
