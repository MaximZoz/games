import 'package:flutter/material.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/widgets/framed_button.dart';

/// Кнопка «Новая игра» после офлайн-партии — одна на все игры.
class GameNewGameButton extends StatelessWidget {
  const GameNewGameButton({
    super.key,
    required this.onPressed,
    this.busy = false,
  });

  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return FramedButton(
      onPressed: busy ? null : onPressed,
      icon: Icons.replay_rounded,
      label: context.l10n.gameNewGame,
      loading: busy,
    );
  }
}
