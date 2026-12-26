import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/games/framework/game_gamepad.dart';
import 'package:multigames_client/core/haptics.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/games/game_balance_settle.dart';
import 'package:multigames_client/games/game_stake.dart';
import 'package:multigames_client/games/games_provider.dart' show GameInvite;
import 'package:multigames_client/games/rematch_match.dart';

export 'package:multigames_client/games/rematch_match.dart' show RematchTable;
export 'package:multigames_client/ui/widgets/game_outcome_panel.dart';
export 'package:multigames_game_kit/theme/turn_timer_style.dart';
import 'package:multigames_client/games/games_repository.dart'
    show formatStakeAmount, stakeCoinType;
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/pets/pet_win_bonus_line.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/widgets/balance_gain_animation.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/framed_avatar.dart';
import 'package:multigames_client/ui/widgets/framed_button.dart';
import 'package:multigames_client/ui/widgets/app_icon_button.dart';
import 'package:multigames_client/ui/widgets/app_text_link_button.dart';
import 'package:multigames_client/ui/widgets/framed_icon_button.dart';
import 'package:multigames_client/ui/widgets/game_fly_overlay.dart';
import 'package:multigames_client/ui/widgets/game_outcome_panel.dart';
import 'package:multigames_client/ui/widgets/gradient_card.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_game_kit/theme/turn_timer_style.dart';

/// Салют при победе — общий для всех игр.
class GameConfettiOverlay extends StatefulWidget {
  const GameConfettiOverlay({super.key, this.particleCount = 150});

  final int particleCount;

  @override
  State<GameConfettiOverlay> createState() => _GameConfettiOverlayState();
}

class _GameConfettiOverlayState extends State<GameConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_ConfettiParticle> _particles = [];
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _done = true);
      }
    });
    _controller.forward();
    Sfx.play(SfxId.win);
    Haptics.play(HapticKind.win);

    final r = math.Random();
    final dark = AppThemeBinding.current.brightness == Brightness.dark;
    final colors = [
      AppColors.accentStart,
      AppColors.accentEnd,
      Color(0xFFEC4899),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
    ];
    if (dark) {
      colors[2] = AppColors.accentSoft;
    }
    for (var i = 0; i < widget.particleCount; i++) {
      _particles.add(_ConfettiParticle(
        angle: r.nextDouble() * 2 * math.pi,
        speed: 350 + r.nextDouble() * 450,
        color: colors[r.nextInt(colors.length)],
        size: 4 + r.nextDouble() * 6,
        rotationSpeed: (r.nextDouble() * 2 - 1) * 8,
        gravity: 280 + r.nextDouble() * 120,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
          ),
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  _ConfettiParticle({
    required this.angle,
    required this.speed,
    required this.color,
    required this.size,
    required this.rotationSpeed,
    required this.gravity,
  });

  final double angle;
  final double speed;
  final Color color;
  final double size;
  final double rotationSpeed;
  final double gravity;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.particles, required this.progress});

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width * 0.5;
    final centerY = size.height * 0.35;
    const burstT = 0.12;
    const fadeStart = 0.55;
    final scale = math.min(size.width, size.height) / 400;

    for (final p in particles) {
      if (progress < burstT) {
        final t = progress / burstT;
        _drawParticle(
          canvas,
          centerX + math.cos(p.angle) * p.speed * t * scale,
          centerY + math.sin(p.angle) * p.speed * t * scale,
          p,
          t * 2 * math.pi,
          1,
        );
      } else {
        final fallT = (progress - burstT) / (1 - burstT);
        final burstX = centerX + math.cos(p.angle) * p.speed * scale;
        final burstY = centerY + math.sin(p.angle) * p.speed * scale;
        final alpha =
            1.0 - ((progress - fadeStart) / (1 - fadeStart)).clamp(0.0, 1.0);
        if (alpha > 0.01) {
          _drawParticle(
            canvas,
            burstX + math.sin(fallT * 2) * 20,
            burstY + p.gravity * fallT * fallT * scale * 1.5,
            p,
            fallT * p.rotationSpeed * math.pi,
            alpha,
          );
        }
      }
    }
  }

  void _drawParticle(
    Canvas canvas,
    double x,
    double y,
    _ConfettiParticle p,
    double rotation,
    double alpha,
  ) {
    final paint = Paint()
      ..color = p.color.withValues(alpha: alpha)
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.6),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) =>
      old.progress != progress;
}

const _presetAvatarIcons = <IconData>[
  Icons.face_rounded,
  Icons.face_2_rounded,
  Icons.face_3_rounded,
  Icons.face_4_rounded,
  Icons.face_5_rounded,
  Icons.face_6_rounded,
  Icons.man_rounded,
  Icons.woman_rounded,
  Icons.elderly_rounded,
  Icons.elderly_woman_rounded,
  Icons.person_rounded,
  Icons.child_care_rounded,
];

/// Последний показанный портрет игрока.
///
/// Кадр хода иногда приходит без `avatar_kind`: виджет на секунду получает
/// «letter» и рисует букву. Пока жив процесс, для того же id остаётся фото.
class PlayerAvatarMemory {
  PlayerAvatarMemory._();

  static final Map<String, ({String kind, String value})> _byUser = {};

  static bool hasPortrait(String kind, String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return false;
    if (kind == 'file') return true;
    if (kind == 'preset') {
      final idx = int.tryParse(raw);
      return idx != null && idx >= 0 && idx < _presetAvatarIcons.length;
    }
    return false;
  }

  static void store(String? userId, String kind, String value) {
    final id = userId?.trim() ?? '';
    if (id.isEmpty || id.startsWith('bot:')) return;
    if (!hasPortrait(kind, value)) return;
    _byUser[id] = (kind: kind, value: value.trim());
  }

  static ({String kind, String value})? lookup(String? userId) {
    final id = userId?.trim() ?? '';
    if (id.isEmpty || id.startsWith('bot:')) return null;
    return _byUser[id];
  }

  @visibleForTesting
  static void clear() => _byUser.clear();
}

/// Аватар игрока в рамке — общий для экранов партий.
class GamePlayerAvatar extends StatefulWidget {
  const GamePlayerAvatar({
    super.key,
    required this.displayName,
    required this.avatarKind,
    required this.avatarValue,
    this.userId,
    this.frameCode,
    this.frameColor,
    this.compact = false,
  });

  final String displayName;
  final String avatarKind;
  final String? avatarValue;
  final String? userId;
  final String? frameCode;
  final String? frameColor;
  final bool compact;

  @override
  State<GamePlayerAvatar> createState() => _GamePlayerAvatarState();
}

class _GamePlayerAvatarState extends State<GamePlayerAvatar> {
  String? _kind;
  String? _value;

  @override
  void initState() {
    super.initState();
    _remember(widget.avatarKind, widget.avatarValue);
  }

  @override
  void didUpdateWidget(covariant GamePlayerAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _kind = null;
      _value = null;
    }
    _remember(widget.avatarKind, widget.avatarValue);
  }

  void _remember(String kind, String? value) {
    if (PlayerAvatarMemory.hasPortrait(kind, value)) {
      _kind = kind;
      _value = value;
      PlayerAvatarMemory.store(widget.userId, kind, value!);
      return;
    }
    final held = PlayerAvatarMemory.lookup(widget.userId);
    if (held != null) {
      _kind = held.kind;
      _value = held.value;
      return;
    }
    if (_kind == null) {
      _kind = kind;
      _value = value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final kind = _kind ?? widget.avatarKind;
    final value = _value ?? widget.avatarValue;
    final r = widget.compact ? 18.0 : 22.0;
    Widget avatar;
    if (kind == 'file') {
      final raw = value?.trim() ?? '';
      if (raw.isEmpty) {
        avatar = _loading(r);
      } else {
        final img = AvatarMemoryCache.fromAvatarValue(value);
        avatar = img != null
            ? CircleAvatar(radius: r, backgroundImage: img)
            : _letter(r);
      }
    } else if (kind == 'preset' && value != null) {
      final idx = int.tryParse(value);
      avatar = (idx != null && idx >= 0 && idx < _presetAvatarIcons.length)
          ? CircleAvatar(
              radius: r,
              backgroundColor: AppColors.accentSoft,
              child:
                  Icon(_presetAvatarIcons[idx], color: AppColors.accentStart),
            )
          : _letter(r);
    } else {
      avatar = _letter(r);
    }
    return FramedAvatar(
      size: r * 2,
      borderWidth: widget.compact ? 2.4 : 3.0,
      frameCode: widget.frameCode,
      frameColor: widget.frameColor,
      animate: false,
      child: avatar,
    );
  }

  Widget _loading(double r) {
    return CircleAvatar(
      radius: r,
      backgroundColor: AppColors.accentSoft,
      child: SizedBox(
        width: r,
        height: r,
        child: const ThemeGradientLoader(),
      ),
    );
  }

  Widget _letter(double r) {
    final letter = widget.displayName.trim().isEmpty
        ? '?'
        : widget.displayName[0].toUpperCase();
    return CircleAvatar(
      radius: r,
      backgroundColor: AppColors.accentSoft,
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: widget.compact ? 14 : 16,
        ),
      ),
    );
  }
}

