import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AAB для Play Internal собирается с targetSdk 36', () {
    final file = File('android/app/build.gradle.kts');
    expect(file.existsSync(), isTrue);
    expect(
      file.readAsStringSync().contains(RegExp(r'targetSdk\s*=\s*36')),
      isTrue,
      reason: 'Play с 31.08.2026 отклоняет AAB с targetSdk < 36',
    );
  });

  test('release включает R8: shrink, obfuscate, optimize', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final rules = File('android/app/proguard-rules.pro');
    expect(gradle, contains('isMinifyEnabled = true'));
    expect(gradle, contains('isShrinkResources = true'));
    expect(gradle, contains('proguard-android-optimize.txt'));
    expect(rules.existsSync(), isTrue);
    expect(rules.readAsStringSync(), contains('com.zozugames.app.MainActivity'));
  });

  test('release R8: Play Core не дублирует in_app_update', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    final rules = File('android/app/proguard-rules.pro').readAsStringSync();
    expect(
      gradle.contains('implementation("com.google.android.play:core:'),
      isFalse,
      reason:
          'play:core:1.10.x дублирует app-update из in_app_update и роняет checkDevReleaseDuplicateClasses',
    );
    expect(
      gradle.contains("implementation('com.google.android.play:core:"),
      isFalse,
    );
    expect(
      rules,
      contains('-dontwarn com.google.android.play.core.**'),
      reason:
          'embedding Flutter ссылается на splitinstall; deferred components нет, классы не грузятся',
    );
  });
}
