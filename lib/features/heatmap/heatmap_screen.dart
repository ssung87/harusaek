import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/mood_colors.dart';
import '../../core/utils/harusaek_date.dart';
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
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({
    required this.year,
    required this.today,
    required this.entries,
  });

  final int year;
  final DateTime today;
  final Map<String, Entry> entries;

  @override
  Widget build(BuildContext context) {
    final grid = buildYearGrid(year);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MonthLabels(grid: grid),
                const SizedBox(height: AppSpacing.xs),
                _Grid(grid: grid, today: today, entries: entries),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Legend(),
        ],
      ),
    );
  }
}

const double _cellSize = 14;
const double _cellGap = 2;
const double _columnWidth = _cellSize + _cellGap;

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
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              HarusaekDate.formatKorean(date),
              style: Theme.of(ctx).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            if (entry == null)
              const Text('기록 없음')
            else
              Text(entry.text, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: AppSpacing.lg),
          ],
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

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('적음', style: TextStyle(fontSize: 12)),
        const SizedBox(width: AppSpacing.sm),
        ...Mood.values.map((mood) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: _cellSize,
                height: _cellSize,
                decoration: BoxDecoration(
                  color: MoodColors.of(mood, brightness),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            )),
        const SizedBox(width: AppSpacing.sm),
        const Text('많음', style: TextStyle(fontSize: 12)),
      ],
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