/// Иконка-кнопка со счётчиком непрочитанного.
class GameIconWithBadge extends StatelessWidget {
  const GameIconWithBadge({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.opponentTurn = false,
    this.framed = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badge;

  /// Ход соперника: иконка становится акцентной.
  final bool opponentTurn;

  /// false — без своей рамки: иконка стоит внутри карточки соперника, у
  /// которой рамка уже есть.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    const size = 40.0;
    final color = opponentTurn ? AppColors.accentEnd : AppColors.textPrimary;
    final Widget btn = framed
        ? FramedIconButton(
            icon: icon,
            tooltip: tooltip,
            onPressed: onPressed,
            size: size,
            iconSize: 20,
            iconColor: color,
          )
        : AppIconButton(
            onPressed: onPressed,
            icon: Icon(icon, size: 22),
            tooltip: tooltip,
            fillColor: Colors.transparent,
            style: IconButton.styleFrom(
              foregroundColor: color,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.all(8),
              minimumSize: const Size(size, size),
              fixedSize: const Size(size, size),
            ),
          );
    final badgeInset = framed ? -2.0 : 2.0;
    if (badge <= 0) return SizedBox(width: size, height: size, child: btn);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          btn,
          Positioned(
            right: badgeInset,
            top: badgeInset,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge > 99 ? '99+' : '$badge',
                style: TextStyle(
                  color: AppColors.surfaceCard,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Рамка с соперником: аватар (тап — профиль), имя, чат и «в друзья».
///
/// Одна на все игры 1×1 и намеренно без слота под значки игры: счёт, число
/// карт, фишки и прочее рисует сама игра рядом со столом, не в карточке.
/// Игры не создают её напрямую — только через `GameOpponentPanel`.
class GameOpponentCard extends StatelessWidget {
  const GameOpponentCard({
    super.key,
    required this.displayName,
    required this.avatarKind,
    required this.avatarValue,
    this.userId,
    this.frameCode,
    this.frameColor,
    this.isBot = false,
    this.messageUnread = 0,
    this.theirTurn = false,
    required this.onInfoTap,
    this.onAvatarTap,
    this.onMessageTap,
    this.infoTooltip = '',
    this.messageTooltip = '',
    this.showAddFriend = false,
    this.addFriendEnabled = true,
    this.addFriendBadge = 0,
    this.addFriendTooltip = '',
    this.onAddFriendTap,
    this.compact = false,
    this.maxWidth = 400,
    this.align,
    this.borderWidth = 2,
  });

  final String displayName;
  final String avatarKind;
  final String? avatarValue;
  final String? userId;
  final String? frameCode;
  final String? frameColor;
  final bool isBot;
  final int messageUnread;

  /// Ход этого соперника: иконка чата становится фиолетовой.
  final bool theirTurn;
  final VoidCallback onInfoTap;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onMessageTap;
  final String infoTooltip;
  final String messageTooltip;

  /// Кнопка «добавить в друзья» (как в крестиках-ноликах).
  final bool showAddFriend;
  final bool addFriendEnabled;
  final int addFriendBadge;
  final String addFriendTooltip;
  final VoidCallback? onAddFriendTap;
  final bool compact;
  final double maxWidth;

  /// Если null — карточка по центру (как раньше). Иначе — Align.
  final Alignment? align;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final card = GradientCard(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 8 : 12,
      ),
      margin: EdgeInsets.zero,
      animate: false,
      borderWidth: borderWidth,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Tooltip(
            message: infoTooltip,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: AppMagnifySurface(
                fillColor: Colors.transparent,
                child: GestureDetector(
                  onTap: onAvatarTap ?? onInfoTap,
                  behavior: HitTestBehavior.opaque,
                  child: GamePlayerAvatar(
                  displayName: displayName,
                  avatarKind: avatarKind,
                  avatarValue: avatarValue,
                  userId: userId,
                  frameCode: frameCode,
                  frameColor: frameColor,
                  compact: compact,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: compact ? 10 : 14),
          Flexible(
            child: Tooltip(
              message: infoTooltip,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AppMagnifySurface(
                  fillColor: Colors.transparent,
                  child: GestureDetector(
                    onTap: onInfoTap,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                    displayName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: compact ? 14 : 16,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!isBot && onMessageTap != null)
            GameIconWithBadge(
              icon: Icons.chat_bubble_outline_rounded,
              badge: messageUnread,
              tooltip: messageTooltip,
              onPressed: onMessageTap,
              opponentTurn: theirTurn,
              framed: false,
            ),
          if (!isBot && showAddFriend)
            GameIconWithBadge(
              icon: Icons.person_add_alt_1_rounded,
              badge: addFriendBadge,
              tooltip: addFriendTooltip,
              onPressed: addFriendEnabled ? onAddFriendTap : null,
              framed: false,
            ),
        ],
      ),
    );
    final boxed = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: card,
    );
    // widthFactor/heightFactor — не растягивать Align на всю ширину родителя.
    return Align(
      alignment: align ?? Alignment.center,
      widthFactor: 1,
      heightFactor: 1,
      child: boxed,
    );
  }
}

/// Overlay «сдаться» / «ничья» справа сверху под кнопкой правил.
/// Общий для 1×1 партий (крестики-нолики, дурак).
class GameActionsOverlay extends StatelessWidget {
  const GameActionsOverlay({
    super.key,
    this.canSurrender = true,
    required this.canDraw,
    required this.iOfferedDraw,
    required this.opponentOfferedDraw,
    required this.onSurrender,
    required this.onDraw,
    required this.surrenderTooltip,
    required this.drawTooltip,
    required this.acceptDrawTooltip,
    required this.drawOfferedTooltip,
  });

  /// Флаг «сдаться». false — в столбике остаётся только ничья.
  final bool canSurrender;
  final bool canDraw;
  final bool iOfferedDraw;
  final bool opponentOfferedDraw;
  final VoidCallback onSurrender;
  final VoidCallback onDraw;
  final String surrenderTooltip;
  final String drawTooltip;
  final String acceptDrawTooltip;
  final String drawOfferedTooltip;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canSurrender)
          gamepadFocusTarget(
            radius: 22,
            includeInEdgeFocus: false,
            onActivate: onSurrender,
            child: AppIconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              iconSize: 22,
              icon: const Icon(Icons.flag_outlined),
              tooltip: surrenderTooltip,
              onPressed: onSurrender,
              fillColor: Colors.transparent,
            ),
          ),
        if (canDraw) ...[
          if (canSurrender) const SizedBox(height: 4),
          DrawOfferButton(
            iOffered: iOfferedDraw,
            opponentOffered: opponentOfferedDraw,
            onPressed: onDraw,
            offerTooltip: drawTooltip,
            acceptTooltip: acceptDrawTooltip,
            offeredTooltip: drawOfferedTooltip,
          ),
        ],
      ],
    );
  }
}

/// Обратный отсчёт до конца хода — общий для всех игр.
/// [onExpired] вызывается один раз, когда время вышло.
class GameTurnCountdown extends StatefulWidget {
  const GameTurnCountdown({
    super.key,
    required this.turnDeadline,
    required this.isMyTurn,
    required this.onExpired,
    required this.labelBuilder,
    this.turnTimeSec = 0,
  });

  /// Unix-время (сек) окончания хода.
  final int turnDeadline;
  final bool isMyTurn;
  final VoidCallback onExpired;

  /// Полная длительность хода (сек) — для зелёный→оранжевый→красный.
  final int turnTimeSec;

  /// Локализованная подпись, например `(s) => l10n.gameSecondsLeft(s)`.
  final String Function(int secondsLeft) labelBuilder;

  @override
  State<GameTurnCountdown> createState() => _GameTurnCountdownState();
}

class _GameTurnCountdownState extends State<GameTurnCountdown>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  int _remaining = 0;
  bool _expiredFired = false;

