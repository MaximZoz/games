import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => '首页';

  @override
  String get navProfile => '个人资料';

  @override
  String get navFriends => '好友';

  @override
  String get navChats => '聊天';

  @override
  String get navGames => '游戏';

  @override
  String get navSettings => '设置';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDusk => '暮色';

  @override
  String get settingsThemeNight => '夜间';

  @override
  String get settingsThemeLightHint => '浅色背景，黑色文字';

  @override
  String get settingsThemeDuskHint => '暖色深色背景';

  @override
  String get settingsThemeNightHint => '冷色深色背景';

  @override
  String get settingsThemeNeon => '霓虹';

  @override
  String get settingsThemeNeonHint => '赛博朋克：青色与品红';

  @override
  String get settingsThemeLocked => '未解锁 — 请先购买主题';

  @override
  String get settingsThemeNeedPurchase => '请先购买“霓虹”主题';

  @override
  String get settingsThemeBuyOffline => '只能在联网时购买主题';

  @override
  String get settingsSoundTitle => '声音';

  @override
  String get settingsSoundSubtitle => '游戏和通知';

  @override
  String get settingsSoundGames => '游戏';

  @override
  String get settingsSoundNotifications => '通知';

  @override
  String get settingsSoundTurn => '回合';

  @override
  String get settingsHapticsTitle => '振动';

  @override
  String get settingsHapticsSubtitle => '点按、胜利、发牌和提醒';

  @override
  String get settingsGamepadTitle => '手柄';

  @override
  String get settingsGamepadSubtitle => '用手柄操作菜单和对局';

  @override
  String settingsGamepadConnected(String name) {
    return '已连接：$name';
  }

  @override
  String get settingsGamepadDisconnected => '未检测到手柄。请连接并按下任意键。';

  @override
  String get settingsGamepadGenericName => '手柄';

  @override
  String get settingsGamepadHelpNavigate => '导航';

  @override
  String get settingsGamepadHelpConfirm => '选择';

  @override
  String get settingsGamepadHelpBack => '返回';

  @override
  String get settingsGamepadHelpTabs => '标签';

  @override
  String get settingsGamepadHelpPlay => '棋盘与手牌光标：跳棋、井字棋、海战、杜拉克、UNO、扑克和西洋双陆';

  @override
  String get settingsGamepadHelpCards => '卡牌';

  @override
  String get settingsGamepadHelpKeyboard => '键盘';

  @override
  String get settingsGamepadHelpBalance => '余额';

  @override
  String get settingsGamepadHelpLogout => '退出';

  @override
  String get settingsGamepadHelpPage => '翻页';

  @override
  String get settingsGamepadLayoutXbox => 'Xbox 布局';

  @override
  String get settingsGamepadLayoutPlayStation => 'PlayStation 布局';

  @override
  String get settingsGamepadLayoutNintendo => 'Nintendo 布局';

  @override
  String get gamepadKeyboardTitle => '键盘';

  @override
  String get gamepadKeyboardSpace => '空格';

  @override
  String get gamepadLegendConfirm => '选择';

  @override
  String get gamepadLegendBack => '返回';

  @override
  String get gamepadLegendTabs => '标签';

  @override
  String get gamepadLegendCycle => '切换';

  @override
  String gamepadConnectedSnack(String name) {
    return '手柄已连接：$name';
  }

  @override
  String get settingsOfflineModeTitle => '网络模式';

  @override
  String get settingsOfflineModeSubtitle => '离线：立即与机器人对战，无赌注和奖励，无聊天和好友。购买会保存并在在线模式下生效。在线 — 有网络时或按用户设置。';

  @override
  String get settingsModeOnline => '在线';

  @override
  String get settingsModeOffline => '离线';

  @override
  String get gamesAlternateStartsHint => '轮流决定谁先开局';

  @override
  String get rulesAlternateStarts => '谁先手每局轮换。';

  @override
  String get offlineBadgeTooltip => '离线模式';

  @override
  String get offlineBadgeNoLink => '无连接';

  @override
  String get offlineBadgeCanGoOnline => '已连接 — 可以回到在线';

  @override
  String get offlineModePopupTitle => '离线模式';

  @override
  String get offlineModePopupBody => '离线模式已开启。与机器人对战，无赌注和奖励。聊天、好友和大厅已隐藏。购买将在在线模式下生效。';

  @override
  String get offlineModePopupSettings => '设置';

  @override
  String get offlineModeOfferBody => '没有网络或连接非常慢。可以开启离线模式与机器人对战。';

  @override
  String get offlineModeOfferAction => '开启离线';

  @override
  String get serverUnreachableTitle => '无法连接服务器';

  @override
  String get serverUnreachableBody => '无法连接到服务器。请检查网络后重试，或切换到离线模式。';

  @override
  String get serverUnreachableGoOffline => '切换到离线';

  @override
  String get serverUnreachableStillDown => '仍然没有连接。';

  @override
  String get serverReachableAgain => '已恢复与服务器的连接。';

  @override
  String get offlineOnlineOnlyHint => '在线模式下可用';

  @override
  String get gamesPlay => '开始';

  @override
  String get offlineGameTitle => '与机器人对战';

  @override
  String get offlineGameHint => '无赌注和奖励 · 仅离线';

  @override
  String get offlineBotWon => '机器人获胜';

  @override
  String get offlineBotThinking => '机器人思考中…';

  @override
  String get offlinePlayAgain => '新游戏';

  @override
  String offlineBotName(int n) {
    return '机器人 $n';
  }

  @override
  String get durakActionTake => '拿牌';

  @override
  String get durakActionAll => '全部';

  @override
  String get durakActionDone => '完成';

  @override
  String get durakActionBito => '打完';

  @override
  String get durakHintDefend => '防守';

  @override
  String get durakHintDefendOrTransfer => '防守或转攻';

  @override
  String get durakHintOpponentDefends => '对手正在防守';

  @override
  String get durakHintThrowInFirst => '加牌（首轮最多 5 张）';

  @override
  String get durakHintThrowIn => '加牌或等待防守';

  @override
  String get durakHintOpponentThrows => '对手正在追加';

  @override
  String get durakHintTakeFollow => '收下后追加或点「完成」';

  @override
  String get durakHintOpponentTakeFollow => '对手收下后可追加';

  @override
  String get durakHintBito => '追加一张牌或说「打完」';

  @override
  String get durakHintOpponentBito => '对手追加或说「打完」';

  @override
  String get durakHintYourAttack => '你的回合 — 进攻';

  @override
  String get durakHintOpponentAttack => '对手正在进攻';

  @override
  String get durakHintYouLost => '你输了 — 你是傻瓜';

  @override
  String get durakHintDrawAllOut => '平局 — 所有人都出局';

  @override
  String get durakHintYouFinished => '你已出局 — 等待结束';

  @override
  String get durakFirstLeadYou => '你先出';

  @override
  String get durakFirstLeadOpponent => '对手先出';

  @override
  String get durakFirstLeadBot => '机器人先出';

  @override
  String durakFirstLeadOf(String name) {
    return '$name先出';
  }

  @override
  String get durakFirstLeadReason => '最小王牌';

  @override
  String get shopPurchaseQueued => '购买已保存 — 将在在线模式下生效';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — 购买已生效';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — 购买未生效：$reason';
  }

  @override
  String get settingsFriendsOnlyTitle => '仅接收好友消息';

  @override
  String get settingsFriendsOnlySubtitle => '非好友只能发送表情。如遇骚扰，可暂时屏蔽该用户。';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsPushChat => '聊天';

  @override
  String get settingsPushFriends => '好友';

  @override
  String get settingsPushGames => '游戏';

  @override
  String get settingsPushRewards => '奖励';

  @override
  String settingsAppVersion(String version) {
    return '版本 $version';
  }

  @override
  String get appUpdateTitle => '有可用更新';

  @override
  String get appUpdateBody => '有新版本可用。请更新以继续使用。';

  @override
  String get appUpdateWhatsNew => '更新内容';

  @override
  String get appUpdateOk => '更新';

  @override
  String get appUpdateLaterBanner => '本局结束后将更新应用';

  @override
  String get loginTitle => '登录';

  @override
  String get loginSubtitle => '输入邮箱或用户名和密码';

  @override
  String get loginEmailLabel => '邮箱或用户名';

  @override
  String get loginPasswordLabel => '密码';

  @override
  String get loginSubmit => '登录';

  @override
  String get loginNoAccount => '没有账号？注册';

  @override
  String get loginEmailRequired => '请输入邮箱或用户名';

  @override
  String get loginPasswordRequired => '请输入密码';

  @override
  String get loginTooltip => '登录';

  @override
  String get logoutTooltip => '退出登录';

  @override
  String get registerTitle => '注册';

  @override
  String get registerSubtitle => '创建账号开始游戏';

  @override
  String get registerNameLabel => '名称（用户名）';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => '密码';

  @override
  String get registerSubmit => '注册';

  @override
  String get registerHaveAccount => '已有账号？登录';

  @override
  String get registerNameRequired => '请输入名称';

  @override
  String get registerNameNoSpaces => '名称不能包含空格';

  @override
  String get registerNameMax => '最多 20 个字符';

  @override
  String get registerNameHint => '最多 20 个字符';

  @override
  String get registerEmailRequired => '请输入邮箱';

  @override
  String get registerEmailInvalid => '邮箱格式无效';

  @override
  String get registerPasswordHint => '至少 6 个字符';

  @override
  String get registerPasswordMin => '密码至少需要 6 个字符';

  @override
  String get commonCancel => '取消';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonEdit => '编辑';

  @override
  String get commonReply => '回复';

  @override
  String get commonSend => '发送';

  @override
  String get commonClose => '关闭';

  @override
  String get openInApp => '在应用中打开';

  @override
  String get commonRetry => '重试';

  @override
  String get commonLoading => '加载中…';

  @override
  String get commonError => '错误';

  @override
  String get commonOnline => '在线';

  @override
  String get commonOffline => '离线';

  @override
  String get commonOnlineCap => '在线';

  @override
  String get commonUser => '用户';

  @override
  String get commonPlayer => '玩家';

  @override
  String get commonAboutMe => '关于我';

  @override
  String get commonBack => '返回';

  @override
  String get commonAccept => '接受';

  @override
  String get commonDecline => '拒绝';

  @override
  String get commonCreating => '创建中…';

  @override
  String get commonSearching => '搜索中…';

  @override
  String get commonInsufficientCoins => '金币不足';

  @override
  String get commonNotFound => '未找到';

  @override
  String get commonServerErrorShort => '服务器错误';

  @override
  String get commonForbidden => '无权访问';

  @override
  String get commonUserBlocked => '用户已被屏蔽';

  @override
  String get commonUserNotFound => '未找到用户';

  @override
  String get commonGenericError => '出了点问题，请重试。';

  @override
  String get apiErrWrongGameType => '游戏类型不正确';

  @override
  String get apiErrWrongGameTypeOrState => '游戏类型或状态不正确';

  @override
  String get apiErrLobbyFull => '大厅已满';

  @override
  String get apiErrBadState => '游戏状态无效';

  @override
  String get apiErrIllegalMove => '这一步不合法';

  @override
  String get apiErrUnknownMoveType => '未知的着法类型';

  @override
  String get apiErrNoOpponents => '没有对手';

  @override
  String get apiErrNoOpponentsRematch => '没有可再战的对手';

  @override
  String get apiErrAlreadyInLobby => '你已在此大厅中';

  @override
  String get apiErrGameNotActive => '对局未在进行';

  @override
  String get apiErrNotInBattle => '现在不是战斗阶段';

  @override
  String get apiErrNotInSetup => '现在不是布置阶段';

  @override
  String get apiErrAlreadyReady => '你已经准备好了';

  @override
  String get apiErrAlreadyForfeited => '你已经认输了';

  @override
  String get apiErrYouHaveForfeited => '你已认输';

  @override
  String get apiErrNoDrawOffer => '没有和棋提议';

  @override
  String get apiErrDrawOnlyPvp => '仅限玩家对战求和';

  @override
  String get apiErrDrawOnly1v1 => '仅限单挑求和';

  @override
  String get apiErrDrawVsBot => '无法与机器人求和';

  @override
  String get apiErrDrawMultiplayer => '多人模式无法求和';

  @override
  String get apiErrDeck24TwoPlayers => '24 张牌组仅限两人';

  @override
  String get apiErrDeck52ThreeOrFour => '52 张牌组需要 3 或 4 人';

  @override
  String get apiErrAccountFrozen => '账户已冻结';

  @override
  String get apiErrTurnTimeInvalid => '回合时间必须是 0、20、60 或 600 秒';

  @override
  String get timeJustNow => '刚刚';

  @override
  String get timeYesterday => '昨天';

  @override
  String timeMinutesAgo(int count) {
    return '$count 分钟前';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count 小时前';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count 天前';
  }

  @override
  String get timeWeekAgo => '一周前';

  @override
  String timeWeeksAgo(int count) {
    return '$count 周前';
  }

  @override
  String get timeMonthAgo => '一个月前';

  @override
  String timeMonthsAgo(int count) {
    return '$count 个月前';
  }

  @override
  String get timeYearAgo => '一年前';

  @override
  String timeYearsAgo(int count) {
    return '$count 年前';
  }

  @override
  String get weekdaySun => '日';

  @override
  String get weekdayMon => '一';

  @override
  String get weekdayTue => '二';

  @override
  String get weekdayWed => '三';

  @override
  String get weekdayThu => '四';

  @override
  String get weekdayFri => '五';

  @override
  String get weekdaySat => '六';

  @override
  String get monthJan => '1月';

  @override
  String get monthFeb => '2月';

  @override
  String get monthMar => '3月';

  @override
  String get monthApr => '4月';

  @override
  String get monthMay => '5月';

  @override
  String get monthJun => '6月';

  @override
  String get monthJul => '7月';

  @override
  String get monthAug => '8月';

  @override
  String get monthSep => '9月';

  @override
  String get monthOct => '10月';

  @override
  String get monthNov => '11月';

  @override
  String get monthDec => '12月';

  @override
  String get homeAchievements => '成就';

  @override
  String get homeAchievementsSubtitle => '你的游戏战绩';

  @override
  String get homeAchievementsRewards => '有可领取的奖励';

  @override
  String get homeCoins => '金币';

  @override
  String get homeCoinsSubtitle => '余额与奖励';

  @override
  String get homeCoinsDailyReward => '可领取每日登录奖励';

  @override
  String get homeItems => '物品';

  @override
  String get homeItemsInventory => '你的背包';

  @override
  String get homeItemsGifted => '有人赠送了你一套收藏';

  @override
  String get homeItemsIncome => '收藏收益可领取';

  @override
  String get homeShop => '商店';

  @override
  String get homeShopSubtitle => '表情、赌注、收藏、主题';

  @override
  String get gamesTitle => '游戏';

  @override
  String get gamesFindMatch => '寻找对局';

  @override
  String get gamesMyTurn => '轮到你了';

  @override
  String get gamesWaiting => '等待中';

  @override
  String get gamesLobbyTab => '大厅';

  @override
  String get gamesTicTacToe => '井字棋';

  @override
  String get gamesDurak => '傻瓜牌';

  @override
  String get gamesBattleship => 'Battleship';

  @override
  String get gamesBattleshipRandomPlace => 'Place randomly';

  @override
  String get gamesBattleshipConfirmPlace => 'Ready';

  @override
  String get gamesBattleshipRotate => '旋转';

  @override
  String get gamesBattleshipSetupPhase => 'Setup';

  @override
  String get gamesBattleshipBattlePhase => 'Battle';

  @override
  String get gamesBattleshipWaitingOpponentSetup => 'Waiting for opponent…';

  @override
  String get gamesBattleshipYouWon => 'You won!';

  @override
  String get gamesBattleshipYouLost => 'You lost';

  @override
  String get gamesBattleshipShipsMustNotTouch => 'Ships must not touch';

  @override
  String gamesBattleshipFleetScore(String name, int sunk, int left) {
    return '$name：击沉 $sunk，剩余 $left';
  }

  @override
  String get rulesBattleshipTitle => 'Battleship — rules';

  @override
  String get rulesBattleshipPlayers => 'Players: 2.';

  @override
  String rulesBattleshipSetupTime(String time) {
    return 'Setup time: $time.';
  }

  @override
  String get rulesBattleshipIntro => '10×10 grid. Fleet: one 4-deck, two 3-deck, three 2-deck and four 1-deck ships. Ships must not touch, including diagonally.';

  @override
  String get rulesBattleshipSetup => 'If setup time runs out, the current valid placement is kept; if it is invalid, a default layout is used.';

  @override
  String get rulesBattleshipPlay => 'After setup, a random player shoots first. Fire at the opponent’s cells: a hit grants another shot, a miss passes the turn. On your turn you see the opponent’s board; on theirs you see yours.';

  @override
  String get rulesBattleshipWin => 'The first to sink the entire enemy fleet wins.';

  @override
  String get gamesPoker => '扑克';

  @override
  String get gamesUno => '乌诺';

  @override
  String get gamesNardy => '西洋双陆';

  @override
  String get gamesNardyModeShort => '短盘';

  @override
  String get gamesNardyModeLong => '长盘';

  @override
  String get gamesCheckers => '国际跳棋';

  @override
  String get gamesCheckersModeRussian => '俄式';

  @override
  String get gamesCheckersModeEnglish => '英式';

  @override
  String get gamesCheckersModeGiveaway => '让子跳棋';

  @override
  String get gamesCheckersModeCorners => '角落棋';

  @override
  String get gamesChess => '国际象棋';

  @override
  String get gamesDomino => '多米诺';

  @override
  String get gamesDominoModeKozel => '山羊';

  @override
  String get gamesDominoModeClassic => '经典';

  @override
  String get gamesDominoModeSea => '海上';

  @override
  String get rulesDominoDeal => '每人 7 张。2 人或 3 人时其余在牌库，4 人时牌库为空。';

  @override
  String get rulesDominoOpen => '第一局从 1-1 到 6-6 的最小对子开局，然后是 0-0。没有对子就用最大的牌，并且必须打出。';

  @override
  String get rulesDominoPlay => '把牌接到数字相同的开口。对子接在一端时，这一端的数字不变。';

  @override
  String get rulesDominoDraw => '无法出牌就一张张抽，直到能出或牌库抽完。最后一张可以抽。仍然不能出就过牌。';

  @override
  String get rulesDominoScore => '一局结束时，每人记下手里剩余点数。出完记 0。先到 101 的人是山羊，也就是输家。';

  @override
  String get rulesDominoFish => '鱼：牌库已空且谁都不能接。唯一最少的点数记 0，其他人记自己的总和。最少点数相同则大家都记。';

  @override
  String get rulesDominoMatch => '同一局有多人达到 101 时，分数最高的是山羊。分数最低的人获胜。所有人同分则平局。';

  @override
  String get rulesDominoOffline => '离线：你和机器人。机器人计算点数，不会看别人的手牌。';

  @override
  String rulesDominoMode(String mode) {
    return '模式：$mode';
  }

  @override
  String get rulesDominoClassicDeal => '两人、三人各发 7 张，四人各发 5 张。其余为牌库。';

  @override
  String get rulesDominoClassicOpen => '第一局从双六开始，然后是双零，再是更小的双牌。没有双牌就出最大的一张。';

  @override
  String get rulesDominoClassicScore => '先出完的人记下对手剩余点数。先到 100 的人赢得整场。';

  @override
  String get rulesDominoClassicFish => '封锁时，唯一点数最少的人记下与每只其他手的差。并列最少则本局不计分。';

  @override
  String get rulesDominoClassicMatch => '并列最高分的人一起获胜。如果所有人分数相同，则为平局。';

  @override
  String get rulesDominoSeaSame => '发牌、首张和补牌与山羊相同。链只有两端。';

  @override
  String get rulesDominoSeaScore => '只有这一局的输家记分——手里剩余点数最多的人。若有两人并列，谁也不记。少于 25 不记。';

  @override
  String get rulesDominoSeaWipe => '如果两人都有 25 或更多，这一局谁也不记。';

  @override
  String get rulesDominoSeaBlank => '用 0-0 出完手牌，整场立刻结束：不论比分，手里剩余点数最多的人就是山羊。';

  @override
  String get rulesDominoSeaSix => '用最后一张 6-6 结束时，输家记 100，出牌者的整场分数清零。';

  @override
  String get rulesDominoSeaMatch => '整场到 125。达到的人输。';

  @override
  String get dominoBoneyard => '牌库';

  @override
  String get dominoChooseEnd => '选择一端';

  @override
  String get dominoFish => '鱼';

  @override
  String get dominoYouGoat => '你是山羊';

  @override
  String dominoGoatNamed(String name) {
    return '山羊 — $name';
  }

  @override
  String get dominoLeft => '左侧';

  @override
  String get dominoRight => '右侧';

  @override
  String get gamesChessModeClassic => '经典';

  @override
  String get gamesChessModeRapid => '快棋';

  @override
  String get gamesChessModeBlitz => '闪击';

  @override
  String get gamesChessModeBullet => '子弹';

  @override
  String get chessPieceQueen => '皇后';

  @override
  String get chessPieceRook => '车';

  @override
  String get chessPieceBishop => '象';

  @override
  String get chessPieceKnight => '马';

  @override
  String get chessPromotionTitle => '兵的升变';

  @override
  String get chessDrawStalemate => '和棋：逼和';

  @override
  String get chessDrawInsufficient => '和棋：子力不足';

  @override
  String get chessDrawRepetition => '和棋：三次重复局面';

  @override
  String get chessDrawFiftyMove => '和棋：50回合规则';

  @override
  String get chessCheck => '将军';

  @override
  String get rulesCheckersPlayers => '玩家：2 人。';

  @override
  String rulesCheckersMode(String mode) {
    return '模式：$mode。';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => '8×8 棋盘，两人对抗。';

  @override
  String get rulesCheckersPlay => '必须吃子。王或兵只要从落点还能再跳吃，就必须继续，不能中途停下。若有多个方向，可任选其一，不必走最长路线。到达底线的兵升为王。';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => '俄式跳棋：各 12 枚棋子放在深色格。兵斜向前走，可向前或向后跳吃。王可飞任意格。必须吃子：还能再跳则不能停下，但有多个方向时可任选，不必走最长。吃光对方棋子或让对方无子可走即胜。';

  @override
  String get rulesCheckersPlayEnglish => '英式跳棋：各 12 枚。兵只能斜向前走和跳吃。王斜走一格。必须吃子。吃光对方棋子或让对方无子可走即胜。';

  @override
  String get rulesCheckersPlayGiveaway => '让子跳棋：走法与俄式相同，但目标相反——送掉全部己方棋子或让自己无子可走。仍必须吃子。';

  @override
  String get rulesCheckersPlayCorners => '角落棋：棋子从对角摆起。可走到相邻空格（横或竖），或跳过任意棋子但不吃子。目标是把己方棋子全部走到对方角落。';

  @override
  String get rulesCheckersPlayCornersNoReturn => '已经离开己方起始角落的棋子不得再回到该角落。';

  @override
  String get rulesCheckersPlayCornersLeaveHome => '仍留在家里的棋子必须在该玩家前 25 步内离开家。';

  @override
  String get rulesCheckersDrawRussian => '同一局面出现三次，或双方各走 15 步没有进展（无吃子、无兵移动、无升变）则为和棋。';

  @override
  String get rulesCheckersDrawEnglish => '同一局面出现三次，双方各走 40 步无吃子且无兵移动，或双方各剩一王，则为和棋。';

  @override
  String get rulesCheckersDrawGiveaway => '同一局面出现三次，或让子模式中双方各走 15 步没有进展（无吃子、无兵移动、无升变）则为和棋。';

  @override
  String get rulesCheckersDrawCorners => '同一局面出现三次，或双方各走 25 步未再有棋子进入目标角，则为和棋。';

  @override
  String get rulesChessPlayers => '玩家：2 人。';

  @override
  String rulesChessMode(String mode) {
    return '模式：$mode。';
  }

  @override
  String get rulesChessPlayClassic => '8×8 棋盘。各方有王、后、双车、双象、双马和八兵。白方先行。常规走法，可吃过路兵、升变和王车易位。将死或对手认输即胜。';

  @override
  String get rulesChessDrawClassic => '和棋：逼和、三次重复、50 步规则、不足以将死或双方同意。';

  @override
  String get rulesChessClockClassic => '对局时限：60+0 — 整局 60 分钟，无加秒。';

  @override
  String get rulesChessClockRapid => '对局时限：10+0 — 整局 10 分钟，无加秒。';

  @override
  String get rulesChessClockBlitz => '对局时限：5+0 — 整局 5 分钟，无加秒。';

  @override
  String get rulesChessClockBullet => '对局时限：3+2 — 3 分钟，每步加 2 秒。';

  @override
  String get checkersDrawRepetition => '和棋 — 同一局面三次';

  @override
  String get checkersDrawNoProgress => '和棋 — 着法无法取胜';

  @override
  String get checkersDrawInsufficient => '和棋 — 不足以取胜';

  @override
  String get rulesNardyTitle => '西洋双陆 — 规则';

  @override
  String get rulesNardyPlayers => '玩家：2 人。';

  @override
  String rulesNardyMode(String mode) {
    return '模式：$mode。';
  }

  @override
  String get rulesNardyIntro => '24 点棋盘，每人 15 枚棋子。两枚骰子：一枚棋子走总和，或两枚分别走点数。';

  @override
  String get rulesNardyPlayShort => '短盘：相向而行，可打对方单子。被打的棋子上栏后须重新进入。全部进入本营后即可出局。';

  @override
  String get rulesNardyPlayLong => '长盘：双方从同一头出发、同向而行。每回合最多从开头走出一枚棋。不可打子。全部进入本营后出局。';

  @override
  String get rulesNardyWin => '先将全部棋子出局者获胜。';

  @override
  String get rulesNardySixPrime => '在对手没有任何棋子越过之前，不能连续封锁六个点。';

  @override
  String get nardyRoll => '掷骰';

  @override
  String get nardySkipTurn => '跳过回合';

  @override
  String get nardyUndoMove => '撤销';

  @override
  String get nardyDoneTurn => '完成';

  @override
  String get nardyAutoConfirm => '自动确认';

  @override
  String get nardyAutoConfirmHint => '走完所有步后自动把回合交给对手';

  @override
  String get nardyLayoutToggle => '更换布局';

  @override
  String get nardyNoMoves => '无棋可走';

  @override
  String get nardyYourRoll => '你的掷骰';

  @override
  String get nardyPipsShort => '剩余：';

  @override
  String get nardyYouWonMars => '你赢了 — 双倍胜！';

  @override
  String get nardyYouLostMars => '失败 — 双倍负';

  @override
  String get rulesNardyOfflineBot => '离线：与机器人对战。';

  @override
  String rulesUnoPlayers(int players) {
    return '玩家：$players。';
  }

  @override
  String get rulesUnoOfflineBot => '与机器人对战，无回合时限。';

  @override
  String get rulesUnoIntro => '每人发 7 张牌。打出同色或同点数（数字或相同功能）的牌。';

  @override
  String get rulesUnoPlay => '跳过——下家失去回合。两人时转向等同跳过。+2 只能叠在 +2 上，+4 只能叠在 +4 上：罚牌累加（两张 +2 则下家摸 4）。不能把 +2 叠在 +4 上。不叠牌者摸走整叠并跳过。两张相同的非万能牌（例如两张黄 8）会一起打出：打出一张，另一张自动跟上。';

  @override
  String get rulesUnoWild => '黑色牌指定新颜色。打出 +4 后，下家摸 4 张或再打一张 +4。';

  @override
  String get rulesUnoDraw => '轮到你时，即使有可出的牌也可以从牌堆摸 1 张。若摸到的牌可出，可以立即打出，或留下并结束回合。';

  @override
  String get rulesUnoWin => '双人先到 100 分，三人及以上先到 200。一局由出完手牌者获胜。';

  @override
  String get rulesUnoCall => '只剩一张牌时立刻点「Uno！」。对手要等一秒后才能因没喊 Uno 抓住你——那时你摸 2 张。';

  @override
  String get rulesUnoScoring => '先出完手牌者赢得本局，并计对手手牌分数：数字按点数，功能牌 20，黑色 50。双人先到 100，三人及以上先到 200。';

  @override
  String get unoColorRed => '红色';

  @override
  String get unoColorYellow => '黄色';

  @override
  String get unoColorGreen => '绿色';

  @override
  String get unoColorBlue => '蓝色';

  @override
  String get unoDraw => '抽牌';

  @override
  String get unoKeep => '保留';

  @override
  String get unoSayUno => '乌诺！';

  @override
  String get unoChallengeUno => '挑战乌诺';

  @override
  String get unoChallengeWd4 => '挑战+4';

  @override
  String get unoChooseColor => '选择颜色';

  @override
  String get unoDrawPile => '牌堆';

  @override
  String get unoDiscardPile => '弃牌堆';

  @override
  String unoCardsCount(int count) {
    return '手牌：$count';
  }

  @override
  String unoScore(int score) {
    return '得分：$score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return '第$round轮 · 目标$target';
  }

  @override
  String get unoYourTurn => '你的回合';

  @override
  String get unoWaitingTurn => '对手回合';

  @override
  String get unoChooseColorHint => '为万能牌选择颜色';

  @override
  String get unoWd4Hint => '摸罚牌，或打出同样的牌';

  @override
  String get unoDrawnHint => '打出抽到的牌或保留';

  @override
  String get unoPlayHint => '出牌，或从牌堆摸一张';

  @override
  String get unoDrawHint => '可以从牌堆摸一张牌';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count张',
      one: '+$count张',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => '你赢得了比赛！';

  @override
  String get unoYouLost => '比赛结束';

  @override
  String get unoYouLostTimeout => '你因超时而输了';

  @override
  String unoWinner(String name) {
    return '获胜者：$name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name 赢得本局';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => '继续';

  @override
  String get unoRoundScoresTitle => '本局得分';

  @override
  String get unoDirectionClockwise => '顺时针';

  @override
  String get unoDirectionCounterclockwise => '逆时针';

  @override
  String get unoErrStackSameOnly => '只能用 +2 叠 +2，用 +4 叠 +4。不能把 +2 叠在 +4 上。';

  @override
  String get unoErrCatchTooEarly => '等一秒——对方还可以喊 Uno。';

  @override
  String get unoErrCallTooLate => '不能再喊 Uno 了。下一名玩家已经出牌。';

  @override
  String get gamesInDevelopment => '开发中';

  @override
  String rulesPokerPlayers(int players) {
    return '玩家：$players。';
  }

  @override
  String get rulesPokerIntro => '德州扑克。每人两张底牌；桌上发出五张公共牌。';

  @override
  String get rulesPokerPlay => '下注轮次：翻牌前、翻牌、转牌、河牌。可弃牌、跟注、下注或加注。';

  @override
  String get rulesPokerWin => '用底牌与公共牌组成的最强五张牌获胜；或其余人弃牌后仅剩者获胜。';

  @override
  String get pokerFold => 'Fold';

  @override
  String get pokerCheck => 'Check';

  @override
  String pokerCall(int amount) {
    return 'Call $amount';
  }

  @override
  String get pokerCallShort => 'Call';

  @override
  String get pokerRaise => 'Raise';

  @override
  String pokerRaiseTo(int amount) {
    return 'Raise to $amount';
  }

  @override
  String get pokerRaiseTitle => 'Raise';

  @override
  String get pokerAllIn => 'All-in';

  @override
  String get pokerAllInBadge => 'All-in';

  @override
  String get pokerFolded => 'Folded';

  @override
  String pokerPot(int amount) {
    return 'Pot: $amount';
  }

  @override
  String get pokerYourTurn => 'Your turn';

  @override
  String pokerToAct(String name) {
    return '$name to act';
  }

  @override
  String pokerWinner(String name) {
    return '$name wins';
  }

  @override
  String get pokerYouWonHand => 'You won the pot!';

  @override
  String pokerWinners(String names) {
    return '$names win';
  }

  @override
  String pokerYouWonHandWith(String names) {
    return 'You and $names won the pot!';
  }

  @override
  String get pokerListAnd => 'and';

  @override
  String get pokerHandOver => 'Hand over';

  @override
  String get pokerStreetPreflop => 'Pre-flop';

  @override
  String get pokerStreetFlop => 'Flop';

  @override
  String get pokerStreetTurn => 'Turn';

  @override
  String get pokerStreetRiver => 'River';

  @override
  String get pokerStreetShowdown => 'Showdown';

  @override
  String get pokerHandHighCard => 'High card';

  @override
  String get pokerHandOnePair => 'One pair';

  @override
  String get pokerHandTwoPair => 'Two pair';

  @override
  String get pokerHandThreeOfAKind => 'Three of a kind';

  @override
  String get pokerHandStraight => 'Straight';

  @override
  String get pokerHandFlush => 'Flush';

  @override
  String get pokerHandFullHouse => 'Full house';

  @override
  String get pokerHandFourOfAKind => 'Four of a kind';

  @override
  String get pokerHandStraightFlush => 'Straight flush';

  @override
  String get pokerHandRoyalFlush => 'Royal flush';

  @override
  String get pokerCombinationsTitle => 'Hand rankings';

  @override
  String pokerHandNumber(int n) {
    return 'Hand $n';
  }

  @override
  String pokerBlinds(int sb, int bb) {
    return 'Blinds $sb/$bb';
  }

  @override
  String get pokerTableYouWon => 'You won the table!';

  @override
  String get pokerNextHandSoon => 'Next hand…';

  @override
  String get pokerShowCards => 'Show cards';

  @override
  String get rulesPokerTable => '牌桌一直进行到有人收齐全部筹码。盲注每 6–8 手上涨（单挑 8、三人 7、四人 6）。获胜者拿走全部赌注奖池，其余人输掉自己的赌注。';

  @override
  String get gamesRules => '规则';

  @override
  String get gamesRulesTitle => '游戏规则';

  @override
  String get gamesCreate => '创建对局';

  @override
  String get gamesJoin => '加入';

  @override
  String get gamesOpponentTurn => '对手回合';

  @override
  String get gamesCurrentGame => '当前对局';

  @override
  String get gamesInvitedYou => '你收到了邀请';

  @override
  String get gamesTurnTime => '回合时限';

  @override
  String get gamesGridSize => '棋盘大小';

  @override
  String get gamesSwapSides => '交换阵营';

  @override
  String get gamesNoCenter => '禁止中心开局';

  @override
  String get gamesObservation => '观战';

  @override
  String get gamesObservationHint => '可以观战至对局结束';

  @override
  String get gamesFinishCurrentFirst => '请先完成当前对局';

  @override
  String get gamesVariantClassic => '经典';

  @override
  String get gamesVariantGomoku => '五子棋';

  @override
  String get gamesVariantUltimate => '终极';

  @override
  String get gamesVariantMulti3 => '三人';

  @override
  String get gamesVariantMulti4 => '四人';

  @override
  String get gamesDurakModePodkidnoi => '加牌';

  @override
  String get gamesDurakModePerevodnoi => '转攻';

  @override
  String get gamesDurakDeck24 => '24 张';

  @override
  String get gamesDurakDeck36 => '36 张';

  @override
  String get gamesDurakDeck52 => '52 张';

  @override
  String rulesDurakMode(String mode) {
    return '模式：$mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return '玩家：$players。牌组：$deck。';
  }

  @override
  String get rulesDurakOfflineBot => '与机器人对战，无赌注、无回合时限。';

  @override
  String get rulesDurakAttack => '进攻方出牌；防守方用同花色更大的牌或王牌盖住。王牌只能被更大的王牌盖住。';

  @override
  String get rulesDurakBeat => '全部盖住后，进攻方说「打完」，牌进入弃牌堆；否则防守方收走桌上所有牌。';

  @override
  String get rulesDurakLoser => '终局仍有手牌的人落败——「傻瓜」。 只有一名获胜者，拿走剩余奖池。若有人离开，其赌注由仍在局中的人平分。开局时所有人下相同赌注。';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return '玩家 $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return '大厅 $name';
  }

  @override
  String get lobbyMatchmake => '大厅';

  @override
  String get lobbyPrivateGame => '私人对局';

  @override
  String get lobbySearchingOpponent => '正在寻找对手…';

  @override
  String lobbyPlayersSearching(int count) {
    return '正在寻找此对局：$count';
  }

  @override
  String get lobbyWaitingJoin => '等待他人点击“寻找对局”或“加入”';

  @override
  String get lobbyInviteTitle => '对局邀请';

  @override
  String get lobbyInvitedToPlay => '你被邀请参加对局';

  @override
  String get lobbyEnterGame => '进入对局';

  @override
  String get lobbyGone => '大厅已不可用';

  @override
  String get lobbyInvite => '邀请';

  @override
  String get lobbyInviteSent => '邀请已发送';

  @override
  String get lobbyCopyLink => '分享对局链接';

  @override
  String get lobbyLinkCopied => '链接已复制';

  @override
  String get lobbyNoFriendsOnline => '暂无好友在线。可分享上方对局链接，或等待好友上线。';

  @override
  String get gameBot => 'Bot';

  @override
  String get gameOpponent => '对手';

  @override
  String get gameYou => '你';

  @override
  String get gameYouWon => '你赢了！';

  @override
  String get gameYouWonShort => '你赢了';

  @override
  String get gameYouLost => '你输了';

  @override
  String get gameYouWonOpponentLeft => '你赢了 — 对手已离开';

  @override
  String get gameYouWonOpponentTimeout => '你赢了 — 对手超时';

  @override
  String get gameDraw => '平局';

  @override
  String get gameExitTitle => '离开对局';

  @override
  String get gameExitConfirm => '离开将判定为失败。确定离开吗？';

  @override
  String get gameStay => '留下';

  @override
  String get gameLeave => '离开';

  @override
  String get gameSurrender => '认输';

  @override
  String get gameSurrenderTitle => '认输？';

  @override
  String get gameSurrenderConfirm => '你将输掉对局和赌注币。';

  @override
  String get gameOfferDraw => '提议和棋';

  @override
  String get gameFlipBoard => '翻转棋盘';

  @override
  String get gameReviewStart => '回到开局';

  @override
  String get gameReviewPrev => '后退一步';

  @override
  String get gameReviewNext => '前进一步';

  @override
  String get gameReviewEnd => '回到当前局面';

  @override
  String get gameOfferDrawTitle => '提议和棋？';

  @override
  String get gameOfferDrawConfirm => '对手可以接受或拒绝和棋。';

  @override
  String get gameAcceptDrawTitle => '接受和棋？';

  @override
  String get gameAcceptDrawConfirm => '对局将以和棋结束。';

  @override
  String get gameDrawOffered => '对手提出和棋';

  @override
  String get gameConnecting => '正在连接对局…';

  @override
  String get gameWaitingOpponent => '等待对手';

  @override
  String get gameRematchOffer => '对手请求再来一局';

  @override
  String get gameRematchDeclined => '对手拒绝了再战';

  @override
  String get gameRematch => '新游戏';

  @override
  String get gameOtherOpponent => '换对手';

  @override
  String get gameSwapSidesAction => '交换阵营';

  @override
  String get gameWriteMessage => '写一条消息';

  @override
  String get chatsTitle => '聊天';

  @override
  String get chatsEmpty => '暂无聊天。\n点击右上角图标选择好友开始对话。';

  @override
  String get chatsNewChat => '新聊天';

  @override
  String get chatsNoMessages => '暂无消息';

  @override
  String get chatsClearTitle => '清空对话？';

  @override
  String get chatsClearDesc => '聊天将永久删除。';

  @override
  String get chatsClearConfirm => '清空';

  @override
  String get chatsBlockTitle => '屏蔽此用户？';

  @override
  String get chatsBlockDesc => '之后将无法互相发消息。聊天和好友关系将被移除。';

  @override
  String get chatsBlockConfirm => '屏蔽';

  @override
  String get chatsBlockedUsers => '已屏蔽用户';

  @override
  String get chatsUnblock => '取消屏蔽';

  @override
  String get chatDialog => '聊天';

  @override
  String get chatEmpty => '暂无消息。\n发送第一条吧。';

  @override
  String get chatMessageHint => '消息';

  @override
  String get chatPaste => '粘贴';

  @override
  String get chatEmoji => '表情';

  @override
  String get chatBuyEmojiHint => '可在首页商店购买表情';

  @override
  String get chatEditing => '编辑中';

  @override
  String get chatToday => '今天';

  @override
  String get chatYesterday => '昨天';

  @override
  String get chatFriendsOnly => '仅好友可发文字';

  @override
  String get emojiGroupEmotions => '表情';

  @override
  String get emojiGroupGame => '游戏';

  @override
  String get emojiGroupFlags => '旗帜';

  @override
  String get emojiGroupAnimals => '动物';

  @override
  String get emojiGroupFood => '食物';

  @override
  String get emojiGroupTravel => '旅行';

  @override
  String get emojiGroupParty => '庆祝';

  @override
  String get emojiGroupObjects => '物品';

  @override
  String get friendsTitle => '好友';

  @override
  String get friendsTabFriends => '好友';

  @override
  String get friendsTabIncoming => '收到的';

  @override
  String get friendsTabOutgoing => '发出的';

  @override
  String get friendsAdd => '添加好友';

  @override
  String get friendsRequestSent => '请求已发送';

  @override
  String get friendsFindTab => '查找好友';

  @override
  String get friendsSearchHint => '按用户名搜索';

  @override
  String get friendsSearchPrompt => '使用搜索寻找新好友';

  @override
  String get friendsNothingFound => '未找到结果';

  @override
  String get friendsEmpty => '你还没有好友';

  @override
  String get friendsSearchNoMatches => '没有符合搜索的好友';

  @override
  String get friendsIncomingSearchNoMatches => '没有符合搜索的收到请求';

  @override
  String get friendsOutgoingSearchNoMatches => '没有符合搜索的已发请求';

  @override
  String get friendsNoIncoming => '暂无收到的请求';

  @override
  String get friendsNoOutgoing => '暂无发出的请求';

  @override
  String get friendsAlreadyFriends => '已是好友';

  @override
  String get friendsRemoveTitle => '从好友中移除？';

  @override
  String get friendsRemoved => '已从好友中移除';

  @override
  String get friendsRequestAccepted => '已接受请求';

  @override
  String get friendsRequestDeclined => '已拒绝请求';

  @override
  String get friendsRequestCancelled => '已取消请求';

  @override
  String get profileTitle => '个人资料';

  @override
  String get profileSignInPrompt => '登录你的账号';

  @override
  String get profileSignInHint => '以设置个人资料';

  @override
  String get profileEdit => '编辑';

  @override
  String get profileCollections => '收藏';

  @override
  String get profileAge => '年龄';

  @override
  String get profileGender => '性别';

  @override
  String get profileGenderUnset => '未设置';

  @override
  String get profileGenderMale => '男';

  @override
  String get profileGenderFemale => '女';

  @override
  String get profileAvatar => '头像';

  @override
  String get profileUploadPhoto => '上传照片';

  @override
  String get profileChangePhoto => '更换头像';

  @override
  String get shopTitle => '商店';

  @override
  String get shopEmojis => '表情';

  @override
  String get shopEmojisSubtitle => '聊天用动态表情';

  @override
  String get shopCollections => '收藏';

  @override
  String get shopCollectionsSubtitle => '资料展示、礼物与收益';

  @override
  String get shopStakes => '赌注';

  @override
  String get shopStakesSubtitle => '解锁更高赌注';

  @override
  String get shopThemes => '主题';

  @override
  String get shopThemesSubtitle => '付费应用外观';

  @override
  String get shopEmojisHelp => '聊天用动态表情。购买一套后即可发给好友。';

  @override
  String get shopCollectionsHelp => '只能出售崭新或古旧的收藏：崭新按价格的 80% 出售，古旧按价格的 300% 出售。破旧、疲倦和残旧不能出售。\n\n收集一套物品：它们会显示在个人橱窗，可以赠送。每件物品每天带来金币，集齐的一套还会额外给一笔奖励。\n\n物品的每日收入取决于状态，按平时的数额计算。崭新为 100%。破旧为 60%。疲倦为 40%。残旧为 100%。古旧物品为 200%，也就是平时收入的两倍。\n\n整套奖励保持不变，直到整套都成为古旧。当套装里的每件物品都是古旧时，套装奖励为 300%，即平时的三倍。\n\n状态取决于物品在你这里多久。崭新——前 7 天。破旧——第 8 天到 2 个月。疲倦——2 到 6 个月。残旧——6 个月到 1 年。古旧——满 1 年。';

  @override
  String get shopStakesHelp => '解锁更高赌注。赌注越高，奖池和收益越大。';

  @override
  String get shopThemesHelp => '“霓虹”主题只需购买一次，并保存在账号中。购买后可在设置中启用。未购买时无法启用，换设备也一样。离线时已购买的主题仍可使用。';

  @override
  String get inventoryTitle => '物品';

  @override
  String get inventoryEmpty => '这里还是空的 — 去商店看看吧';

  @override
  String get inventoryFrames => '边框';

  @override
  String get inventoryThemes => '主题';

  @override
  String get inventoryClaim => '领取';

  @override
  String get inventorySell => '出售';

  @override
  String get inventoryGift => '赠送';

  @override
  String get messageEdited => '已编辑';

  @override
  String get messageDeleted => '消息已删除';

  @override
  String get photo => '照片';

  @override
  String get camera => '相机';

  @override
  String get gallery => '相册';

  @override
  String get connectionError => '无法连接服务器。';

  @override
  String get serverError => '服务器错误，请稍后再试。';

  @override
  String get sessionExpired => '会话已过期，请重新登录。';

  @override
  String get errNoInternet => '无网络连接。';

  @override
  String get errTimeout => '请求超时，请重试。';

  @override
  String loadErrorTimeout(int seconds) {
    return '服务器在 $seconds 秒内没有响应。请检查网络并点「重试」。';
  }

  @override
  String get loadErrorTimeoutUnknown => '服务器没有及时响应。请检查网络并点「重试」。';

  @override
  String get loadErrorNoConnection => '无法连接到服务器。请检查网络并点「重试」。';

  @override
  String get loadErrorUnavailable => '服务器暂时不可用。请稍等片刻再点「重试」。';

  @override
  String get loadErrorGeneric => '请求没有完成。请点「重试」。如果仍然失败，请检查网络。';

  @override
  String get errGamesUnavailable => '游戏暂时不可用';

  @override
  String get errSettingsSaveFailed => '无法保存设置';

  @override
  String get errPushPermission => '请在浏览器或系统设置中允许通知。';

  @override
  String get balanceTitle => '余额';

  @override
  String get coinBronze => '青铜';

  @override
  String get coinSilver => '白银';

  @override
  String get coinGold => '黄金';

  @override
  String get coinDiamond => '钻石';

  @override
  String get balanceZeroBronze => '0 青铜';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 青铜',
      one: '$count 青铜',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 白银',
      one: '$count 白银',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 黄金',
      one: '$count 黄金',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 钻石',
      one: '$count 钻石',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/天';
  }

  @override
  String get balanceAbbrBronze => '铜';

  @override
  String get balanceAbbrSilver => '银';

  @override
  String get balanceAbbrGold => '金';

  @override
  String get commonBackHome => '返回首页';

  @override
  String get commonCopied => '已复制';

  @override
  String get commonClear => '清除';

  @override
  String get commonTryLater => '请稍后再试。';

  @override
  String get commonTryRefresh => '请尝试刷新页面。';

  @override
  String get coinsTitle => '金币';

  @override
  String get coinsLoginReward => '登录奖励';

  @override
  String get coinsLoginAvailableToday => '今日奖励可领取';

  @override
  String get coinsLoginStreak => '每日登录连续奖励';

  @override
  String get coinsFriendReward => '好友奖励';

  @override
  String get coinsTasks => '任务';

  @override
  String get coinsTasksSubtitle => '资料、好友和对局奖励';

  @override
  String get coinsTasksRewards => '有可领取的奖励';

  @override
  String coinsFriendRewardHint(String amount) {
    return '通过您的链接注册可获得 +$amount';
  }

  @override
  String get coinsLoadRewardsFailed => '无法加载奖励';

  @override
  String get coinsClaimReward => '领取奖励';

  @override
  String get coinsAlreadyClaimed => '已领取';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · 今天';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · 还剩 1 天';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · 还剩 $remaining';
  }

  @override
  String get coinsInviteFriend => '邀请好友';

  @override
  String coinsInviteHint(String amount) {
    return '每位通过您的链接注册的用户可获得 +$amount';
  }

  @override
  String get coinsCopyLink => '复制链接';

  @override
  String get coinsHowItWorks => '如何运作';

  @override
  String get coinsHowStep1 => '复制链接并发送给好友';

  @override
  String get coinsHowStep2 => '好友通过该链接注册';

  @override
  String coinsHowStep3(String amount) {
    return '您将获得 $amount';
  }

  @override
  String get achievementsTitle => '成就';

  @override
  String achievementsProgress(String progress) {
    return '进度：$progress';
  }

  @override
  String get achievementsFrameClaimed => '已获得边框';

  @override
  String get achievementsClaimed => '已获得';

  @override
  String get achievementsOpenFrame => '打开边框';

  @override
  String friendsRemoveConfirm(String name) {
    return '确定要将 $name 移出好友吗？';
  }

  @override
  String get friendsRemoveConfirmAction => '移除';

  @override
  String get friendsRemove => '移出好友';

  @override
  String get friendsAcceptRequest => '接受请求';

  @override
  String get friendsDeclineRequest => '拒绝请求';

  @override
  String get friendsCancelRequest => '取消请求';

  @override
  String get friendsSendRequest => '发送好友请求';

  @override
  String get friendsRequestAlreadySent => '请求已发送';

  @override
  String get friendsIncomingStatus => '收到的请求';

  @override
  String get friendsOutgoingStatus => '发出的请求';

  @override
  String get friendsNotFriends => '还不是好友';

  @override
  String get friendsCollapseSearch => '收起搜索';

  @override
  String get friendsExpandSearch => '显示搜索';

  @override
  String get friendsLoadFailed => '无法加载好友';

  @override
  String friendsSince(String date) {
    return '成为好友：$date';
  }

  @override
  String friendsIncomingAt(String date) {
    return '收到的请求：$date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return '发出的请求：$date';
  }

  @override
  String get userInfoTitle => '用户信息';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age 岁',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => '购买';

  @override
  String get shopBuyTitle => '购买？';

  @override
  String get shopBuyStakeTitle => '购买赌注？';

  @override
  String get shopBuyEmojiTitle => '购买表情？';

  @override
  String get shopBuyCollectionTitle => '购买收藏？';

  @override
  String shopPrice(String price) {
    return '价格：$price';
  }

  @override
  String get shopOwned => '已购买';

  @override
  String get shopHave => '已有';

  @override
  String get shopEmpty => '暂无内容';

  @override
  String shopPurchased(String title) {
    return '已购买 $title';
  }

  @override
  String get shopEmojiUses => '获得：10 次使用';

  @override
  String shopEmojiBought(String title) {
    return '$title：+10 次使用';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 次使用';
  }

  @override
  String get shopBuyTen => '购买 · 10 个';

  @override
  String shopDailyIncome(String amount) {
    return '收益：$amount';
  }

  @override
  String get shopBuyOnce => '一次性购买';

  @override
  String get shopSellRefund => '出售价格取决于收藏状态';

  @override
  String get collectionConditionNew => '崭新';

  @override
  String get collectionConditionWorn => '破旧';

  @override
  String get collectionConditionTired => '疲倦';

  @override
  String get collectionConditionShabby => '残旧';

  @override
  String get collectionConditionVintage => '古旧';

  @override
  String shopCollectionAdded(String title) {
    return '$title 已添加到个人资料';
  }

  @override
  String shopSetBonus(int percent) {
    return '套装加成 +$percent%';
  }

  @override
  String get shopSetComplete => '已集齐';

  @override
  String shopSetProgress(int owned, int total) {
    return '已收集 · $owned/$total';
  }

  @override
  String get inventorySellTitle => '出售？';

  @override
  String inventorySellDesc(String amount) {
    return '您将获得 $amount';
  }

  @override
  String get inventoryCollectionNotSellable => '只能出售崭新或古旧的收藏。';

  @override
  String get inventoryCollectionNotSellableTitle => '无法出售';

  @override
  String get inventoryCollectionNotSellableHint => '只能出售崭新或古旧的物品。请用灵药改变状态。';

  @override
  String inventorySold(String amount) {
    return '已出售：+$amount';
  }

  @override
  String get inventoryNeedFriends => '请先添加好友';

  @override
  String get inventoryGiftTitle => '赠送收藏？';

  @override
  String inventoryGiftDesc(String title, String name) {
    return '将「$title」赠送给 $name？';
  }

  @override
  String inventoryGifted(String title) {
    return '已赠送：$title';
  }

  @override
  String get inventoryGiftAlreadyOwns => '该玩家已拥有此物品';

  @override
  String get inventoryGiftSelf => '不能送给自己';

  @override
  String get inventoryGiftNotOwned => '物品不在你的背包中';

  @override
  String get inventoryLoadFailed => '无法加载物品';

  @override
  String get inventoryNoCollections => '没有收藏 — 请在商店购买';

  @override
  String get inventoryNoEmojis => '没有表情 — 请在商店购买';

  @override
  String get inventoryNoFrames => '没有边框 — 在联赛中赢 10 场（成就）';

  @override
  String get inventoryNoThemes => '没有已购买的主题 — 去商店看看';

  @override
  String get inventoryNoStakes => '没有已购买的赌注';

  @override
  String inventoryEmojiLeft(int count) {
    return '剩余 $count';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return '收益：+$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return '明日收益：$amount';
  }

  @override
  String get inventoryIncomeReadyLabel => '可领取';

  @override
  String get inventoryIncomeTomorrowLabel => '明天';

  @override
  String inventoryStakeGold(String amount) {
    return '可以下注 $amount 黄金';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return '可以下注 $amount 白银';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return '已领取 +$amount';
  }

  @override
  String get chatsLoadFailed => '无法加载聊天';

  @override
  String get chatsLoadListFailed => '无法加载列表';

  @override
  String get chatsBlockedEmpty => '列表为空';

  @override
  String chatsBlockedAt(String date) {
    return '已屏蔽：$date';
  }

  @override
  String get chatsCreateFailed => '无法创建聊天';

  @override
  String get chatsNeedFriendsFirst => '请先添加好友，然后才能打开聊天。';

  @override
  String get chatsFriendsNotFound => '未找到好友';

  @override
  String get chatsFindFriendHint => '按昵称查找好友';

  @override
  String get chatsSelectChat => '选择聊天';

  @override
  String get chatsSelectHint => '从左侧列表选择对话';

  @override
  String get chatEditFailed => '无法编辑消息';

  @override
  String get chatSendFailed => '无法发送消息';

  @override
  String get chatDeleteFailed => '无法删除消息';

  @override
  String get chatEmojiSendFailed => '无法发送表情';

  @override
  String get chatLoadFailed => '无法加载消息';

  @override
  String get chatBackToGame => '返回游戏';

  @override
  String get chatBackToChats => '返回聊天';

  @override
  String get chatActions => '聊天操作';

  @override
  String get chatAutoTranslate => '自动翻译';

  @override
  String get chatScrollToEnd => '转到对话末尾';

  @override
  String chatReplyingTo(String name) {
    return '回复 $name';
  }

  @override
  String get chatGift => '礼物';

  @override
  String get chatCollection => '收藏';

  @override
  String get chatGiftCollection => '礼物 · 收藏';

  @override
  String get chatThisUser => '此用户';

  @override
  String get gamesLobbyLoadFailed => '无法加载大厅。';

  @override
  String get gamesTapChangeStake => '点击更改赌注';

  @override
  String get gamesTapChangeTurnTime => '点击更改回合时间';

  @override
  String get gamesTapChangeGrid => '点击更改网格大小';

  @override
  String get gamesSwapSidesHint => '第一步后 O 可能变成 X';

  @override
  String get gamesNoCenterHint => '第一步不能下在中心';

  @override
  String get lobbyInviteSentShort => '已发送';

  @override
  String get lobbySearchShort => '搜索';

  @override
  String get lobbySearchPlayers => '寻找玩家';

  @override
  String get lobbyInviteDeclinedShort => '已拒绝';

  @override
  String get lobbyInvitesSentWaiting => '邀请已发送。等待回复。';

  @override
  String get lobbyLinkCopiedHint => '将其粘贴到聊天或发给好友的消息中';

  @override
  String get lobbyCopyLinkHint => '复制链接到剪贴板';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name 邀请您一起玩$game';
  }

  @override
  String gameOpponentWon(String name) {
    return '$name 获胜';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return '时间到。$name 获胜';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get adminTitle => '管理后台';

  @override
  String get tournamentsTitle => '锦标赛';

  @override
  String get profileAgeInvalid => '请输入 1 到 111 之间的年龄';

  @override
  String get profileSaveFailed => '无法保存个人资料';

  @override
  String get profileNameHint => '拉丁字母、数字、_，最多 10 个字符';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => '1 到 111';

  @override
  String get profileAboutHint => '最多 100 个字符（可选）';

  @override
  String get profileProcessingPhoto => '正在处理照片…';

  @override
  String get profileCropTitle => '选择头像区域';

  @override
  String get profileCropHint => '缩放并移动照片';

  @override
  String get profileApply => '应用';

  @override
  String get profilePreparing => '准备中…';

  @override
  String get profileGalleryTitle => '照片';

  @override
  String get profileGalleryAdd => '添加照片';

  @override
  String get profileMakePrimary => '设为头像';

  @override
  String get profilePhotoDelete => '删除照片';

  @override
  String get profilePhotosLimit => '最多可上传 3 张照片';

  @override
  String get profilePhotosEmpty => '暂无照片';

  @override
  String get profilePhotoUploadFailed => '无法上传照片';

  @override
  String get profilePhotoDeleteFailed => '无法删除照片';

  @override
  String get profilePhotoTooLarge => '照片太大';

  @override
  String get profileSetPrimaryFailed => '无法设为头像';

  @override
  String timeSecondsShort(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get timeOneMin => '1 分钟';

  @override
  String get timeTenMin => '10 分钟';

  @override
  String rulesIntro(String grid) {
    return '在 $grid 棋盘上玩井字棋。轮流落子，X 先行。';
  }

  @override
  String rulesWin(int n) {
    return '获胜：在横向、纵向或对角线连成 $n 个。';
  }

  @override
  String get rulesNoTimeLimit => '每步不限时。';

  @override
  String rulesTurnTime(String time) {
    return '每步时间：$time。超时即负。';
  }

  @override
  String rulesStake(String stake) {
    return '赌注：$stake。';
  }

  @override
  String get lossReasonTimeout => '时间到了';

  @override
  String get lossReasonSurrender => '你认输了';

  @override
  String get lossReasonCheckmate => '将死';

  @override
  String get lossReasonNoMoves => '无棋可走';

  @override
  String get lossReasonGiveaway => '棋子没送完';

  @override
  String get lossReasonCorners => '没占住角';

  @override
  String get lossReasonOpponentOut => '对手出完了';

  @override
  String get lossReasonFool => '你是傻瓜';

  @override
  String get lossReasonShips => '军舰被击沉';

  @override
  String get lossReasonLine => '三子一线';

  @override
  String get lossReasonNardy => '对手走完了棋子';

  @override
  String get lossReasonChips => '筹码用完了';

  @override
  String get rulesSwap => '换边：X 首步之后，O 可与 X 互换。';

  @override
  String get rulesNoCenter => '禁中：X 首步不能下在中心。';

  @override
  String get collectionSetLegends => '传奇';

  @override
  String get collectionSetSpace => '太空';

  @override
  String get collectionSetGems => '宝石';

  @override
  String get collectionSetParty => '派对';

  @override
  String get collectionSetNature => '自然';

  @override
  String get collectionSetAdventures => '冒险';

  @override
  String collectionCardMeta(String amount) {
    return '收藏 · 展示 · 赠送 · 出售 · +$amount';
  }

  @override
  String get coinsDayOne => '天';

  @override
  String get coinsDayFew => '天';

  @override
  String get coinsDayMany => '天';

  @override
  String get giftFriendTitle => '送给好友';

  @override
  String photoCount(int count) {
    return '照片（$count）';
  }

  @override
  String photoCountWithText(int count, String text) {
    return '照片（$count）：$text';
  }

  @override
  String photoWithText(String text) {
    return '照片：$text';
  }

  @override
  String shopEmojiGroupMeta(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个表情 · 每个 $price',
      one: '$count 个表情 · 每个 $price',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => '展开面板';

  @override
  String get chatsCollapsePanel => '收起面板';

  @override
  String get chatReplySourceMissing => '找不到原消息';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '赌注 $n 银',
      one: '赌注 $n 银',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '赌注 $n 金',
      one: '赌注 $n 金',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '解锁以 $n 银下注',
      one: '解锁以 $n 银下注',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '解锁以 $n 金下注',
      one: '解锁以 $n 金下注',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => '自己';

  @override
  String get chatReplyPeer => '对方';

  @override
  String get verifyEmailTitle => 'Verify email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'We sent a code to $email';
  }

  @override
  String get verifyEmailCodeLabel => 'Code from email';

  @override
  String get verifyEmailCodeRequired => 'Enter the code';

  @override
  String get verifyEmailSubmit => 'Verify';

  @override
  String get verifyEmailResend => 'Resend code';

  @override
  String get verifyEmailResent => 'A new code was sent';

  @override
  String get oauthOrContinue => 'or continue with';

  @override
  String get oauthGoogle => 'Google';

  @override
  String get oauthApple => 'Apple';

  @override
  String get oauthYandex => 'Yandex';

  @override
  String get oauthVK => 'VK';

  @override
  String get oauthError => 'Could not sign in with this service';

  @override
  String get oauthCallbackTitle => 'Signing in…';

  @override
  String verifyEmailResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String verifyEmailDevCodeHint(String code) {
    return 'Email is not configured on the server yet. Use this code: $code';
  }

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordSubtitle => 'Enter your email — we’ll send a code for a new password';

  @override
  String get forgotPasswordSubmit => 'Send code';

  @override
  String get forgotPasswordSent => 'If the account exists, a code was sent to your email';

  @override
  String get resetPasswordTitle => 'New password';

  @override
  String resetPasswordSubtitle(String email) {
    return 'We sent a code to $email';
  }

  @override
  String get resetPasswordCodeLabel => 'Code from email';

  @override
  String get resetPasswordCodeRequired => 'Enter the code';

  @override
  String get resetPasswordNewLabel => 'New password';

  @override
  String get resetPasswordNewRequired => 'Enter a new password';

  @override
  String get resetPasswordNewShort => 'At least 6 characters';

  @override
  String get resetPasswordConfirmLabel => 'Confirm password';

  @override
  String get resetPasswordConfirmMismatch => 'Passwords do not match';

  @override
  String get resetPasswordSubmit => 'Save password';

  @override
  String get resetPasswordResend => 'Resend code';

  @override
  String get resetPasswordResent => 'A new code was sent';

  @override
  String resetPasswordResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get resetPasswordBackToLogin => 'Back to sign in';

  @override
  String get statsTitle => '统计';

  @override
  String get statsLoadFailed => '无法加载统计';

  @override
  String get statsAllGames => '全部游戏';

  @override
  String get statsEmptyTitle => '暂无已完成的对局';

  @override
  String get statsEmptyHint => '先玩一局，统计就会显示在这里。';

  @override
  String get statsWins => '胜场';

  @override
  String get statsDraws => '平局';

  @override
  String get statsLosses => '负场';

  @override
  String get statsWinRate => '胜率';

  @override
  String get statsTopWon => '胜场最多对手';

  @override
  String get statsTopDrawn => '平局最多对手';

  @override
  String get statsTopLost => '负场最多对手';

  @override
  String get statsTimePlayed => '游戏时长';

  @override
  String get statsYourScore => '你们的比分';

  @override
  String get profileShowStats => '显示统计';

  @override
  String get statsDurationZeroMinutes => '0 分钟';

  @override
  String get gameYouWonOpponentForfeit => '对手认输了。你赢了！';

  @override
  String get lobbyLeaveTitle => '离开大厅？';

  @override
  String get lobbyLeaveConfirm => '离开后大厅将被删除。受邀好友会收到拒绝。';

  @override
  String get lobbyLeave => '离开';

  @override
  String statsDurationHours(int hours) {
    return '$hours 小时';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return '你认输了。$name 获胜';
  }

  @override
  String get supportTitle => '客服支持';

  @override
  String get supportUnavailable => '客服暂不可用';

  @override
  String get supportOpenFailed => '无法打开客服聊天';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '已为您发放 $amount 枚金币',
      one: '已为您发放 $amount 枚金币',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '已扣除 $amount 枚金币',
      one: '已扣除 $amount 枚金币',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => '已为您发放金币';

  @override
  String get coinsClaim => '领取';

  @override
  String get durakActionPass => '过牌';

  @override
  String get durakRoleTook => '收下';

  @override
  String get durakRoleBeats => '防守';

  @override
  String get durakRoleThrowIn => '追加';

  @override
  String get durakRoleTurn => '回合';

  @override
  String get durakRoleDefends => '防守中';

  @override
  String get durakStatusTaking => '收下中';

  @override
  String get durakHintDefenderTurn => '防守方回合';

  @override
  String get gameYouEliminated => '你已出局';

  @override
  String gameYouPlaced(int place) {
    return '你获得第 $place 名';
  }

  @override
  String get gameOverNeutral => '对局结束';

  @override
  String gameTurnOf(String name) {
    return '$name 的回合';
  }

  @override
  String get chatGroupTooltip => '群聊';

  @override
  String get lobbyChatNotReady => '大厅聊天尚未创建';

  @override
  String get chatsGroupChat => '群聊';

  @override
  String chatsMembersCount(int count) {
    return '成员：$count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count人';
  }

  @override
  String get chatsYouSuffix => '(你)';

  @override
  String get chatTitleDurak3 => '傻瓜牌 · 3人';

  @override
  String get chatTitleDurak4 => '傻瓜牌 · 4人';

  @override
  String get rulesTttUltimate => '终极井字棋：九个 3×3 小棋盘。落子会把对手送到对应小盘。在元棋盘连成一线即胜。';

  @override
  String get rulesTttMulti3 => '三人局：3×3 棋盘，三位玩家（X、O、△）。用自己的符号连成一线即胜。';

  @override
  String get rulesTttMulti4 => '四人局：4×4 棋盘，四位玩家（X、O、△、□）。用自己的符号连成一线即胜。';

  @override
  String get adminUsersTab => '用户';

  @override
  String get adminSupportTab => '支持';

  @override
  String get adminSearchHint => '按邮箱或昵称搜索';

  @override
  String get adminRoleAdmins => '管理员';

  @override
  String get adminRoleUsers => '用户';

  @override
  String get adminRoleAll => '全部角色';

  @override
  String get adminStatusFrozen => '已冻结';

  @override
  String get adminStatusActive => '活跃';

  @override
  String get adminStatusAny => '任意状态';

  @override
  String get adminOrderDesc => '降序';

  @override
  String get adminOrderAsc => '升序';

  @override
  String adminLoadFailed(String error) {
    return '加载失败：$error';
  }

  @override
  String get adminUsersEmpty => '没有用户';

  @override
  String get adminSortLastSeen => '按最近访问';

  @override
  String get adminSortEmail => '按邮箱';

  @override
  String get adminSortCreated => '按注册日期';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount 铜币';
  }

  @override
  String get adminRevokeAdmin => '取消管理员';

  @override
  String get adminGrantAdmin => '设为管理员';

  @override
  String get adminAdminRevoked => '已取消管理员权限';

  @override
  String get adminAdminGranted => '已授予管理员权限';

  @override
  String get adminGrantCoins => '发放金币';

  @override
  String get adminWriteSupport => '以支持身份写信';

  @override
  String get adminUnfreeze => '解冻';

  @override
  String get adminFreeze => '冻结';

  @override
  String get adminUnfrozen => '已解冻';

  @override
  String get adminFrozenDone => '已冻结';

  @override
  String get adminResetPassword => '重置密码';

  @override
  String get adminCoinsAmountHint => '数量（负数为扣除）';

  @override
  String get adminReasonOptional => '原因（可选）';

  @override
  String get adminGrantSent => '卡片已发到支持聊天';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '已扣除 $amount 铜币',
      one: '已扣除 $amount 铜币',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => '发放';

  @override
  String get adminNewPasswordHint => '新密码（至少 6 位）';

  @override
  String get adminPasswordReset => '密码已重置';

  @override
  String get adminResetVerb => '重置';

  @override
  String adminShortError(String error) {
    return '错误：$error';
  }

  @override
  String get adminSupportEmpty => '没有支持请求';

  @override
  String get adminUserFallback => '用户';

  @override
  String get apiErrTooManyRequests => '请求过多，请稍后再试。';

  @override
  String get apiErrMoveConflict => '着法冲突，请重试。';

  @override
  String get shopElixirs => '灵药';

  @override
  String get shopElixirsSubtitle => '让藏品回春、老化或加速';

  @override
  String get shopElixirsHelp => '三层货架：回春、老化和加速。每层六瓶，每个藏品套装一瓶。灵药只对所属套装生效。\n\n回春让藏品年轻一步，不会比全新更年轻。老化让它老一步，不会比破旧更老。加速只用于破旧：距离古董还剩 3 个月，只能用一次。灵药本身不会变成古董。\n\n买下的灵药放在物品里。可以从藏品卡片或灵药卡片使用。每次消耗一瓶。';

  @override
  String get elixirGroupRejuvenate => '回春';

  @override
  String get elixirGroupAge => '老化';

  @override
  String get elixirGroupAccelerate => '加速';

  @override
  String get elixirEffectRejuvenate => '回春';

  @override
  String get elixirEffectAge => '老化';

  @override
  String get elixirEffectAccelerate => '加速';

  @override
  String get elixirAdjCelebration => '节日';

  @override
  String get elixirAdjNature => '自然';

  @override
  String get elixirAdjLegends => '传说';

  @override
  String get elixirAdjCosmic => '宇宙';

  @override
  String get elixirAdjAdventure => '冒险';

  @override
  String get elixirAdjJewels => '宝石';

  @override
  String elixirName(String adjective, String effect) {
    return '$adjective$effect灵药';
  }

  @override
  String get elixirHelpRejuvenate => '让藏品年轻一步。不会比全新更年轻。';

  @override
  String get elixirHelpAge => '让藏品老一步。不会比破旧更老。';

  @override
  String get elixirHelpAccelerate => '仅限破旧。距离古董还剩 3 个月，只能用一次。';

  @override
  String get elixirUseRejuvenate => '回春';

  @override
  String get elixirUseAge => '老化';

  @override
  String get elixirUseAccelerate => '加速';

  @override
  String get elixirUse => '使用';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count天',
      one: '$count天',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count小时',
      one: '$count小时',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分钟',
      one: '$count分钟',
    );
    return '$_temp0';
  }

  @override
  String elixirSetOnly(String set) {
    return '仅限「$set」套装。';
  }

  @override
  String get elixirPickCollection => '选择藏品';

  @override
  String get elixirNoTarget => '这套藏品里没有能用这瓶灵药的';

  @override
  String get elixirApplied => '已使用灵药';

  @override
  String get elixirConfirmTitle => '使用这瓶灵药？';

  @override
  String elixirConfirmBody(String elixir, String collection) {
    return '$elixir\n$collection';
  }

  @override
  String get inventoryNoElixirs => '没有灵药 — 去商店购买';

  @override
  String get elixirNotApplicable => '这瓶灵药现在不能用在这件藏品上';

  @override
  String get elixirWrongSet => '这瓶灵药属于另一套';

  @override
  String get elixirNotOwned => '没有这瓶灵药';

  @override
  String collectionUntil(String state, String left) {
    return '距$state还有 $left';
  }

  @override
  String get collectionLeftSoon => '不到一分钟';

  @override
  String get collectionCondGenNew => 'new';

  @override
  String get collectionCondGenWorn => 'worn';

  @override
  String get collectionCondGenTired => 'tired';

  @override
  String get collectionCondGenShabby => 'shabby';

  @override
  String get collectionCondGenVintage => 'vintage';

  @override
  String get statsRecentTitle => '最近的对局';

  @override
  String get statsOutcomeWin => '胜利';

  @override
  String get statsOutcomeLoss => '失败';

  @override
  String get statsOutcomeDraw => '平局';

  @override
  String get statsAllModes => '全部模式';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => '游戏';

  @override
  String get statsSelectMode => '模式';

  @override
  String get statsRecentEmpty => '还没有对局';

  @override
  String rulesPlayers(int players) {
    return '玩家：$players。';
  }

  @override
  String rulesMode(String mode) {
    return '模式：$mode。';
  }

  @override
  String get gamesModeClassic => '经典';

  @override
  String rulesDeck(String deck) {
    return '牌组：$deck。';
  }

  @override
  String get gamesPokerModeHoldem => '德州扑克';

  @override
  String get rulesStakeNone => '无赌注。';

  @override
  String get rulesDominoSeaPair => '一步出两张对子：如果你同时有两端数字的对子，可以一起打出，每端各接一张。';

  @override
  String get rulesDominoSeaLone => '手里只剩一张 0-0 记 25，只剩一张 6-6 记 50。只剩 0-0 和 6-6 两张时记 12。';

  @override
  String get rulesDominoSeaFast => '快局：以 6-6 开局，输家正好记 50；以 0-0 开局，记 75。只有当所有对手都已有记分时，才能用 6-6 或 0-0 开局。快局里的“鱼”不算。';

  @override
  String get dominoPlayPair => '两张对子';

  @override
  String get btEnableTitle => '附近的蓝牙';

  @override
  String get btIntroText => '无需网络即可与附近的人一起玩游戏和聊天。手机会自动找到彼此。';

  @override
  String get btEnable => '开启蓝牙';

  @override
  String get btDisable => '关闭蓝牙';

  @override
  String get btStarting => '正在开启蓝牙…';

  @override
  String get btBlockedPermission => '需要蓝牙权限。请允许应用查找附近的设备；在 Android 上还需要位置权限，否则系统不允许搜索附近的设备。';

  @override
  String get btBlockedOff => '蓝牙已关闭。请在手机上开启。';

  @override
  String get btBlockedUnsupported => '此设备不支持蓝牙。';

  @override
  String get btOpenSettings => '打开设置';

  @override
  String get btSearching => '正在寻找附近的人…';

  @override
  String get btSearchingHint => '请让朋友打开应用，并开启离线模式和蓝牙。';

  @override
  String get btNearby => '在附近';

  @override
  String get btAway => '不在附近';

  @override
  String get btRoomEmpty => '消息直接在手机之间传送，只保存在这两部手机上。';

  @override
  String get btRoomAway => '对方不在附近。等对方出现后消息会自动发送。';

  @override
  String get btOnLink => '已接通';

  @override
  String get btRadioOffRoom => '蓝牙已关闭。请在设备上打开。';

  @override
  String get btRoomQueued => '对方在附近。通道打开后消息会发出。';

  @override
  String get btFriendWhenOnline => '申请会在你重新联网后发送。';

  @override
  String get btDeleteChat => '删除对话';

  @override
  String get btPlay => '通过蓝牙';

  @override
  String get btPlayBot => '与机器人';

  @override
  String get btLobbyTitle => '蓝牙游戏';

  @override
  String get btLobbySearching => '正在寻找附近的对手…';

  @override
  String get btLobbyHint => '对手需要打开同一个游戏并点按“通过蓝牙”。';

  @override
  String btLobbyPlayers(int count, int max) {
    return '玩家：$count/$max';
  }

  @override
  String get btLobbyStart => '开始游戏';

  @override
  String btLobbyWaitHost(String name) {
    return '$name 将开始游戏';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name 正在另一个游戏中寻找对手';
  }

  @override
  String get btLobbyFailed => '无法开始游戏，请重试。';

  @override
  String get btYou => '你';

  @override
  String btPlayerLeft(String name) {
    return '$name 离开了游戏';
  }

  @override
  String btPlayerWaiting(String name) {
    return '与 $name 的连接已断开，正在等待…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name 已重新连接';
  }

  @override
  String btHostLeft(String name) {
    return '游戏已关闭：$name 已离开';
  }

  @override
  String get btOfflineHint => '和附近的朋友可以通过蓝牙一起玩游戏、聊天。';

  @override
  String get gameNewGame => '新游戏';

  @override
  String get onlineOfferTitle => '离线模式';

  @override
  String get onlineOfferBody => '当前为离线模式：没有网络时只能使用蓝牙和与机器人对局。';

  @override
  String get onlineOfferGoOnline => 'Go online';

  @override
  String get onlineOfferStayOffline => 'Stay offline';

  @override
  String get onlineStayOfflineNoInternet => 'There is still no internet. You stay offline.';

  @override
  String get onlineStayOfflineServer => 'The server is still unavailable. You stay offline.';

  @override
  String get btLobbySectionTitle => 'Bluetooth lobbies';

  @override
  String get btLobbyJoin => 'Join';

  @override
  String btLobbyCreatedBy(String name) {
    return 'Created by $name';
  }

  @override
  String btLobbySettingsDiffer(String name) {
    return '$name has different settings';
  }

  @override
  String get btLobbySettingsDifferHint => 'The match starts only with the settings of the lobby you join.';

  @override
  String get btLobbyInviteNearby => 'Invite nearby';

  @override
  String btLobbyInvite(String name) {
    return 'Invite $name';
  }

  @override
  String get btLobbyInviteShort => 'Invite';

  @override
  String btLobbyInviteReceived(String name) {
    return '$name invites you to a game';
  }

  @override
  String get btNearbyPlayerNotifyTitle => 'Player nearby';

  @override
  String btNearbyPlayerNotifyBody(String name) {
    return '$name is nearby via Bluetooth';
  }

  @override
  String get btLobbyNotifyTitle => 'Bluetooth lobby';

  @override
  String btLobbyNotifyBody(String name, String game) {
    return '$name opened $game';
  }

  @override
  String get btInviteNotifyTitle => 'Game invite';

  @override
  String btInviteNotifyBody(String name) {
    return '$name invites you to a Bluetooth game';
  }

  @override
  String get onlineGoOnlineNoServer => '无法连接服务器。';

  @override
  String get petTitle => '宠物';

  @override
  String get petClassBase => '基础';

  @override
  String get petClassSmart => '聪明';

  @override
  String get petClassCheerful => '快乐';

  @override
  String get petClassCunning => '狡黠';

  @override
  String get petClassBold => '勇敢';

  @override
  String get petStageChick => '雏鸟';

  @override
  String get petStageAdult => '成年';

  @override
  String get petStageWise => '睿智';

  @override
  String petHealthValue(int health) {
    return '健康：$health';
  }

  @override
  String get petMoodHealthy => '宠物精神饱满、吃得很饱';

  @override
  String get petMoodTired => '宠物有些疲惫';

  @override
  String get petMoodWeak => '缺乏照料的宠物变得虚弱';

  @override
  String get petBonusTitle => '胜利加成';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return '对局：$progress/100（$games）';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return '金币：$progress/100（$gold）';
  }

  @override
  String get petClassHint => '类别随常玩游戏变化：国际象棋和跳棋为聪明；井字棋和UNO为快乐；傻瓜牌和扑克为狡黠；海战、西洋双陆棋和多米诺为勇敢。';

  @override
  String get petFeedTitle => '喂食';

  @override
  String get petFeedBronze => '铜币';

  @override
  String get petFeedSilver => '银币';

  @override
  String get petFeedGold => '金币';

  @override
  String get petFeedAction => '喂食';

  @override
  String get petFeedConfirmTitle => '喂养宠物？';

  @override
  String get petFeedConfirmBronze => '花费1铜币并稍微恢复健康？';

  @override
  String get petFeedConfirmSilver => '花费1银币并恢复健康？';

  @override
  String get petFeedConfirmGold => '花费1金币：暂停饥饿并提升加成？';

  @override
  String get petFeedSuccess => '宠物已喂食';

  @override
  String get petFeedOffline => '离线时无法喂食';

  @override
  String get petPeerHint => '该玩家宠物的类别、阶段和外观';

  @override
  String petFindBronze(String amount) {
    return '宠物找到了$amount';
  }

  @override
  String petFindSilver(String amount) {
    return '宠物找到了$amount';
  }

  @override
  String petFindGold(String amount) {
    return '宠物找到了$amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return '宠物：+$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Seasonal background effects';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => '简化图形';

  @override
  String get settingsSimplifiedGraphicsSubtitle => '开启后隐藏雪花、粒子、放大镜和重特效。关闭后会再次显示季节背景。在较弱设备上会自动开启';

  @override
  String get homeSeasonTitle => 'Season';

  @override
  String get homeSeasonSubtitle => 'Month wins and the seasonal reward';

  @override
  String get homeSeasonRewards => 'Season rewards ready to claim';

  @override
  String get seasonScreenTitle => 'Season';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonAutumn => 'Autumn';

  @override
  String get seasonMonthJanuary => 'January';

  @override
  String get seasonMonthFebruary => 'February';

  @override
  String get seasonMonthMarch => 'March';

  @override
  String get seasonMonthApril => 'April';

  @override
  String get seasonMonthMay => 'May';

  @override
  String get seasonMonthJune => 'June';

  @override
  String get seasonMonthJuly => 'July';

  @override
  String get seasonMonthAugust => 'August';

  @override
  String get seasonMonthSeptember => 'September';

  @override
  String get seasonMonthOctober => 'October';

  @override
  String get seasonMonthNovember => 'November';

  @override
  String get seasonMonthDecember => 'December';

  @override
  String seasonStageLabel(String season, int stage, String month) {
    return '$season · stage $stage of 3 · $month';
  }

  @override
  String seasonDates(String start, String end) {
    return '$start — $end';
  }

  @override
  String seasonCountdown(int days, int hours) {
    return 'Stage ends in ${days}d ${hours}h';
  }

  @override
  String seasonWinsProgress(int wins, int target) {
    return '$wins of $target wins';
  }

  @override
  String seasonMilestoneTitle(int wins) {
    return '$wins wins';
  }

  @override
  String get seasonClaimMilestone => 'Claim';

  @override
  String get seasonClaimed => 'Claimed';

  @override
  String get seasonClaimForWins => 'Claim for wins';

  @override
  String get seasonBuyGold => 'Buy with gold';

  @override
  String get seasonTopUpGold => 'Top up with gold';

  @override
  String get seasonBuyPast => 'Buy at the higher price';

  @override
  String get seasonOwned => 'Already in the collection';

  @override
  String get seasonNeedOnline => 'Season rewards can be claimed or bought only with a server connection';

  @override
  String get seasonBuyTitle => 'Seasonal reward';

  @override
  String seasonBuyConfirm(String price) {
    return 'Spend $price?';
  }

  @override
  String get seasonMainReward => 'Seasonal reward of the month';

  @override
  String get seasonUnclaimedPast => 'Unclaimed rewards from past months';

  @override
  String get seasonRewardLocked => 'This seasonal reward is not available yet';

  @override
  String get collectionSetSeasonal => 'Seasonal rewards';

  @override
  String collectionCardMetaSeasonal(String amount) {
    return 'Seasonal reward · showcase · +$amount';
  }

  @override
  String profileSeasonalBadge(int owned, int total) {
    return 'Seasonal rewards · $owned of $total';
  }

  @override
  String get seasonLoadFailed => '无法加载赛季';
}
