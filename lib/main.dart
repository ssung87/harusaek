import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/auth/onboarding_providers.dart';
import 'features/notifications/notification_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await MobileAds.instance.initialize();

  final container = ProviderContainer();
  await container.read(notificationServiceProvider).initialize();

  final prefs = await SharedPreferences.getInstance();
  final onboardingDone = prefs.getBool(onboardingDoneKey) ?? false;
  container.read(onboardingDoneProvider.notifier).set(onboardingDone);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const HarusaekApp(),
    ),
  );
}