  /// Был ли остаток > 0 хотя бы раз. Без этого onExpired не зовём — иначе при
  /// перекосе часов / устаревшем дедлайне срабатывает мгновенный автоход.
  bool _sawPositive = false;
  AnimationController? _blink;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _updateRemaining();
    _startTimer();
    _syncBlink();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emitTurnSfx();
    });
  }

  @override
  void didUpdateWidget(covariant GameTurnCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turnDeadline != widget.turnDeadline) {
      _expiredFired = false;
      _sawPositive = false;
      _timer?.cancel();
      _updateRemaining();
      _startTimer();
    }
    if (oldWidget.isMyTurn && !widget.isMyTurn) {
      // Ход ушёл — не дожимаем чужой таймаут этим виджетом.
      _expiredFired = true;
    } else if (!oldWidget.isMyTurn && widget.isMyTurn) {
      _expiredFired = false;
      _updateRemaining();
    }
    _syncBlink();
    _emitTurnSfx();
  }

  bool get _isRedZone {
    final total = widget.turnTimeSec > 0 ? widget.turnTimeSec : 60;
    final fraction = (_remaining / total).clamp(0.0, 1.0);
    return widget.isMyTurn && fraction <= 0.18;
  }

  void _syncBlink() {
    final c = _blink;
    if (c == null) return;
    if (_isRedZone) {
      if (!c.isAnimating) c.repeat(reverse: true);
    } else if (c.isAnimating) {
      c
        ..stop()
        ..value = 1;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _updateRemaining();
      _emitTurnSfx();
      _syncBlink();
      // Только свой ход: чужой/скрытый виджет не должен штрафовать соперника.
      // И только если таймер реально тикал с positive remaining — иначе при
      // дедлайне уже в прошлом (перекос часов) будет мгновенный автоход.
      if (_remaining <= 0 &&
          !_expiredFired &&
          widget.isMyTurn &&
          _sawPositive) {
        _expiredFired = true;
        widget.onExpired();
      }
    });
  }

  void _updateRemaining() {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final r = widget.turnDeadline - now;
    if (r > 0) _sawPositive = true;
    if (r != _remaining && mounted) {
      setState(() => _remaining = r.clamp(0, 999));
    } else if (r <= 0 && _remaining != 0 && mounted) {
      setState(() => _remaining = 0);
    }
  }

  void _emitTurnSfx() {
    if (!mounted) return;
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final leftMs =
        widget.turnDeadline > 0 ? widget.turnDeadline * 1000 - nowMs : 0;
    TurnClockSfx.sync(
      isMyTurn: widget.isMyTurn,
      remainingSeconds: _remaining,
      remainingMs: leftMs,
      turnTimeSec: widget.turnTimeSec,
      clockVisible: GameFlyOverlay.shouldKeepTurnClock(context),
      hasTimer: widget.turnDeadline > 0,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _blink?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.turnTimeSec > 0 ? widget.turnTimeSec : 60;
    final fraction = (_remaining / total).clamp(0.0, 1.0);
    final color = widget.isMyTurn
        ? TurnTimerStyle.colorsFor(hasTimer: true, fraction: fraction).first
        : AppColors.textSecondary;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.timer_outlined, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          widget.labelBuilder(_remaining),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
    final blink = _blink;
    if (blink == null || !_isRedZone) return row;
    return AnimatedBuilder(
      animation: blink,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(blink.value);
        return Opacity(
          opacity: 0.35 + 0.65 * t,
          child: Transform.scale(
            scale: 1.0 + 0.06 * t,
            child: child,
          ),
        );
      },
      child: row,
    );
  }
}

/// Сигнал «ваш ход» без таймера (крестики, Уно без лимита и т.п.).
///
/// В [Stack], где остальные дети [Positioned], кладите [stackLeaf] —
/// обычный [SizedBox.shrink] станет единственным loose-ребёнком и
/// схлопнет стек в 0×0 (пустой стол).
class MyTurnAlert extends StatefulWidget {
  const MyTurnAlert({super.key, required this.isMyTurn});

  /// Лист стека без влияния на размер родителя.
  static Widget stackLeaf({Key? key, required bool isMyTurn}) {
    return Positioned(
      left: 0,
      top: 0,
      width: 0,
      height: 0,
      child: MyTurnAlert(key: key, isMyTurn: isMyTurn),
    );
  }

  final bool isMyTurn;

  @override
  State<MyTurnAlert> createState() => _MyTurnAlertState();
}

class _MyTurnAlertState extends State<MyTurnAlert> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emit();
    });
  }

  @override
  void didUpdateWidget(covariant MyTurnAlert oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isMyTurn != widget.isMyTurn) _emit();
  }

  void _emit() {
    TurnClockSfx.sync(
      isMyTurn: widget.isMyTurn,
      remainingSeconds: 0,
      clockVisible: GameFlyOverlay.shouldKeepTurnClock(context),
      hasTimer: false,
      announceOnly: true,
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Мягкий бордер-прогресс вокруг [child]: линия по периметру укорачивается.
///
/// Padding под обводку всегда одинаковый — смена [active] не двигает layout.
class TurnTimerBorder extends StatelessWidget {
  const TurnTimerBorder({
    super.key,
    required this.child,
    required this.active,
    this.turnDeadline = 0,
    this.turnTimeSec = 0,
    this.borderWidth = 2.5,
    this.radius = 22,
    this.onExpired,

    /// Рисовать фиолетовую рамку, когда ход не активен (1×1-карточка).
    /// В multi-сиденьях — false: место под обводку резервируется, линии нет.
    this.showIdleBorder = true,

    /// Тик часов и «ваш ход», если [active] — это местный игрок.
    this.myTurnClock = false,
  });

  final Widget child;
  final bool active;
  final int turnDeadline;
  final int turnTimeSec;
  final double borderWidth;
  final double radius;
  final VoidCallback? onExpired;
  final bool showIdleBorder;
  final bool myTurnClock;

  @override
  Widget build(BuildContext context) {
    // Тикер живёт в overlay и не перестраивает [child] / не двигает layout.
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.all(borderWidth),
          child: child,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: _TurnTimerRing(
              active: active,
              turnDeadline: turnDeadline,
              turnTimeSec: turnTimeSec,
              borderWidth: borderWidth,
              radius: radius,
              showIdleBorder: showIdleBorder,
              myTurnClock: myTurnClock,
              onExpired: onExpired,
            ),
          ),
        ),
      ],
    );
  }
}

/// Кто сейчас ходит: рамка на актёре, с таймером или без.
///
/// Подключайте в новой игре вокруг аватара/неймплейта:
/// `GameActorHighlight(isActing: seatIsCurrent && !over, ...)`.
/// Без лимита времени остаётся акцентная обводка — как в дураке и покере.
/// Idle-рамки нет, чтобы ход был виден только у текущего игрока.
class GameActorHighlight extends StatelessWidget {
  const GameActorHighlight({
    super.key,
    required this.child,
    required this.isActing,
    this.turnDeadline = 0,
    this.turnTimeSec = 0,
    this.borderWidth = 2.5,
    this.radius = 16,
    this.onExpired,
  });

  final Widget child;
  final bool isActing;
  final int turnDeadline;
  final int turnTimeSec;
  final double borderWidth;
  final double radius;
  final VoidCallback? onExpired;

  /// Ход этого места: не окончена партия, игрок не выбыл, сейчас его очередь.
  static bool isActingSeat({
    required bool isCurrentActor,
    required bool isOver,
    bool eliminated = false,
    bool paused = false,
  }) {
    return isCurrentActor && !isOver && !eliminated && !paused;
  }

  @override
  Widget build(BuildContext context) {
    return TurnTimerBorder(
      active: isActing,
      turnDeadline: turnDeadline,
      turnTimeSec: turnTimeSec,
      borderWidth: borderWidth,
      radius: radius,
      onExpired: onExpired,
      showIdleBorder: false,
      child: child,
    );
  }
}

class _TurnTimerRing extends StatefulWidget {
  const _TurnTimerRing({
    required this.active,
    required this.turnDeadline,
    required this.turnTimeSec,
    required this.borderWidth,
    required this.radius,
    required this.showIdleBorder,
    this.myTurnClock = false,
    this.onExpired,
  });

  final bool active;
  final int turnDeadline;
  final int turnTimeSec;
  final double borderWidth;
  final double radius;
  final bool showIdleBorder;
  final bool myTurnClock;
  final VoidCallback? onExpired;

  @override
  State<_TurnTimerRing> createState() => _TurnTimerRingState();
}

class _TurnTimerRingState extends State<_TurnTimerRing> {
  Timer? _timer;
  double _fraction = 1;
  bool _expiredFired = false;

  bool get _hasTimer => widget.turnTimeSec > 0 && widget.turnDeadline > 0;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant _TurnTimerRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turnDeadline != widget.turnDeadline ||
        oldWidget.active != widget.active) {
      _expiredFired = false;
      _tick();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!widget.active) {
      if (_fraction != 1) _fraction = 1;
      _emitTurnSfx(0);
      return;
    }
    if (!_hasTimer) {
      if (_fraction != 1 && mounted) setState(() => _fraction = 1);
      _emitTurnSfx(0);
      return;
    }
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final leftMs = widget.turnDeadline * 1000 - nowMs;
    final f = (leftMs / (widget.turnTimeSec * 1000)).clamp(0.0, 1.0);
    if ((f - _fraction).abs() > 0.002 && mounted) {
      setState(() => _fraction = f);
    }
    if (leftMs <= 0 && !_expiredFired) {
      _expiredFired = true;
      widget.onExpired?.call();
    }
    _emitTurnSfx(leftMs);
  }

  void _emitTurnSfx(int leftMs) {
    if (!widget.myTurnClock || !mounted) return;
    final remaining = leftMs > 0 ? leftMs ~/ 1000 : 0;
    TurnClockSfx.sync(
      isMyTurn: widget.active,
      remainingSeconds: remaining,
      remainingMs: leftMs,
      turnTimeSec: widget.turnTimeSec,
      clockVisible: GameFlyOverlay.shouldKeepTurnClock(context),
      hasTimer: _hasTimer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final timed = widget.active && _hasTimer;
    final colors = timed
        ? TurnTimerStyle.colorsFor(hasTimer: true, fraction: _fraction)
        : [AppColors.accentStart, AppColors.accentEnd];
    return RepaintBoundary(
      child: CustomPaint(
        painter: _ShrinkingBorderPainter(
          fraction: timed ? _fraction : 1.0,
          colors: colors,
          strokeWidth: widget.borderWidth,
          radius: widget.radius,
          paintTimer: timed,
          paintBase: widget.showIdleBorder || widget.active,
          timerStrokeWidth: widget.borderWidth,
          baseColors: [
            AppColors.accentStart,
            AppColors.accentEnd,
          ],
        ),
      ),
    );
  }
}

