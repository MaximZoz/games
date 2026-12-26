import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/achievements/achievements_provider.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/chats/bt_offline_avatar.dart';
import 'package:multigames_client/chats/bt_peer_info.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/chats/chat_image_pick.dart';
import 'package:multigames_client/chats/chat_image_widgets.dart';
import 'package:multigames_client/chats/chat_room_gamepad.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_profile_sync.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/chats/chats_repository.dart';
import 'package:multigames_client/chats/coins_credit_message.dart';
import 'package:multigames_client/ui/widgets/balance_gain_animation.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/utils/user_error.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_auth.dart';
import 'package:multigames_client/core/gamepad/gamepad_confirm_dialog.dart';
import 'package:multigames_client/core/gamepad/gamepad_family.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_keyboard.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_service.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/core/keep_soft_keyboard.dart';
import 'package:multigames_client/core/presence_provider.dart';
import 'package:multigames_client/core/presence_repository.dart';
import 'package:multigames_client/core/realtime_events_provider.dart';
import 'package:multigames_client/utils/relative_time.dart';
import 'package:multigames_client/friends/friends_provider.dart';
import 'package:multigames_client/friends/friends_repository.dart';
import 'package:multigames_client/games/battleship/battleship_provider.dart';
import 'package:multigames_client/games/durak/durak_provider.dart';
import 'package:multigames_client/games/domino/domino_provider.dart';
import 'package:multigames_client/games/uno/uno_provider.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/games/invite_link.dart';
import 'package:multigames_client/ui/widgets/game_type_icon.dart';
import 'package:multigames_client/shop/animated_emoji_util.dart';
import 'package:multigames_client/shop/collection_widgets.dart';
import 'package:multigames_client/shop/flag_emojis.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/shop/unread_gifted_collections.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';
import 'package:multigames_client/ui/keyboard_inset.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/framed_avatar.dart';
import 'package:multigames_client/ui/widgets/message_status_ticks.dart';
import 'package:multigames_client/ui/widgets/swipe_back.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/ui/widgets/user_profile_dialog.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/l10n/catalog_l10n.dart';
import 'package:multigames_client/l10n/display_names.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  const ChatRoomScreen({
    super.key,
    required this.chatID,
    this.peerName,
    this.fromFriends = false,
    this.fromGames = false,
    this.gameReturnPath,
    this.inSplitView = false,
    this.actingAsUserId,
    this.peerUser,
    this.onLeave,
    this.onMarkedRead,
    this.hidePeerActions = false,
  });

  final String chatID;
  final String? peerName;
  final bool fromFriends;
  final bool fromGames;
  final String? gameReturnPath;
  final bool inSplitView;

  /// Админ в поддержке: пузыри/редактирование от имени support-аккаунта.
  final String? actingAsUserId;

  /// Явный собеседник (пользователь в админ-поддержке), не из личного inbox.
  final ChatUserItem? peerUser;

  /// Встроенный режим (админка): назад без ухода на `/chats`.
  final VoidCallback? onLeave;

  /// После markRead — сбросить бейдж inbox поддержки.
  final VoidCallback? onMarkedRead;

  /// Скрыть блок/дружбу/очистку (диалог поддержки в админке).
  final bool hidePeerActions;

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

enum _RoomAction {
  clearChat,
  blockUser,
  sendFriendRequest,
  acceptFriendRequest,
  removeFriend,
}

