import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/rive_scene.dart';
import 'package:multigames_ui/widgets/app_appear.dart';

/// Пустое состояние: сцена Rive и уже существующая подпись экрана.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.message,
    this.sceneSize = 88,
  });

  final String message;
  final double sceneSize;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    return AppAppear(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RiveScene(kind: RiveSceneKind.empty, size: sceneSize),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