class _ShrinkingBorderPainter extends CustomPainter {
  _ShrinkingBorderPainter({
    required this.fraction,
    required this.colors,
    required this.strokeWidth,
    required this.radius,
    this.paintTimer = true,
    this.paintBase = true,
    this.timerStrokeWidth,
    this.baseColors = const [
      AppPalettes.lightAccentStart,
      AppPalettes.lightAccentEnd,
    ],
  });

  final double fraction;
  final List<Color> colors;
  final double strokeWidth;
  final double radius;
  final bool paintTimer;
  final bool paintBase;
  final double? timerStrokeWidth;

  /// Полная фиолетовая рамка — остаётся, когда таймер исчезает.
  final List<Color> baseColors;

  @override
  void paint(Canvas canvas, Size size) {
    final paintW = math.max(strokeWidth, timerStrokeWidth ?? strokeWidth);
    final inset = paintW / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - paintW,
      size.height - paintW,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    // 1) Базовая фиолетовая рамка на всём периметре.
    if (paintBase) {
      final basePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = paintW
        ..strokeCap = StrokeCap.square
        ..shader = LinearGradient(colors: baseColors).createShader(rect);
      canvas.drawRRect(rrect, basePaint);
    }

    if (!paintTimer) return;

    // 2) Поверх — тот же путь и толщина, чтобы полностью закрыть фиолетовую.
    final f = fraction.clamp(0.0, 1.0);
    if (f <= 0.001) return;
    for (final metric in path.computeMetrics()) {
      final len = metric.length * f;
      final extract = metric.extractPath(0, len);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = paintW
        ..strokeCap = StrokeCap.square
        ..shader = LinearGradient(colors: colors).createShader(rect);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShrinkingBorderPainter old) =>
      old.fraction != fraction ||
      old.strokeWidth != strokeWidth ||
      old.paintTimer != paintTimer ||
      old.paintBase != paintBase ||
      old.colors != colors ||
      old.timerStrokeWidth != timerStrokeWidth ||
      old.baseColors != baseColors;
}

/// Рамка по границе всего приложения: время «съедается» сверху вниз симметрично.
///
/// Рисуется поверх [child] (обычно весь экран). При [fraction]=1 — полный контур;
/// по мере убывания верх пропадает, стороны укорачиваются сверху одинаково.
class TurnTimerAppFrame extends StatefulWidget {
  const TurnTimerAppFrame({
    super.key,
    required this.child,
    required this.active,
    this.turnDeadline = 0,
    this.turnTimeSec = 0,
    this.borderWidth = 3.0,
    this.radius = 28,
    this.onExpired,
  });

  final Widget child;
  final bool active;
  final int turnDeadline;
  final int turnTimeSec;
  final double borderWidth;
  final double radius;
  final VoidCallback? onExpired;

  @override
  State<TurnTimerAppFrame> createState() => _TurnTimerAppFrameState();
}

class _TurnTimerAppFrameState extends State<TurnTimerAppFrame> {
  Timer? _timer;
  double _fraction = 1;
  bool _expiredFired = false;

