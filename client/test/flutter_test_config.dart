import 'dart:async';

import 'package:multigames_client/core/graphics_quality.dart';

/// В тестах сезон по умолчанию выключен: бесконечные частицы не дают
/// pumpAndSettle завершиться. Проверки сезона сами включают полную графику.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  debugAutoSimplifiedGraphics = true;
  await testMain();
}
