import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class _MilestoneCopy {
  const _MilestoneCopy({
    required this.emoji,
    required this.title,
    required this.body,
  });

  final String emoji;
  final String title;
  final String body;
}

const _copy = <int, _MilestoneCopy>{
  3: _MilestoneCopy(
    emoji: '🌱',
    title: '3일 연속!',
    body: '작은 시작이 큰 결과를 만들어요',
  ),
  7: _MilestoneCopy(
    emoji: '🔥',
    title: '일주일 연속!',
    body: '한 주를 지켜냈어요',
  ),
  30: _MilestoneCopy(
    emoji: '⭐',
    title: '30일 연속!',
    body: '한 달의 기록을 완성했어요',
  ),
  100: _MilestoneCopy(
    emoji: '👑',
    title: '100일 연속!',
    body: '정말 대단해요',
  ),
};

Future<void> showStreakMilestoneDialog(BuildContext context, int milestone) {
  final copy = _copy[milestone];
  if (copy == null) return Future.value();

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => _MilestoneContent(copy: copy),
  );
}

class _MilestoneContent extends StatelessWidget {
  const _MilestoneContent({required this.copy});

  final _MilestoneCopy copy;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        builder: (context, t, child) {
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(copy.emoji, style: const TextStyle(fontSize: 72)),
              const SizedBox(height: AppSpacing.md),
              Text(
                copy.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                copy.body,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('계속하기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