  bool get _hasTimer => widget.turnTimeSec > 0 && widget.turnDeadline > 0;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant TurnTimerAppFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turnDeadline != widget.turnDeadline ||
        oldWidget.active != widget.active) {
      _expiredFired = false;
      _tick();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!widget.active) return;
    if (!_hasTimer) {
      if (_fraction != 1 && mounted) setState(() => _fraction = 1);
      return;
    }
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final leftMs = widget.turnDeadline * 1000 - nowMs;
    final f = (leftMs / (widget.turnTimeSec * 1000)).clamp(0.0, 1.0);
    if ((f - _fraction).abs() > 0.002 && mounted) {
      setState(() => _fraction = f);
    }
    if (leftMs <= 0 && !_expiredFired) {
      _expiredFired = true;
      widget.onExpired?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Всегда Stack на весь экран — рамка по краю приложения, не блока игры.
    final colors = TurnTimerStyle.colorsFor(
      hasTimer: _hasTimer,
      fraction: _hasTimer ? _fraction : 1,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (widget.active)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _TopDownFramePainter(
                  fraction: _hasTimer ? _fraction : 1,
                  colors: colors,
                  strokeWidth: widget.borderWidth,
                  radius: widget.radius,
                  baseColors: [
                    AppColors.accentStart,
                    AppColors.accentEnd,
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TopDownFramePainter extends CustomPainter {
  _TopDownFramePainter({
    required this.fraction,
    required this.colors,
    required this.strokeWidth,
    required this.radius,
    this.baseColors = const [
      AppPalettes.lightAccentStart,
      AppPalettes.lightAccentEnd,
    ],
  });

  final double fraction;
  final List<Color> colors;
  final double strokeWidth;
  final double radius;
  final List<Color> baseColors;

  void _strokeFrame(Canvas canvas, Rect rect, double f, Paint paint) {
    final left = rect.left;
    final right = rect.right;
    final top = rect.top;
    final bottom = rect.bottom;
    final h = rect.height;
    final w = rect.width;
    final rad = radius.clamp(0.0, math.min(w, h) / 2);

    if (f >= 0.995) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(rad)),
        paint,
      );
      return;
    }

    // Симметрия: обе стороны укорачиваются сверху одинаково.
    final yCut = top + h * (1.0 - f);

    final u = Path();
    if (yCut < bottom - rad) {
      u.moveTo(left, yCut);
      u.lineTo(left, bottom - rad);
      u.arcToPoint(
        Offset(left + rad, bottom),
        radius: Radius.circular(rad),
        clockwise: false,
      );
      u.lineTo(right - rad, bottom);
      u.arcToPoint(
        Offset(right, bottom - rad),
        radius: Radius.circular(rad),
        clockwise: false,
      );
      u.lineTo(right, yCut);
    } else if (yCut < bottom) {
      // Почти только нижняя грань.
      final t = ((bottom - yCut) / rad).clamp(0.0, 1.0);
      final insetX = rad * (1 - t);
      u.moveTo(left + insetX, bottom);
      u.lineTo(right - insetX, bottom);
    }
    canvas.drawPath(u, paint);

    // Верх: сужается от краёв к центру в конце полного цикла (f → 1).
    if (f > 0.78) {
      final topT = ((f - 0.78) / 0.22).clamp(0.0, 1.0);
      final half = (w / 2 - rad) * topT + rad * topT;
      final mid = (left + right) / 2;
      canvas.drawLine(
        Offset(mid - half, top),
        Offset(mid + half, top),
        paint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // По самому краю экрана приложения.
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final f = fraction.clamp(0.0, 1.0);
    if (f <= 0.001) return;

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(colors: baseColors).createShader(rect);
    _strokeFrame(canvas, rect, f, basePaint);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(colors: colors).createShader(rect);
    _strokeFrame(canvas, rect, f, paint);
  }

  @override
  bool shouldRepaint(covariant _TopDownFramePainter old) =>
      old.fraction != fraction ||
      old.strokeWidth != strokeWidth ||
      old.colors != colors ||
      old.baseColors != baseColors ||
      old.radius != radius;
}

/// Тонкая горизонтальная линия-прогресс внизу: укорачивается со временем.
class TurnTimerBottomBar extends StatefulWidget {
  const TurnTimerBottomBar({
    super.key,
    required this.active,
    this.turnDeadline = 0,
    this.turnTimeSec = 0,
    this.onExpired,
    this.height = 3,
  });

  final bool active;
  final int turnDeadline;
  final int turnTimeSec;
  final VoidCallback? onExpired;
  final double height;

  @override
  State<TurnTimerBottomBar> createState() => _TurnTimerBottomBarState();
}

class _TurnTimerBottomBarState extends State<TurnTimerBottomBar> {
  Timer? _timer;
  double _fraction = 1;
  bool _expiredFired = false;

  bool get _hasTimer => widget.turnTimeSec > 0 && widget.turnDeadline > 0;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant TurnTimerBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.turnDeadline != widget.turnDeadline ||
        oldWidget.active != widget.active) {
      _expiredFired = false;
      _tick();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!widget.active) return;
    if (!_hasTimer) {
      if (_fraction != 1 && mounted) setState(() => _fraction = 1);
      return;
    }
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final leftMs = widget.turnDeadline * 1000 - nowMs;
    final f = (leftMs / (widget.turnTimeSec * 1000)).clamp(0.0, 1.0);
    if ((f - _fraction).abs() > 0.002 && mounted) {
      setState(() => _fraction = f);
    }
    if (leftMs <= 0 && !_expiredFired) {
      _expiredFired = true;
      widget.onExpired?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    final colors = TurnTimerStyle.colorsFor(
      hasTimer: _hasTimer,
      fraction: _hasTimer ? _fraction : 1,
    );
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth * (_hasTimer ? _fraction : 1);
          return Align(
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.linear,
              width: w.clamp(0.0, constraints.maxWidth),
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(colors: colors),
                boxShadow: [
                  BoxShadow(
                    color: colors.first.withValues(alpha: 0.4),
                    blurRadius: 6,
                    spreadRadius: 0.2,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Строка статуса партии («Ваш ход», «Ход X», «Вы выиграли») со значком.
class GameStatusLine extends StatelessWidget {
  const GameStatusLine({
    super.key,
    required this.text,
    this.leading,
    this.highlight = false,
  });

  final String text;

  /// Значок хода — фигура игрока / масть / что угодно.
  final Widget? leading;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 8)],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: highlight ? AppColors.accentStart : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}

/// Действия в AppBar экрана партии — общий набор для всех игр.
/// Кнопки показываются только если передан соответствующий колбэк.
/// Крестик выхода из партии — один и тот же во всех играх.
///
/// Держим его отдельным виджетом, чтобы новая игра не изобретала свой размер
/// и отступы: иначе кнопка съезжает и налезает на игровое поле.
class GameCloseButton extends StatelessWidget {
  const GameCloseButton({super.key, required this.onPressed, this.tooltip});

  final VoidCallback? onPressed;
  final String? tooltip;

  /// Ширина `leading` под один крестик.
  static const double width = 48;

  /// Ширина `leading`, когда рядом стоит ещё одна кнопка (групповой чат).
  static const double widthWithExtra = 96;

  @override
  Widget build(BuildContext context) {
    return gamepadFocusTarget(
      radius: 22,
      includeInEdgeFocus: false,
      onActivate: onPressed,
      child: AppIconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        icon: const Icon(Icons.close_rounded),
        tooltip:
            tooltip ?? MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: onPressed,
        fillColor: Colors.transparent,
      ),
    );
  }
}

/// `leading` игрового AppBar: крестик и, при необходимости, соседняя кнопка.
Widget buildGameAppBarLeading({
  required VoidCallback? onClose,
  String? closeTooltip,
  Widget? extra,
}) {
  final close = GameCloseButton(onPressed: onClose, tooltip: closeTooltip);
  if (extra == null) return close;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [close, extra],
  );
}

/// Ширина `leading` под крестик игрового AppBar.
double gameAppBarLeadingWidth({bool withExtra = false}) =>
    withExtra ? GameCloseButton.widthWithExtra : GameCloseButton.width;

List<Widget> buildGameAppBarActions({
  required BuildContext context,
  VoidCallback? onSurrender,
  String? surrenderTooltip,
  VoidCallback? onOfferDraw,
  String? drawTooltip,
  bool iOfferedDraw = false,
  bool opponentOfferedDraw = false,
  String? acceptDrawTooltip,
  String? drawOfferedTooltip,
  required VoidCallback onShowRules,
  required String rulesTooltip,
  Widget? timer,
}) {
  const constraints = BoxConstraints(minWidth: 40, minHeight: 40);
  final showDraw = onOfferDraw != null || iOfferedDraw || opponentOfferedDraw;
  return [
    if (onSurrender != null)
      AppIconButton(
        padding: EdgeInsets.zero,
        constraints: constraints,
        iconSize: 22,
        icon: const Icon(Icons.flag_outlined),
        tooltip: surrenderTooltip,
        onPressed: onSurrender,
        fillColor: Colors.transparent,
      ),
    if (showDraw)
      DrawOfferButton(
        iOffered: iOfferedDraw,
        opponentOffered: opponentOfferedDraw,
        onPressed: iOfferedDraw ? null : onOfferDraw,
        offerTooltip: drawTooltip ?? '',
        acceptTooltip: acceptDrawTooltip ?? drawTooltip ?? '',
        offeredTooltip: drawOfferedTooltip ?? drawTooltip ?? '',
        constraints: constraints,
        iconSize: 22,
      ),
    if (timer != null) timer,
    AppIconButton(
      padding: EdgeInsets.zero,
      constraints: constraints,
      iconSize: 22,
      icon: const Icon(Icons.rule_rounded),
      tooltip: rulesTooltip,
      onPressed: onShowRules,
      fillColor: Colors.transparent,
    ),
  ];
}

/// Кто предложил ничью относительно меня.
class DrawOfferFlags {
  const DrawOfferFlags({this.iOffered = false, this.opponentOffered = false});

  final bool iOffered;
  final bool opponentOffered;
}

/// Пустой [offerBy] или неизвестный я — предложения нет.
DrawOfferFlags drawOfferFlags(String? offerBy, String? meId) {
  final offer = offerBy?.trim() ?? '';
  final me = meId?.trim() ?? '';
  if (offer.isEmpty || me.isEmpty) return const DrawOfferFlags();
  if (offer == me) return const DrawOfferFlags(iOffered: true);
  return const DrawOfferFlags(opponentOffered: true);
}

/// Рукопожатие ничьей: как в крестиках-ноликах.
///
/// Я уже предложил — кнопка тусклая и не жмётся. Соперник предложил —
/// иконка мигает, нажатие принимает ничью.
class DrawOfferButton extends StatefulWidget {
  const DrawOfferButton({
    super.key,
    required this.iOffered,
    required this.opponentOffered,
    required this.onPressed,
    required this.offerTooltip,
    required this.acceptTooltip,
    required this.offeredTooltip,
    this.constraints = const BoxConstraints(minWidth: 44, minHeight: 44),
    this.iconSize = 22,
  });

  final bool iOffered;
  final bool opponentOffered;
  final VoidCallback? onPressed;
  final String offerTooltip;
  final String acceptTooltip;
  final String offeredTooltip;
  final BoxConstraints constraints;
  final double iconSize;

  @override
  State<DrawOfferButton> createState() => _DrawOfferButtonState();
}

class _DrawOfferButtonState extends State<DrawOfferButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink;
  late final Animation<Color?> _color;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _color = ColorTween(
      begin: AppColors.accentStart,
      end: AppColors.textPrimary,
    ).animate(_blink);
    _applyBlink();
  }

  @override
  void didUpdateWidget(covariant DrawOfferButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.opponentOffered != widget.opponentOffered) {
      _applyBlink();
    }
    if (!oldWidget.opponentOffered && widget.opponentOffered) {
      AlertSfx.playNotify();
    }
  }

  void _applyBlink() {
    if (widget.opponentOffered) {
      _blink.repeat(reverse: true);
    } else {
      _blink.stop();
      _blink.value = 0;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tooltip = widget.opponentOffered
        ? widget.acceptTooltip
        : (widget.iOffered ? widget.offeredTooltip : widget.offerTooltip);
    return AnimatedBuilder(
      animation: _color,
      builder: (_, child) => child!,
      child: gamepadFocusTarget(
        radius: 22,
        includeInEdgeFocus: false,
        onActivate: widget.iOffered ? null : widget.onPressed,
        child: AppIconButton(
          padding: EdgeInsets.zero,
          constraints: widget.constraints,
          iconSize: widget.iconSize,
          icon: Icon(
            widget.opponentOffered
                ? Icons.handshake_rounded
                : Icons.handshake_outlined,
            color: widget.opponentOffered
                ? _color.value
                : (widget.iOffered
                    ? AppColors.accentStart.withValues(alpha: 0.45)
                    : null),
          ),
          tooltip: tooltip,
          onPressed: widget.iOffered ? null : widget.onPressed,
          fillColor: Colors.transparent,
        ),
      ),
    );
  }
}

/// Секунда, которую показывают часы (округление вверх, как [formatClockMs]).
@visibleForTesting
int clockDisplayedSec(int ms) {
  if (ms < 0) ms = 0;
  return (ms / 1000).ceil();
}

/// Щелчок часов. Без [playOnArm] первый кадр только запоминает секунду.
/// Дальше звук на каждой смене показанной секунды. Скачок на несколько
/// секунд — один щелчок, без очереди. [playOnArm] щёлкает сразу, когда
/// часы начали идти.
@visibleForTesting
class GameClockTick {
  const GameClockTick({required this.play, required this.sec});

  final bool play;
  final int? sec;
}

@visibleForTesting
GameClockTick nextGameClockTick({
  required bool enabled,
  required bool running,
  required int displayedSec,
  required int? lastSec,
  bool playOnArm = false,
}) {
  if (!enabled || !running) {
    return const GameClockTick(play: false, sec: null);
  }
  if (lastSec == null) {
    return GameClockTick(play: playOnArm, sec: displayedSec);
  }
  if (lastSec == displayedSec) {
    return GameClockTick(play: false, sec: displayedSec);
  }
  return GameClockTick(play: true, sec: displayedSec);
}

/// Форматирует остаток времени в `MM:SS` (60:00, 17:14).
/// Часы появляются только от 100 минут: `1:40:00`.
String formatClockMs(int ms) {
  if (ms < 0) ms = 0;
  final totalSec = clockDisplayedSec(ms);
  final h = totalSec ~/ 3600;
  final m = (totalSec % 3600) ~/ 60;
  final s = totalSec % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  if (h == 0 || totalSec < 100 * 60) {
    return '${totalSec ~/ 60}:${two(s)}';
  }
  return '$h:${two(m)}:${two(s)}';
}

/// Часы игрока: общий остаток времени (формат `M:SS`), для активного игрока
/// локально тикает вниз. Общий для настольных игр с контролем времени.
class GameClock extends StatefulWidget {
  const GameClock({
    super.key,
    required this.remainingMs,
    required this.running,
    this.label,
    this.compact = false,
    this.prominent = false,
    this.tickSound = false,
    this.tickOnStart = false,
  });

  /// Остаток времени на момент снимка сервера, мс.
  final int remainingMs;

  /// Идут ли сейчас часы этого игрока (тикаем локально).
  final bool running;

  /// Подпись слева (например, «Вы» / имя соперника).
  final String? label;

  final bool compact;

  /// Крупная плашка у края доски (как на lichess): большие цифры, без подписи.
  /// Пока [running], цифры красные — это ход владельца часов.
  final bool prominent;

  /// Щелчок раз в секунду, пока [running].
  final bool tickSound;

  /// Щелчок сразу, когда часы начали идти, не дожидаясь смены секунды.
  final bool tickOnStart;

  /// Подмена прошедшего времени в widget-тестах: [Stopwatch] там идёт
  /// в реальном времени и не совпадает с `tester.pump`.
  @visibleForTesting
  static int Function()? debugElapsedMs;

  /// Вместо [Sfx.play] в тестах.
  @visibleForTesting
  static void Function()? debugOnTick;

  @override
  State<GameClock> createState() => _GameClockState();
}

class _GameClockState extends State<GameClock> {
  final Stopwatch _sw = Stopwatch();
  int _baseMs = 0;
  int? _lastTickSec;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  /// Откуда считать прошедшее время. В тестах [GameClock.debugElapsedMs]
  /// не обнуляется вместе со [Stopwatch], поэтому запоминаем точку сброса.
  int _elapsedOrigin = 0;

  void _reset({bool keepTickArm = false}) {
    _baseMs = widget.remainingMs;
    if (!keepTickArm) _lastTickSec = null;
    _sw
      ..reset()
      ..stop();
    _elapsedOrigin = GameClock.debugElapsedMs?.call() ?? 0;
    _timer?.cancel();
    if (widget.running) {
      _sw.start();
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        _emitTick();
        if (mounted) setState(() {});
      });
    }
  }