const List<IconData> _chatAvatarIcons = [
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

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen>
    with WidgetsBindingObserver {
  static const int _messagesPageSize = 20;
  static const int _messagesInitialLoad = 15;
  static const double _loadOlderThreshold = 120;

  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _composerFocusNode = FocusNode();

  /// Кнопка «Отправить» снаружи поля — зона keep-keyboard на web/iOS.
  final GlobalKey _sendButtonKey = GlobalKey();
  final Set<String> _messageIDs = <String>{};

  bool _loading = true;
  bool _sending = false;
  bool _loadingOlder = false;
  bool _hasMoreOlder = true;
  bool _initialScrollDone = false;
  bool _leavingToChats = false;
  bool _showScrollToBottomButton = false;
  bool _roomActionInFlight = false;
  bool _emojiOnly = false;
  String? _composerAlert;
  String? _error;
  List<ChatMessageItem> _messages = const [];
  ChatMessageItem? _replyTo;
  ChatMessageItem? _editingMessage;
  final List<_PendingImageEntry> _pendingImages = [];
  static const int _maxPendingImages = 3;
  int _pendingImageSeq = 0;
  static const Color _composerIconPurple = Color(0xFF8B5CF6);
  final Map<String, GlobalKey> _messageKeys = <String, GlobalKey>{};
  String? _highlightedMessageID;
  int _gamepadMessageIndex = 0;
  ChatRoomGamepadZone _gamepadZone = ChatRoomGamepadZone.messages;
  bool _jumpingToMessage = false;

  /// Всплывашка «Вставить» для скопированной invite-ссылки.
  String? _pasteInviteUrl;
  bool _pasteSuggestionVisible = false;
  bool _applyingPaste = false;

  /// Статусы, пришедшие по WS раньше, чем сообщение попало в ленту.
  final Set<String> _pendingDeliveredIDs = <String>{};
  final Set<String> _pendingReadIDs = <String>{};
  final Map<String, String> _pendingDeliveredAtByID = <String, String>{};
  final Map<String, String> _pendingReadAtByID = <String, String>{};

  /// Автоперевод входящих сообщений (локальный переключатель на чат).
  bool _autoTranslate = false;

  /// Выбор пользователя для этого чата; null — ещё не трогал переключатель.
  bool? _autoTranslatePref;

  /// Пуш открывает чат без списка: подтягиваем собеседника, чтобы не писать «Диалог».
  ChatPreviewItem? _fetchedChat;
  final Map<String, String> _translations = <String, String>{};
  bool _translateInFlight = false;
  String? _peerLanguageHint;

  BtChatController? _btChatController;
  BtGroupChatController? _btGroupController;
  VoidCallback? _btChatListener;
  String? _btOpenDeviceId;
  StateController<Widget?>? _mobileToolbarLeading;

  bool get _isBtRoom {
    final id = btChatDeviceId(widget.chatID);
    if (id != null && id.isNotEmpty) return true;
    return btIsGroupChatId(widget.chatID);
  }

  String get _autoTranslatePrefsKey => 'chat_auto_translate_${widget.chatID}';

  String? get _selfId => chatSelfId(
        actingAsUserId: widget.actingAsUserId,
        authUserId: ref.read(authStateProvider).valueOrNull?.id,
      );

  Future<void> _fetchChatPreview() async {
    final wanted = widget.chatID.trim();
    if (wanted.isEmpty) return;
    const pageSize = 100;
    try {
      for (var offset = 0; offset < 500; offset += pageSize) {
        final chats = await ref.read(chatsRepositoryProvider).listChats(
              limit: pageSize,
              offset: offset,
            );
        if (!mounted || widget.chatID.trim() != wanted) return;
        for (final chat in chats) {
          if (chat.chatID != wanted) continue;
          setState(() => _fetchedChat = chat);
          return;
        }
        if (chats.length < pageSize) return;
      }
    } catch (_) {}
  }

  void _markReadLocally(String chatId) {
    // Пустой или уже прочитанный Bluetooth-диалог не кладём в locallyRead:
    // open() не шлёт _changed, флаг не снимается, список и баннер iPhone
    // потом прячут новое входящее. Онлайн по-прежнему маскирует, пока
    // сервер не подтвердит 0.
    if (_isBtRoom) {
      final device = btChatDeviceId(chatId);
      final unread = device == null
          ? 0
          : ref.read(btHubProvider).chat.entry(device).unread;
      if (unread <= 0) return;
    }
    markChatReadInChatsCache(ref, chatId);
    widget.onMarkedRead?.call();
  }

  @override
  void initState() {
    super.initState();
    _mobileToolbarLeading = ref.read(mobileToolbarLeadingProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
    _composerFocusNode.addListener(_onComposerFocusChanged);
    _textController.addListener(_onComposerTextChanged);
    _scrollController.addListener(_onMessagesScroll);
    installKeepSoftKeyboardGuard();
    unawaited(_restoreAutoTranslatePref());
    if (!_isBtRoom) unawaited(_fetchChatPreview());
    _loadMessages(initial: true);
    unawaited(_loadCapabilities());
    _attachBtChatListener();
    // Сразу гасим бейдж таба при входе в чат (не ждём ответ markRead).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _markReadLocally(widget.chatID);
      if (!_isBtRoom) unawaited(_maybeShowPasteSuggestion());
      _syncKeepSoftKeyboardRects();
    });
  }

  void _attachBtChatListener() {
    _detachBtChatListener();
    if (!_isBtRoom) {
      if (!ref.read(btRadioOnProvider) && !ref.read(btAvailableProvider)) {
        return;
      }
      final hub = ref.read(btHubProvider);
      if (!hub.ready) return;
      void onChanged() {
        if (!mounted || _leavingToChats) return;
        unawaited(_loadMessages(surfaceErrors: false));
      }

      _btChatController = hub.chat;
      _btChatListener = onChanged;
      hub.chat.addListener(onChanged);
      return;
    }
    final groupId = btGroupChatKey(widget.chatID);
    if (groupId != null) {
      final group = ref.read(btHubProvider).groupChat;
      _btGroupController = group;
      _btOpenDeviceId = groupId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncBtThreadWithShell();
      });
      void onChanged() {
        if (!mounted || _leavingToChats) return;
        unawaited(_loadMessages(surfaceErrors: false));
      }

      _btChatListener = onChanged;
      group.addListener(onChanged);
      return;
    }
    final deviceId = btChatDeviceId(widget.chatID);
    if (deviceId == null) return;
    _btChatController = ref.read(btHubProvider).chat;
    _btOpenDeviceId = deviceId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncBtThreadWithShell();
      unawaited(requestBtProfileSync(ref, deviceId));
    });
    void onChanged() {
      if (!mounted || _leavingToChats) return;
      unawaited(_loadMessages(surfaceErrors: false));
    }

    _btChatListener = onChanged;
    _btChatController!.addListener(onChanged);
  }

  void _detachBtChatListener() {
    final device = _btOpenDeviceId;
    final chat = _btChatController;
    final listener = _btChatListener;
    if (chat != null && listener != null) {
      chat.removeListener(listener);
    }
    if (chat != null && device != null) {
      chat.close(device);
    }
    final group = _btGroupController;
    if (group != null && listener != null) {
      group.removeListener(listener);
    }
    if (group != null && device != null) {
      group.close(device);
    }
    _btChatController = null;
    _btGroupController = null;
    _btChatListener = null;
    _btOpenDeviceId = null;
  }

  @override
  void didUpdateWidget(covariant ChatRoomScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chatID != widget.chatID) {
      _fetchedChat = null;
      _messages = const [];
      _loading = true;
      _loadingOlder = false;
      _hasMoreOlder = true;
      _initialScrollDone = false;
      _emojiOnly = false;
      _composerAlert = null;
      _highlightedMessageID = null;
      _pasteInviteUrl = null;
      _pasteSuggestionVisible = false;
      _messageKeys.clear();
      _messageIDs.clear();
      _translations.clear();
      _autoTranslate = false;
      _autoTranslatePref = null;
      _peerLanguageHint = null;
      unawaited(_restoreAutoTranslatePref());
      if (!_isBtRoom) unawaited(_fetchChatPreview());
      _attachBtChatListener();
      _loadMessages(initial: true);
      unawaited(_loadCapabilities());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isBtRoom) unawaited(_maybeShowPasteSuggestion());
      });
    }
  }

  Future<void> _restoreAutoTranslatePref() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getBool(_autoTranslatePrefsKey);
    if (!mounted) return;
    _autoTranslatePref = stored;
    _applyAutoTranslateDefault();
  }

  /// Свести переключатель с языком собеседника: у иностранца перевод сразу
  /// включён, пока пользователь сам его не выключил.
  void _applyAutoTranslateDefault() {
    if (!mounted) return;
    final enabled = chatAutoTranslateEnabled(
      stored: _autoTranslatePref,
      peerLanguage: _peerLanguageHint,
      myLanguage: effectiveAppLocale(ref.read(appLocaleProvider)).languageCode,
    );
    if (enabled == _autoTranslate) return;
    setState(() {
      _autoTranslate = enabled;
      if (!enabled) _translations.clear();
    });
    if (enabled) unawaited(_ensureTranslations());
  }

  Future<void> _setAutoTranslate(bool enabled) async {
    setState(() {
      _autoTranslatePref = enabled;
      _autoTranslate = enabled;
      if (!enabled) _translations.clear();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoTranslatePrefsKey, enabled);
    if (enabled) unawaited(_ensureTranslations());
  }

  bool _isTranslatableBody(String body) {
    final t = body.trim();
    if (t.isEmpty) return false;
    if (isAnimatedEmojiMessage(t) ||
        isGiftCollectionMessage(t) ||
        isCoinsCreditMessage(t) ||
        isInviteLobbyMessage(t)) {
      return false;
    }
    return true;
  }

  String _displayBodyFor(ChatMessageItem message, {required bool mine}) {
    if (!_autoTranslate || mine) return message.body;
    return _translations[message.id] ?? message.body;
  }

  Future<void> _ensureTranslations({String? onlyMessageID}) async {
    if (!_autoTranslate || _translateInFlight || !mounted) return;
    final meID = _selfId;
    if (meID == null || meID.isEmpty) return;
    final targetLang =
        effectiveAppLocale(ref.read(appLocaleProvider)).languageCode;
    final items = <({String id, String text})>[];
    for (final m in _messages) {
      if (m.senderUserID == meID) continue;
      if (onlyMessageID != null && m.id != onlyMessageID) continue;
      if (_translations.containsKey(m.id)) continue;
      if (!_isTranslatableBody(m.body)) continue;
      items.add((id: m.id, text: m.body));
    }
    if (items.isEmpty) return;
    _translateInFlight = true;
    try {
      final mapped = await ref.read(chatsRepositoryProvider).translateMessages(
            items: items,
            targetLang: targetLang,
            sourceLang: _peerLanguageHint,
            chatID: widget.chatID,
          );
      if (!mounted || !_autoTranslate) return;
      if (mapped.isEmpty) return;
      setState(() => _translations.addAll(mapped));
    } catch (_) {
      // оставляем оригинал
    } finally {
      _translateInFlight = false;
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncKeepSoftKeyboardRects();
      if (_composerFocusNode.hasFocus) _scrollToBottom();
    });
  }

  @override
  void dispose() {
    _detachBtChatListener();
    clearKeepSoftKeyboardRects();
    // ref в dispose уже недоступен: нотификатор читаем, пока элемент жив.
    final toolbar = _mobileToolbarLeading;
    if (toolbar != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        clearToolbarChrome(toolbar, toolbarRouteChatRoom);
      });
    }
    WidgetsBinding.instance.removeObserver(this);
    _composerFocusNode.removeListener(_onComposerFocusChanged);
    _textController.removeListener(_onComposerTextChanged);
    _scrollController.removeListener(_onMessagesScroll);
    _composerFocusNode.dispose();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Координаты кнопки «Отправить» для web-guard (preventDefault → нет blur).
  void _syncKeepSoftKeyboardRects() {
    final ctx = _sendButtonKey.currentContext;
    if (ctx == null) {
      clearKeepSoftKeyboardRects();
      return;
    }
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) {
      clearKeepSoftKeyboardRects();
      return;
    }
    final origin = box.localToGlobal(Offset.zero);
    // Небольшой запас под палец / hit-slop IconButton.
    setKeepSoftKeyboardRects([
      (origin & box.size).inflate(6),
    ]);
  }

  void _onComposerTextChanged() {
    if (_applyingPaste) return;
    if (!_pasteSuggestionVisible && _composerAlert == null) return;
    setState(() {
      _pasteSuggestionVisible = false;
      _composerAlert = null;
    });
  }

  Future<void> _maybeShowPasteSuggestion() async {
    if (!mounted || _textController.text.trim().isNotEmpty) return;

    // Только явный copy из лобби. Скан буфера в Chrome даёт «Вставить»
    // при каждом открытии чата, если ссылка ещё в clipboard.
    final url = ref.read(pendingInvitePasteProvider)?.trim();
    if (url == null || url.isEmpty || parseInviteLobbyShareUrl(url) == null) {
      return;
    }
    if (!mounted || _textController.text.trim().isNotEmpty) return;
    setState(() {
      _pasteInviteUrl = url;
      _pasteSuggestionVisible = true;
    });
  }

  void _dismissPasteSuggestion() {
    if (!_pasteSuggestionVisible && _pasteInviteUrl == null) return;
    setState(() {
      _pasteSuggestionVisible = false;
    });
  }

  void _applyPasteSuggestion() {
    final url = _pasteInviteUrl?.trim();
    if (url == null || url.isEmpty) return;
    _applyingPaste = true;
    _textController.text = url;
    _textController.selection = TextSelection.collapsed(offset: url.length);
    ref.read(pendingInvitePasteProvider.notifier).state = null;
    setState(() {
      _pasteSuggestionVisible = false;
      _pasteInviteUrl = null;
      _composerAlert = null;
    });
    _applyingPaste = false;
    _composerFocusNode.requestFocus();
  }

  /// Диалог видим в shell (не фоновая вкладка и не уходим назад).
  /// Для markRead по WS — иначе сообщения помечаются прочитанными «в фоне».
  bool _isChatRoomVisibleInShell() {
    if (_leavingToChats || !mounted) return false;
    if (widget.onLeave != null) return true;
    return ref.read(currentRoutePathProvider) == '/chats/${widget.chatID}';
  }

  /// IndexedStack не уничтожает комнату на другой вкладке. `open` держит
  /// тред прочитанным; как онлайн-`markRead`, держим его только пока маршрут
  /// shell — этот диалог. Иначе бейдж, AlertSfx и локальный баннер молчат.
  void _syncBtThreadWithShell() {
    final device = _btOpenDeviceId;
    if (device == null) return;
    final visible = _isChatRoomVisibleInShell();
    final group = _btGroupController;
    if (group != null) {
      if (visible) {
        group.open(device);
      } else {
        group.close(device);
      }
      return;
    }
    final chat = _btChatController;
    if (chat == null) return;
    if (visible) {
      chat.open(device);
    } else {
      chat.close(device);
    }
  }

  void _onComposerFocusChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncKeepSoftKeyboardRects();
      if (_composerFocusNode.hasFocus) _scrollToBottom();
    });
    if (!_composerFocusNode.hasFocus) return;
    if (gamepadConnected() && _gamepadZone != ChatRoomGamepadZone.composer) {
      setState(() => _gamepadZone = ChatRoomGamepadZone.composer);
    }
    unawaited(_loadCapabilities());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      unawaited(_loadCapabilities());
    }
  }

  void _goBackToChats() {
    if (_leavingToChats) return;
    _leavingToChats = true;

    final chatId = widget.chatID;
    // Локально сразу сбрасываем unread — список чатов без мигания.
    _markReadLocally(chatId);

    if (widget.onLeave != null) {
      widget.onLeave!();
      unawaited(
        ref.read(chatsRepositoryProvider).markRead(chatId).then<void>(
              (_) {},
              onError: (_, __) {},
            ),
      );
      return;
    }

    if (widget.fromGames && widget.gameReturnPath != null) {
      context.go(widget.gameReturnPath!);
    } else if (widget.fromFriends) {
      context.go('/friends');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/chats');
    }

    // markRead на сервере — в фоне, не блокирует «Назад».
    unawaited(
      ref.read(chatsRepositoryProvider).markRead(chatId).then<void>(
            (_) {},
            onError: (_, __) {},
          ),
    );
  }

  Future<bool> _confirmAction({
    required String title,
    required String description,
    required String confirmText,
  }) async {
    return showGamepadChoiceDialog(
      context: context,
      title: title,
      message: description,
      confirmLabel: confirmText,
    );
  }

  Future<void> _showRoomActionsMenu({
    required ChatPreviewItem? chat,
    required ChatUserItem? peerUser,
  }) async {
    if (_roomActionInFlight) return;
    final isGroup = !_isBtRoom && chat?.isGroup == true;
    final peerId = (peerUser?.id ?? '').trim();
    final isSupport = peerUser?.isSupport == true ||
        peerUser?.displayName?.trim() == 'Поддержка';
    final snapshot = ref.read(friendsSnapshotProvider).valueOrNull;
    final isFriend = peerId.isNotEmpty &&
        snapshot?.friends.any((f) => f.user.id == peerId) == true;
    final hasOutgoing = peerId.isNotEmpty &&
        snapshot?.outgoing.any((r) => r.user.id == peerId) == true;
    final hasIncoming = peerId.isNotEmpty &&
        snapshot?.incoming.any((r) => r.user.id == peerId) == true;
    String? incomingRequestId;
    if (snapshot != null && peerId.isNotEmpty) {
      for (final r in snapshot.incoming) {
        if (r.user.id == peerId) {
          incomingRequestId = r.requestId;
          break;
        }
      }
    }

    final entries = <({_RoomAction action, String label, bool enabled})>[];
    if (isGroup) {
      entries.add((
        action: _RoomAction.sendFriendRequest,
        label: context.l10n.friendsAdd,
        enabled: true,
      ));
    } else {
      if (!isSupport && isFriend) {
        entries.add((
          action: _RoomAction.removeFriend,
          label: context.l10n.friendsRemove,
          enabled: true,
        ));
      } else if (!isSupport && peerId.isNotEmpty && snapshot != null) {
        if (hasIncoming) {
          entries.add((
            action: _RoomAction.acceptFriendRequest,
            label: context.l10n.friendsAcceptRequest,
            enabled: true,
          ));
        } else if (hasOutgoing) {
          entries.add((
            action: _RoomAction.sendFriendRequest,
            label: context.l10n.friendsRequestAlreadySent,
            enabled: false,
          ));
        } else {
          entries.add((
            action: _RoomAction.sendFriendRequest,
            label: context.l10n.friendsSendRequest,
            enabled: true,
          ));
        }
      }
      entries.add((
        action: _RoomAction.clearChat,
        label: context.l10n.chatsClearConfirm,
        enabled: true,
      ));
      if (!isSupport) {
        entries.add((
          action: _RoomAction.blockUser,
          label: context.l10n.chatsBlockConfirm,
          enabled: peerId.isNotEmpty,
        ));
      }
    }
    if (_isBtRoom) {
      entries.removeWhere(
        (e) =>
            e.action != _RoomAction.clearChat &&
            e.action != _RoomAction.blockUser,
      );
    }
    if (entries.isEmpty) return;

    const menuWidth = 260.0;
    final future = showSeasonalGeneralDialog<_RoomAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        var closed = false;
        void close([_RoomAction? value]) {
          if (closed) return;
          closed = true;
          final nav = Navigator.of(ctx);
          if (nav.canPop()) nav.pop(value);
        }

        return GamepadScope(
          exclusive: true,
          onAction: (pad) {
            if (chatRoomActionMenuKeepsOpen(pad)) {
              final nav = pad == GamepadAction.scrollUp
                  ? GamepadAction.up
                  : pad == GamepadAction.scrollDown
                      ? GamepadAction.down
                      : pad;
              return handleGamepadUiAction(ctx, nav);
            }
            close();
            return true;
          },
          child: GamepadNavGroup(
            name: _isBtRoom ? 'bt-chat-room-actions' : 'chat-room-actions',
            exclusive: true,
            child: Stack(
              children: [
                Positioned(
                  right: 12,
                  top: MediaQuery.paddingOf(ctx).top + 48,
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                    ),
                    child: Material(
                      color: AppColors.surfaceCardOpaque,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      elevation: 8,
                      clipBehavior: Clip.antiAlias,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 168,
                          maxWidth: menuWidth,
                        ),
                        child: IntrinsicWidth(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < entries.length; i++)
                                GamepadFocusBlock(
                                  autofocus: i == 0,
                                  focusable: entries[i].enabled,
                                  radius: AppRadius.input,
                                  onActivate: entries[i].enabled
                                      ? () => close(entries[i].action)
                                      : null,
                                  child: AppMagnifySurface(
                                    fillColor: AppColors.surfaceCard,
                                    child: InkWell(
                                      key: _isBtRoom
                                          ? (entries[i].action ==
                                                  _RoomAction.clearChat
                                              ? const ValueKey(
                                                  'bt-room-menu-clear',
                                                )
                                              : entries[i].action ==
                                                      _RoomAction.blockUser
                                                  ? const ValueKey(
                                                      'bt-room-menu-block',
                                                    )
                                                  : null)
                                          : null,
                                      onTap: entries[i].enabled
                                          ? () => close(entries[i].action)
                                          : null,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 12,
                                        ),
                                        child: Text(
                                          entries[i].label,
                                          style: TextStyle(
                                            color: entries[i].enabled
                                                ? (entries[i].action ==
                                                        _RoomAction.blockUser
                                                    ? Colors.red.shade700
                                                    : AppColors.textPrimary)
                                                : AppColors.textSecondary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusFirstVisibleGamepadTarget();
    });
    final action = await future;
    if (!mounted || action == null) return;
    if (isGroup && action == _RoomAction.sendFriendRequest) {
      unawaited(_showGroupMembersFriendSheet(chat));
      return;
    }
    unawaited(_runRoomAction(
      action,
      peerUserID: peerUser?.id,
      incomingRequestId: incomingRequestId,
    ));
  }

  Future<void> _runRoomAction(
    _RoomAction action, {
    required String? peerUserID,
    String? incomingRequestId,
  }) async {
    if (_roomActionInFlight) return;

    if (action == _RoomAction.sendFriendRequest ||
        action == _RoomAction.acceptFriendRequest) {
      final id = (peerUserID ?? '').trim();
      if (id.isEmpty) return;
      final chats =
          ref.read(chatsListProvider).valueOrNull ?? const <ChatPreviewItem>[];
      for (final c in chats) {
        if (c.chatID == widget.chatID &&
            (c.user.isSupport || c.user.displayName?.trim() == 'Поддержка')) {
          return;
        }
      }
      setState(() => _roomActionInFlight = true);
      try {
        final repo = ref.read(friendsRepositoryProvider);
        if (action == _RoomAction.acceptFriendRequest) {
          final requestId = (incomingRequestId ?? '').trim();
          if (requestId.isEmpty) return;
          await repo.acceptRequest(requestId);
        } else {
          await repo.sendRequest(id);
        }
        await refreshFriendsSnapshot(ref);
        unawaited(_loadCapabilities());
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: action == _RoomAction.acceptFriendRequest
              ? context.l10n.friendsRequestAccepted
              : context.l10n.friendsRequestSent,
          kind: AppSnackKind.success,
        );
      } on FriendsException catch (e) {
        if (e.statusCode == 401) {
          await ref.read(authStateProvider.notifier).logout();
          if (mounted) context.go('/login');
          return;
        }
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: e.message,
          kind: AppSnackKind.error,
        );
      } catch (e) {
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: e.toString(),
          kind: AppSnackKind.error,
        );
      } finally {
        if (mounted) setState(() => _roomActionInFlight = false);
      }
      return;
    }

    if (action == _RoomAction.removeFriend) {
      final id = (peerUserID ?? '').trim();
      if (id.isEmpty) return;
      final chats =
          ref.read(chatsListProvider).valueOrNull ?? const <ChatPreviewItem>[];
      String peerName = LocaleService.l10n.chatThisUser;
      for (final item in chats) {
        if (item.chatID == widget.chatID) {
          final n = (item.user.displayName ?? '').trim();
          if (n.isNotEmpty) peerName = n;
          break;
        }
      }
      if (peerName == LocaleService.l10n.chatThisUser) {
        final routeName = (widget.peerName ?? '').trim();
        if (routeName.isNotEmpty) peerName = routeName;
      }
      final confirmed = await _confirmAction(
        title: context.l10n.friendsRemoveTitle,
        description: LocaleService.l10n.friendsRemoveConfirm(peerName),
        confirmText: LocaleService.l10n.friendsRemoveConfirmAction,
      );
      if (!confirmed) return;

      setState(() => _roomActionInFlight = true);
      try {
        await ref.read(friendsRepositoryProvider).removeFriend(id);
        await refreshFriendsSnapshot(ref);
        unawaited(_loadCapabilities());
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: LocaleService.l10n.friendsRemoved,
          kind: AppSnackKind.success,
        );
      } on FriendsException catch (e) {
        if (e.statusCode == 401) {
          await ref.read(authStateProvider.notifier).logout();
          if (mounted) context.go('/login');
          return;
        }
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: e.message,
          kind: AppSnackKind.error,
        );
      } catch (e) {
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: e.toString(),
          kind: AppSnackKind.error,
        );
      } finally {
        if (mounted) setState(() => _roomActionInFlight = false);
      }
      return;
    }

    if (action == _RoomAction.blockUser) {
      final id = (peerUserID ?? '').trim();
      if (id.isEmpty) return;
      final chats =
          ref.read(chatsListProvider).valueOrNull ?? const <ChatPreviewItem>[];
      for (final c in chats) {
        if (c.chatID == widget.chatID && c.user.isSupport) return;
      }
      final confirmed = await _confirmAction(
        title: context.l10n.chatsBlockTitle,
        description: context.l10n.chatsBlockDesc,
        confirmText: context.l10n.chatsBlockConfirm,
      );
      if (!confirmed) return;

      setState(() => _roomActionInFlight = true);
      try {
        final chatId = widget.chatID;
        await ref.read(chatsRepositoryProvider).blockUser(id);
        // Сразу убираем из сайдбара (десктоп split-view) и уходим из комнаты.
        removeChatFromChatsCache(ref, chatId);
        if (!mounted) return;
        context.go('/chats');
        unawaited(refreshChatsList(ref, force: true).catchError((_) {}));
        unawaited(refreshFriendsSnapshot(ref).catchError((_) {}));
      } on ChatException catch (e) {
        if (e.statusCode == 401) {
          await ref.read(authStateProvider.notifier).logout();
          if (mounted) context.go('/login');
          return;
        }
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: e.message,
          kind: AppSnackKind.error,
        );
      } finally {
        if (mounted) setState(() => _roomActionInFlight = false);
      }
      return;
    }

    final confirmed = await _confirmAction(
      title: context.l10n.chatsClearTitle,
      description: context.l10n.chatsClearDesc,
      confirmText: context.l10n.chatsClearConfirm,
    );
    if (!confirmed) return;

    setState(() => _roomActionInFlight = true);
    try {
      final chatId = widget.chatID;
      await ref.read(chatsRepositoryProvider).clearChat(chatId);
      // Сайдбар на десктопе живёт в отдельном State — refreshChatsList его
      // не трогает. Удаляем локально и сразу закрываем комнату.
      removeChatFromChatsCache(ref, chatId);
      if (!mounted) return;
      context.go('/chats');
      unawaited(refreshChatsList(ref, force: true).catchError((_) {}));
    } on ChatException catch (e) {
      if (e.statusCode == 401) {
        await ref.read(authStateProvider.notifier).logout();
        if (mounted) context.go('/login');
        return;
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: e.message,
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _roomActionInFlight = false);
    }
  }

  Future<void> _loadCapabilities() async {
    try {
      final caps = await ref
          .read(chatsRepositoryProvider)
          .getCapabilities(widget.chatID);
      if (!mounted) return;
      if (_emojiOnly != caps.emojiOnly ||
          (!caps.emojiOnly && _composerAlert == _friendsOnlyAlert)) {
        setState(() {
          _emojiOnly = caps.emojiOnly;
          if (!caps.emojiOnly && _composerAlert == _friendsOnlyAlert) {
            _composerAlert = null;
          }
        });
      }
    } catch (_) {
      // Не блокируем чат при ошибке capabilities.
    }
  }

  static String get _friendsOnlyAlert => LocaleService.l10n.chatFriendsOnly;

  bool _isFriendsOnlySendError(ChatException e) {
    if (e.statusCode != 403) return false;
    final m = e.message.toLowerCase();
    return m.contains('only friends') ||
        m.contains('только друзья') ||
        m.contains('текст только для друзей') ||
        m.contains('только смайлик') ||
        m.contains('friends can send');
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (_sending) return;
    _dismissPasteSuggestion();
    if (_editingMessage != null) {
      if (text.isEmpty && !_editingMessage!.hasImage) return;
      setState(() {
        _sending = true;
        _composerAlert = null;
      });
      try {
        final edited = await ref
            .read(chatsRepositoryProvider)
            .editMessage(_editingMessage!.id, text);
        if (!mounted) return;
        _upsertMessage(edited);
        _textController.clear();
        setState(() {
          _sending = false;
          _editingMessage = null;
          _composerAlert = null;
        });
      } on ChatException catch (e) {
        if (e.statusCode == 401) {
          await ref.read(authStateProvider.notifier).logout();
          if (mounted) context.go('/login');
          return;
        }
        if (!mounted) return;
        setState(() {
          _sending = false;
          _composerAlert = e.message;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _sending = false;
          _composerAlert = LocaleService.l10n.chatEditFailed;
        });
      }
      return;
    }

    if (_pendingImages.any((e) => e.isLoading)) return;
    final readyImages = [
      for (final e in _pendingImages)
        if (e.image != null) e.image!,
    ];
    if (text.isEmpty && readyImages.isEmpty) return;

    setState(() {
      _sending = true;
      _composerAlert = null;
    });
    try {
      final images = readyImages;
      final replyID = _replyTo?.id;
      if (images.isEmpty) {
        final sent = await ref.read(chatsRepositoryProvider).sendMessage(
              widget.chatID,
              text,
              replyToMessageID: replyID,
            );
        if (!mounted) return;
        _upsertMessage(sent);
      } else {
        final sent = await ref.read(chatsRepositoryProvider).sendMessage(
          widget.chatID,
          text,
          replyToMessageID: replyID,
          images: [
            for (final img in images) (base64: img.base64, mime: img.mime),
          ],
        );
        if (!mounted) return;
        _upsertMessage(sent);
      }
      if (!mounted) return;
      _textController.clear();
      setState(() {
        _sending = false;
        _emojiOnly = false;
        _composerAlert = null;
        _replyTo = null;
        _pendingImages.clear();
      });
    } on ChatException catch (e) {
      if (e.statusCode == 401) {
        await ref.read(authStateProvider.notifier).logout();
        if (mounted) context.go('/login');
        return;
      }
      if (!mounted) return;
      final friendsOnly = _isFriendsOnlySendError(e);
      setState(() {
        _sending = false;
        if (friendsOnly) _emojiOnly = true;
        _composerAlert = friendsOnly ? _friendsOnlyAlert : e.message;
      });
      if (!friendsOnly) {
        unawaited(_loadCapabilities());
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _composerAlert = LocaleService.l10n.chatSendFailed;
      });
      unawaited(_loadCapabilities());
    }
  }

  void _startReply(ChatMessageItem message) {
    setState(() {
      _replyTo = message;
      _editingMessage = null;
      _composerAlert = null;
      _pasteSuggestionVisible = false;
      if (gamepadConnected()) {
        _gamepadZone = ChatRoomGamepadZone.composer;
      }
    });
    _composerFocusNode.requestFocus();
  }

  void _startEdit(ChatMessageItem message) {
    _applyingPaste = true;
    setState(() {
      _editingMessage = message;
      _replyTo = null;
      _pendingImages.clear();
      _composerAlert = null;
      _pasteSuggestionVisible = false;
      _textController.text = message.body;
      _textController.selection = TextSelection.collapsed(
        offset: _textController.text.length,
      );
    });
    _applyingPaste = false;
    _composerFocusNode.requestFocus();
  }

  void _cancelComposerContext() {
    final wasEditing = _editingMessage != null;
    setState(() {
      _replyTo = null;
      _editingMessage = null;
      _pasteSuggestionVisible = false;
      if (wasEditing) {
        _textController.clear();
      }
    });
  }

  Future<void> _pickPhoto() async {
    if (_sending ||
        _editingMessage != null ||
        _emojiOnly ||
        _pendingImages.length >= _maxPendingImages) {
      return;
    }
    _dismissPasteSuggestion();
    // Сначала выбор файла; превью с лоадером — сразу после выбора, до сжатия.
    final raw = await pickChatImageRawBytes(ImageSource.gallery);
    if (!mounted || raw == null) return;
    if (_pendingImages.length >= _maxPendingImages) return;

    final entryId = 'pending_${_pendingImageSeq++}';
    setState(() {
      _pendingImages.add(_PendingImageEntry.loading(entryId));
      _composerAlert = null;
    });
    // Дать кадру отрисовать плейсхолдер с лоадером до тяжёлого сжатия.
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 16));
    if (!mounted) return;

    PickedChatImage? picked;
    try {
      picked = _isBtRoom
          ? await compressRawBtChatImageAsync(raw)
          : await compressRawChatImageAsync(raw);
    } catch (_) {
      picked = null;
    }
    if (!mounted) return;
    setState(() {
      final index = _pendingImages.indexWhere((e) => e.id == entryId);
      if (index < 0) return;
      if (picked == null) {
        _pendingImages.removeAt(index);
        _composerAlert = LocaleService.l10n.commonGenericError;
      } else {
        _pendingImages[index] = _PendingImageEntry.ready(entryId, picked);
      }
    });
  }

  void _removePendingImage(int index) {
    if (index < 0 || index >= _pendingImages.length) return;
    setState(() => _pendingImages.removeAt(index));
  }

  void _previewPendingImage(PickedChatImage image) {
    ChatImageFullscreenViewer.open(context, image.bytes);
  }

  Future<void> _showMessageActions(ChatMessageItem message) async {
    final meID = _selfId;
    final mine = meID != null && message.senderUserID == meID;
    final canEdit = mine &&
        (message.body.trim().isNotEmpty || message.hasImage) &&
        !isAnimatedEmojiMessage(message.body) &&
        !isGiftCollectionMessage(message.body) &&
        !isCoinsCreditMessage(message.body) &&
        !isInviteLobbyMessage(message.body);

    final media = MediaQuery.of(context);
    final screen = media.size;
    final pad = media.padding;
    const menuWidth = 180.0;
    const menuMaxHeight = 168.0;
    const gap = 6.0;

    double? left;
    double? right;
    var top = screen.height * 0.35;

    final box = _keyForMessage(message.id).currentContext?.findRenderObject()
        as RenderBox?;
    if (box != null && box.hasSize && box.attached) {
      final origin = box.localToGlobal(Offset.zero);
      final bubble = box.size;
      final spaceBelow =
          screen.height - pad.bottom - (origin.dy + bubble.height);
      if (spaceBelow >= menuMaxHeight + gap) {
        top = origin.dy + bubble.height + gap;
      } else {
        top = (origin.dy - menuMaxHeight - gap)
            .clamp(pad.top + 8.0, screen.height - pad.bottom - menuMaxHeight);
      }
      if (mine) {
        right = (screen.width - origin.dx - bubble.width)
            .clamp(8.0, screen.width - menuWidth - 8.0);
      } else {
        left = origin.dx.clamp(8.0, screen.width - menuWidth - 8.0);
      }
    } else if (mine) {
      right = 16;
    } else {
      left = 16;
    }

    final future = showSeasonalGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black26,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        var closed = false;
        void close([String? value]) {
          if (closed) return;
          closed = true;
          final nav = Navigator.of(ctx);
          if (nav.canPop()) nav.pop(value);
        }

        return GamepadScope(
          exclusive: true,
          onAction: (pad) {
            if (chatRoomActionMenuKeepsOpen(pad)) {
              final nav = pad == GamepadAction.scrollUp
                  ? GamepadAction.up
                  : pad == GamepadAction.scrollDown
                      ? GamepadAction.down
                      : pad;
              return handleGamepadUiAction(ctx, nav);
            }
            close();
            return true;
          },
          child: GamepadNavGroup(
            name: 'chat-msg-actions',
            exclusive: true,
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  right: right,
                  top: top,
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                    ),
                    child: Material(
                      color: AppColors.surfaceCardOpaque,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      elevation: 8,
                      clipBehavior: Clip.antiAlias,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 148,
                          maxWidth: menuWidth,
                        ),
                        child: IntrinsicWidth(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _messageActionTile(
                                ctx,
                                key: ValueKey('bt-msg-reply-${message.id}'),
                                value: 'reply',
                                label: context.l10n.commonReply,
                                onSelect: close,
                                autofocus: true,
                              ),
                              if (canEdit)
                                _messageActionTile(
                                  ctx,
                                  key: ValueKey('bt-msg-edit-${message.id}'),
                                  value: 'edit',
                                  label: context.l10n.commonEdit,
                                  onSelect: close,
                                ),
                              if (mine)
                                _messageActionTile(
                                  ctx,
                                  key: ValueKey('bt-msg-delete-${message.id}'),
                                  value: 'delete',
                                  label: context.l10n.commonDelete,
                                  danger: true,
                                  onSelect: close,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      focusFirstVisibleGamepadTarget();
    });
    final action = await future;
    if (!mounted || action == null) return;
    switch (action) {
      case 'reply':
        _startReply(message);
      case 'edit':
        _startEdit(message);
      case 'delete':
        unawaited(_deleteMessage(message));
    }
  }

  Widget _messageActionTile(
    BuildContext ctx, {
    Key? key,
    required String value,
    required String label,
    required void Function([String? value]) onSelect,
    bool danger = false,
    bool autofocus = false,
  }) {
    return GamepadFocusBlock(
      key: key,
      autofocus: autofocus,
      radius: AppRadius.input,
      onActivate: () => onSelect(value),
      child: AppMagnifySurface(
        fillColor: AppColors.surfaceCard,
        child: InkWell(
          onTap: () => onSelect(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text(
              label,
              style: TextStyle(
                color: danger ? Colors.red.shade700 : AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteMessage(ChatMessageItem message) async {
    try {
      await ref.read(chatsRepositoryProvider).deleteMessage(message.id);
      if (!mounted) return;
      _removeMessageLocally(message.id);
    } on ChatException catch (e) {
      if (e.statusCode == 401) {
        await ref.read(authStateProvider.notifier).logout();
        if (mounted) context.go('/login');
        return;
      }
      if (!mounted) return;
      setState(() => _composerAlert = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _composerAlert = LocaleService.l10n.chatDeleteFailed);
    }
  }

  void _removeMessageLocally(String messageID) {
    if (!mounted) return;
    setState(() {
      _messages = _messages.where((m) => m.id != messageID).toList();
      _messageIDs.remove(messageID);
      if (_replyTo?.id == messageID) _replyTo = null;
      if (_editingMessage?.id == messageID) {
        _editingMessage = null;
        _textController.clear();
      }
    });
  }

  Widget _wrapSwipeReply({
    required ChatMessageItem message,
    required AlignmentGeometry alignment,
    required Widget child,
  }) {
    final gamepadHit = gamepadConnected() &&
        _gamepadZone == ChatRoomGamepadZone.messages &&
        _messages.isNotEmpty &&
        _messages[_gamepadMessageIndex.clamp(0, _messages.length - 1)].id ==
            message.id;
    final highlighted = _highlightedMessageID == message.id || gamepadHit;
    return KeyedSubtree(
      key: _keyForMessage(message.id),
      child: KeyedSubtree(
        key: ValueKey('bt-bubble-${message.id}'),
        child: Dismissible(
          key: ValueKey('swipe_${message.id}'),
          direction: DismissDirection.endToStart,
          dismissThresholds: const {
            DismissDirection.endToStart: 0.15,
          },
          movementDuration: const Duration(milliseconds: 180),
          confirmDismiss: (_) async {
            _startReply(message);
            return false;
          },
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 18),
            child: Icon(
              Icons.reply_rounded,
              color: AppColors.accentStart,
              size: 26,
            ),
          ),
          child: Align(
            alignment: alignment,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              decoration: highlighted
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentStart.withValues(alpha: 0.35),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    )
                  : null,
              child: GestureDetector(
                onLongPress: () => unawaited(_showMessageActions(message)),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendAnimatedEmoji(InventoryItem item) async {
    final name = item.animatedName;
    if (name == null || name.isEmpty || _sending) return;
    if (item.quantity <= 0) return;

    setState(() {
      _sending = true;
    });
    try {
      final body = encodeAnimatedEmojiMessage(name);
      if (_isBtRoom) {
        final sent = await ref
            .read(chatsRepositoryProvider)
            .sendMessage(widget.chatID, body);
        if (!mounted) return;
        _upsertMessage(sent);
        await consumeInventoryEmojiLocally(ref, item);
        setState(() {
          _sending = false;
          _composerAlert = null;
        });
        return;
      }
      await ref.read(shopRepositoryProvider).consumeEmoji(item.code);
      ref.invalidate(inventoryListProvider);
      final sent = await ref
          .read(chatsRepositoryProvider)
          .sendMessage(widget.chatID, body);
      if (!mounted) return;
      _upsertMessage(sent);
      setState(() {
        _sending = false;
        _composerAlert = null;
      });
    } on AuthException catch (e) {
      if (e.statusCode == 401) {
        await ref.read(authStateProvider.notifier).logout();
        if (mounted) context.go('/login');
        return;
      }
      if (!mounted) return;
      setState(() {
        _sending = false;
        _composerAlert = e.message;
      });
      ref.invalidate(inventoryListProvider);
    } on ChatException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _composerAlert =
            _isFriendsOnlySendError(e) ? _friendsOnlyAlert : e.message;
      });
      ref.invalidate(inventoryListProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _composerAlert = LocaleService.l10n.chatEmojiSendFailed;
      });
      ref.invalidate(inventoryListProvider);
    }
  }

  Future<void> _loadMessages(
      {bool initial = false, bool surfaceErrors = true}) async {
    try {
      final list = await ref.read(chatsRepositoryProvider).listMessages(
            widget.chatID,
            limit: initial ? _messagesInitialLoad : _messagesPageSize,
          );
      if (!mounted) return;

      final previousLastID = _messages.isEmpty ? null : _messages.last.id;
      final nextLastID = list.isEmpty ? null : list.last.id;
      final hasNewTail = previousLastID != nextLastID;
      final changed = !_areMessagesEqual(_messages, list);

      final limitUsed = initial ? _messagesInitialLoad : _messagesPageSize;
      if (_loading || _error != null || changed) {
        setState(() {
          _messages = list;
          if (initial && list.isNotEmpty) {
            _gamepadMessageIndex = list.length - 1;
          }
          _messageIDs
            ..clear()
            ..addAll(list.map((e) => e.id));
          _error = null;
          _loading = false;
          _loadingOlder = false;
          _hasMoreOlder = list.length >= limitUsed;
        });
      } else if (_loadingOlder || _hasMoreOlder != (list.length >= limitUsed)) {
        setState(() {
          _loadingOlder = false;
          _hasMoreOlder = list.length >= limitUsed;
        });
      }

      if (hasNewTail || initial) {
        // ListView.builder строит элементы лениво. Длинные сообщения требуют нескольких
        // layout-проходов — повторяем скролл до низа, пока позиция не стабилизируется.
        _scheduleScrollToBottom(retriesLeft: 8);
      }
      // Подарки коллекций: бейдж на Главной/Предметах, даже если подарок
      // пришёл офлайн и пользователь сразу открыл чат (до sync списка).
      // Только ещё не прочитанные — чтобы старые подарки не поднимали бейдж снова.
      final me = _selfId;
      // В группе read_at на сообщениях больше не ставится — не поднимаем подарки
      // повторно после локального markRead.
      final groupAlreadyRead =
          ref.read(locallyReadChatIdsProvider).contains(widget.chatID);
      if (me != null && me.isNotEmpty && !groupAlreadyRead) {
        final giftCodes = <String>{};
        for (final m in list) {
          if (m.senderUserID == me) continue;
          if (m.readAt != null && m.readAt!.trim().isNotEmpty) continue;
          final code = giftCollectionCodeFromBody(m.body);
          if (code != null) giftCodes.add(code);
        }
        if (giftCodes.isNotEmpty) {
          unawaited(
            ref
                .read(unreadGiftedCollectionsProvider.notifier)
                .addCodes(giftCodes),
          );
          ref.invalidate(inventoryListProvider);
          ref.invalidate(collectionIncomeProvider);
        }
      }
      // При открытии комнаты всегда отмечаем прочитанным (экран только что создан).
      // Повторные фоновые вызовы _loadMessages при уходе — нет (_leavingToChats).
      // Скрытая вкладка Bluetooth не должна снова звать open(): входящее
      // тогда не растит unread.
      if (!_leavingToChats && (!_isBtRoom || _isChatRoomVisibleInShell())) {
        unawaited(() async {
          try {
            await ref.read(chatsRepositoryProvider).markRead(widget.chatID);
            if (!mounted) return;
            // Сразу гасим бейдж таба, не дожидаясь reload списка.
            _markReadLocally(widget.chatID);
          } catch (_) {
            // Ошибку чтения не показываем пользователю в фоне.
          }
        }());
      }
      if (_autoTranslate) {
        unawaited(_ensureTranslations());
      }
    } on ChatException catch (e) {
      if (e.statusCode == 401) {
        await ref.read(authStateProvider.notifier).logout();
        if (mounted) context.go('/login');
        return;
      }
      // Удалённый групповой чат / нет доступа — на список, не «Доступ запрещён».
      if (e.statusCode == 403 || e.statusCode == 404) {
        removeChatFromChatsCache(ref, widget.chatID);
        if (mounted) context.go('/chats');
        return;
      }
      if (!surfaceErrors) return;
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!surfaceErrors) return;
      if (!mounted) return;
      setState(() {
        _error = LocaleService.l10n.chatLoadFailed;
        _loading = false;
      });
    }
  }

  static const double _scrollToBottomThreshold = 80;

  void _onMessagesScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final nearBottom = pos.pixels <= _scrollToBottomThreshold;
    if (_showScrollToBottomButton != !nearBottom) {
      setState(() => _showScrollToBottomButton = !nearBottom);
    }
    if (!_initialScrollDone ||
        _loading ||
        _loadingOlder ||
        !_hasMoreOlder ||
        _messages.isEmpty) {
      return;
    }
    if (pos.pixels >= pos.maxScrollExtent - _loadOlderThreshold) {
      unawaited(_loadOlderMessages());
    }
  }

  Future<void> _loadOlderMessages() async {
    if (_loading || _loadingOlder || !_hasMoreOlder || _messages.isEmpty) {
      return;
    }
    final before = DateTime.tryParse(_messages.first.createdAt);
    if (before == null) {
      if (mounted) {
        setState(() => _hasMoreOlder = false);
      }
      return;
    }

    if (mounted) {
      setState(() => _loadingOlder = true);
    }

    try {
      final older = await ref.read(chatsRepositoryProvider).listMessages(
            widget.chatID,
            limit: _messagesPageSize,
            before: before.toUtc(),
          );
      if (!mounted) return;

      if (older.isEmpty) {
        setState(() {
          _loadingOlder = false;
          _hasMoreOlder = false;
        });
        return;
      }

      final deduplicated =
          older.where((m) => !_messageIDs.contains(m.id)).toList();
      // reverse: true сам удерживает якорь у низа — jumpTo(offset+delta)
      // сдвигал ленту вверх при подгрузке истории.
      setState(() {
        if (deduplicated.isNotEmpty) {
          _messages = [...deduplicated, ..._messages];
          _messageIDs.addAll(deduplicated.map((m) => m.id));
        }
        _loadingOlder = false;
        _hasMoreOlder = older.length >= _messagesPageSize;
      });
      if (_autoTranslate && deduplicated.isNotEmpty) {
        unawaited(_ensureTranslations());
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingOlder = false);
    }
  }

  void _handleRealtimeEvent(Map<String, dynamic> payload) {
    if (!mounted || _isBtRoom) return;
    final type = payload['type']?.toString() ?? '';
    final chatID = payload['chat_id']?.toString() ?? '';
    if (type == 'chat_message') {
      if (chatID != widget.chatID) return;
      final messageRaw = payload['message'];
      if (messageRaw is! Map) return;
      final item =
          ChatMessageItem.fromJson(Map<String, dynamic>.from(messageRaw));
      _upsertMessage(item);
      if (!mounted) return;
      final meID = _selfId;
      if (item.senderUserID != meID && _isChatRoomVisibleInShell()) {
        // Доставку отмечает chatsListProvider глобально; здесь только прочтение.
        unawaited(() async {
          try {
            await ref.read(chatsRepositoryProvider).markRead(widget.chatID);
            if (!mounted) return;
            _markReadLocally(widget.chatID);
          } catch (_) {}
        }());
      }
      return;
    }
    if (type == 'chat_message_updated') {
      if (chatID != widget.chatID) return;
      final messageRaw = payload['message'];
      if (messageRaw is! Map) return;
      final item =
          ChatMessageItem.fromJson(Map<String, dynamic>.from(messageRaw));
      _upsertMessage(item);
      return;
    }
    if (type == 'chat_message_deleted') {
      if (chatID != widget.chatID) return;
      final messageID = payload['message_id']?.toString() ?? '';
      if (messageID.isEmpty) return;
      _removeMessageLocally(messageID);
      return;
    }
    if (type == 'chat_delivered') {
      if (chatID != widget.chatID) return;
      final meID = _selfId;
      final delivererID = payload['deliverer_user_id']?.toString();
      if (meID == null || delivererID == null || delivererID == meID) return;
      final at = payload['delivered_at']?.toString() ??
          DateTime.now().toUtc().toIso8601String();
      _markOwnMessagesDelivered(
        meID,
        at,
        _parseMessageIDs(payload['message_ids']),
      );
      return;
    }
    if (type == 'chat_read') {
      if (chatID != widget.chatID) return;
      final meID = _selfId;
      final readerID = payload['reader_user_id']?.toString();
      if (meID == null || readerID == null || readerID == meID) return;
      final at = payload['read_at']?.toString() ??
          DateTime.now().toUtc().toIso8601String();
      _markOwnMessagesRead(
        meID,
        at,
        _parseMessageIDs(payload['message_ids']),
      );
      return;
    }
  }

  Set<String> _parseMessageIDs(dynamic raw) {
    if (raw is! List) return const <String>{};
    return raw
        .map((e) => e?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  String? _preferStatusTs(String? incoming, String? existing) {
    if (existing != null && existing.isNotEmpty) return existing;
    if (incoming != null && incoming.isNotEmpty) return incoming;
    return null;
  }

  bool _messageMatchesStatusEvent(
    ChatMessageItem message,
    Set<String> messageIDs,
    String eventAt,
  ) {
    if (messageIDs.isNotEmpty) return messageIDs.contains(message.id);
    // Fallback без message_ids: не трогаем сообщения новее события.
    final at = DateTime.tryParse(eventAt)?.toUtc();
    final created = DateTime.tryParse(message.createdAt)?.toUtc();
    if (at == null || created == null) return true;
    return !created.isAfter(at);
  }

  void _markOwnMessagesDelivered(
    String meID,
    String deliveredAt,
    Set<String> messageIDs,
  ) {
    if (!mounted) return;
    if (messageIDs.isNotEmpty) {
      _pendingDeliveredIDs.addAll(messageIDs);
      for (final id in messageIDs) {
        _pendingDeliveredAtByID[id] = deliveredAt;
      }
    }
    var changed = false;
    final updated = _messages.map((m) {
      if (m.senderUserID != meID) return m;
      if (!_messageMatchesStatusEvent(m, messageIDs, deliveredAt)) return m;
      if (m.deliveredAt != null && m.deliveredAt!.isNotEmpty) return m;
      changed = true;
      return m.copyWith(deliveredAt: deliveredAt);
    }).toList(growable: false);
    if (!changed) return;
    setState(() => _messages = updated);
  }

  void _markOwnMessagesRead(
    String meID,
    String readAt,
    Set<String> messageIDs,
  ) {
    if (!mounted) return;
    if (messageIDs.isNotEmpty) {
      _pendingReadIDs.addAll(messageIDs);
      _pendingDeliveredIDs.addAll(messageIDs);
      for (final id in messageIDs) {
        _pendingReadAtByID[id] = readAt;
        _pendingDeliveredAtByID.putIfAbsent(id, () => readAt);
      }
    }
    var changed = false;
    final updated = _messages.map((m) {
      if (m.senderUserID != meID) return m;
      if (!_messageMatchesStatusEvent(m, messageIDs, readAt)) return m;
      final needDelivered = m.deliveredAt == null || m.deliveredAt!.isEmpty;
      final needRead = m.readAt == null || m.readAt!.isEmpty;
      if (!needDelivered && !needRead) return m;
      changed = true;
      return m.copyWith(
        deliveredAt: needDelivered ? readAt : m.deliveredAt,
        readAt: needRead ? readAt : m.readAt,
      );
    }).toList(growable: false);
    if (!changed) return;
    setState(() => _messages = updated);
  }

  ChatMessageItem _applyPendingStatus(ChatMessageItem item) {
    var deliveredAt = item.deliveredAt;
    var readAt = item.readAt;
    final pendingDelivered = _pendingDeliveredAtByID[item.id];
    final pendingRead = _pendingReadAtByID[item.id];
    if (pendingDelivered != null) {
      deliveredAt = _preferStatusTs(deliveredAt, pendingDelivered);
    }
    if (pendingRead != null) {
      readAt = _preferStatusTs(readAt, pendingRead);
      deliveredAt = _preferStatusTs(deliveredAt, pendingRead);
    }
    if (deliveredAt == item.deliveredAt && readAt == item.readAt) return item;
    return item.copyWith(deliveredAt: deliveredAt, readAt: readAt);
  }

  void _upsertMessage(ChatMessageItem item) {
    if (!mounted) return;

    final withPending = _applyPendingStatus(item);
    final existingIndex = _messages.indexWhere((m) => m.id == withPending.id);
    if (existingIndex >= 0) {
      final existing = _messages[existingIndex];
      // WS-эхо нового сообщения приходит без delivered/read — не затираем статусы.
      final merged = withPending.copyWith(
        body: withPending.body,
        editedAt: withPending.editedAt ?? existing.editedAt,
        hasImage: withPending.hasImage,
        imageCount: withPending.imageCount > 0
            ? withPending.imageCount
            : existing.imageCount,
        replyToMessageID:
            withPending.replyToMessageID ?? existing.replyToMessageID,
        replyToBody: withPending.replyToBody ?? existing.replyToBody,
        replyToHasImage: withPending.replyToHasImage,
        replyToSenderID:
            withPending.replyToSenderID ?? existing.replyToSenderID,
        deliveredAt:
            _preferStatusTs(withPending.deliveredAt, existing.deliveredAt),
        readAt: _preferStatusTs(withPending.readAt, existing.readAt),
      );
      final updated = List<ChatMessageItem>.of(_messages);
      updated[existingIndex] = merged;
      setState(() {
        _messages = updated;
        _messageIDs.add(withPending.id);
        // Текст мог измениться — сбросить кэш перевода.
        if (existing.body != merged.body) {
          _translations.remove(merged.id);
        }
      });
      if (_autoTranslate) {
        unawaited(_ensureTranslations(onlyMessageID: merged.id));
      }
      return;
    }

    setState(() {
      _messages = [..._messages, withPending];
      _messageIDs.add(withPending.id);
    });
    if (_autoTranslate) {
      unawaited(_ensureTranslations(onlyMessageID: withPending.id));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  bool _areMessagesEqual(List<ChatMessageItem> a, List<ChatMessageItem> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final left = a[i];
      final right = b[i];
      if (left.id != right.id ||
          left.senderUserID != right.senderUserID ||
          left.body != right.body ||
          left.createdAt != right.createdAt ||
          left.deliveredAt != right.deliveredAt ||
          left.readAt != right.readAt ||
          left.editedAt != right.editedAt ||
          left.hasImage != right.hasImage ||
          left.imageCount != right.imageCount ||
          left.replyToMessageID != right.replyToMessageID) {
        return false;
      }
    }
    return true;
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    const target = 0.0;
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  GlobalKey _keyForMessage(String messageID) {
    return _messageKeys.putIfAbsent(messageID, GlobalKey.new);
  }

  Future<void> _jumpToMessage(String messageID) async {
    final targetID = messageID.trim();
    if (targetID.isEmpty || _jumpingToMessage) return;
    _jumpingToMessage = true;
    try {
      var found = _messages.any((m) => m.id == targetID);
      var guard = 0;
      while (!found && mounted && guard < 50) {
        guard++;
        if (_loadingOlder) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          found = _messages.any((m) => m.id == targetID);
          continue;
        }
        if (!_hasMoreOlder) break;
        final beforeCount = _messages.length;
        await _loadOlderMessages();
        if (!mounted) return;
        found = _messages.any((m) => m.id == targetID);
        if (!found && _messages.length == beforeCount) {
          await Future<void>.delayed(const Duration(milliseconds: 80));
          if (_messages.length == beforeCount && !_loadingOlder) break;
        }
      }
      if (!mounted) return;
      if (!found) {
        setState(() => _composerAlert = context.l10n.chatReplySourceMissing);
        return;
      }

      setState(() {
        _highlightedMessageID = targetID;
        _composerAlert = null;
      });

      // С reverse-списком сначала прыгаем ближе по оценке, затем ensureVisible.
      if (_scrollController.hasClients) {
        final timeline = _buildTimelineEntries();
        final ti = timeline.indexWhere((e) => e.message?.id == targetID);
        if (ti >= 0) {
          var itemsFromEnd = 0;
          for (var i = timeline.length - 1; i > ti; i--) {
            itemsFromEnd++;
          }
          final estimated = (itemsFromEnd * 96.0)
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(estimated);
        }
      }

      for (var attempt = 0; attempt < 12; attempt++) {
        await Future<void>.delayed(Duration.zero);
        if (!mounted) return;
        await WidgetsBinding.instance.endOfFrame;
        final ctx = _keyForMessage(targetID).currentContext;
        if (ctx != null && ctx.mounted) {
          await Scrollable.ensureVisible(
            ctx,
            duration: attempt == 0
                ? Duration.zero
                : const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: 0.28,
          );
          break;
        }
        if (_scrollController.hasClients) {
          final next = (_scrollController.offset + 220)
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          _scrollController.jumpTo(next);
        }
      }

      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      if (_highlightedMessageID == targetID) {
        setState(() => _highlightedMessageID = null);
      }
    } finally {
      _jumpingToMessage = false;
    }
  }

  void _scheduleScrollToBottom({int retriesLeft = 12}) {
    if (!mounted || retriesLeft <= 0) {
      if (mounted) setState(() => _initialScrollDone = true);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients || !mounted) return;
      _scrollController.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients || !mounted) return;
        final pos = _scrollController.position;
        const threshold = 24.0;
        if (pos.pixels > threshold) {
          _scheduleScrollToBottom(retriesLeft: retriesLeft - 1);
        } else {
          setState(() {
            _initialScrollDone = true;
            _showScrollToBottomButton = pos.pixels > _scrollToBottomThreshold;
          });
        }
      });
    });
  }

  String _formatBubbleDateTime(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return '';
    final local = parsed.toLocal();
    final dd = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    final yyyy = local.year.toString();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$dd.$mo.$yyyy $hh:$mm';
  }

  String _formatDateGroupTitle(DateTime localDate) {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    final yesterdayKey = todayKey.subtract(const Duration(days: 1));
    final dateKey = DateTime(localDate.year, localDate.month, localDate.day);
    if (dateKey == todayKey) return context.l10n.chatToday;
    if (dateKey == yesterdayKey) return context.l10n.chatYesterday;
    final dd = localDate.day.toString().padLeft(2, '0');
    final mo = localDate.month.toString().padLeft(2, '0');
    final yyyy = localDate.year.toString();
    return '$dd.$mo.$yyyy';
  }

  String _peerTitle(ChatUserItem user) {
    final value = user.displayName?.trim();
    if (user.isSupport || value == 'Поддержка') {
      return context.l10n.supportTitle;
    }
    if (value == null || value.isEmpty) return context.l10n.commonUser;
    return value;
  }

  String _chatTitle(ChatPreviewItem? item, String fallback) {
    if (item?.isGroup == true) {
      final title = item?.title?.trim();
      if (title != null && title.isNotEmpty) {
        return localizeChatTitle(title, context.l10n);
      }
      return context.l10n.chatsGroupChat;
    }
    final user = item?.user;
    return user == null ? fallback : _peerTitle(user);
  }

  /// Имя отправителя для группового чата (внутри пузыря, как в Telegram).
  String? _groupSenderName({
    required ChatPreviewItem? chat,
    required bool mine,
    required String senderUserID,
  }) {
    if (chat?.isGroup != true || mine) return null;
    final senderUser = _chatMember(chat, senderUserID);
    return senderUser == null
        ? context.l10n.commonUser
        : _peerTitle(senderUser);
  }

  /// Аватар слева для чужих сообщений в групповом чате (логин — внутри пузыря).
  Widget _wrapGroupSender({
    required ChatPreviewItem? chat,
    required bool mine,
    required String senderUserID,
    required Widget child,
  }) {
    final show = chat?.isGroup == true && !mine;
    if (!show) return child;
    final senderUser = _chatMember(chat, senderUserID);
    final senderName =
        senderUser == null ? context.l10n.commonUser : _peerTitle(senderUser);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppMagnifySurface(
            fillColor: Colors.transparent,
            child: GestureDetector(
              onTap: senderUser == null
                  ? null
                  : () => unawaited(_showUserInfoDialog(senderUser)),
              child: _buildPeerAvatar(
                user: senderUser,
                fallbackTitle: senderName,
                radius: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(child: child),
      ],
    );
  }

  ChatUserItem? _chatMember(ChatPreviewItem? item, String userId) {
    if (item == null || userId.isEmpty) return null;
    for (final member in item.members) {
      if (member.id == userId) return member;
    }
    return null;
  }

  Widget _buildPeerAvatar({
    required ChatUserItem? user,
    required String fallbackTitle,
    double radius = 18,
    bool? isOnline,
  }) {
    Widget avatar;
    if (user != null &&
        (user.isSupport || user.displayName?.trim() == 'Поддержка')) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.accentSoft,
        child: Icon(
          Icons.support_agent_rounded,
          color: AppColors.accentStart,
          size: radius * 1.15,
        ),
      );
    } else if (user != null &&
        user.avatarKind == 'file' &&
        user.avatarValue != null &&
        user.avatarValue!.trim().isNotEmpty) {
      final memoryImage = AvatarMemoryCache.fromAvatarValue(user.avatarValue);
      if (memoryImage != null) {
        avatar = CircleAvatar(
          radius: radius,
          backgroundImage: memoryImage,
        );
      } else {
        avatar = _buildLetterAvatar(
            raw: user.displayName?.trim() ?? fallbackTitle.trim(),
            radius: radius);
      }
    } else if (user != null && user.avatarKind == 'preset') {
      final iconIndex = int.tryParse(user.avatarValue ?? '');
      if (iconIndex != null) {
        final idx = iconIndex % _chatAvatarIcons.length;
        avatar = CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.accentSoft,
          child: Icon(
            _chatAvatarIcons[idx],
            color: AppColors.accentStart,
            size: radius,
          ),
        );
      } else {
        avatar = _buildLetterAvatar(
            raw: user.displayName?.trim() ?? fallbackTitle.trim(),
            radius: radius);
      }
    } else {
      final raw = user?.displayName?.trim() ?? fallbackTitle.trim();
      avatar = _buildLetterAvatar(raw: raw, radius: radius);
    }
    avatar = FramedAvatar(
      size: radius * 2,
      borderWidth: radius < 18 ? 2.2 : 2.8,
      frameCode: user?.frameCode,
      frameColor: user?.frameColor,
      child: avatar,
    );
    if (isOnline == true) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: radius * 0.4,
              height: radius * 0.4,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surfaceCard, width: 1),
              ),
            ),
          ),
        ],
      );
    }
    return avatar;
  }

  Widget _buildGroupAvatarStack(ChatPreviewItem? chat, {double radius = 18}) {
    final members =
        chat?.members.take(3).toList(growable: false) ?? const <ChatUserItem>[];
    final size = radius * 2;
    return SizedBox(
      width: size + 18,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.accentSoft,
            child: Icon(
              Icons.grid_3x3_rounded,
              color: AppColors.accentStart,
              size: radius * 1.15,
            ),
          ),
          for (var i = 0; i < members.length; i++)
            Positioned(
              left: radius * 0.9 + i * (radius * 0.48),
              bottom: i.isEven ? -1 : radius * 0.28,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surfaceCard, width: 1),
                ),
                child: _buildPeerAvatar(
                  user: members[i],
                  fallbackTitle: members[i].displayName ?? '?',
                  radius: radius * 0.38,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLetterAvatar({required String raw, required double radius}) {
    final letter = raw.isEmpty ? '?' : raw.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.accentSoft,
      child: Text(
        letter,
        style: TextStyle(
          color: AppColors.accentStart,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }

  Future<void> _showUserInfoDialog(ChatUserItem user,
      {PresenceEntry? presence}) async {
    if (_isBtRoom) {
      final deviceId = btChatDeviceId(widget.chatID);
      if (deviceId != null) {
        final hub = ref.read(btHubProvider);
        final live = hub.ready ? hub.chat.entry(deviceId) : null;
        final name = (live?.name.trim().isNotEmpty == true)
            ? live!.name
            : _peerTitle(user);
        await openBtPeerProfile(
          context: context,
          ref: ref,
          entry: BtChatEntry(
            deviceId: deviceId,
            name: name,
            avatarKind: live?.avatarKind ?? user.avatarKind,
            avatarValue: live?.avatarValue ?? user.avatarValue,
            frameCode: live?.frameCode ?? user.frameCode,
            frameColor: live?.frameColor ?? user.frameColor,
            nearby: live?.nearby ?? user.isOnline ?? false,
            linked: live?.linked ?? false,
            unread: live?.unread ?? 0,
            last: live?.last,
          ),
          showMessage: false,
          messageFrom: widget.fromGames ? 'games' : 'chats',
          messageReturnPath: widget.fromGames ? widget.gameReturnPath : null,
        );
        return;
      }
    }
    if (presence?.online == false &&
        !user.isSupport &&
        !isSupportDisplayName(user.displayName)) {
      final hub = ref.read(btHubProvider);
      await openOfflinePeerPhotos(
        context: context,
        ref: ref,
        name: _peerTitle(user),
        avatarKind: user.avatarKind,
        avatarValue: user.avatarValue,
        accountId: user.id,
        deviceId: hub.ready ? hub.chat.deviceIdForAccount(user.id) : null,
      );
      return;
    }
    // В личке кнопка «написать» не нужна. В групповом — открыть личные сообщения.
    var isGroup = false;
    final chats =
        ref.read(chatsListProvider).valueOrNull ?? const <ChatPreviewItem>[];
    for (final c in chats) {
      if (c.chatID == widget.chatID) {
        isGroup = c.isGroup;
        break;
      }
    }
    await showUserProfileDialog(
      context: context,
      ref: ref,
      userId: user.id,
      displayName: _peerTitle(user),
      isSupport: user.isSupport || isSupportDisplayName(user.displayName),
      avatarKind: user.avatarKind,
      avatarValue: user.avatarValue,
      frameCode: user.frameCode,
      frameColor: user.frameColor,
      age: user.age,
      gender: user.gender,
      about: user.about,
      messageFrom: widget.fromGames ? 'games' : 'chats',
      messageReturnPath: widget.fromGames ? widget.gameReturnPath : null,
      showMessageButton: isGroup,
    );
  }

  List<_ChatTimelineEntry> _buildTimelineEntries() {
    final entries = <_ChatTimelineEntry>[];
    DateTime? previousDate;
    for (final message in _messages) {
      final parsed = DateTime.tryParse(message.createdAt)?.toLocal();
      if (parsed != null) {
        final currentDate = DateTime(parsed.year, parsed.month, parsed.day);
        if (previousDate == null || currentDate != previousDate) {
          entries.add(_ChatTimelineEntry.header(_formatDateGroupTitle(parsed)));
          previousDate = currentDate;
        }
      }
      entries.add(_ChatTimelineEntry.message(message));
    }
    return entries;
  }

  /// Сумма бейджей нижнего меню, пока открыт этот чат:
  /// другие диалоги + игры (инвайты/ход) + друзья + главная.
  int _shellNotificationCount() {
    final chats =
        ref.watch(chatsListProvider).valueOrNull ?? const <ChatPreviewItem>[];
    final localRead = ref.watch(locallyReadChatIdsProvider);
    var otherChats = 0;
    for (final item in chats) {
      if (item.chatID == widget.chatID) continue;
      if (localRead.contains(item.chatID)) continue;
      otherChats += item.unreadCount;
    }
    final incomingFriends = ref.watch(friendsIncomingCountProvider);
    final gamesMyTurn = ref.watch(gamesMyTurnCountProvider);
    final gameInvites = ref.watch(gameInvitesCountProvider);
    final dailyReward =
        ref.watch(dailyRewardAvailableProvider).valueOrNull == true ? 1 : 0;
    final achievements =
        ref.watch(achievementsUnclaimedCountProvider).valueOrNull ?? 0;
    final tasks = ref.watch(tasksUnclaimedCountProvider).valueOrNull ?? 0;
    final collectionIncome =
        ref.watch(collectionIncomeAvailableProvider) ? 1 : 0;
    final gifted = ref.watch(unreadGiftedCollectionsCountProvider);
    return otherChats +
        incomingFriends +
        gamesMyTurn +
        gameInvites +
        dailyReward +
        achievements +
        tasks +
        collectionIncome +
        gifted;
  }

  Widget _btRoomNotice() {
    final device = btChatDeviceId(widget.chatID);
    final hub = ref.watch(btHubProvider);
    final l10n = context.l10n;
    if (hub.phase != BtHubPhase.on) {
      return Container(
        key: const ValueKey('bt-room-radio'),
        width: double.infinity,
        color: AppColors.danger.withValues(alpha: 0.16),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 6,
        ),
        child: Text(
          l10n.btRadioOffRoom,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.danger,
          ),
        ),
      );
    }
    final linked = device != null && hub.ready && hub.mesh.isConnected(device);
    if (linked) return const SizedBox.shrink();
    final inRange = device != null && hub.ready && hub.mesh.isInRange(device);
    if (inRange) return const SizedBox.shrink(key: ValueKey('bt-room-nearby'));
    return Container(
      key: const ValueKey('bt-room-away'),
      width: double.infinity,
      color: AppColors.accentSoft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      child: Text(
        l10n.btRoomAway,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildChatToolbar({
    required ChatUserItem? peerUser,
    required ChatPreviewItem? chat,
    required String title,
    PresenceEntry? presence,
  }) {
    final infoUser = peerUser;
    final isGroup = chat?.isGroup == true;
    final String? statusText;
    if (_isBtRoom && !isGroup) {
      final device = btChatDeviceId(widget.chatID);
      final hub = ref.watch(btHubProvider);
      // «Bluetooth не включён» уже написано красной плашкой над полем ввода.
      if (hub.phase != BtHubPhase.on) {
        statusText = null;
      } else {
        statusText = device != null && hub.ready
            ? btPeerPresenceLabel(hub.chat.entry(device), context.l10n)
            : context.l10n.btAway;
      }
    } else if (isGroup || presence == null) {
      statusText = null;
    } else {
      statusText = presence.online
          ? context.l10n.commonOnlineCap
          : formatLastSeen(presence.lastSeenAt);
    }
    final notifyCount = _shellNotificationCount();
    final notifyLabel = notifyCount > 99 ? '99+' : '$notifyCount';
    final inToolbar = _gamepadZone == ChatRoomGamepadZone.toolbar;
    return ChatRoomGamepadLaneHint(
      action: GamepadAction.actionY,
      leading: false,
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: GamepadNavGroup(
          name: _isBtRoom ? 'bt-chat-toolbar' : 'chat-toolbar',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.inSplitView &&
                  !widget.fromFriends &&
                  !widget.fromGames)
                const SizedBox(width: 8)
              else
                GamepadFocusBlock(
                  focusable: inToolbar,
                  radius: 20,
                  onActivate: _leavingToChats ? null : _goBackToChats,
                  child: Tooltip(
                    message: widget.fromGames
                        ? context.l10n.chatBackToGame
                        : context.l10n.chatBackToChats,
                    child: AppMagnifySurface(
                      fillColor: Colors.transparent,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key:
                              _isBtRoom ? const ValueKey('bt-room-back') : null,
                          onTap: _leavingToChats ? null : _goBackToChats,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              8,
                              10,
                              notifyCount > 0 ? 6 : 8,
                              10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back_rounded,
                                  color: _leavingToChats
                                      ? AppColors.textSecondary
                                          .withValues(alpha: 0.4)
                                      : null,
                                ),
                                if (notifyCount > 0) ...[
                                  const SizedBox(width: 2),
                                  Text(
                                    '($notifyLabel)',
                                    key: _isBtRoom
                                        ? const ValueKey('bt-room-back-badge')
                                        : null,
                                    style: TextStyle(
                                      color: _leavingToChats
                                          ? AppColors.accentStart
                                              .withValues(alpha: 0.4)
                                          : AppColors.accentStart,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              GamepadFocusBlock(
                focusable: inToolbar,
                radius: 20,
                shape: GamepadHighlightShape.circle,
                onActivate: isGroup
                    ? () => unawaited(_showGroupParticipantsSheet(chat))
                    : (infoUser == null
                        ? null
                        : () {
                            final user = infoUser;
                            unawaited(
                              _showUserInfoDialog(user, presence: presence),
                            );
                          }),
                child: isGroup
                    ? Tooltip(
                        message: context.l10n.userInfoTitle,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: AppMagnifySurface(
                            fillColor: Colors.transparent,
                            child: GestureDetector(
                              onTap: () => unawaited(
                                _showGroupParticipantsSheet(chat),
                              ),
                              behavior: HitTestBehavior.opaque,
                              child: _buildGroupAvatarStack(chat, radius: 18),
                            ),
                          ),
                        ),
                      )
                    : Tooltip(
                        message: context.l10n.userInfoTitle,
                        child: MouseRegion(
                          cursor: infoUser == null
                              ? SystemMouseCursors.basic
                              : SystemMouseCursors.click,
                          child: AppMagnifySurface(
                            fillColor: Colors.transparent,
                            child: GestureDetector(
                              key: _isBtRoom
                                  ? const ValueKey('bt-room-avatar')
                                  : null,
                              onTap: infoUser == null
                                  ? null
                                  : () {
                                      final user = infoUser;
                                      unawaited(
                                        _showUserInfoDialog(
                                          user,
                                          presence: presence,
                                        ),
                                      );
                                    },
                              behavior: HitTestBehavior.opaque,
                              child: _buildPeerAvatar(
                                user: peerUser,
                                fallbackTitle: title,
                                radius: 18,
                                isOnline: presence?.online,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: isGroup
                    ? MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AppMagnifySurface(
                          fillColor: Colors.transparent,
                          child: GestureDetector(
                            onTap: () => unawaited(
                              _showGroupParticipantsSheet(chat),
                            ),
                            behavior: HitTestBehavior.opaque,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                Text(
                                  context.l10n.chatsMembersShort(
                                    chat?.members.length ?? 0,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : AppMagnifySurface(
                        fillColor: Colors.transparent,
                        child: GestureDetector(
                          onTap: infoUser == null
                              ? null
                              : () {
                                  final user = infoUser;
                                  unawaited(
                                    _showUserInfoDialog(
                                      user,
                                      presence: presence,
                                    ),
                                  );
                                },
                          behavior: HitTestBehavior.opaque,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              if (statusText != null && statusText.isNotEmpty)
                                Text(
                                  statusText,
                                  key: _isBtRoom
                                      ? const ValueKey('bt-room-status')
                                      : null,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
              ),
              if (!widget.hidePeerActions)
                GamepadFocusBlock(
                  focusable: inToolbar,
                  radius: 20,
                  shape: GamepadHighlightShape.circle,
                  onActivate: _roomActionInFlight
                      ? null
                      : () => unawaited(
                            _showRoomActionsMenu(
                              chat: chat,
                              peerUser: peerUser,
                            ),
                          ),
                  child: AppIconButton(
                    key: _isBtRoom ? const ValueKey('bt-room-menu') : null,
                    tooltip: context.l10n.chatActions,
                    onPressed: _roomActionInFlight
                        ? null
                        : () => unawaited(
                              _showRoomActionsMenu(
                                chat: chat,
                                peerUser: peerUser,
                              ),
                            ),
                    icon: const Icon(Icons.more_vert_rounded),
                  ),
                ),
              if (_shouldShowAutoTranslate(peerUser))
                GamepadFocusBlock(
                  focusable: inToolbar,
                  radius: 20,
                  shape: GamepadHighlightShape.circle,
                  onActivate: () =>
                      unawaited(_setAutoTranslate(!_autoTranslate)),
                  child: Tooltip(
                    message: context.l10n.chatAutoTranslate,
                    child: AppIconButton(
                      onPressed: () =>
                          unawaited(_setAutoTranslate(!_autoTranslate)),
                      icon: Icon(
                        Icons.translate_rounded,
                        color: _autoTranslate
                            ? AppColors.accentStart
                            : AppColors.textPrimary,
                        shadows: _autoTranslate
                            ? const [
                                Shadow(
                                  color: Color(0x996366F1),
                                  blurRadius: 10,
                                ),
                                Shadow(
                                  color: Color(0x668B5CF6),
                                  blurRadius: 16,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _shouldShowAutoTranslate(ChatUserItem? peerUser) {
    if (_isBtRoom) return false;
    final peerLang = (peerUser?.preferredLanguage ?? _peerLanguageHint ?? '')
        .trim()
        .toLowerCase();
    if (peerLang.isEmpty) return false;
    final myLang = effectiveAppLocale(ref.read(appLocaleProvider)).languageCode;
    return peerLang != myLang;
  }

  Future<void> _showGroupMembersFriendSheet(ChatPreviewItem? chat) async {
    await _showGroupParticipantsSheet(chat);
  }

  /// Список участников группового чата → карточка профиля.
  Future<void> _showGroupParticipantsSheet(ChatPreviewItem? chat) async {
    if (chat == null || !chat.isGroup) return;
    final members =
        chat.members.where((m) => m.id.isNotEmpty).toList(growable: false);
    if (members.isEmpty) return;
    final meId = _selfId;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GradientCard(
              animate: false,
              opaque: true,
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (chat.title ?? '').trim().isNotEmpty
                        ? localizeChatTitle(chat.title, context.l10n)
                        : context.l10n.navChats,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.chatsMembersCount(members.length),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final title = _peerTitle(member);
                        final isMe = member.id == meId;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: AppMagnifySurface(
                            fillColor: AppColors.surfaceCard,
                            child: Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: _buildPeerAvatar(
                                  user: member,
                                  fallbackTitle: title,
                                  radius: 20,
                                ),
                                title: Text(
                                  isMe
                                      ? '$title ${context.l10n.chatsYouSuffix}'
                                      : title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: isMe
                                    ? null
                                    : Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.textSecondary,
                                      ),
                                onTap: isMe
                                    ? null
                                    : () {
                                        Navigator.of(sheetContext).pop();
                                        unawaited(_showUserInfoDialog(member));
                                      },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<Map<String, dynamic>>>(
      realtimeEventsProvider,
      (_, next) {
        if (_isBtRoom) return;
        final event = next.valueOrNull;
        if (event == null) return;
        _handleRealtimeEvent(event);
      },
    );

    // Вернулись на вкладку с открытым диалогом — дочитываем накопившееся.
    ref.listen<String>(currentRoutePathProvider, (prev, next) {
      if (_leavingToChats) return;
      if (_isBtRoom) _syncBtThreadWithShell();
      final roomPath = '/chats/${widget.chatID}';
      if (next != roomPath || prev == roomPath) return;
      unawaited(() async {
        try {
          await ref.read(chatsRepositoryProvider).markRead(widget.chatID);
        } catch (_) {}
      }());
    });

    // Дружба изменилась — пересчитать «только смайлики».
    ref.listen(friendsSnapshotProvider, (prev, next) {
      if (prev?.valueOrNull == next.valueOrNull) return;
      unawaited(_loadCapabilities());
    });

    final meID = chatSelfId(
      actingAsUserId: widget.actingAsUserId,
      authUserId: ref.watch(authStateProvider).valueOrNull?.id,
    );
    // Нужен watch: пункты меню «заявка» / «убрать из друзей» зависят от снимка.
    ref.watch(friendsSnapshotProvider);
    ref.watch(appLocaleProvider);
    final media = MediaQuery.of(context);
    final narrowLandscape =
        isNarrow(context) && media.size.width > media.size.height;
    final routeTitle = (widget.peerName ?? '').trim();
    final chats =
        ref.watch(chatsListProvider).valueOrNull ?? const <ChatPreviewItem>[];
    final presence = ref.watch(presenceMapProvider).valueOrNull ?? const {};
    ChatPreviewItem? currentChat;
    ChatUserItem? listPeer;
    for (final item in chats) {
      if (item.chatID == widget.chatID) {
        currentChat = item;
        listPeer = item.user;
        break;
      }
    }
    final fetched = _fetchedChat?.chatID == widget.chatID ? _fetchedChat : null;
    currentChat ??= fetched;
    listPeer ??= fetched?.user;
    final peerUser = chatRoomPeerUser(
      actingAsUserId: widget.actingAsUserId,
      listPeer: listPeer,
      overridePeer: widget.peerUser,
    );
    if ((widget.actingAsUserId ?? '').trim().isNotEmpty) {
      currentChat = null;
    }
    final peerLang = (peerUser?.preferredLanguage ?? '').trim();
    if (peerLang.isNotEmpty && peerLang != _peerLanguageHint) {
      _peerLanguageHint = peerLang;
      // Язык собеседника приходит уже после открытия чата — только сейчас
      // видно, нужен ли перевод по умолчанию.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _applyAutoTranslateDefault(),
      );
    }
    final title = _chatTitle(currentChat, routeTitle);
    final peerPresence = currentChat?.isGroup == true || peerUser == null
        ? null
        : (_isBtRoom
            ? (peerUser.isOnline == true
                ? PresenceEntry(online: true, lastSeenAt: null)
                : null)
            : presence[peerUser.id]);

    if (narrowLandscape && widget.onLeave == null) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(mobileToolbarLeadingProvider.notifier).state = ToolbarChrome(
          routeKey: toolbarRouteChatRoom,
          child: _buildChatToolbar(
            peerUser: peerUser,
            chat: currentChat,
            title: title,
            presence: peerPresence,
          ),
        );
      });
    }

    Widget messagesWidget;
    if (_loading) {
      messagesWidget =
          const Center(child: CircularProgressIndicator(strokeWidth: 2));
    } else if (_error != null) {
      messagesWidget = Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red.shade700),
          ),
        ),
      );
    } else {
      final timeline = _buildTimelineEntries();
      final listView = _messages.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              children: [
                const SizedBox(height: 120),
                Center(
                  child: Text(
                    context.l10n.chatEmpty,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            )
          : ListView.builder(
              controller: _scrollController,
              reverse: true,
              addAutomaticKeepAlives: true,
              addRepaintBoundaries: true,
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              cacheExtent: 1200,
              itemCount:
                  timeline.length + ((_loadingOlder || _hasMoreOlder) ? 1 : 0),
              itemBuilder: (context, index) {
                final topLoaderVisible = _loadingOlder || _hasMoreOlder;
                final itemCount = timeline.length + (topLoaderVisible ? 1 : 0);
                if (topLoaderVisible && index == itemCount - 1) {
                  if (_loadingOlder) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 4, bottom: 8),
                      child: Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    );
                  }
                  return const SizedBox(height: 8);
                }

                final timelineIndex = timeline.length - 1 - index;
                final entry = timeline[timelineIndex];
                if (entry.headerLabel != null) {
                  return Padding(
                    key: ValueKey('bt-date-${entry.headerLabel}'),
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.hairline),
                        ),
                        child: Text(
                          entry.headerLabel!,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final message = entry.message!;
                final mine = message.senderUserID == meID;
                final isEmoji = isAnimatedEmojiMessage(message.body);
                final isGift = isGiftCollectionMessage(message.body);
                final isCoinsCredit = isCoinsCreditMessage(message.body);
                final inviteLink = parseInviteLobbyShareUrl(message.body);
                if (inviteLink != null) {
                  return _wrapSwipeReply(
                    message: message,
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14, top: 6),
                      child: _ChatInviteCardGate(
                        link: inviteLink,
                        messageId: message.id,
                        createdAtLabel:
                            _formatBubbleDateTime(message.createdAt),
                        deliveredAt: message.deliveredAt,
                        readAt: message.readAt,
                        mine: mine,
                        onExpired: () => _removeMessageLocally(message.id),
                      ),
                    ),
                  );
                }
                if (isGift) {
                  return _wrapSwipeReply(
                    message: message,
                    alignment: mine
                        ? Alignment.centerRight
                        : (currentChat?.isGroup == true
                            ? Alignment.centerLeft
                            : Alignment.center),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14, top: 6),
                      child: _wrapGroupSender(
                        chat: currentChat,
                        mine: mine,
                        senderUserID: message.senderUserID,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_groupSenderName(
                                  chat: currentChat,
                                  mine: mine,
                                  senderUserID: message.senderUserID,
                                ) !=
                                null) ...[
                              Text(
                                _groupSenderName(
                                  chat: currentChat,
                                  mine: mine,
                                  senderUserID: message.senderUserID,
                                )!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF7C3AED),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            _ChatGiftCard(body: message.body),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatBubbleDateTime(message.createdAt),
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                                if (mine) ...[
                                  const SizedBox(width: 4),
                                  MessageStatusTicks(
                                    deliveredAt: message.deliveredAt,
                                    readAt: message.readAt,
                                    size: 14,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                if (isCoinsCredit) {
                  return _wrapSwipeReply(
                    message: message,
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14, top: 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ChatCoinsCreditCard(
                            messageId: message.id,
                            body: message.body,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _formatBubbleDateTime(message.createdAt),
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (isEmoji) {
                  return _wrapSwipeReply(
                    message: message,
                    alignment: mine
                        ? Alignment.centerRight
                        : (currentChat?.isGroup == true
                            ? Alignment.centerLeft
                            : Alignment.center),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12, top: 4),
                      child: _wrapGroupSender(
                        chat: currentChat,
                        mine: mine,
                        senderUserID: message.senderUserID,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_groupSenderName(
                                  chat: currentChat,
                                  mine: mine,
                                  senderUserID: message.senderUserID,
                                ) !=
                                null) ...[
                              Text(
                                _groupSenderName(
                                  chat: currentChat,
                                  mine: mine,
                                  senderUserID: message.senderUserID,
                                )!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF7C3AED),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            _ChatMessageBody(
                              body: message.body,
                              largeCentered: true,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatBubbleDateTime(message.createdAt),
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                                if (mine) ...[
                                  const SizedBox(width: 4),
                                  MessageStatusTicks(
                                    deliveredAt: message.deliveredAt,
                                    readAt: message.readAt,
                                    size: 14,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return _wrapSwipeReply(
                  message: message,
                  alignment:
                      mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: _wrapGroupSender(
                    chat: currentChat,
                    mine: mine,
                    senderUserID: message.senderUserID,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: mine
                              ? AppColors.accentSoft
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: mine
                                ? AppColors.accentStart.withValues(alpha: 0.35)
                                : AppColors.hairline,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_groupSenderName(
                                  chat: currentChat,
                                  mine: mine,
                                  senderUserID: message.senderUserID,
                                ) !=
                                null) ...[
                              Text(
                                _groupSenderName(
                                  chat: currentChat,
                                  mine: mine,
                                  senderUserID: message.senderUserID,
                                )!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF7C3AED),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],
                            if (message.replyToMessageID != null) ...[
                              Material(
                                key: ValueKey('bt-reply-quote-${message.id}'),
                                color: Colors.transparent,
                                child: AppMagnifySurface(
                                  fillColor: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => unawaited(
                                      _jumpToMessage(message.replyToMessageID!),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.only(bottom: 6),
                                      padding:
                                          const EdgeInsets.fromLTRB(8, 6, 8, 6),
                                      decoration: BoxDecoration(
                                        color: AppColors.hairline,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border(
                                          left: BorderSide(
                                            color: AppColors.accentStart,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        message.replyToHasImage
                                            ? (message.replyToBody
                                                        ?.trim()
                                                        .isNotEmpty ==
                                                    true
                                                ? context.l10n.photoWithText(
                                                    formatChatMessagePreview(
                                                      message.replyToBody!,
                                                    ),
                                                  )
                                                : context.l10n.photo)
                                            : (message.replyToBody
                                                        ?.trim()
                                                        .isNotEmpty ==
                                                    true
                                                ? formatChatMessagePreview(
                                                    message.replyToBody!)
                                                : context.l10n.chatMessageHint),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (message.hasImage) ...[
                              Builder(
                                builder: (context) {
                                  final count = message.imageCount > 0
                                      ? message.imageCount.clamp(1, 3)
                                      : 1;
                                  final side = count == 1
                                      ? 168.0
                                      : (count == 2 ? 128.0 : 88.0);
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (var i = 0; i < count; i++) ...[
                                        if (i > 0) const SizedBox(width: 4),
                                        ChatMessageImageThumb(
                                          key: ValueKey(
                                            'bt-photo-${message.id}-$i',
                                          ),
                                          messageID: message.id,
                                          imageIndex: i,
                                          width: side,
                                          height: side,
                                          borderRadius: 10,
                                        ),
                                      ],
                                    ],
                                  );
                                },
                              ),
                              if (message.body.trim().isNotEmpty)
                                const SizedBox(height: 6),
                            ],
                            if (message.body.trim().isNotEmpty)
                              _ChatMessageBody(
                                body: _displayBodyFor(message, mine: mine),
                              ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (message.editedAt != null &&
                                      message.editedAt!.isNotEmpty) ...[
                                    Text(
                                      context.l10n.messageEdited,
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 10,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    _formatBubbleDateTime(message.createdAt),
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                  if (mine) ...[
                                    const SizedBox(width: 4),
                                    MessageStatusTicks(
                                      deliveredAt: message.deliveredAt,
                                      readAt: message.readAt,
                                      size: 14,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
      // Без RefreshIndicator: у reverse-списка он цепляется за визуальный верх
      // и сбрасывает пагинацию при подгрузке старых сообщений.
      messagesWidget = listView;
    }

    final canSwipeBack =
        !(widget.inSplitView && !widget.fromFriends && !widget.fromGames) &&
            !_leavingToChats;

    return GamepadScope(
      onAction: _onGamepad,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _handleChatBack();
        },
        child: Scaffold(
          backgroundColor: Colors.transparent,
          // Если клавиатуру уже вычел AppShell, второй раз нельзя: композер
          // уезжает выше клавиатуры, а сообщения схлопываются в ноль.
          resizeToAvoidBottomInset: !KeyboardInsetScope.handledOf(context),
          body: SafeArea(
            child: SwipeBackScope(
              enabled: canSwipeBack,
              onBack: _handleChatBack,
              // Композер слева (смайлик) не должен перекрываться edge-зоной свайпа.
              bottomInset: 72,
              child: Column(
                children: [
                  if (!narrowLandscape)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                      child: _buildChatToolbar(
                        peerUser: peerUser,
                        chat: currentChat,
                        title: title,
                        presence: peerPresence,
                      ),
                    ),
                  Expanded(
                    child: Stack(
                      children: [
                        messagesWidget,
                        if (_showScrollToBottomButton && _messages.isNotEmpty)
                          Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: Tooltip(
                                message: context.l10n.chatScrollToEnd,
                                child: AppMagnifySurface(
                                  fillColor: AppColors.surfaceCard,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: _scrollToBottom,
                                      borderRadius: BorderRadius.circular(28),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          gradient: AppGradients.borderAt(0.22),
                                          borderRadius:
                                              BorderRadius.circular(28),
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(26),
                                          ),
                                          child: Icon(
                                            Icons
                                                .keyboard_double_arrow_down_rounded,
                                            color: AppColors.accentStart,
                                            size: 28,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_isBtRoom) _btRoomNotice(),
                  if (_composerAlert != null)
                    Padding(
                      key: const ValueKey('bt-composer-alert'),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                      child: Text(
                        _composerAlert!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  if (_pasteSuggestionVisible && _pasteInviteUrl != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(48, 0, 12, 6),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AppMagnifySurface(
                          fillColor: AppColors.surfaceCard,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _applyPasteSuggestion,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 8, 14, 8),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.borderCycle.first,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.hairline,
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.content_paste_rounded,
                                      size: 18,
                                      color: AppColors.accentStart,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      context.l10n.chatPaste,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_pendingImages.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < _pendingImages.length; i++)
                              SizedBox(
                                width: 64,
                                height: 64,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned.fill(
                                      child: Material(
                                        color: Colors.transparent,
                                        child: AppMagnifySurface(
                                          fillColor: Colors.transparent,
                                          child: InkWell(
                                            onTap: _pendingImages[i].image ==
                                                    null
                                                ? null
                                                : () => _previewPendingImage(
                                                      _pendingImages[i].image!,
                                                    ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: _pendingImages[i].image ==
                                                      null
                                                  ? ColoredBox(
                                                      color: const Color(
                                                          0xFFE9E4F8),
                                                      child: Center(
                                                        child: SizedBox(
                                                          width: 28,
                                                          height: 28,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 3,
                                                            color:
                                                                _composerIconPurple,
                                                            backgroundColor:
                                                                Colors.white
                                                                    .withValues(
                                                              alpha: 0.85,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    )
                                                  : Image.memory(
                                                      _pendingImages[i]
                                                          .image!
                                                          .bytes,
                                                      fit: BoxFit.cover,
                                                    ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: AppMagnifySurface(
                                        fillColor: AppColors.surfaceCard,
                                        child: Material(
                                          color: AppColors.surfaceCard,
                                          shape: const CircleBorder(),
                                          child: InkWell(
                                            customBorder: const CircleBorder(),
                                            onTap: () => _removePendingImage(i),
                                            child: const Padding(
                                              padding: EdgeInsets.all(2),
                                              child: Icon(
                                                Icons.close_rounded,
                                                size: 16,
                                                color: _composerIconPurple,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 0, 6, 6),
                    child: ChatRoomGamepadLaneHint(
                      action: GamepadAction.actionX,
                      child: GamepadNavGroup(
                        name: _isBtRoom ? 'bt-chat-composer' : 'chat-composer',
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            GamepadFocusBlock(
                              focusable:
                                  _gamepadZone == ChatRoomGamepadZone.composer,
                              radius: 20,
                              shape: GamepadHighlightShape.circle,
                              onActivate: (_sending ||
                                      _editingMessage != null ||
                                      _emojiOnly ||
                                      _pendingImages.length >=
                                          _maxPendingImages)
                                  ? null
                                  : _pickPhoto,
                              child: AppIconButton(
                                key: _isBtRoom
                                    ? const ValueKey('bt-room-photo')
                                    : null,
                                onPressed: (_sending ||
                                        _editingMessage != null ||
                                        _emojiOnly ||
                                        _pendingImages.length >=
                                            _maxPendingImages)
                                    ? null
                                    : _pickPhoto,
                                tooltip: context.l10n.photo,
                                padding: const EdgeInsets.all(10),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.surfaceCard,
                                  foregroundColor: _composerIconPurple,
                                ),
                                icon: Icon(
                                  Icons.image_outlined,
                                  color: (_sending ||
                                          _editingMessage != null ||
                                          _emojiOnly ||
                                          _pendingImages.length >=
                                              _maxPendingImages)
                                      ? _composerIconPurple.withValues(
                                          alpha: 0.35)
                                      : _composerIconPurple,
                                  size: 28,
                                ),
                              ),
                            ),
                            Expanded(
                              child: GamepadFieldBlock(
                                inputFocus: _composerFocusNode,
                                openOnFocus: false,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (_replyTo != null ||
                                          _editingMessage != null)
                                        Padding(
                                          key: ValueKey(
                                            _editingMessage != null
                                                ? 'bt-edit-banner-${_editingMessage!.id}'
                                                : 'bt-reply-banner-${_replyTo!.id}',
                                          ),
                                          padding: const EdgeInsets.fromLTRB(
                                              12, 8, 4, 0),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 3,
                                                height: 34,
                                                decoration: BoxDecoration(
                                                  color: _composerIconPurple,
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      _editingMessage != null
                                                          ? context
                                                              .l10n.chatEditing
                                                          : context.l10n
                                                              .chatReplyingTo(
                                                                  _replyAuthorLabel(
                                                                      _replyTo!)),
                                                      style: const TextStyle(
                                                        color:
                                                            _composerIconPurple,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    Text(
                                                      (_editingMessage ??
                                                              _replyTo)!
                                                          .previewText,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: AppColors
                                                            .textSecondary,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              AppIconButton(
                                                onPressed:
                                                    _cancelComposerContext,
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.close_rounded,
                                                  size: 18,
                                                  color: _composerIconPurple,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      TextField(
                                        key: _isBtRoom
                                            ? const ValueKey('bt-room-input')
                                            : null,
                                        controller: _textController,
                                        focusNode: _composerFocusNode,
                                        readOnly: gamepadConnected(),
                                        showCursor: true,
                                        contextMenuBuilder:
                                            (ctx, editableTextState) {
                                          return AdaptiveTextSelectionToolbar
                                              .editableText(
                                            editableTextState:
                                                editableTextState,
                                          );
                                        },
                                        minLines: 1,
                                        // В альбоме над клавиатурой остаётся полоска —
                                        // 4 строки съели бы её целиком.
                                        maxLines: narrowLandscape ? 1 : 4,
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 1.3,
                                          color: AppColors.textPrimary,
                                        ),
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        // Тема приложения рисует OutlineInputBorder —
                                        // явно гасим все границы и заливку.
                                        decoration: InputDecoration(
                                          hintText:
                                              context.l10n.chatMessageHint,
                                          hintStyle: TextStyle(
                                            fontSize: 16,
                                            color: AppColors.textSecondary
                                                .withValues(alpha: 0.85),
                                          ),
                                          filled: false,
                                          isDense: true,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          disabledBorder: InputBorder.none,
                                          errorBorder: InputBorder.none,
                                          focusedErrorBorder: InputBorder.none,
                                          contentPadding:
                                              const EdgeInsets.fromLTRB(
                                            16,
                                            14,
                                            16,
                                            14,
                                          ),
                                        ),
                                        textInputAction: TextInputAction.send,
                                        onTap: () {
                                          _scrollToBottom();
                                          if (gamepadConnected()) {
                                            GamepadKeyboardController.instance
                                                .show();
                                          }
                                        },
                                        // Не снимать фокус при тапе по «Отправить»
                                        // (снаружи поля). Иначе Flutter + WebKit
                                        // моргают клавиатурой.
                                        onTapOutside: (event) {
                                          final sendCtx =
                                              _sendButtonKey.currentContext;
                                          if (sendCtx != null) {
                                            final box =
                                                sendCtx.findRenderObject()
                                                    as RenderBox?;
                                            if (box != null && box.hasSize) {
                                              final local = box.globalToLocal(
                                                  event.position);
                                              if (box.paintBounds
                                                  .inflate(8)
                                                  .contains(local)) {
                                                return;
                                              }
                                            }
                                          }
                                          _composerFocusNode.unfocus();
                                        },
                                        // Перехват send с клавиатуры без unfocus.
                                        onEditingComplete: () {
                                          unawaited(_sendMessage());
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            GamepadFocusBlock(
                              focusable:
                                  _gamepadZone == ChatRoomGamepadZone.composer,
                              radius: 20,
                              shape: GamepadHighlightShape.circle,
                              onActivate: _sending
                                  ? null
                                  : () => unawaited(_openEmojiPicker()),
                              child: AppIconButton(
                                key: _isBtRoom
                                    ? const ValueKey('bt-room-emoji')
                                    : null,
                                onPressed: _sending
                                    ? null
                                    : () => unawaited(_openEmojiPicker()),
                                tooltip: context.l10n.chatEmoji,
                                padding: const EdgeInsets.all(10),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                icon: const Icon(
                                  Icons.emoji_emotions_outlined,
                                  color: _composerIconPurple,
                                  size: 28,
                                ),
                              ),
                            ),
                            GamepadFocusBlock(
                              focusable:
                                  _gamepadZone == ChatRoomGamepadZone.composer,
                              radius: 20,
                              shape: GamepadHighlightShape.circle,
                              onActivate: (_sending ||
                                      _pendingImages.any((e) => e.isLoading))
                                  ? null
                                  : () {
                                      _syncKeepSoftKeyboardRects();
                                      unawaited(_sendMessage());
                                    },
                              child: Focus(
                                key: _sendButtonKey,
                                canRequestFocus: false,
                                skipTraversal: true,
                                descendantsAreFocusable: false,
                                child: AppIconButton(
                                  key: _isBtRoom
                                      ? const ValueKey('bt-room-send')
                                      : null,
                                  onPressed: (_sending ||
                                          _pendingImages
                                              .any((e) => e.isLoading))
                                      ? null
                                      : () {
                                          _syncKeepSoftKeyboardRects();
                                          unawaited(_sendMessage());
                                        },
                                  tooltip: _editingMessage != null
                                      ? context.l10n.commonSave
                                      : context.l10n.commonSend,
                                  padding: const EdgeInsets.all(10),
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                  icon: _sending
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: _composerIconPurple,
                                          ),
                                        )
                                      : Icon(
                                          _editingMessage != null
                                              ? Icons.check_rounded
                                              : Icons.send_rounded,
                                          color: _composerIconPurple,
                                          size: 28,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _handleChatBack() {
    if (_replyTo != null || _editingMessage != null) {
      _cancelComposerContext();
      return true;
    }
    _goBackToChats();
    return true;
  }

  bool _onGamepad(GamepadAction action) {
    if (action == GamepadAction.shoulderL ||
        action == GamepadAction.shoulderR) {
      return false;
    }
    if (chatRoomGoesToToolbar(action)) {
      _enterGamepadZone(ChatRoomGamepadZone.toolbar);
      return true;
    }
    if (chatRoomGoesToComposer(action)) {
      _enterGamepadZone(ChatRoomGamepadZone.composer);
      return true;
    }
    if (GamepadKeyboardController.instance.visible || isEditableTextFocused()) {
      if (action == GamepadAction.cancel &&
          !GamepadKeyboardController.instance.visible) {
        return _handleChatBack();
      }
      if (action == GamepadAction.confirm &&
          !GamepadKeyboardController.instance.visible) {
        GamepadKeyboardController.instance.show();
        return true;
      }
      if (chatRoomStickReturnsToMessages(
            zone: ChatRoomGamepadZone.composer,
            action: action,
          ) &&
          !GamepadKeyboardController.instance.visible) {
        _enterGamepadZone(ChatRoomGamepadZone.messages);
        return true;
      }
      return false;
    }
    if (action == GamepadAction.cancel) {
      return _handleChatBack();
    }
    if (_messages.isNotEmpty) {
      _gamepadMessageIndex =
          _gamepadMessageIndex.clamp(0, _messages.length - 1);
    }
    if (chatRoomStickReturnsToMessages(zone: _gamepadZone, action: action)) {
      _enterGamepadZone(ChatRoomGamepadZone.messages);
      return true;
    }
    if (action == GamepadAction.up || action == GamepadAction.down) {
      if (_gamepadZone == ChatRoomGamepadZone.messages &&
          _messages.isNotEmpty) {
        setState(() {
          _gamepadMessageIndex = chatRoomMessageIndexAfterMove(
            index: _gamepadMessageIndex,
            count: _messages.length,
            action: action,
          );
        });
        _ensureGamepadMessageVisible();
      }
      return true;
    }
    if (_gamepadZone == ChatRoomGamepadZone.messages) {
      if (chatRoomHorizontalIsReply(action) && _messages.isNotEmpty) {
        _startReply(_messages[_gamepadMessageIndex]);
        return true;
      }
      if (action == GamepadAction.scrollUp ||
          action == GamepadAction.scrollDown) {
        unawaited(
          _pageGamepadMessages(visualUp: action == GamepadAction.scrollUp),
        );
        return true;
      }
      if (action == GamepadAction.confirm) {
        if (_messages.isEmpty) {
          _enterGamepadZone(ChatRoomGamepadZone.composer);
          return true;
        }
        unawaited(_showMessageActions(_messages[_gamepadMessageIndex]));
        return true;
      }
      return true;
    }
    if (action == GamepadAction.left ||
        action == GamepadAction.right ||
        action == GamepadAction.confirm) {
      return handleGamepadUiAction(context, action);
    }
    return true;
  }

  void _enterGamepadZone(ChatRoomGamepadZone zone) {
    setState(() => _gamepadZone = zone);
    if (zone == ChatRoomGamepadZone.toolbar ||
        zone == ChatRoomGamepadZone.messages) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (zone == ChatRoomGamepadZone.messages) {
      if (_messages.isNotEmpty) {
        _gamepadMessageIndex =
            _gamepadMessageIndex.clamp(0, _messages.length - 1);
        _ensureGamepadMessageVisible();
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _gamepadZone != zone) return;
      // Сначала кадр с новыми focusable, потом фокус: иначе шапка ещё не цель.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _gamepadZone != zone) return;
        focusFirstVisibleGamepadTarget();
      });
    });
  }

  void _ensureGamepadMessageVisible() {
    if (_messages.isEmpty) return;
    final id = _messages[_gamepadMessageIndex].id;
    final ctx = _keyForMessage(id).currentContext;
    if (ctx != null && ctx.mounted) {
      unawaited(
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.12,
          duration: const Duration(milliseconds: 140),
        ),
      );
    }
  }

  Future<void> _pageGamepadMessages({required bool visualUp}) async {
    if (_messages.isEmpty || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (!pos.hasPixels || !pos.hasContentDimensions) return;
    final viewport = pos.viewportDimension;
    if (viewport <= 0) return;
    // reverse ListView: вверх (старее) — больше pixels.
    final delta = viewport * (visualUp ? 1.0 : -1.0);
    final next = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    if ((next - pos.pixels).abs() >= 1) {
      await pos.animateTo(
        next,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
      );
    } else {
      final step = chatRoomPageStep(viewport: viewport, itemExtent: 72);
      setState(() {
        _gamepadMessageIndex = chatRoomPageIndex(
          index: _gamepadMessageIndex,
          count: _messages.length,
          step: step,
          visualUp: visualUp,
        );
      });
      _ensureGamepadMessageVisible();
      return;
    }
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _selectFirstVisibleGamepadMessage();
  }

  void _selectFirstVisibleGamepadMessage() {
    if (_messages.isEmpty) return;
    final scrollCtx = _scrollController.hasClients
        ? _scrollController.position.context.notificationContext
        : null;
    final listBox = scrollCtx?.findRenderObject();
    Rect? viewport;
    if (listBox is RenderBox && listBox.hasSize && listBox.attached) {
      final origin = listBox.localToGlobal(Offset.zero);
      viewport = origin & listBox.size;
    }
    String? firstId;
    var bestTop = double.infinity;
    for (final message in _messages) {
      final ctx = _keyForMessage(message.id).currentContext;
      if (ctx == null || !ctx.mounted) continue;
      final box = ctx.findRenderObject();
      if (box is! RenderBox || !box.hasSize || !box.attached) continue;
      final origin = box.localToGlobal(Offset.zero);
      final rect = origin & box.size;
      if (viewport != null && !rect.overlaps(viewport)) continue;
      if (origin.dy < bestTop) {
        bestTop = origin.dy;
        firstId = message.id;
      }
    }
    if (firstId == null) return;
    final index = _messages.indexWhere((m) => m.id == firstId);
    if (index < 0) return;
    setState(() {
      _gamepadZone = ChatRoomGamepadZone.messages;
      _gamepadMessageIndex = index;
    });
  }

  String _replyAuthorLabel(ChatMessageItem message) {
    final meID = _selfId;
    if (meID != null && message.senderUserID == meID) {
      return context.l10n.chatReplySelf;
    }
    final name = (widget.peerName ?? '').trim();
    if (name.isNotEmpty) return name;
    return context.l10n.chatReplyPeer;
  }

  Future<void> _openEmojiPicker() async {
    _dismissPasteSuggestion();
    _composerFocusNode.unfocus();
    // Не invalidate: иначе на мобиле valueOrNull=null и панель «пустая».
    final cached = ref.read(inventoryListProvider).valueOrNull;
    if (cached == null) {
      unawaited(ref
          .read(inventoryListProvider.future)
          .then((_) {}, onError: (_, __) {}));
    }

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final items = ref.watch(inventoryListProvider).valueOrNull ??
                cached ??
                const [];
            final emojis = items
                .where((e) => e.kind == 'emoji' && e.quantity > 0)
                .toList();
            return _ChatEmojiPickerSheet(
              emojis: emojis,
              onPick: (it) {
                Navigator.of(sheetContext).pop();
                unawaited(_sendAnimatedEmoji(it));
              },
            );
          },
        );
      },
    );
  }
}

class _ChatEmojiPickerSheet extends StatefulWidget {
  const _ChatEmojiPickerSheet({
    required this.emojis,
    required this.onPick,
  });

  final List<InventoryItem> emojis;
  final ValueChanged<InventoryItem> onPick;

  @override
  State<_ChatEmojiPickerSheet> createState() => _ChatEmojiPickerSheetState();
}

class _ChatEmojiPickerSheetState extends State<_ChatEmojiPickerSheet> {
  static const _collapsedSize = kChatRoomEmojiSheetCollapsed;
  static const _expandedThreshold = 0.26;

  final DraggableScrollableController _sheet = DraggableScrollableController();
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focusFirstVisibleGamepadTarget();
    });
  }

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _closeSheet() {
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop();
  }

  void _resizeSheet({required bool expand}) {
    if (!_sheet.isAttached) return;
    final next = chatRoomEmojiSheetSizeAfterScroll(
      current: _sheet.size,
      expand: expand,
    );
    _sheet.animateTo(
      next,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  bool _onEmojiGamepad(GamepadAction action) {
    if (action == GamepadAction.cancel) {
      _closeSheet();
      return true;
    }
    if (action == GamepadAction.scrollUp ||
        action == GamepadAction.scrollDown) {
      _resizeSheet(expand: action == GamepadAction.scrollUp);
      return true;
    }
    if (action == GamepadAction.confirm || action.isDirection) {
      return handleGamepadUiAction(context, action);
    }
    return true;
  }

  Map<String, String> get _groupTitles {
    final l10n = LocaleService.l10n;
    return {
      'emotions': l10n.emojiGroupEmotions,
      'game': l10n.emojiGroupGame,
      'flags': l10n.emojiGroupFlags,
      'animals': l10n.emojiGroupAnimals,
      'food': l10n.emojiGroupFood,
      'travel': l10n.emojiGroupTravel,
      'party': l10n.emojiGroupParty,
      'objects': l10n.emojiGroupObjects,
    };
  }

  Widget _emojiTile(
    InventoryItem it, {
    Key? key,
    required double emojiSize,
    required double qtySize,
  }) {
    return GamepadFocusBlock(
      key: key,
      radius: 12,
      onActivate: () => widget.onPick(it),
      child: AppMagnifySurface(
        fillColor: AppColors.surfaceCard,
        child: InkWell(
          onTap: () => widget.onPick(it),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShopAnimatedEmoji(
                  animatedName: it.animatedName ?? 'smile',
                  size: emojiSize,
                  fallback: it.emoji,
                ),
                Text(
                  '${it.quantity}',
                  style: TextStyle(
                    fontSize: qtySize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final preferredFlagIso = preferredFlagIsoForLocale(LocaleService.locale);
    final emojis = List<InventoryItem>.from(widget.emojis);
    preferFlagIsoFirstInMixedList<InventoryItem>(
      emojis,
      preferredIso: preferredFlagIso,
      isFlag: (e) => (e.group ?? '') == 'flags',
      codeOf: (e) => e.code,
      animatedNameOf: (e) => e.animatedName,
    );
    final grouped = <String, List<InventoryItem>>{};
    for (final e in emojis) {
      grouped.putIfAbsent(e.group ?? 'other', () => []).add(e);
    }
    const known = [
      'emotions',
      'game',
      'flags',
      'animals',
      'food',
      'travel',
      'party',
      'objects',
    ];
    final groupOrder = [
      ...known.where(grouped.containsKey),
      ...grouped.keys.where((k) => !known.contains(k)),
    ];

    return GamepadScope(
      exclusive: true,
      onAction: _onEmojiGamepad,
      child: GamepadNavGroup(
        name: 'chat-emoji',
        exclusive: true,
        child: NotificationListener<DraggableScrollableNotification>(
          onNotification: (n) {
            final next = n.extent >= _expandedThreshold;
            if (next != _expanded) {
              setState(() => _expanded = next);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) focusFirstVisibleGamepadTarget();
              });
            }
            return false;
          },
          child: DraggableScrollableSheet(
            key: const ValueKey('bt-emoji-sheet'),
            controller: _sheet,
            expand: false,
            snap: true,
            snapSizes: const [
              kChatRoomEmojiSheetCollapsed,
              kChatRoomEmojiSheetMid,
            ],
            initialChildSize: _collapsedSize,
            minChildSize: _collapsedSize,
            maxChildSize: kChatRoomEmojiSheetMax,
            builder: (context, scrollController) {
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardOpaque,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppColors.hairline,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                    if (widget.emojis.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              key: const ValueKey('bt-emoji-empty'),
                              context.l10n.chatBuyEmojiHint,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      )
                    else if (!_expanded)
                      // Одна горизонтальная полоса, без названий групп.
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: SizedBox(
                            key: const ValueKey('bt-emoji-strip'),
                            height: 72,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              itemCount: emojis.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 2),
                              itemBuilder: (context, index) {
                                return SizedBox(
                                  width: 58,
                                  child: _emojiTile(
                                    emojis[index],
                                    key: ValueKey(
                                        'bt-emoji-tile-${emojis[index].code}'),
                                    emojiSize: 42,
                                    qtySize: 11,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(8, 4, 8, 12 + bottom),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final key = groupOrder[index];
                              final items = grouped[key]!;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.fromLTRB(4, 0, 4, 6),
                                      child: Text(
                                        _groupTitles[key] ??
                                            context.l10n.chatEmoji,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final cols = (constraints.maxWidth / 68)
                                            .floor()
                                            .clamp(4, 8);
                                        return GridView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: items.length,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: cols,
                                            mainAxisSpacing: 2,
                                            crossAxisSpacing: 2,
                                            childAspectRatio: 0.82,
                                          ),
                                          itemBuilder: (context, i) {
                                            return _emojiTile(
                                              items[i],
                                              emojiSize: 48,
                                              qtySize: 12,
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                            childCount: groupOrder.length,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Проверяет лобби при показе: нет лобби / игра началась → карточка исчезает.
class _ChatInviteCardGate extends ConsumerStatefulWidget {
  const _ChatInviteCardGate({
    required this.link,
    required this.messageId,
    required this.createdAtLabel,
    required this.deliveredAt,
    required this.readAt,
    required this.mine,
    required this.onExpired,
  });

  final InviteLobbyLink link;
  final String messageId;
  final String createdAtLabel;
  final String? deliveredAt;
  final String? readAt;
  final bool mine;
  final VoidCallback onExpired;

  @override
  ConsumerState<_ChatInviteCardGate> createState() =>
      _ChatInviteCardGateState();
}

class _ChatInviteCardGateState extends ConsumerState<_ChatInviteCardGate> {
  bool _alive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_validateLobby());
    });
  }

  Future<void> _validateLobby() async {
    final expired = await _isLobbyInviteExpired(ref, widget.link);
    if (!mounted || !expired) return;
    setState(() => _alive = false);
    widget.onExpired();
  }

  @override
  Widget build(BuildContext context) {
    if (!_alive) return const SizedBox.shrink();
    // Пока проверяем — карточка видна; GetLobby дожимает 404/in_game.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ChatInviteCard(
          link: widget.link,
          messageId: widget.messageId,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.createdAtLabel,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            if (widget.mine) ...[
              const SizedBox(width: 4),
              MessageStatusTicks(
                deliveredAt: widget.deliveredAt,
                readAt: widget.readAt,
                size: 14,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

Future<bool> _isLobbyInviteExpired(WidgetRef ref, InviteLobbyLink link) async {
  final lobbyId = link.lobbyId.trim();
  if (lobbyId.isEmpty) return true;
  try {
    final gt = gameRegistry.contains(link.gameType)
        ? link.gameType
        : gameRegistry.normalizeId(link.gameType);
    if (gt == 'durak') {
      final lobby = await ref.read(durakRepositoryProvider).getLobby(lobbyId);
      return lobby.status == 'in_game';
    }
    if (gt == 'battleship') {
      final lobby =
          await ref.read(battleshipRepositoryProvider).getLobby(lobbyId);
      return lobby.status == 'in_game';
    }
    if (gt == 'uno') {
      final lobby = await ref.read(unoRepositoryProvider).getLobby(lobbyId);
      return lobby.status == 'in_game';
    }
    if (gt == 'domino') {
      final lobby = await ref.read(dominoRepositoryProvider).getLobby(lobbyId);
      return lobby.status == 'in_game';
    }
    final lobby = await ref.read(gamesRepositoryProvider).getLobby(lobbyId);
    return lobby.status == 'in_game';
  } on GamesException catch (e) {
    // 404 — лобби нет; GetLobby на сервере уже чистит chat-сообщения.
    return e.statusCode == 404;
  } catch (_) {
    return false;
  }
}

class _ChatInviteCard extends StatelessWidget {
  const _ChatInviteCard({
    required this.link,
    required this.messageId,
  });

  final InviteLobbyLink link;
  final String messageId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: AppMagnifySurface(
        fillColor: Colors.transparent,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            // Не join: для двоих стол сразу становится партией.
            onTap: () => context.go(link.appPathFromMessage(messageId)),
            child: Ink(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.accentStart.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                color: Colors.transparent,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.accentStart,
                              AppColors.accentEnd
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: GameTypeIcon(
                          gameType: link.gameType,
                          size: 26,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.lobbyInviteTitle,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              localizedGameTypeName(link.gameType, l10n),
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.accentStart.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 20,
                          color: AppColors.accentStart,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.lobbyEnterGame,
                          style: TextStyle(
                            color: AppColors.accentStart,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatCoinsCreditCard extends ConsumerStatefulWidget {
  const _ChatCoinsCreditCard({
    required this.messageId,
    required this.body,
  });

  final String messageId;
  final String body;

  @override
  ConsumerState<_ChatCoinsCreditCard> createState() =>
      _ChatCoinsCreditCardState();
}

class _ChatCoinsCreditCardState extends ConsumerState<_ChatCoinsCreditCard> {
  final GlobalKey _claimKey = GlobalKey();
  bool _claiming = false;
  bool? _claimedOverride;

  @override
  void didUpdateWidget(covariant _ChatCoinsCreditCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.body != widget.body) {
      _claimedOverride = null;
    }
  }

  Future<void> _claim(CoinsCreditPayload credit) async {
    if (_claiming || credit.claimed || (_claimedOverride ?? false)) return;
    setState(() => _claiming = true);
    try {
      final fromBalance =
          ref.read(authStateProvider).valueOrNull?.balanceBronze ?? 0;
      final result = await ref
          .read(authRepositoryProvider)
          .claimAdminGrant(credit.grantId);
      if (!mounted) return;
      setState(() => _claimedOverride = true);
      if (result.rewardBronze > 0) {
        await playBalanceGain(
          ref: ref,
          context: context,
          newBalanceBronze: result.balanceBronze,
          fromBronze: fromBalance,
          rewardBronze: result.rewardBronze,
          sourceKey: _claimKey,
        );
      } else {
        await ref
            .read(authStateProvider.notifier)
            .applyBalance(result.balanceBronze);
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        message: formatUserError(e, fallback: context.l10n.commonGenericError),
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _claiming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final credit = parseCoinsCreditMessage(widget.body);
    if (credit == null) {
      return _ChatMessageBody(body: widget.body, largeCentered: true);
    }
    final claimed = _claimedOverride ?? credit.claimed;
    final l10n = context.l10n;
    final reason = credit.reason.trim();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: AppMagnifySurface(
        fillColor: Colors.transparent,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.accentStart.withValues(alpha: 0.35),
                width: 1.5,
              ),
              color: Colors.transparent,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.accentStart, AppColors.accentEnd],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.monetization_on_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.coinsCreditCardTitle,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                if (reason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    reason,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (claimed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.accentStart.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: AppColors.accentStart.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.coinsAlreadyClaimed,
                          style: TextStyle(
                            color: AppColors.accentStart.withValues(alpha: 0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  AppFilledButton(
                    key: _claimKey,
                    onPressed: _claiming ? null : () => _claim(credit),
                    style: AppButtonStyles.of(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    child: _claiming
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.coinsClaim,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: BalanceDisplay(
                                  bronze: credit.amountBronze,
                                  coinSize: 18,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  spacing: 5,
                                ),
                              ),
                            ],
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatGiftCard extends StatelessWidget {
  const _ChatGiftCard({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final gift = parseGiftCollectionMessage(body);
    if (gift == null) {
      return _ChatMessageBody(body: body, largeCentered: true);
    }
    final title = catalogTitle(
      gift.code,
      fallback: gift.title.isNotEmpty
          ? gift.title
          : LocaleService.l10n.chatCollection,
    );
    final name = gift.animatedName.isNotEmpty ? gift.animatedName : 'sparkles';

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: AppMagnifySurface(
        fillColor: Colors.transparent,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => showCollectionFullscreen(
              context,
              title: title,
              animatedName: name,
              fallback: gift.emoji.isNotEmpty ? gift.emoji : null,
              subtitle: LocaleService.l10n.chatGiftCollection,
            ),
            child: Ink(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.accentStart.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                color: Colors.transparent,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.card_giftcard_rounded,
                          size: 15,
                          color: AppColors.accentStart,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          LocaleService.l10n.chatGift,
                          style: TextStyle(
                            color: AppColors.accentStart,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.accentStart.withValues(alpha: 0.12),
                      ),
                    ),
                    child: ShopAnimatedEmoji(
                      animatedName: name,
                      size: 112,
                      fallback: gift.emoji.isNotEmpty ? gift.emoji : null,
                      animate: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LocaleService.l10n.inventoryTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatMessageBody extends StatelessWidget {
  const _ChatMessageBody({
    required this.body,
    this.largeCentered = false,
  });

  final String body;
  final bool largeCentered;

  @override
  Widget build(BuildContext context) {
    final gift = parseGiftCollectionMessage(body);
    if (gift != null) {
      // Запасной путь — основная отрисовка через [_ChatGiftCard].
      return _ChatGiftCard(body: body);
    }
    if (isCoinsCreditMessage(body)) {
      return _ChatCoinsCreditCard(messageId: '', body: body);
    }
    final name = parseAnimatedEmojiName(body);
    if (name != null) {
      return ShopAnimatedEmoji(
        animatedName: name,
        size: largeCentered ? 168 : 56,
        fallback: formatChatMessagePreview(body),
        animate: true,
      );
    }
    if (!animatedEmojiTokenAnywhereRe.hasMatch(body)) {
      return Text(
        body,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
        ),
      );
    }
    // В тексте есть `[ae:…]` — рисуем смайлики inline, не сырой код.
    final spans = <InlineSpan>[];
    var start = 0;
    for (final m in animatedEmojiTokenAnywhereRe.allMatches(body)) {
      if (m.start > start) {
        spans.add(TextSpan(text: body.substring(start, m.start)));
      }
      final tokenName = m.group(1) ?? '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: ShopAnimatedEmoji(
              animatedName: tokenName,
              size: 22,
              fallback: unicodeEmojiFromAnimatedName(tokenName) ?? '🙂',
              animate: true,
            ),
          ),
        ),
      );
      start = m.end;
    }
    if (start < body.length) {
      spans.add(TextSpan(text: body.substring(start)));
    }
    return Text.rich(
      TextSpan(
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
        ),
        children: spans,
      ),
    );
  }
}

class _ChatTimelineEntry {
  const _ChatTimelineEntry.header(this.headerLabel) : message = null;
  const _ChatTimelineEntry.message(this.message) : headerLabel = null;

  final String? headerLabel;
  final ChatMessageItem? message;
}

/// Слот превью вложения: сначала лоадер, затем готовое фото.
class _PendingImageEntry {
  const _PendingImageEntry.loading(this.id) : image = null;
  const _PendingImageEntry.ready(this.id, this.image);

  final String id;
  final PickedChatImage? image;

  bool get isLoading => image == null;
}
