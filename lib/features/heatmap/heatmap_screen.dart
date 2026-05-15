import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/mood_colors.dart';
import '../../core/utils/harusaek_date.dart';
import '../ads/banner_ad_widget.dart';
import '../entry/entry_model.dart';
import '../entry/entry_providers.dart';
import 'year_grid.dart';

class HeatmapScreen extends ConsumerStatefulWidget {
  const HeatmapScreen({super.key});

  @override
  ConsumerState<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends ConsumerState<HeatmapScreen> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = HarusaekDate.today().year;
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(yearEntriesProvider(_year));
    final today = HarusaekDate.today();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _year -= 1),
            ),
            Text('$_year', style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _year >= today.year
                  ? null
                  : () => setState(() => _year += 1),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: entriesAsync.when(
        loading: () => const _HeatmapSkeleton(),
        error: (e, _) => Center(child: Text('오류: $e')),
        data: (entries) => _Heatmap(year: _year, today: today, entries: entries),
      ),
      bottomNavigationBar: const BannerAdWidget(),
    );
  }
}

const double _cellSize = 22;
const double _cellGap = 3;
const double _columnWidth = _cellSize + _cellGap;

class _Heatmap extends StatefulWidget {
  const _Heatmap({
    required this.year,
    required this.today,
    required this.entries,
  });

  final int year;
  final DateTime today;
  final Map<String, Entry> entries;

  @override
  State<_Heatmap> createState() => _HeatmapState();
}

class _HeatmapState extends State<_Heatmap> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToToday());
  }

  @override
  void didUpdateWidget(covariant _Heatmap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.year != widget.year) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToToday());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToToday() {
    if (!_scrollController.hasClients) return;
    if (widget.year != widget.today.year) {
      _scrollController.jumpTo(0);
      return;
    }
    final firstDay = DateTime(widget.year, 1, 1);
    final daysFromJan1 = widget.today.difference(firstDay).inDays;
    final firstDayRow = firstDay.weekday % 7;
    final columnIndex = (daysFromJan1 + firstDayRow) ~/ 7;
    final viewport = _scrollController.position.viewportDimension;
    final target = columnIndex * _columnWidth - viewport / 2 + _cellSize / 2;
    final clamped = target.clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController.jumpTo(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final grid = buildYearGrid(widget.year);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MonthLabels(grid: grid),
                const SizedBox(height: AppSpacing.xs),
                _Grid(
                  grid: grid,
                  today: widget.today,
                  entries: widget.entries,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _YearRecap(
            year: widget.year,
            today: widget.today,
            entries: widget.entries,
          ),
        ],
      ),
    );
  }
}

class _YearRecap extends StatelessWidget {
  const _YearRecap({
    required this.year,
    required this.today,
    required this.entries,
  });

  final int year;
  final DateTime today;
  final Map<String, Entry> entries;

  int get _daysInPeriod {
    if (year < today.year) {
      return DateTime(year + 1, 1, 1)
          .subtract(const Duration(days: 1))
          .difference(DateTime(year, 1, 1))
          .inDays +
          1;
    }
    if (year == today.year) {
      return today.difference(DateTime(year, 1, 1)).inDays + 1;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final totalEntries = entries.length;
    final daysInPeriod = _daysInPeriod;
    final ratio = daysInPeriod == 0
        ? 0.0
        : (totalEntries / daysInPeriod).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();

    final moodCounts = <Mood, int>{for (final m in Mood.values) m: 0};
    for (final entry in entries.values) {
      moodCounts[entry.mood] = (moodCounts[entry.mood] ?? 0) + 1;
    }
    final visibleMoods =
        Mood.values.where((m) => (moodCounts[m] ?? 0) > 0).toList();

    if (totalEntries == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Center(child: Text('아직 기록이 없어요')),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '$year년 $totalEntries일 기록 ($percent%)',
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
          ),
          const SizedBox(height: AppSpacing.lg),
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
                      flex: moodCounts[mood]!,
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
                  Text('${moodCounts[mood]}일'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const _moodLabels = <Mood, String>{
  Mood.red: '빨강',
  Mood.orange: '주황',
  Mood.yellow: '노랑',
  Mood.green: '초록',
  Mood.blue: '파랑',
  Mood.none: '미선택',
};

class _Grid extends StatelessWidget {
  const _Grid({
    required this.grid,
    required this.today,
    required this.entries,
  });

  final YearGrid grid;
  final DateTime today;
  final Map<String, Entry> entries;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grid.columns
          .map((week) => _Week(week: week, today: today, entries: entries))
          .toList(),
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({
    required this.week,
    required this.today,
    required this.entries,
  });

  final List<DateTime?> week;
  final DateTime today;
  final Map<String, Entry> entries;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: _cellGap),
      child: Column(
        children: week
            .map((date) => _Cell(date: date, today: today, entries: entries))
            .toList(),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.date,
    required this.today,
    required this.entries,
  });

  final DateTime? date;
  final DateTime today;
  final Map<String, Entry> entries;

  @override
  Widget build(BuildContext context) {
    if (date == null) {
      return const SizedBox(width: _cellSize, height: _cellSize + _cellGap);
    }

    final brightness = Theme.of(context).brightness;
    final isFuture = date!.isAfter(today);
    final id = HarusaekDate.formatId(date!);
    final entry = entries[id];

    final Color color;
    if (isFuture) {
      color = Colors.transparent;
    } else if (entry != null) {
      color = MoodColors.of(entry.mood, brightness);
    } else {
      color = Theme.of(context).colorScheme.surfaceContainerHighest;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: _cellGap),
      child: GestureDetector(
        onTap: isFuture ? null : () => _showDetail(context, date!, entry),
        child: Container(
          width: _cellSize,
          height: _cellSize,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: isFuture
                ? Border.all(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    width: 0.5,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, DateTime date, Entry? entry) {
    final brightness = Theme.of(context).brightness;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.5,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (entry != null) ...[
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: MoodColors.of(entry.mood, brightness),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Text(
                      HarusaekDate.formatKorean(date),
                      style: Theme.of(ctx).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: SingleChildScrollView(
                    child: entry == null
                        ? Text(
                            '기록 없음',
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                            ),
                          )
                        : Text(
                            entry.text,
                            style: const TextStyle(fontSize: 18, height: 1.6),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthLabels extends StatelessWidget {
  const _MonthLabels({required this.grid});

  final YearGrid grid;

  @override
  Widget build(BuildContext context) {
    final labels = <Widget>[];
    var currentMonth = -1;

    for (var col = 0; col < grid.columns.length; col++) {
      final firstDayOfWeek = grid.columns[col].firstWhere(
        (d) => d != null,
        orElse: () => null,
      );
      if (firstDayOfWeek == null) continue;
      if (firstDayOfWeek.month != currentMonth) {
        currentMonth = firstDayOfWeek.month;
        labels.add(Positioned(
          left: col * _columnWidth,
          child: Text(
            '${firstDayOfWeek.month}월',
            style: const TextStyle(fontSize: 11),
          ),
        ));
      }
    }

    return SizedBox(
      width: grid.weekCount * _columnWidth,
      height: 18,
      child: Stack(children: labels),
    );
  }
}

class _HeatmapSkeleton extends StatelessWidget {
  const _HeatmapSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(53, (_) {
            return Padding(
              padding: const EdgeInsets.only(right: _cellGap),
              child: Column(
                children: List.generate(
                  7,
                  (_) => Padding(
                    padding: const EdgeInsets.only(bottom: _cellGap),
                    child: Container(
                      width: _cellSize,
                      height: _cellSize,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
