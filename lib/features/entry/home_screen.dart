import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/mood_colors.dart';
import '../../core/utils/harusaek_date.dart';
import '../auth/auth_providers.dart';
import '../auth/user_repository.dart';
import '../notifications/notification_preferences.dart';
import '../notifications/notification_providers.dart';
import '../streak/streak_milestone_dialog.dart';
import 'entry_model.dart';
import 'entry_providers.dart';

const _notificationsAskedKey = 'notifications_asked';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAskForNotifications());
  }

  Future<void> _maybeAskForNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_notificationsAskedKey) == true) return;
    final service = ref.read(notificationServiceProvider);
    final granted = await service.requestPermission();
    if (granted) {
      await service.scheduleDailyReminder();
      await NotificationPreferences.setEnabled(true);
    } else {
      await NotificationPreferences.setEnabled(false);
    }
    await prefs.setBool(_notificationsAskedKey, true);
  }

  @override
  Widget build(BuildContext context) {
    final today = HarusaekDate.today();
    final dateId = HarusaekDate.formatId(today);
    final entryAsync = ref.watch(entryByDateProvider(dateId));
    final userDoc = ref.watch(userDocProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(HarusaekDate.formatKorean(today)),
        actions: [
          if (userDoc != null && userDoc.streakCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Center(
                child: Text(
                  '🔥 ${userDoc.streakCount}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.calendar_view_month),
            tooltip: '연간 히트맵',
            onPressed: () => context.push('/heatmap'),
          ),
          IconButton(
            icon: const Icon(Icons.insights),
            tooltip: '월별 회고',
            onPressed: () => context.push('/review'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: '설정',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: entryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('오류: $e')),
        data: (entry) => entry == null
            ? _EntryEditor(date: dateId)
            : _EntryDisplay(entry: entry),
      ),
    );
  }
}

class _EntryEditor extends ConsumerStatefulWidget {
  const _EntryEditor({required this.date, this.initial});

  final String date;
  final Entry? initial;

  @override
  ConsumerState<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends ConsumerState<_EntryEditor> {
  late final TextEditingController _controller;
  late Mood _mood;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial?.text ?? '');
    _mood = widget.initial?.mood ?? Mood.none;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _saving = true);
    try {
      await ref.read(entryRepositoryProvider).saveEntry(
            user.uid,
            Entry(
              date: widget.date,
              text: text,
              mood: _mood,
              createdAt: widget.initial?.createdAt ?? DateTime.now(),
            ),
          );
      final todayId = HarusaekDate.formatId(HarusaekDate.today());
      StreakApplyResult? streakResult;
      if (widget.date == todayId) {
        streakResult = await ref
            .read(userRepositoryProvider)
            .applyEntryStreak(user.uid, todayId);
      }
      if (!mounted) return;
      if (streakResult?.graceConsumed == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('유예권 1장 사용됨 ✨')),
        );
      }
      final milestone = streakResult?.milestoneReached;
      if (milestone != null) {
        await showStreakMilestoneDialog(context, milestone);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 100,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: '오늘 하루를 한 문장으로...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('오늘의 기분', style: TextStyle(fontSize: 14)),
          const SizedBox(height: AppSpacing.sm),
          _MoodPicker(
            selected: _mood,
            onSelected: (m) => setState(() => _mood = m),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? '저장 중...' : '저장'),
          ),
        ],
      ),
    );
  }
}

class _EntryDisplay extends ConsumerWidget {
  const _EntryDisplay({required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final moodColor = MoodColors.of(entry.mood, brightness);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: moodColor.withAlpha(60),
              border: Border(left: BorderSide(color: moodColor, width: 4)),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(AppRadius.md),
                bottomRight: Radius.circular(AppRadius.md),
              ),
            ),
            child: Text(
              entry.text,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: TextButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('수정'),
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (ctx) => Padding(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.of(ctx).viewInsets.bottom,
                    ),
                    child: _EntryEditor(date: entry.date, initial: entry),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodPicker extends StatelessWidget {
  const _MoodPicker({required this.selected, required this.onSelected});

  final Mood selected;
  final ValueChanged<Mood> onSelected;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Wrap(
      spacing: AppSpacing.sm,
      children: Mood.values.map((mood) {
        final color = MoodColors.of(mood, brightness);
        final isSelected = selected == mood;
        return GestureDetector(
          onTap: () => onSelected(mood),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? Theme.of(context).colorScheme.onSurface
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