  void _emitTick() {
    if (!widget.tickSound) return;
    final decision = nextGameClockTick(
      enabled: true,
      running: widget.running,
      displayedSec: clockDisplayedSec(_currentMs),
      lastSec: _lastTickSec,
      playOnArm: widget.tickOnStart,
    );
    _lastTickSec = decision.sec;
    if (!decision.play) return;
    final hook = GameClock.debugOnTick;
    if (hook != null) {
      hook();
      return;
    }
    Sfx.play(SfxId.tick);
  }

  @override
  void didUpdateWidget(covariant GameClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    final soundChanged = oldWidget.tickSound != widget.tickSound;
    if (oldWidget.running != widget.running || soundChanged) {
      _reset(
        keepTickArm: widget.running &&
            oldWidget.running &&
            widget.tickSound &&
            oldWidget.tickSound,
      );
      return;
    }
    if (!widget.running) {
      if (oldWidget.remainingMs != widget.remainingMs) {
        _baseMs = widget.remainingMs;
      }
      return;
    }
    if (oldWidget.remainingMs == widget.remainingMs) return;
    // Родитель часто присылает тот же банк или снимок на пару сотен мс.
    // Сброс секундомера в этот момент замораживает чужие часы: цифра
    // прыгает назад к старому остатку и не успевает тикать.
    final drift = (widget.remainingMs - _currentMs).abs();
    if (drift > 1200) {
      _reset(keepTickArm: widget.tickSound);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _elapsedMs {
    final raw = GameClock.debugElapsedMs?.call() ?? _sw.elapsedMilliseconds;
    final d = raw - _elapsedOrigin;
    return d < 0 ? 0 : d;
  }

  int get _currentMs {
    final ms = widget.running ? _baseMs - _elapsedMs : _baseMs;
    return ms < 0 ? 0 : ms;
  }

  @override
  Widget build(BuildContext context) {
    final ms = _currentMs;
    final low = widget.running && ms <= 20000;
    if (widget.prominent) return _prominentBox(ms, low);
    final bg = widget.running
        ? (low
            ? const Color(0x33E53935)
            : AppColors.accentStart.withValues(alpha: 0.18))
        : Colors.white.withValues(alpha: 0.06);
    final border = widget.running
        ? (low ? const Color(0xFFE53935) : AppColors.accentStart)
        : Colors.white24;
    final fg = low ? const Color(0xFFFF8A80) : Colors.white;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? 8 : 10,
        vertical: widget.compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: widget.running ? 1.4 : 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded,
              size: widget.compact ? 13 : 15, color: fg.withValues(alpha: 0.8)),
          const SizedBox(width: 4),
          if (widget.label != null && widget.label!.isNotEmpty) ...[
            Text(
              widget.label!,
              style: TextStyle(
                color: Colors.white70,
                fontSize: widget.compact ? 11 : 12,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            formatClockMs(ms),
            style: TextStyle(
              color: fg,
              fontSize: widget.compact ? 14 : 16,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// Часы у края доски: та же системная рамка, что у кнопок. Без чёрной заливки
  /// и без толстой акцентной обводки. Цифры красные, пока идут эти часы.
  /// Цейтнот дополнительно красит рамку.
  Widget _prominentBox(int ms, bool low) {
    final fg = widget.running ? const Color(0xFFE53935) : AppColors.textPrimary;
    final border = low ? const Color(0xFFE53935) : AppColors.buttonBorder;
    return Container(
      constraints: const BoxConstraints(minWidth: 64, minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.buttonFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Text(
        formatClockMs(ms),
        style: TextStyle(
          color: fg,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          height: 1.0,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Панель просмотра партии (как на lichess): кнопка переворота доски и
/// стрелки перемотки ходов (в начало / назад / вперёд / в конец).
///
/// Общая для настольных игр: достаточно передать колбэки. `null` — кнопка
/// недоступна (например, нет истории ходов или уже первый/последний ход).
class GameReviewBar extends StatelessWidget {
  const GameReviewBar({
    super.key,
    this.onFlip,
    this.flipTooltip,
    this.onFirst,
    this.onPrev,
    this.onNext,
    this.onLast,
    this.reviewing = false,
    this.flipped = false,
    this.showNavigation = true,
  });

  /// Перевернуть доску (белые ↔ чёрные снизу). `null` — кнопки нет.
  final VoidCallback? onFlip;
  final String? flipTooltip;
  final VoidCallback? onFirst;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onLast;

  /// Сейчас смотрим не последнюю позицию — фиолетовые только стрелки.
  final bool reviewing;

  /// Доска перевёрнута относительно вида по умолчанию — фиолетовая кнопка вида.
  /// Перемотка ходов это не включает.
  final bool flipped;

  /// Показывать стрелки перемотки (для игр с историей ходов).
  final bool showNavigation;

  @override
  Widget build(BuildContext context) {
    Widget btn(
      IconData icon,
      VoidCallback? onTap,
      String? tip, {
      required bool highlighted,
      double width = 32,
      double iconSize = 22,
    }) {
      final color = onTap == null
          ? Colors.black38
          : (highlighted ? AppColors.accentStart : AppColors.textPrimary);
      return gamepadFocusTarget(
        radius: 12,
        onActivate: onTap,
        child: AppIconButton(
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          constraints: BoxConstraints.tightFor(width: width, height: 36),
          iconSize: iconSize,
          icon: Icon(icon, color: color),
          color: color,
          disabledColor: Colors.black38,
          tooltip: tip,
          onPressed: onTap,
          fillColor: Colors.transparent,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onFlip != null)
          btn(Icons.cached_rounded, onFlip, flipTooltip, highlighted: flipped),
        if (showNavigation) ...[
          btn(
            Icons.first_page_rounded,
            onFirst,
            context.l10n.gameReviewStart,
            highlighted: reviewing,
            width: 24,
            iconSize: 20,
          ),
          btn(
            Icons.chevron_left_rounded,
            onPrev,
            context.l10n.gameReviewPrev,
            highlighted: reviewing,
            width: 24,
            iconSize: 20,
          ),
          btn(
            Icons.chevron_right_rounded,
            onNext,
            context.l10n.gameReviewNext,
            highlighted: reviewing,
            width: 24,
            iconSize: 20,
          ),
          btn(
            Icons.last_page_rounded,
            onLast,
            context.l10n.gameReviewEnd,
            highlighted: reviewing,
            width: 24,
            iconSize: 20,
          ),
        ],
      ],
    );
  }
}

/// Диалог подтверждения (сдаться / выйти / ничья) — общий стиль.
Future<bool> confirmGameActionDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
}) async {
  return showGamepadChoiceDialog(
    context: context,
    title: title,
    message: message,
    cancelLabel: cancelLabel,
    confirmLabel: confirmLabel,
  );
}

/// Подтверждение сдачи. Один диалог для всех игр.
Future<bool> confirmSurrenderDialog(BuildContext context) {
  final l10n = context.l10n;
  return confirmGameActionDialog(
    context: context,
    title: l10n.gameSurrenderTitle,
    message: l10n.gameSurrenderConfirm,
    cancelLabel: l10n.gameStay,
    confirmLabel: l10n.gameSurrender,
  );
}

/// Подтверждение ничьей: [accept] — принять предложение соперника.
///
/// «Предложить ничью» и «Отмена» всегда в одну линию, с зазором между ними.
Future<bool> confirmDrawDialog(BuildContext context,
    {bool accept = false}) async {
  final l10n = context.l10n;
  final result = await showSeasonalDialog<bool>(
    context: context,
    builder: (dialogContext) {
      var closed = false;
      void close([bool ok = false]) {
        if (closed) return;
        closed = true;
        final nav = Navigator.of(dialogContext);
        if (nav.canPop()) nav.pop(ok);
      }

      Widget action(String label, bool value) => Expanded(
            child: gamepadFocusTarget(
              autofocus: !value,
              onActivate: () => close(value),
              child: FramedButton(
                onPressed: () => close(value),
                label: label,
                expanded: true,
                minHeight: 40,
                fontSize: 13,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
            ),
          );

      return GamepadScope(
        exclusive: true,
        onAction: (action) {
          if (action == GamepadAction.cancel) {
            close(false);
            return true;
          }
          if (action == GamepadAction.confirm) {
            return handleGamepadUiAction(dialogContext, action);
          }
          if (action.isDirection || action.isScroll) {
            return handleGamepadUiAction(dialogContext, action);
          }
          return true;
        },
        child: AlertDialog(
          title:
              Text(accept ? l10n.gameAcceptDrawTitle : l10n.gameOfferDrawTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                accept ? l10n.gameAcceptDrawConfirm : l10n.gameOfferDrawConfirm,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  action(l10n.commonCancel, false),
                  const SizedBox(width: 12),
                  action(accept ? l10n.gameDraw : l10n.gameOfferDraw, true),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result == true;
}

/// Крестик / свайп «назад» на экране партии — общая логика для всех игр.
///
/// - Партия окончена или [canLeaveFreely] (выбыли) → сразу [onLeaveFinished].
/// - Партия активна → диалог «выйдете = проиграете», затем [onForfeitAndLeave]
///   (forfeit + переход в `/games`).
Future<void> handleGameScreenClose({
  required BuildContext context,
  required bool isActive,
  bool canLeaveFreely = false,
  required Future<void> Function() onLeaveFinished,
  required Future<void> Function() onForfeitAndLeave,
}) async {
  if (!isActive || canLeaveFreely) {
    await onLeaveFinished();
    return;
  }
  final leave = await confirmGameActionDialog(
    context: context,
    title: context.l10n.gameExitTitle,
    message: context.l10n.gameExitConfirm,
    cancelLabel: context.l10n.gameStay,
    confirmLabel: context.l10n.gameLeave,
  );
  if (!leave || !context.mounted) return;
  await onForfeitAndLeave();
}

/// Начисление выигрыша с анимацией баланса — общий сценарий для всех игр.
///
/// [creditBronze] — сколько реально придёт на баланс (банк),
/// [displayRewardBronze] — что показать в «+N» (чистый выигрыш).
/// Возвращает false, если анимация не запускалась.
Future<bool> playGameSettledReward({
  required WidgetRef ref,
  required BuildContext context,
  required int creditBronze,
  required int displayRewardBronze,
  GlobalKey? sourceKey,
}) async {
  if (creditBronze <= 0) {
    unawaited(ref.read(authStateProvider.notifier).refresh());
    return false;
  }
  final fromBalance =
      ref.read(authStateProvider).valueOrNull?.balanceBronze ?? 0;
  final reward = displayRewardBronze > 0 ? displayRewardBronze : creditBronze;
  // Держим тулбар на старом значении до конца анимации.
  lockBalanceDisplay(
    ref: ref,
    fromBronze: fromBalance,
    toBronze: fromBalance + creditBronze,
    rewardBronze: reward,
  );
  try {
    await ref.read(authStateProvider.notifier).refresh();
    if (!context.mounted) return false;
    final toBalance =
        ref.read(authStateProvider).valueOrNull?.balanceBronze ?? fromBalance;
    if (toBalance <= fromBalance) return false;
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return false;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!context.mounted) return false;
    await playBalanceGain(
      ref: ref,
      context: context,
      newBalanceBronze: toBalance,
      fromBronze: fromBalance,
      rewardBronze: reward,
      sourceKey: sourceKey,
      skipApply: true,
    );
    return true;
  } finally {
    if (ref.read(balanceGainProvider).active) {
      ref.read(balanceGainProvider.notifier).end();
    }
  }
}

/// Конец партии 1 на 1: анимация ±, и только после неё новый баланс в тулбаре.
///
/// Ничья и стол больше чем на двоих — без ложного ±, только сверка с сервером.
/// `true` — проигрыш: чип «−N» можно показать после анимации.
Future<bool> playHeadToHeadFinish({
  required WidgetRef ref,
  required BuildContext context,
  required String gameId,
  required int stakeBronze,
  required bool iWon,
  required bool isDraw,
  int playerCount = 2,
  GlobalKey? sourceKey,
}) async {
  // Стол ещё жив: не помечаем партию рассчитанной, иначе финальная
  // анимация места в multi не запустится.
  if (playerCount > 2) {
    try {
      await ref.read(authStateProvider.notifier).refresh();
    } catch (_) {}
    return false;
  }
  if (isGameBalanceSettled(ref, gameId)) return false;
  markGameBalanceSettled(ref, gameId);
  if (stakeBronze <= 0 || isDraw) {
    try {
      await ref.read(authStateProvider.notifier).refresh();
    } catch (_) {}
    return false;
  }
  final players = playerCount < 2 ? 2 : playerCount;
  var credit = iWon
      ? stakeWinnerCredit(
          stake: stakeBronze,
          playerCount: players,
          winnerCount: 1,
        )
      : 0;
  var display = iWon
      ? stakeWinnerNetProfit(
          stake: stakeBronze,
          playerCount: players,
          winnerCount: 1,
        )
      : 0;
  if (iWon) {
    try {
      ref.invalidate(myPetProvider);
      final pet = await ref.read(myPetProvider.future);
      if (pet.lastWinIsFresh) {
        credit += pet.lastWinBonusBronze;
        display += pet.lastWinBonusBronze;
      }
    } catch (_) {}
  }
  if (!context.mounted) return false;
  final lost = stakeLostOnFinish(
    stakeBronze: stakeBronze,
    isDraw: isDraw,
    iWon: iWon,
  );
  if (lost > 0 && credit <= 0) {
    await playGameSettledLoss(
      ref: ref,
      context: context,
      lostBronze: lost,
    );
    return true;
  }
  await playGameSettledReward(
    ref: ref,
    context: context,
    creditBronze: credit,
    displayRewardBronze: display,
    sourceKey: sourceKey,
  );
  return false;
}

/// Проигрыш ставки: списание в тулбаре → полёт монеты.
///
/// Чип «−N» экран показывает сам после успешного return
/// (сначала анимация, потом блок проигрыша).
///
/// Ставка уже удержана на старте — после refresh баланс не должен упасть ещё раз;
/// показываем from = to + lost → to.
Future<bool> playGameSettledLoss({
  required WidgetRef ref,
  required BuildContext context,
  required int lostBronze,
}) async {
  if (lostBronze <= 0) {
    unawaited(ref.read(authStateProvider.notifier).refresh());
    return false;
  }
  final before = ref.read(authStateProvider).valueOrNull?.balanceBronze ?? 0;
  try {
    await ref.read(authStateProvider.notifier).refresh();
    if (!context.mounted) return false;
    final toBalance =
        ref.read(authStateProvider).valueOrNull?.balanceBronze ?? before;
    // Ничья: сервер вернул ставку — баланс вырос, это не проигрыш.
    if (toBalance > before) return false;
    // Если refresh ещё списал ставку — крутим реальный дроп; иначе визуальный.
    final fromBalance = toBalance < before ? before : toBalance + lostBronze;
    if (fromBalance <= toBalance) return false;
    lockBalanceDisplay(
      ref: ref,
      fromBronze: fromBalance,
      toBronze: toBalance,
      rewardBronze: lostBronze,
    );
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return false;
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!context.mounted) return false;
    await playBalanceLoss(
      ref: ref,
      context: context,
      fromBronze: fromBalance,
      toBronze: toBalance,
      lostBronze: lostBronze,
    );
    return true;
  } finally {
    if (ref.read(balanceGainProvider).active) {
      ref.read(balanceGainProvider.notifier).end();
    }
  }
}

/// Статус партии и чип «+N» / «−N» в одной строке (крестики / дурак / морской бой).
class GameStatusWithReward extends StatelessWidget {
  const GameStatusWithReward({
    super.key,
    required this.statusText,
    required this.showReward,
    required this.rewardBronze,
    required this.rewardKey,
    this.fontSize,
    this.maxLines = 1,
    this.wrap = false,
    this.outcome = false,
    this.outcomeKind = GameOutcomeKind.neutral,
  });

  final String statusText;
  final bool showReward;

  /// Положительный = выигрыш, отрицательный = проигрыш ставки.
  final int rewardBronze;
  final GlobalKey rewardKey;
  final double? fontSize;

  /// Сколько строк статуса; в диалоге конца партии — 2+.
  final int maxLines;

  /// Если true — статус и награда могут переноситься столбцом на узкой ширине.
  final bool wrap;

  /// Итог партии: плашка на столе, не обычная строка статуса.
  final bool outcome;

  /// Победа, поражение или ничья. Берётся из флагов партии, не из текста.
  final GameOutcomeKind outcomeKind;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          fontSize: fontSize ?? 16,
          height: 1.15,
        );
    final Widget body;
    if (!showReward) {
      body = Text(
        statusText,
        textAlign: TextAlign.center,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    } else {
      final text = Text(
        statusText,
        textAlign: TextAlign.center,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
      final chip = GameRewardChip(
        key: rewardKey,
        rewardBronze: rewardBronze,
      );
      if (wrap) {
        body = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            text,
            const SizedBox(height: 8),
            chip,
          ],
        );
      } else {
        // Без жёсткой высоты снаружи: иначе «−2» и монета обрезаются.
        body = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(child: text),
            const SizedBox(width: 6),
            chip,
          ],
        );
      }
    }
    if (!outcome) return body;
    final panelChild = outcomeKind == GameOutcomeKind.win
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              body,
              const PetWinBonusLine(),
            ],
          )
        : body;
    return GameOutcomePanel(kind: outcomeKind, child: panelChild);
  }
}

/// Чип дельты монет — источник/цель полёта монеты в баланс.
class GameRewardChip extends StatelessWidget {
  const GameRewardChip({
    super.key,
    required this.rewardBronze,
  });

  /// Положительный = «+N», отрицательный = «−N».
  final int rewardBronze;

  @override
  Widget build(BuildContext context) {
    final abs = rewardBronze.abs();
    final label = rewardBronze >= 0
        ? '+${formatStakeAmount(abs)}'
        : '−${formatStakeAmount(abs)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.accentSoft.withValues(alpha: 0.9),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.0,
              leadingDistribution: TextLeadingDistribution.even,
            ),
          ),
          const SizedBox(width: 4),
          // Чуть меньше 20 — стабильно влезает в узкий статус-слот.
          CoinIcon(
            coinType: stakeCoinType(abs),
            size: 18,
            showBorder: true,
          ),
        ],
      ),
    );
  }
}

/// Звук [SfxId.notify], когда [token] впервые появляется или меняется.
class _SfxNotifyOnChange extends StatefulWidget {
  const _SfxNotifyOnChange({required this.token, required this.child});

  final String token;
  final Widget child;

  @override
  State<_SfxNotifyOnChange> createState() => _SfxNotifyOnChangeState();
}

class _SfxNotifyOnChangeState extends State<_SfxNotifyOnChange> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AlertSfx.playNotify();
    });
  }

  @override
  void didUpdateWidget(covariant _SfxNotifyOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.token != oldWidget.token) {
      AlertSfx.playNotify();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Блок «Новая игра» / «Другой соперник» и принятие реванша — общий для игр.
class GameRematchSection extends StatelessWidget {
  const GameRematchSection({
    super.key,
    required this.rematchLobbyId,
    required this.rematchDeclined,
    required this.iDeclinedRematch,
    required this.isRematching,
    required this.isAcceptingRematch,
    required this.isFindingGame,
    required this.peerIds,
    required this.invites,
    required this.onRematch,
    required this.onAccept,
    required this.onDecline,
    required this.onCancelWait,
    required this.onFindGame,
    this.compact = false,
    this.table,
  });

  final String? rematchLobbyId;
  final bool rematchDeclined;
  final bool iDeclinedRematch;
  final bool isRematching;
  final bool isAcceptingRematch;
  final bool isFindingGame;
  final List<String> peerIds;
  final List<GameInvite> invites;
  final VoidCallback onRematch;
  final void Function(String lobbyId) onAccept;
  final void Function(String lobbyId) onDecline;
  final VoidCallback? onCancelWait;
  final VoidCallback onFindGame;
  final bool compact;

  /// Стол текущей партии. Без него любой инвайт соперника считается реваншем.
  final RematchTable? table;

  @override
  Widget build(BuildContext context) {
    final peerSet = peerIds.toSet();
    final table = this.table;
    final rematchOffer = invites.where((invite) {
      if (table == null) return peerSet.contains(invite.creatorId);
      return inviteIsRematch(invite, table, peerSet);
    }).firstOrNull;

    if (isAcceptingRematch) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.hourglass_empty_rounded,
              size: 20, color: AppColors.accentStart),
          const SizedBox(width: 8),
          Text(
            context.l10n.gameConnecting,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }
    if (rematchOffer != null) {
      final btnPad = compact
          ? const EdgeInsets.symmetric(horizontal: 18, vertical: 12)
          : const EdgeInsets.symmetric(horizontal: 22, vertical: 14);
      return _SfxNotifyOnChange(
        token: rematchOffer.lobbyId,
        child: _capDesktopWidth(
          context,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.gameRematchOffer,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 15 : 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: compact ? 12 : 14),
              // По ширине содержимого; при длинных переводах переносятся.
              Wrap(
                alignment: WrapAlignment.center,
                spacing: compact ? 10 : 12,
                runSpacing: 8,
                children: [
                  gamepadFocusTarget(
                    onActivate: () => onDecline(rematchOffer.lobbyId),
                    child: FramedButton(
                      onPressed: () => onDecline(rematchOffer.lobbyId),
                      label: context.l10n.commonDecline,
                      padding: btnPad,
                      danger: true,
                    ),
                  ),
                  gamepadFocusTarget(
                    autofocus: true,
                    onActivate: () => onAccept(rematchOffer.lobbyId),
                    child: FramedButton(
                      onPressed: () => onAccept(rematchOffer.lobbyId),
                      icon: Icons.check_rounded,
                      label: context.l10n.commonAccept,
                      padding: btnPad,
                      gamepadAction: GamepadAction.confirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    if (iDeclinedRematch) {
      return _buildRematchButtons(context);
    }
    if (rematchDeclined) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.gameRematchDeclined,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: compact ? 13 : 14,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: compact ? 8 : 12),
          _buildRematchButtons(context),
        ],
      );
    }
    return _buildRematchButtons(
      context,
      waiting: rematchLobbyId != null,
    );
  }

  Widget _buildRematchButtons(BuildContext context, {bool waiting = false}) {
    if (waiting) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hourglass_empty_rounded,
              size: 16, color: AppColors.accentStart),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              context.l10n.gameWaitingOpponent,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onCancelWait != null)
            gamepadFocusTarget(
              autofocus: true,
              onActivate: onCancelWait,
              child: AppTextLinkButton(
                onPressed: onCancelWait,
                child: Text(context.l10n.commonCancel),
              ),
            ),
        ],
      );
    }
    const pad = EdgeInsets.symmetric(horizontal: 8, vertical: 8);
    final rematch = gamepadFocusTarget(
      autofocus: true,
      onActivate: isRematching ? null : onRematch,
      child: FramedButton(
        onPressed: isRematching ? null : onRematch,
        icon: Icons.replay_rounded,
        label: isRematching
            ? context.l10n.commonCreating
            : context.l10n.gameNewGame,
        loading: isRematching,
        expanded: true,
        padding: pad,
        minHeight: 40,
        fontSize: 13,
        iconSize: 16,
        gamepadAction: GamepadAction.confirm,
      ),
    );
    final other = gamepadFocusTarget(
      onActivate: isFindingGame ? null : onFindGame,
      child: FramedButton(
        onPressed: isFindingGame ? null : onFindGame,
        icon: Icons.search_rounded,
        label: isFindingGame
            ? context.l10n.commonSearching
            : context.l10n.gameOtherOpponent,
        loading: isFindingGame,
        expanded: true,
        padding: pad,
        minHeight: 40,
        fontSize: 13,
        iconSize: 16,
      ),
    );
    return Row(
      children: [
        Expanded(child: rematch),
        const SizedBox(width: 8),
        Expanded(child: other),
      ],
    );
  }
}

Widget _capDesktopWidth(BuildContext context, Widget child) {
  if (!isWide(context)) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: child,
    ),
  );
}
