import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/theme/mood_colors.dart';
import '../../core/utils/harusaek_date.dart';
import '../entry/entry_model.dart';
import '../entry/entry_repository.dart';

const _sampleTexts = [
  '오늘은 카페에서 책을 읽었어',
  '비가 와서 우산을 챙겼다',
  '친구랑 저녁 먹으러 갔어',
  '운동하고 푹 잤음',
  '엄마랑 통화. 마음이 따뜻',
  '프로젝트 마감일. 휴',
  '산책하며 봄 냄새 맡음',
  '영화 한 편 봤다',
  '아이스 아메리카노가 최고',
  '고양이가 무릎에 올라왔다',
  '음악 들으며 하루 마무리',
  '바쁘지만 한 줄은 남기자',
  '드디어 주말!',
  '오랜만에 그림을 그렸어',
  '바다 보고 싶다',
  '새 책을 샀다. 설렘',
  '점심에 김치찌개 먹음',
  '회의가 길어서 지쳤다',
  '햇살이 좋아서 산책',
  '저녁에 별이 보였어',
  '오늘은 좀 멍한 하루',
  '드라마 한 편 정주행',
  '비빔밥이 진짜 맛있었음',
  '운동 끝나고 개운함',
  '카페에서 일했다',
  '친구 결혼식 다녀옴',
  '컨디션 좋은 날',
  '책 한 권 다 읽었다',
  '바람이 시원해서 좋음',
  '오늘 하루도 수고했어',
];

const _sampleMoods = [
  Mood.green,
  Mood.blue,
  Mood.yellow,
  Mood.green,
  Mood.orange,
  Mood.red,
  Mood.green,
  Mood.yellow,
  Mood.green,
  Mood.green,
  Mood.blue,
  Mood.yellow,
  Mood.green,
  Mood.green,
  Mood.blue,
  Mood.orange,
  Mood.yellow,
  Mood.red,
  Mood.green,
  Mood.blue,
  Mood.none,
  Mood.green,
  Mood.yellow,
  Mood.green,
  Mood.yellow,
  Mood.green,
  Mood.green,
  Mood.blue,
  Mood.yellow,
  Mood.green,
];

/// 지난 30일치 entry를 생성. 0~7일 전은 연속(streak=8), 8~29일 전은 ~70%만.
/// 결과: 히트맵 채워짐 + streak 8 + 색 분포 다양.
Future<void> seedSampleData({
  required String uid,
  required EntryRepository entryRepo,
  required FirebaseFirestore firestore,
}) async {
  final today = HarusaekDate.today();

  for (var daysAgo = 0; daysAgo < 30; daysAgo++) {
    if (daysAgo > 7 && daysAgo % 3 == 0) continue;

    final date = today.subtract(Duration(days: daysAgo));
    final dateId = HarusaekDate.formatId(date);
    await entryRepo.saveEntry(
      uid,
      Entry(
        date: dateId,
        text: _sampleTexts[daysAgo % _sampleTexts.length],
        mood: _sampleMoods[daysAgo % _sampleMoods.length],
        createdAt: date,
      ),
    );
  }

  await firestore.collection('users').doc(uid).set({
    'streakCount': 8,
    'maxStreak': 8,
    'lastEntryDate': HarusaekDate.formatId(today),
  }, SetOptions(merge: true));
}

/// 시드 데이터 일괄 삭제 (지난 30일 entry + streak 초기화).
Future<void> clearSampleData({
  required String uid,
  required FirebaseFirestore firestore,
}) async {
  final today = HarusaekDate.today();
  final entriesRef = firestore.collection('users').doc(uid).collection('entries');

  for (var daysAgo = 0; daysAgo < 30; daysAgo++) {
    final date = today.subtract(Duration(days: daysAgo));
    final dateId = HarusaekDate.formatId(date);
    await entriesRef.doc(dateId).delete();
  }

  await firestore.collection('users').doc(uid).set({
    'streakCount': 0,
    'maxStreak': 0,
    'lastEntryDate': null,
    'graceUsedAt': null,
  }, SetOptions(merge: true));
}
