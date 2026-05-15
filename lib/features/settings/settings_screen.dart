import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/harusaek_date.dart';
import '../auth/auth_providers.dart';
import '../debug/sample_data_seeder.dart';
import '../entry/entry_providers.dart';
import '../notifications/notification_preferences.dart';
import '../notifications/notification_providers.dart';

const _privacyPolicyUrl =
    'https://ssung87.github.io/harusaek/privacy_policy.html';
const _contactEmail = 'hyunsung1987@gmail.com';
const _appVersion = '1.0.0';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _loading = true;
  bool _enabled = false;
  int _hour = NotificationPreferences.defaultHour;
  int _minute = NotificationPreferences.defaultMinute;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final enabled = await NotificationPreferences.isEnabled();
    final hour = await NotificationPreferences.getHour();
    final minute = await NotificationPreferences.getMinute();
    if (!mounted) return;
    setState(() {
      _enabled = enabled;
      _hour = hour;
      _minute = minute;
      _loading = false;
    });
  }

  Future<void> _toggleEnabled(bool value) async {
    final service = ref.read(notificationServiceProvider);
    if (value) {
      final osEnabled = await service.areNotificationsEnabled();
      if (!osEnabled) {
        final granted = await service.requestPermission();
        if (!granted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('시스템 설정에서 알림 권한을 허용해주세요')),
          );
          return;
        }
      }
      await service.scheduleDailyReminder(hour: _hour, minute: _minute);
    } else {
      await service.cancelDailyReminder();
    }
    await NotificationPreferences.setEnabled(value);
    if (!mounted) return;
    setState(() => _enabled = value);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (picked == null || !mounted) return;
    await NotificationPreferences.setTime(
      hour: picked.hour,
      minute: picked.minute,
    );
    if (_enabled) {
      await ref.read(notificationServiceProvider).scheduleDailyReminder(
            hour: picked.hour,
            minute: picked.minute,
          );
    }
    if (!mounted) return;
    setState(() {
      _hour = picked.hour;
      _minute = picked.minute;
    });
  }

  Future<void> _runSeed(bool clear) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(
      content: Text(clear ? '샘플 데이터 삭제 중...' : '샘플 데이터 생성 중...'),
    ));

    try {
      if (clear) {
        await clearSampleData(
          uid: user.uid,
          firestore: ref.read(firestoreProvider),
        );
      } else {
        await seedSampleData(
          uid: user.uid,
          entryRepo: ref.read(entryRepositoryProvider),
          firestore: ref.read(firestoreProvider),
        );
      }
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(clear ? '샘플 데이터 삭제됨' : '샘플 데이터 30일치 생성됨'),
      ));
    } catch (e) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text('오류: $e')));
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('링크를 열 수 없어요: $url')),
      );
    }
  }

  Future<void> _openEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    final ok = await launchUrl(uri);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('메일 앱을 열 수 없어요')),
      );
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('계정 삭제'),
        content: const Text(
          '정말 계정을 삭제하시겠어요?\n\n'
          '· 작성한 모든 일기가 영구 삭제됩니다\n'
          '· 스트릭 기록이 사라집니다\n'
          '· 이 작업은 되돌릴 수 없습니다',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _performDeleteAccount();
  }

  Future<void> _performDeleteAccount() async {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final user = ref.read(firebaseAuthProvider).currentUser;
      if (user == null) return;
      final uid = user.uid;
      final firestore = ref.read(firestoreProvider);

      // 1. entries 일괄 삭제 (Firestore batch 최대 500/회)
      final entries = await firestore
          .collection('users')
          .doc(uid)
          .collection('entries')
          .get();
      for (var i = 0; i < entries.docs.length; i += 500) {
        final batch = firestore.batch();
        final end = (i + 500).clamp(0, entries.docs.length);
        for (var j = i; j < end; j++) {
          batch.delete(entries.docs[j].reference);
        }
        await batch.commit();
      }

      // 2. user 문서 삭제
      await firestore.collection('users').doc(uid).delete();

      // 3. Firebase Auth 계정 삭제 (재인증 필요 시 재인증)
      try {
        await user.delete();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login') {
          final googleSignIn = ref.read(googleSignInProvider);
          final account = await googleSignIn.authenticate();
          final auth = account.authentication;
          final credential =
              GoogleAuthProvider.credential(idToken: auth.idToken);
          await user.reauthenticateWithCredential(credential);
          await user.delete();
        } else {
          rethrow;
        }
      }

      // 4. Google Sign-In 세션 정리
      await ref.read(googleSignInProvider).signOut();
      // authStateProvider가 null을 emit하면 router가 /login으로 리다이렉트.
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // dismiss progress
      messenger.showSnackBar(SnackBar(content: Text('삭제 실패: $e')));
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('로그아웃'),
        content: const Text('로그아웃 하시겠어요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('로그아웃'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('설정')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
          const _SectionHeader('알림'),
          SwitchListTile(
            title: const Text('매일 알림'),
            value: _enabled,
            onChanged: _toggleEnabled,
          ),
          ListTile(
            title: const Text('알림 시간'),
            trailing: Text(_formatTime(_hour, _minute)),
            enabled: _enabled,
            onTap: _enabled ? _pickTime : null,
          ),
          const Divider(),
          const _SectionHeader('스트릭'),
          const _GraceTile(),
          const Divider(),
          const _SectionHeader('계정'),
          const _AccountTiles(),
          ListTile(
            leading: Icon(
              Icons.delete_forever_outlined,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              '계정 삭제',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            onTap: _confirmDeleteAccount,
          ),
          const Divider(),
          const _SectionHeader('정보'),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('개인정보처리방침'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => _openUrl(_privacyPolicyUrl),
          ),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('문의'),
            subtitle: const Text(_contactEmail),
            onTap: () => _openEmail(_contactEmail),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('앱 버전'),
            trailing: Text(_appVersion),
          ),
          if (kDebugMode) ...[
            const Divider(),
            const _SectionHeader('개발 도구 (디버그 빌드 전용)'),
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: const Text('샘플 데이터 30일 생성'),
              subtitle: const Text('스크린샷용. 8일 연속 streak + 다양한 색.'),
              onTap: () => _runSeed(false),
            ),
            ListTile(
              leading: const Icon(Icons.delete_sweep_outlined),
              title: const Text('샘플 데이터 삭제'),
              onTap: () => _runSeed(true),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: OutlinedButton(
              onPressed: _confirmLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('로그아웃'),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

String _formatTime(int hour, int minute) {
  final h = hour.toString().padLeft(2, '0');
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m';
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _GraceTile extends ConsumerWidget {
  const _GraceTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDoc = ref.watch(userDocProvider).value;
    final today = HarusaekDate.today();
    final todayMonth =
        '${today.year}-${today.month.toString().padLeft(2, '0')}';
    final graceUsedAt = userDoc?.graceUsedAt;
    final usedThisMonth =
        graceUsedAt != null && graceUsedAt.startsWith(todayMonth);

    final subtitle = usedThisMonth
        ? '사용함 (${HarusaekDate.formatKorean(HarusaekDate.parseId(graceUsedAt))})'
        : '사용 가능 (월 1회)';

    return ListTile(
      title: const Text('이번 달 유예권'),
      subtitle: Text(subtitle),
      leading: Icon(
        usedThisMonth ? Icons.bookmark : Icons.bookmark_border,
      ),
    );
  }
}

class _AccountTiles extends ConsumerWidget {
  const _AccountTiles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final email = user?.email ?? '-';
    final created = user?.metadata.creationTime;
    final createdText =
        created == null ? '-' : HarusaekDate.formatKorean(created);

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.email_outlined),
          title: const Text('이메일'),
          subtitle: Text(email),
        ),
        ListTile(
          leading: const Icon(Icons.cake_outlined),
          title: const Text('가입일'),
          subtitle: Text(createdText),
        ),
      ],
    );
  }
}
