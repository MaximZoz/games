import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navFriends => 'الأصدقاء';

  @override
  String get navChats => 'المحادثات';

  @override
  String get navGames => 'الألعاب';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageSystem => 'افتراضي النظام';

  @override
  String get settingsThemeTitle => 'المظهر';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDusk => 'غسق';

  @override
  String get settingsThemeNight => 'ليل';

  @override
  String get settingsThemeLightHint => 'خلفية فاتحة ونص أسود';

  @override
  String get settingsThemeDuskHint => 'خلفية داكنة دافئة';

  @override
  String get settingsThemeNightHint => 'خلفية داكنة باردة';

  @override
  String get settingsThemeNeon => 'نيون';

  @override
  String get settingsThemeNeonHint => 'سايبربانك: سماوي وأرجواني';

  @override
  String get settingsThemeLocked => 'مقفل — اشترِ السمة أولاً';

  @override
  String get settingsThemeNeedPurchase => 'اشترِ سمة نيون أولاً';

  @override
  String get settingsThemeBuyOffline => 'يمكن شراء السمة فقط أثناء الاتصال';

  @override
  String get settingsSoundTitle => 'الصوت';

  @override
  String get settingsSoundSubtitle => 'الألعاب والإشعارات';

  @override
  String get settingsSoundGames => 'الألعاب';

  @override
  String get settingsSoundNotifications => 'الإشعارات';

  @override
  String get settingsSoundTurn => 'الدور';

  @override
  String get settingsHapticsTitle => 'الاهتزاز';

  @override
  String get settingsHapticsSubtitle => 'اللمس والفوز والتوزيع والتنبيهات';

  @override
  String get settingsGamepadTitle => 'وحدة التحكم';

  @override
  String get settingsGamepadSubtitle => 'لوحة ألعاب للقوائم والمباريات';

  @override
  String settingsGamepadConnected(String name) {
    return 'متصل: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'لا توجد لوحة ألعاب. وصّل وحدة التحكم واضغط أي زر.';

  @override
  String get settingsGamepadGenericName => 'وحدة التحكم';

  @override
  String get settingsGamepadHelpNavigate => 'تنقل';

  @override
  String get settingsGamepadHelpConfirm => 'اختيار';

  @override
  String get settingsGamepadHelpBack => 'رجوع';

  @override
  String get settingsGamepadHelpTabs => 'تبويبات';

  @override
  String get settingsGamepadHelpPlay => 'مؤشر اللوحة واليد: الضامة، إكس أو، السفن، الدوراك، أونو، البوكر والنرد';

  @override
  String get settingsGamepadHelpCards => 'أوراق';

  @override
  String get settingsGamepadHelpKeyboard => 'لوحة';

  @override
  String get settingsGamepadHelpBalance => 'الرصيد';

  @override
  String get settingsGamepadHelpLogout => 'خروج';

  @override
  String get settingsGamepadHelpPage => 'صفحة';

  @override
  String get settingsGamepadLayoutXbox => 'تخطيط Xbox';

  @override
  String get settingsGamepadLayoutPlayStation => 'تخطيط PlayStation';

  @override
  String get settingsGamepadLayoutNintendo => 'تخطيط Nintendo';

  @override
  String get gamepadKeyboardTitle => 'لوحة المفاتيح';

  @override
  String get gamepadKeyboardSpace => 'مسافة';

  @override
  String get gamepadLegendConfirm => 'اختيار';

  @override
  String get gamepadLegendBack => 'رجوع';

  @override
  String get gamepadLegendTabs => 'تبويبات';

  @override
  String get gamepadLegendCycle => 'تغيير';

  @override
  String gamepadConnectedSnack(String name) {
    return 'تم توصيل وحدة التحكم: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'وضع الشبكة';

  @override
  String get settingsOfflineModeSubtitle => 'غير متصل: العب فورًا ضد بوت، بدون رهانات أو مكافآت، وبدون دردشات أو أصدقاء. تُحفظ المشتريات وتُطبَّق في وضع الاتصال. متصل — عند وجود إنترنت أو حسب إعداد المستخدم.';

  @override
  String get settingsModeOnline => 'متصل';

  @override
  String get settingsModeOffline => 'غير متصل';

  @override
  String get gamesAlternateStartsHint => 'بالتناوب من يبدأ الجولة';

  @override
  String get rulesAlternateStarts => 'من يبدأ بالتناوب من جولة إلى أخرى.';

  @override
  String get offlineBadgeTooltip => 'وضع عدم الاتصال';

  @override
  String get offlineBadgeNoLink => 'لا يوجد اتصال';

  @override
  String get offlineBadgeCanGoOnline => 'الاتصال متاح — يمكن العودة إلى الإنترنت';

  @override
  String get offlineModePopupTitle => 'وضع عدم الاتصال';

  @override
  String get offlineModePopupBody => 'وضع عدم الاتصال مفعّل. العب ضد بوت بدون رهانات أو مكافآت. الدردشات والأصدقاء والردهة مخفية. تُطبَّق المشتريات في وضع الاتصال.';

  @override
  String get offlineModePopupSettings => 'الإعدادات';

  @override
  String get offlineModeOfferBody => 'لا يوجد إنترنت أو الاتصال ضعيف جداً. يمكنك تفعيل وضع عدم الاتصال واللعب ضد بوت.';

  @override
  String get offlineModeOfferAction => 'تفعيل عدم الاتصال';

  @override
  String get serverUnreachableTitle => 'لا يوجد اتصال بالخادم';

  @override
  String get serverUnreachableBody => 'تعذّر الوصول إلى الخادم. تحقّق من الإنترنت وأعد المحاولة أو انتقل إلى وضع عدم الاتصال.';

  @override
  String get serverUnreachableGoOffline => 'الانتقال إلى وضع عدم الاتصال';

  @override
  String get serverUnreachableStillDown => 'ما زال الاتصال مفقودًا.';

  @override
  String get serverReachableAgain => 'تمت استعادة الاتصال بالخادم.';

  @override
  String get offlineOnlineOnlyHint => 'متاح في وضع الاتصال';

  @override
  String get gamesPlay => 'العب';

  @override
  String get offlineGameTitle => 'لعبة ضد بوت';

  @override
  String get offlineGameHint => 'بدون رهانات أو مكافآت · غير متصل فقط';

  @override
  String get offlineBotWon => 'فاز البوت';

  @override
  String get offlineBotThinking => 'البوت يفكر…';

  @override
  String get offlinePlayAgain => 'لعبة جديدة';

  @override
  String offlineBotName(int n) {
    return 'Bot $n';
  }

  @override
  String get durakActionTake => 'خذ';

  @override
  String get durakActionAll => 'الكل';

  @override
  String get durakActionDone => 'تم';

  @override
  String get durakActionBito => 'Beat';

  @override
  String get durakHintDefend => 'دافع';

  @override
  String get durakHintDefendOrTransfer => 'دافع أو انقل';

  @override
  String get durakHintOpponentDefends => 'الخصم يدافع';

  @override
  String get durakHintThrowInFirst => 'أضف أوراقًا (بحد أقصى 5 في أول تغطية)';

  @override
  String get durakHintThrowIn => 'أضف أوراقًا أو انتظر الدفاع';

  @override
  String get durakHintOpponentThrows => 'الخصم يضيف';

  @override
  String get durakHintTakeFollow => 'أضف بعد الأخذ أو اضغط «تم»';

  @override
  String get durakHintOpponentTakeFollow => 'قد يضيف الخصم بعد الأخذ';

  @override
  String get durakHintBito => 'ألقِ ورقة أو قل «بيتو»';

  @override
  String get durakHintOpponentBito => 'الخصم يضيف أو يقول «بيتو»';

  @override
  String get durakHintYourAttack => 'دورك — اهاجم';

  @override
  String get durakHintOpponentAttack => 'الخصم يهاجم';

  @override
  String get durakHintYouLost => 'لقد خسرت — أنت الأحمق';

  @override
  String get durakHintDrawAllOut => 'تعادل — خرج الجميع';

  @override
  String get durakHintYouFinished => 'خرجت — في انتظار النهاية';

  @override
  String get durakFirstLeadYou => 'أنت تبدأ';

  @override
  String get durakFirstLeadOpponent => 'الخصم يبدأ';

  @override
  String get durakFirstLeadBot => 'البوت يبدأ';

  @override
  String durakFirstLeadOf(String name) {
    return 'يبدأ $name';
  }

  @override
  String get durakFirstLeadReason => 'أدنى ورقة رابحة';

  @override
  String get shopPurchaseQueued => 'تم حفظ الشراء — سيُطبَّق في وضع الاتصال';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — تم تطبيق الشراء';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — لم يُطبَّق الشراء: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'رسائل من الأصدقاء فقط';

  @override
  String get settingsFriendsOnlySubtitle => 'غير الأصدقاء يمكنهم إرسال الرموز التعبيرية فقط. عند الإزعاج، احظر المستخدم مؤقتًا.';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsPushChat => 'المحادثة';

  @override
  String get settingsPushFriends => 'الأصدقاء';

  @override
  String get settingsPushGames => 'الألعاب';

  @override
  String get settingsPushRewards => 'المكافآت';

  @override
  String settingsAppVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get appUpdateTitle => 'يتوفر تحديث';

  @override
  String get appUpdateBody => 'يتوفر إصدار جديد من التطبيق. يرجى التحديث للمتابعة.';

  @override
  String get appUpdateWhatsNew => 'ما الجديد';

  @override
  String get appUpdateOk => 'تحديث';

  @override
  String get appUpdateLaterBanner => 'سنحدّث التطبيق بعد هذه اللعبة';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'أدخل البريد الإلكتروني أو اسم المستخدم وكلمة المرور';

  @override
  String get loginEmailLabel => 'البريد الإلكتروني أو اسم المستخدم';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginSubmit => 'تسجيل الدخول';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟ سجّل الآن';

  @override
  String get loginEmailRequired => 'أدخل البريد الإلكتروني أو اسم المستخدم';

  @override
  String get loginPasswordRequired => 'أدخل كلمة المرور';

  @override
  String get loginTooltip => 'تسجيل الدخول';

  @override
  String get logoutTooltip => 'تسجيل الخروج';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubtitle => 'أنشئ حسابًا للعب';

  @override
  String get registerNameLabel => 'الاسم (اسم المستخدم)';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'كلمة المرور';

  @override
  String get registerSubmit => 'إنشاء حساب';

  @override
  String get registerHaveAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get registerNameRequired => 'أدخل الاسم';

  @override
  String get registerNameNoSpaces => 'لا يمكن أن يحتوي الاسم على مسافات';

  @override
  String get registerNameMax => 'الحد الأقصى 20 حرفًا';

  @override
  String get registerNameHint => 'حتى 20 حرفًا';

  @override
  String get registerEmailRequired => 'أدخل البريد الإلكتروني';

  @override
  String get registerEmailInvalid => 'بريد إلكتروني غير صالح';

  @override
  String get registerPasswordHint => '6 أحرف على الأقل';

  @override
  String get registerPasswordMin => 'يجب أن تكون كلمة المرور 6 أحرف على الأقل';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonReply => 'رد';

  @override
  String get commonSend => 'إرسال';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get openInApp => 'فتح في التطبيق';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonLoading => 'جارٍ التحميل…';

  @override
  String get commonError => 'خطأ';

  @override
  String get commonOnline => 'متصل';

  @override
  String get commonOffline => 'غير متصل';

  @override
  String get commonOnlineCap => 'متصل';

  @override
  String get commonUser => 'مستخدم';

  @override
  String get commonPlayer => 'لاعب';

  @override
  String get commonAboutMe => 'نبذة عني';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonAccept => 'قبول';

  @override
  String get commonDecline => 'رفض';

  @override
  String get commonCreating => 'جارٍ الإنشاء…';

  @override
  String get commonSearching => 'جارٍ البحث…';

  @override
  String get commonInsufficientCoins => 'عملات غير كافية';

  @override
  String get commonNotFound => 'غير موجود';

  @override
  String get commonServerErrorShort => 'خطأ في الخادم';

  @override
  String get commonForbidden => 'تم رفض الوصول';

  @override
  String get commonUserBlocked => 'المستخدم محظور';

  @override
  String get commonUserNotFound => 'المستخدم غير موجود';

  @override
  String get commonGenericError => 'حدث خطأ ما. يُرجى المحاولة مرة أخرى.';

  @override
  String get apiErrWrongGameType => 'نوع اللعبة غير صحيح';

  @override
  String get apiErrWrongGameTypeOrState => 'نوع اللعبة أو حالتها غير صحيحة';

  @override
  String get apiErrLobbyFull => 'الغرفة ممتلئة';

  @override
  String get apiErrBadState => 'حالة اللعبة غير صالحة';

  @override
  String get apiErrIllegalMove => 'حركة غير مسموحة';

  @override
  String get apiErrUnknownMoveType => 'نوع حركة غير معروف';

  @override
  String get apiErrNoOpponents => 'لا يوجد خصوم';

  @override
  String get apiErrNoOpponentsRematch => 'لا يوجد خصوم لإعادة المباراة';

  @override
  String get apiErrAlreadyInLobby => 'أنت بالفعل في هذه الغرفة';

  @override
  String get apiErrGameNotActive => 'اللعبة غير نشطة';

  @override
  String get apiErrNotInBattle => 'لست في مرحلة القتال';

  @override
  String get apiErrNotInSetup => 'لست في مرحلة التجهيز';

  @override
  String get apiErrAlreadyReady => 'أنت جاهز بالفعل';

  @override
  String get apiErrAlreadyForfeited => 'لقد استسلمت بالفعل';

  @override
  String get apiErrYouHaveForfeited => 'لقد استسلمت';

  @override
  String get apiErrNoDrawOffer => 'لا يوجد عرض تعادل';

  @override
  String get apiErrDrawOnlyPvp => 'التعادل متاح فقط ضد لاعب';

  @override
  String get apiErrDrawOnly1v1 => 'التعادل متاح فقط في مباراة فردية';

  @override
  String get apiErrDrawVsBot => 'التعادل غير متاح ضد البوت';

  @override
  String get apiErrDrawMultiplayer => 'التعادل غير متاح في اللعب الجماعي';

  @override
  String get apiErrDeck24TwoPlayers => 'مجموعة 24 بطاقة للاعبين اثنين فقط';

  @override
  String get apiErrDeck52ThreeOrFour => 'مجموعة 52 بطاقة تتطلب 3 أو 4 لاعبين';

  @override
  String get apiErrAccountFrozen => 'تم تجميد الحساب';

  @override
  String get apiErrTurnTimeInvalid => 'يجب أن يكون وقت الدور 0 أو 20 أو 60 أو 600 ثانية';

  @override
  String get timeJustNow => 'الآن';

  @override
  String get timeYesterday => 'أمس';

  @override
  String timeMinutesAgo(int count) {
    return 'منذ $count د';
  }

  @override
  String timeHoursAgo(int count) {
    return 'منذ $count س';
  }

  @override
  String timeDaysAgo(int count) {
    return 'منذ $count ي';
  }

  @override
  String get timeWeekAgo => 'منذ أسبوع';

  @override
  String timeWeeksAgo(int count) {
    return 'منذ $count أسابيع';
  }

  @override
  String get timeMonthAgo => 'منذ شهر';

  @override
  String timeMonthsAgo(int count) {
    return 'منذ $count أشهر';
  }

  @override
  String get timeYearAgo => 'منذ سنة';

  @override
  String timeYearsAgo(int count) {
    return 'منذ $count سنوات';
  }

  @override
  String get weekdaySun => 'أحد';

  @override
  String get weekdayMon => 'إثن';

  @override
  String get weekdayTue => 'ثلا';

  @override
  String get weekdayWed => 'أرب';

  @override
  String get weekdayThu => 'خمي';

  @override
  String get weekdayFri => 'جمع';

  @override
  String get weekdaySat => 'سبت';

  @override
  String get monthJan => 'ينا';

  @override
  String get monthFeb => 'فبر';

  @override
  String get monthMar => 'مار';

  @override
  String get monthApr => 'أبر';

  @override
  String get monthMay => 'ماي';

  @override
  String get monthJun => 'يون';

  @override
  String get monthJul => 'يول';

  @override
  String get monthAug => 'أغس';

  @override
  String get monthSep => 'سبت';

  @override
  String get monthOct => 'أكت';

  @override
  String get monthNov => 'نوف';

  @override
  String get monthDec => 'ديس';

  @override
  String get homeAchievements => 'الإنجازات';

  @override
  String get homeAchievementsSubtitle => 'نتائج ألعابك';

  @override
  String get homeAchievementsRewards => 'مكافآت متاحة للاستلام';

  @override
  String get homeCoins => 'العملات';

  @override
  String get homeCoinsSubtitle => 'الرصيد والمكافآت';

  @override
  String get homeCoinsDailyReward => 'مكافأة تسجيل الدخول اليومي متاحة';

  @override
  String get homeItems => 'العناصر';

  @override
  String get homeItemsInventory => 'مخزونك';

  @override
  String get homeItemsGifted => 'أرسل لك أحدهم مجموعة';

  @override
  String get homeItemsIncome => 'دخل المجموعة جاهز للاستلام';

  @override
  String get homeShop => 'المتجر';

  @override
  String get homeShopSubtitle => 'رموز، رهانات، مجموعات، سمات';

  @override
  String get gamesTitle => 'الألعاب';

  @override
  String get gamesFindMatch => 'ابحث عن لعبة';

  @override
  String get gamesMyTurn => 'دورك';

  @override
  String get gamesWaiting => 'في الانتظار';

  @override
  String get gamesLobbyTab => 'الردهة';

  @override
  String get gamesTicTacToe => 'إكس-أو';

  @override
  String get gamesDurak => 'دوراك';

  @override
  String get gamesBattleship => 'Battleship';

  @override
  String get gamesBattleshipRandomPlace => 'Place randomly';

  @override
  String get gamesBattleshipConfirmPlace => 'Ready';

  @override
  String get gamesBattleshipRotate => 'تدوير';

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
    return '$name: غارقة $sunk، متبقية $left';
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
  String get gamesPoker => 'بوكر';

  @override
  String get gamesUno => 'أونو';

  @override
  String get gamesNardy => 'النرد';

  @override
  String get gamesNardyModeShort => 'قصيرة';

  @override
  String get gamesNardyModeLong => 'طويلة';

  @override
  String get gamesCheckers => 'الضامة';

  @override
  String get gamesCheckersModeRussian => 'روسية';

  @override
  String get gamesCheckersModeEnglish => 'إنجليزية';

  @override
  String get gamesCheckersModeGiveaway => 'الضامة العكسية';

  @override
  String get gamesCheckersModeCorners => 'الزوايا';

  @override
  String get gamesChess => 'شطرنج';

  @override
  String get gamesDomino => 'دومينو';

  @override
  String get gamesDominoModeKozel => 'التيس';

  @override
  String get gamesDominoModeClassic => 'كلاسيك';

  @override
  String get gamesDominoModeSea => 'بحري';

  @override
  String get rulesDominoDeal => 'لكل لاعب 7 قطع. مع لاعبين أو ثلاثة تبقى البقية في الاحتياط، ومع أربعة يكون الاحتياط فارغًا.';

  @override
  String get rulesDominoOpen => 'تبدأ الجولة الأولى بأصغر دبل من 1-1 حتى 6-6 ثم 0-0. إن لم يوجد دبل تبدأ أعلى قطعة ويجب لعبها.';

  @override
  String get rulesDominoPlay => 'تُوضع القطعة على طرف مفتوح بالرقم نفسه. الدبل على الطرف لا يغيّر ذلك الرقم.';

  @override
  String get rulesDominoDraw => 'إن لم تستطع اللعب فاسحب قطعة قطعة حتى تستطيع أو يفرغ الاحتياط. يمكن أخذ آخر قطعة. إن بقي بلا لعب فمرّر.';

  @override
  String get rulesDominoScore => 'في نهاية الجولة يسجّل كل لاعب مجموع قطعه. من فرغت يده يسجّل 0. حتى 101: من يبلغها هو التيس ويخسر.';

  @override
  String get rulesDominoFish => 'سمكة: الاحتياط فارغ ولا أحد يستطيع الوضع. أقل مجموع منفرد يسجّل 0 والباقون مجموعهم. إن تساوى الأدنى سجّل الجميع.';

  @override
  String get rulesDominoMatch => 'إن تجاوز عدة لاعبين 101 في جولة واحدة فالتيس هو الأعلى. الفائزون هم الأقل. إن تعادَل الجميع فهي تعادل.';

  @override
  String get rulesDominoOffline => 'دون اتصال: أنت والبوتات. البوت يعدّ الأرقام ولا ينظر إلى الأيدي المخفية.';

  @override
  String rulesDominoMode(String mode) {
    return 'الوضع: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'لاعبان أو ثلاثة يأخذون 7، وأربعة يأخذون 5. الباقي في السوق.';

  @override
  String get rulesDominoClassicOpen => 'تبدأ اليد الأولى بالدبل 6 ثم الصفر ثم الدبل الأصغر. بلا دبل تُلعب أعلى قطعة.';

  @override
  String get rulesDominoClassicScore => 'من يفرغ يده يسجّل مجموع خصومه. أول من يبلغ 100 يفوز.';

  @override
  String get rulesDominoClassicFish => 'عند الانسداد يسجّل الأخف إذا كان وحيداً الفرق مع كل يد أخرى. عند التعادل لا تُسجَّل نقاط.';

  @override
  String get rulesDominoClassicMatch => 'من يتساوى في الأعلى يتقاسم الفوز. إن تساوى الجميع فهي تعادل.';

  @override
  String get rulesDominoSeaSame => 'التوزيع والافتتاح والسحب كما في التيس. السلسلة بطرفين.';

  @override
  String get rulesDominoSeaScore => 'يسجّل فقط خاسر اليد: من بقيت معه أكثر النقاط. إذا كانا اثنين فلا يُسجَّل أحد. أقل من 25 لا يُسجَّل.';

  @override
  String get rulesDominoSeaWipe => 'إذا كان لدى اثنين 25 أو أكثر فلا يُسجَّل أحد في هذه اليد.';

  @override
  String get rulesDominoSeaBlank => 'إغلاق اليد بقطعة 0-0 ينهي المباراة فوراً: التيس هو من بقيت معه أكثر النقاط، مهما كان الرصيد.';

  @override
  String get rulesDominoSeaSix => 'إن أُغلقت اليد بآخر قطعة 6-6 يُسجَّل للخاسر 100 ويُصفَّر رصيد من أغلق.';

  @override
  String get rulesDominoSeaMatch => 'المباراة حتى 125. من يبلغها يخسر.';

  @override
  String get dominoBoneyard => 'الاحتياط';

  @override
  String get dominoChooseEnd => 'اختر طرفًا';

  @override
  String get dominoFish => 'سمكة';

  @override
  String get dominoYouGoat => 'أنت التيس';

  @override
  String dominoGoatNamed(String name) {
    return 'التيس — $name';
  }

  @override
  String get dominoLeft => 'يسار';

  @override
  String get dominoRight => 'يمين';

  @override
  String get gamesChessModeClassic => 'كلاسيكي';

  @override
  String get gamesChessModeRapid => 'سريع';

  @override
  String get gamesChessModeBlitz => 'برق';

  @override
  String get gamesChessModeBullet => 'رصاصة';

  @override
  String get chessPieceQueen => 'الوزير';

  @override
  String get chessPieceRook => 'الرخ';

  @override
  String get chessPieceBishop => 'الفيل';

  @override
  String get chessPieceKnight => 'الحصان';

  @override
  String get chessPromotionTitle => 'ترقية البيدق';

  @override
  String get chessDrawStalemate => 'تعادل: جمود';

  @override
  String get chessDrawInsufficient => 'تعادل: مواد غير كافية';

  @override
  String get chessDrawRepetition => 'تعادل: تكرار ثلاثي';

  @override
  String get chessDrawFiftyMove => 'تعادل: قاعدة الخمسين نقلة';

  @override
  String get chessCheck => 'كش';

  @override
  String get rulesCheckersPlayers => 'اللاعبون: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'الوضع: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'رقعة 8×8. لاعبان.';

  @override
  String get rulesCheckersPlay => 'الأكل إلزامي. يجب على الملكة والجندي مواصلة الأكل ما دام من مربع الهبوط يمكن القفز مجددًا — لا يجوز التوقف في المنتصف. إن تعددت الاتجاهات يمكن اختيار أي منها وليس بالضرورة الأطول. الجندي الذي يصل الصف الأخير يصبح ملكة.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'الضامة الروسية: 12 قطعة لكل لاعب على المربعات الداكنة. الجنود يتحركون قطريًا للأمام ويأكلون للأمام والخلف. الملكة تطير أي عدد من المربعات. الأكل إلزامي: يجب المواصلة إن أمكن، ويمكن اختيار أي اتجاه وليس بالضرورة الأطول. يفوز من يأكل كل القطع أو يترك الخصم بلا حركات.';

  @override
  String get rulesCheckersPlayEnglish => 'الضامة الإنجليزية: 12 قطعة لكل لاعب. الجنود يتحركون ويأكلون قطريًا للأمام فقط. الملكة تتحرك مربعًا واحدًا قطريًا. الأكل إلزامي. يفوز من يأكل كل القطع أو يترك الخصم بلا حركات.';

  @override
  String get rulesCheckersPlayGiveaway => 'الضامة العكسية: نفس حركات الضامة الروسية لكن الهدف معكوس — أن تخسر كل قطعك أو تبقى بلا حركة. الأكل ما زال إلزاميًا.';

  @override
  String get rulesCheckersPlayCorners => 'الزوايا: القطع تبدأ في الزوايا المتقابلة. تتحرك إلى مربع فارغ مجاور أفقيًا أو عموديًا أو تقفز فوق أي قطعة دون إزالتها. الهدف نقل كل قطعك إلى زاوية الخصم.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'القطعة التي غادرت زاويتها الأولى لا يمكنها العودة إليها.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'يجب أن تغادر القطع التي ما زالت في البيت خلال أول 25 نقلة للاعب.';

  @override
  String get rulesCheckersDrawRussian => 'تعادل إذا تكرر الوضع ثلاث مرات، أو مرّ 15 نقلة لكل جانب دون تقدم: بلا أكل ولا حركة حجر ولا تتويج.';

  @override
  String get rulesCheckersDrawEnglish => 'تعادل إذا تكرر الوضع ثلاث مرات، أو مرّ 40 نقلة لكل جانب بلا أكل ولا حركة حجر، أو بقي ملك واحد لكل جانب.';

  @override
  String get rulesCheckersDrawGiveaway => 'تعادل إذا تكرر الوضع ثلاث مرات، أو مرّ 15 نقلة لكل جانب في لعبة التخلي دون تقدم: بلا أكل ولا حركة حجر ولا تتويج.';

  @override
  String get rulesCheckersDrawCorners => 'تعادل إذا تكرر الوضع ثلاث مرات، أو لم تُضف 25 نقلة لكل جانب حجرًا إلى الزاوية الهدف.';

  @override
  String get rulesChessPlayers => 'اللاعبون: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'الوضع: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'رقعة 8×8. لكل جانب ملك ووزير وقلعتان وفيلان وحصانان وثمانية بيادق. الأبيض يبدأ. حركات معتادة، الأخذ بالمرور، الترقية والتبييت. الفوز بالكش مات أو استسلام الخصم.';

  @override
  String get rulesChessDrawClassic => 'تعادل بالاختناق أو التكرار الثلاثي أو قاعدة 50 نقلة أو نقص القطع أو الاتفاق.';

  @override
  String get rulesChessClockClassic => 'ساعة اللعب: 60+0 — 60 دقيقة للحزب كاملًا دون إضافة.';

  @override
  String get rulesChessClockRapid => 'ساعة اللعب: 10+0 — 10 دقائق للحزب كاملًا دون إضافة.';

  @override
  String get rulesChessClockBlitz => 'ساعة اللعب: 5+0 — 5 دقائق للحزب كاملًا دون إضافة.';

  @override
  String get rulesChessClockBullet => 'ساعة اللعب: 3+2 — 3 دقائق مع ثانيتين عن كل نقلة.';

  @override
  String get checkersDrawRepetition => 'تعادل — تكرر الوضع ثلاث مرات';

  @override
  String get checkersDrawNoProgress => 'تعادل — النقلات لا تؤدي إلى الفوز';

  @override
  String get checkersDrawInsufficient => 'تعادل — لا تكفي القطع للفوز';

  @override
  String get rulesNardyTitle => 'النرد — القواعد';

  @override
  String get rulesNardyPlayers => 'اللاعبون: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'الوضع: $mode.';
  }

  @override
  String get rulesNardyIntro => 'لوحة من 24 نقطة، 15 حجرًا لكل لاعب. نردان: حجر واحد للمجموع أو حجران لقيمتي النرد.';

  @override
  String get rulesNardyPlayShort => 'النرد القصير: تتحركان نحو بعضكما ويمكن ضرب الحجارة المنفردة. الحجر المضروب يذهب إلى الحاجز ويجب أن يدخل من جديد. عندما تكون كل الحجارة في البيت تُخرجها.';

  @override
  String get rulesNardyPlayLong => 'النرد الطويل: يبدأ الاثنان من الرأس نفسه ويسيرن في اتجاه واحد. يخرج من الرأس حجر واحد في الدور. لا يُسمح بالضرب. عندما تكون كلها في البيت تُخرجها.';

  @override
  String get rulesNardyWin => 'يفوز من يُخرج كل أحجاره أولًا.';

  @override
  String get rulesNardySixPrime => 'لا يمكنك إغلاق ست نقاط متتالية ما لم يتجاوزها حجر واحد للخصم على الأقل.';

  @override
  String get nardyRoll => 'ارمِ النرد';

  @override
  String get nardySkipTurn => 'تخطَّ الدور';

  @override
  String get nardyUndoMove => 'تراجع';

  @override
  String get nardyDoneTurn => 'تم';

  @override
  String get nardyAutoConfirm => 'تأكيد تلقائي';

  @override
  String get nardyAutoConfirmHint => 'تمرير الدور تلقائياً بعد كل النقلات';

  @override
  String get nardyLayoutToggle => 'تغيير الترتيب';

  @override
  String get nardyNoMoves => 'لا توجد نقلات';

  @override
  String get nardyYourRoll => 'رميتك';

  @override
  String get nardyPipsShort => 'المتبقي:';

  @override
  String get nardyYouWonMars => 'فزت — مارس!';

  @override
  String get nardyYouLostMars => 'خسارة — مارس';

  @override
  String get rulesNardyOfflineBot => 'دون اتصال: مباراة ضد البوت.';

  @override
  String rulesUnoPlayers(int players) {
    return 'اللاعبون: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'اللعب ضد روبوت بدون حد زمني للدور.';

  @override
  String get rulesUnoIntro => 'يوزَّع على كل لاعب 7 بطاقات. العب بطاقة من نفس اللون أو نفس القيمة (رقم أو نفس الإجراء).';

  @override
  String get rulesUnoPlay => 'التخطي — يفقد التالي دوره. عكس الاتجاه مع لاعبين يعمل كتخطي. تُكدَّس +2 على +2 فقط و+4 على +4 فقط: تتراكم العقوبة (بطاقتا +2 تجعل التالي يسحب 4). لا يجوز وضع +2 على +4. من لا يرد يسحب الكومة كلها ويفقد دوره. ورقتان متطابقتان غير سوداوين (مثل ثمانيتين صفراوين) تُرميان معًا: العب واحدة فتخرج التوأم تلقائيًا.';

  @override
  String get rulesUnoWild => 'البطاقة السوداء تختار لونًا جديدًا. بعد +4 يسحب التالي 4 بطاقات أو يلعب +4 آخر.';

  @override
  String get rulesUnoDraw => 'في دورك يمكنك سحب بطاقة حتى لو كانت لديك بطاقة صالحة. إن ناسبت المسحوبة، العبها فورًا أو احتفظ بها ومرّر الدور.';

  @override
  String get rulesUnoWin => 'اثنان حتى 100 نقطة، و3+ حتى 200. وتُربَح الجولة بتفريغ اليد.';

  @override
  String get rulesUnoCall => 'عند بقاء ورقة واحدة اضغط «أونو!» فورًا. يمكن للآخرين الإمساك بك لنسيان أونو بعد ثانية واحدة فقط — حينها تسحب ورقتين.';

  @override
  String get rulesUnoScoring => 'من يفرّغ يده أولًا يفوز بالجولة ويحصل على نقاط بطاقات الخصوم: الأرقام بقيمتها، الإجراءات 20، السوداء 50. اثنان حتى 100، و3+ حتى 200.';

  @override
  String get unoColorRed => 'أحمر';

  @override
  String get unoColorYellow => 'أصفر';

  @override
  String get unoColorGreen => 'أخضر';

  @override
  String get unoColorBlue => 'أزرق';

  @override
  String get unoDraw => 'اسحب';

  @override
  String get unoKeep => 'احتفظ';

  @override
  String get unoSayUno => 'أونو!';

  @override
  String get unoChallengeUno => 'تحدي أونو';

  @override
  String get unoChallengeWd4 => 'تحدي +4';

  @override
  String get unoChooseColor => 'اختر لونًا';

  @override
  String get unoDrawPile => 'كومة السحب';

  @override
  String get unoDiscardPile => 'كومة الرمي';

  @override
  String unoCardsCount(int count) {
    return 'البطاقات: $count';
  }

  @override
  String unoScore(int score) {
    return 'النقاط: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return 'الجولة $round · حتى $target';
  }

  @override
  String get unoYourTurn => 'دورك';

  @override
  String get unoWaitingTurn => 'دور الخصم';

  @override
  String get unoChooseColorHint => 'اختر لونًا للبطاقة السوداء';

  @override
  String get unoWd4Hint => 'اسحب بطاقات الجزاء أو العب بطاقة مثلها';

  @override
  String get unoDrawnHint => 'العب البطاقة المسحوبة أو احتفظ بها';

  @override
  String get unoPlayHint => 'العب بطاقة أو اسحب من الرزمة';

  @override
  String get unoDrawHint => 'يمكنك سحب بطاقة من الرزمة';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count بطاقات',
      one: '+$count بطاقات',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'فزت بالمباراة!';

  @override
  String get unoYouLost => 'انتهت المباراة';

  @override
  String get unoYouLostTimeout => 'لقد خسرت بسبب الوقت';

  @override
  String unoWinner(String name) {
    return 'الفائز: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name يفوز بالجولة';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'التالي';

  @override
  String get unoRoundScoresTitle => 'نقاط الجولة';

  @override
  String get unoDirectionClockwise => 'مع عقارب الساعة';

  @override
  String get unoDirectionCounterclockwise => 'عكس عقارب الساعة';

  @override
  String get unoErrStackSameOnly => 'يمكنك لعب +2 على +2 فقط، أو +4 على +4. لا يمكن وضع +2 على +4.';

  @override
  String get unoErrCatchTooEarly => 'انتظر ثانية — ما زال بإمكانهم قول أونو.';

  @override
  String get unoErrCallTooLate => 'لم يعد بإمكانك قول أونو. اللاعب التالي لعب بالفعل.';

  @override
  String get gamesInDevelopment => 'قيد التطوير';

  @override
  String rulesPokerPlayers(int players) {
    return 'اللاعبون: $players.';
  }

  @override
  String get rulesPokerIntro => 'تكساس هولدم. يحصل كل لاعب على ورقتين خاصتين؛ وتُوضع 5 أوراق مشتركة على الطاولة.';

  @override
  String get rulesPokerPlay => 'جولات المراهنة: ما قبل الفلوب، الفلوب، الترن والريفر. يمكنك الطي أو المعادلة أو الرهان أو الرفع.';

  @override
  String get rulesPokerWin => 'يفوز أفضل خمسة أوراق (خاصة + مشتركة) أو آخر لاعب يتبقى بعد الطي.';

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
  String get rulesPokerTable => 'تستمر الطاولة حتى يجمع لاعب واحد كل الرقائق. ترتفع الستائر كل 6–8 أيادٍ (ثنائي 8، ثلاثة 7، أربعة 6). الفائز يأخذ كامل وعاء الرهان، والباقون يخسرون رهانهم.';

  @override
  String get gamesRules => 'القواعد';

  @override
  String get gamesRulesTitle => 'قواعد اللعبة';

  @override
  String get gamesCreate => 'إنشاء لعبة';

  @override
  String get gamesJoin => 'انضمام';

  @override
  String get gamesOpponentTurn => 'دور المنافس';

  @override
  String get gamesCurrentGame => 'اللعبة الحالية';

  @override
  String get gamesInvitedYou => 'تمت دعوتك';

  @override
  String get gamesTurnTime => 'وقت الدور';

  @override
  String get gamesGridSize => 'حجم اللوحة';

  @override
  String get gamesSwapSides => 'تبديل الجانب';

  @override
  String get gamesNoCenter => 'بدون بداية من الوسط';

  @override
  String get gamesObservation => 'مشاهدة';

  @override
  String get gamesObservationHint => 'يمكنك المشاهدة حتى نهاية اللعبة';

  @override
  String get gamesFinishCurrentFirst => 'أنهِ لعبتك الحالية أولاً';

  @override
  String get gamesVariantClassic => 'كلاسيكي';

  @override
  String get gamesVariantGomoku => 'Gomoku';

  @override
  String get gamesVariantUltimate => 'Ultimate';

  @override
  String get gamesVariantMulti3 => '3 لاعبين';

  @override
  String get gamesVariantMulti4 => '4 لاعبين';

  @override
  String get gamesDurakModePodkidnoi => 'إضافة';

  @override
  String get gamesDurakModePerevodnoi => 'نقل';

  @override
  String get gamesDurakDeck24 => '24 ورقة';

  @override
  String get gamesDurakDeck36 => '36 ورقة';

  @override
  String get gamesDurakDeck52 => '52 ورقة';

  @override
  String rulesDurakMode(String mode) {
    return 'الوضع: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'اللاعبون: $players. المجموعة: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'العب ضد بوت بلا رهانات ولا مهلة زمنية.';

  @override
  String get rulesDurakAttack => 'المهاجم يلعب أوراقًا؛ والمدافع يرد (نفس النوع أعلى، أو ورقة رابحة). الورقة الرابحة تُرد فقط برابحة أعلى.';

  @override
  String get rulesDurakBeat => 'عندما تُرد كل الأوراق يقول المهاجم «بيتو» وتذهب إلى المهمل. وإلا يأخذ المدافع كل ما على الطاولة.';

  @override
  String get rulesDurakLoser => 'الخاسر من تبقى معه أوراق في النهاية — «الأحمق». هناك فائز واحد يأخذ الوعاء المتبقي. إذا غادر أحدهم تُقسَّم رهانه بالتساوي بين الباقين. في البداية يضع الجميع الرهان نفسه.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'اللاعبون $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Lobby $name';
  }

  @override
  String get lobbyMatchmake => 'الردهة';

  @override
  String get lobbyPrivateGame => 'لعبة خاصة';

  @override
  String get lobbySearchingOpponent => 'جارٍ البحث عن منافس…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'يبحثون عن هذه اللعبة: $count';
  }

  @override
  String get lobbyWaitingJoin => 'بانتظار أن يضغط أحد «ابحث عن لعبة» أو «انضمام»';

  @override
  String get lobbyInviteTitle => 'دعوة للعبة';

  @override
  String get lobbyInvitedToPlay => 'تمت دعوتك للعب';

  @override
  String get lobbyEnterGame => 'ادخل اللعبة';

  @override
  String get lobbyGone => 'الردهة لم تعد متاحة';

  @override
  String get lobbyInvite => 'دعوة';

  @override
  String get lobbyInviteSent => 'تم إرسال الدعوة';

  @override
  String get lobbyCopyLink => 'مشاركة رابط اللعبة';

  @override
  String get lobbyLinkCopied => 'تم نسخ الرابط';

  @override
  String get lobbyNoFriendsOnline => 'لا يوجد أصدقاء متصلون. شارك رابط اللعبة أعلاه أو انتظر حتى يتصل الأصدقاء.';

  @override
  String get gameBot => 'Bot';

  @override
  String get gameOpponent => 'المنافس';

  @override
  String get gameYou => 'أنت';

  @override
  String get gameYouWon => 'لقد فزت!';

  @override
  String get gameYouWonShort => 'لقد فزت';

  @override
  String get gameYouLost => 'لقد خسرت';

  @override
  String get gameYouWonOpponentLeft => 'لقد فزت — غادر المنافس';

  @override
  String get gameYouWonOpponentTimeout => 'لقد فزت — انتهى وقت المنافس';

  @override
  String get gameDraw => 'تعادل';

  @override
  String get gameExitTitle => 'مغادرة اللعبة';

  @override
  String get gameExitConfirm => 'إذا غادرت، ستخسر. هل تريد المغادرة؟';

  @override
  String get gameStay => 'البقاء';

  @override
  String get gameLeave => 'مغادرة';

  @override
  String get gameSurrender => 'استسلام';

  @override
  String get gameSurrenderTitle => 'استسلام؟';

  @override
  String get gameSurrenderConfirm => 'ستخسر الجولة وعملات الرهان.';

  @override
  String get gameOfferDraw => 'عرض التعادل';

  @override
  String get gameFlipBoard => 'اقلب الرقعة';

  @override
  String get gameReviewStart => 'إلى بداية المباراة';

  @override
  String get gameReviewPrev => 'نقلة للخلف';

  @override
  String get gameReviewNext => 'نقلة للأمام';

  @override
  String get gameReviewEnd => 'إلى الوضع الحالي';

  @override
  String get gameOfferDrawTitle => 'عرض التعادل؟';

  @override
  String get gameOfferDrawConfirm => 'يمكن لخصمك قبول التعادل أو رفضه.';

  @override
  String get gameAcceptDrawTitle => 'قبول التعادل؟';

  @override
  String get gameAcceptDrawConfirm => 'ستنتهي الجولة بالتعادل.';

  @override
  String get gameDrawOffered => 'الخصم يعرض التعادل';

  @override
  String get gameConnecting => 'جارٍ الاتصال باللعبة…';

  @override
  String get gameWaitingOpponent => 'بانتظار المنافس';

  @override
  String get gameRematchOffer => 'المنافس يعرض إعادة المباراة';

  @override
  String get gameRematchDeclined => 'رفض المنافس إعادة المباراة';

  @override
  String get gameRematch => 'لعبة جديدة';

  @override
  String get gameOtherOpponent => 'منافس آخر';

  @override
  String get gameSwapSidesAction => 'تبديل الجانب';

  @override
  String get gameWriteMessage => 'اكتب رسالة';

  @override
  String get chatsTitle => 'المحادثات';

  @override
  String get chatsEmpty => 'لا توجد محادثات بعد.\nاضغط الأيقونة أعلى اليمين لاختيار صديق وبدء محادثة.';

  @override
  String get chatsNewChat => 'محادثة جديدة';

  @override
  String get chatsNoMessages => 'لا توجد رسائل';

  @override
  String get chatsClearTitle => 'مسح المحادثة؟';

  @override
  String get chatsClearDesc => 'سيتم حذف المحادثة نهائيًا.';

  @override
  String get chatsClearConfirm => 'مسح';

  @override
  String get chatsBlockTitle => 'حظر هذا المستخدم؟';

  @override
  String get chatsBlockDesc => 'لن تتمكنا من مراسلة بعضكما. ستُحذف المحادثة والصداقة.';

  @override
  String get chatsBlockConfirm => 'حظر';

  @override
  String get chatsBlockedUsers => 'المستخدمون المحظورون';

  @override
  String get chatsUnblock => 'إلغاء الحظر';

  @override
  String get chatDialog => 'محادثة';

  @override
  String get chatEmpty => 'لا توجد رسائل بعد.\nأرسل الأولى.';

  @override
  String get chatMessageHint => 'رسالة';

  @override
  String get chatPaste => 'لصق';

  @override
  String get chatEmoji => 'رموز تعبيرية';

  @override
  String get chatBuyEmojiHint => 'اشترِ الرموز التعبيرية من المتجر في الشاشة الرئيسية';

  @override
  String get chatEditing => 'جارٍ التعديل';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'أمس';

  @override
  String get chatFriendsOnly => 'النص للأصدقاء فقط';

  @override
  String get emojiGroupEmotions => 'مشاعر';

  @override
  String get emojiGroupGame => 'ألعاب';

  @override
  String get emojiGroupFlags => 'أعلام';

  @override
  String get emojiGroupAnimals => 'حيوانات';

  @override
  String get emojiGroupFood => 'طعام';

  @override
  String get emojiGroupTravel => 'سفر';

  @override
  String get emojiGroupParty => 'احتفال';

  @override
  String get emojiGroupObjects => 'أشياء';

  @override
  String get friendsTitle => 'الأصدقاء';

  @override
  String get friendsTabFriends => 'الأصدقاء';

  @override
  String get friendsTabIncoming => 'الواردة';

  @override
  String get friendsTabOutgoing => 'الصادرة';

  @override
  String get friendsAdd => 'إضافة صديق';

  @override
  String get friendsRequestSent => 'تم إرسال الطلب';

  @override
  String get friendsFindTab => 'البحث عن صديق';

  @override
  String get friendsSearchHint => 'البحث باسم المستخدم';

  @override
  String get friendsSearchPrompt => 'استخدم البحث للعثور على أصدقاء جدد';

  @override
  String get friendsNothingFound => 'لم يُعثر على شيء';

  @override
  String get friendsEmpty => 'ليس لديك أصدقاء بعد';

  @override
  String get friendsSearchNoMatches => 'لا يوجد أصدقاء مطابقون للبحث';

  @override
  String get friendsIncomingSearchNoMatches => 'لا توجد طلبات واردة مطابقة للبحث';

  @override
  String get friendsOutgoingSearchNoMatches => 'لا توجد طلبات صادرة مطابقة للبحث';

  @override
  String get friendsNoIncoming => 'لا توجد طلبات واردة';

  @override
  String get friendsNoOutgoing => 'لا توجد طلبات صادرة';

  @override
  String get friendsAlreadyFriends => 'أنتما صديقان بالفعل';

  @override
  String get friendsRemoveTitle => 'إزالة من الأصدقاء؟';

  @override
  String get friendsRemoved => 'تمت الإزالة من الأصدقاء';

  @override
  String get friendsRequestAccepted => 'تم قبول الطلب';

  @override
  String get friendsRequestDeclined => 'تم رفض الطلب';

  @override
  String get friendsRequestCancelled => 'تم إلغاء الطلب';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profileSignInPrompt => 'سجّل الدخول إلى حسابك';

  @override
  String get profileSignInHint => 'لإعداد ملفك الشخصي';

  @override
  String get profileEdit => 'تعديل';

  @override
  String get profileCollections => 'المجموعات';

  @override
  String get profileAge => 'العمر';

  @override
  String get profileGender => 'الجنس';

  @override
  String get profileGenderUnset => 'غير محدد';

  @override
  String get profileGenderMale => 'ذكر';

  @override
  String get profileGenderFemale => 'أنثى';

  @override
  String get profileAvatar => 'الصورة الرمزية';

  @override
  String get profileUploadPhoto => 'رفع صورة';

  @override
  String get profileChangePhoto => 'تغيير الصورة الرمزية';

  @override
  String get shopTitle => 'المتجر';

  @override
  String get shopEmojis => 'رموز تعبيرية';

  @override
  String get shopEmojisSubtitle => 'رموز تعبيرية متحركة للمحادثة';

  @override
  String get shopCollections => 'المجموعات';

  @override
  String get shopCollectionsSubtitle => 'عرض الملف، الهدايا والدخل';

  @override
  String get shopStakes => 'الرهانات';

  @override
  String get shopStakesSubtitle => 'فتح رهانات أعلى';

  @override
  String get shopThemes => 'السمات';

  @override
  String get shopThemesSubtitle => 'مظهر مدفوع للتطبيق';

  @override
  String get shopEmojisHelp => 'رموز تعبيرية متحركة للدردشة. اشترِ مجموعة وأرسلها إلى الأصدقاء.';

  @override
  String get shopCollectionsHelp => 'يمكن بيع مجموعة جديدة أو عتيقة فقط: 80% من السعر إن كانت جديدة و300% من السعر إن كانت عتيقة. البالي والمتعَب والمتهالك لا تُباع.\n\nاجمع مجموعة من العناصر: تظهر في واجهة الملف ويمكن إهداؤها. كل عنصر يجلب عملات كل يوم، والمجموعة المكتملة تضيف مكافأة منفصلة.\n\nالدخل اليومي للعنصر يعتمد على الحالة ويُحسب من المبلغ المعتاد. الجديد يجلب 100%. البالي يجلب 60%. المتعب يجلب 40%. المتهالك يجلب 100%. العنصر العتيق يجلب 200%، أي ضعف الدخل اليومي المعتاد.\n\nمكافأة المجموعة المكتملة تبقى كما هي حتى تصبح المجموعة نفسها عتيقة. المجموعة عتيقة عندما يكون كل عنصر فيها عتيقًا: تصبح المكافأة عندها 300%، ثلاثة أضعاف المعتاد.\n\nالحالة تعتمد على مدة امتلاكك للعنصر. جديد — أول 7 أيام. بالٍ — من اليوم الثامن حتى شهرين. متعب — من شهرين إلى 6 أشهر. متهالك — من 6 أشهر إلى سنة. عتيق — بعد سنة.';

  @override
  String get shopStakesHelp => 'افتح رهانات أعلى. كلما ارتفع الرهان زادت الجائزة والربح.';

  @override
  String get shopThemesHelp => 'تُشترى سمة نيون مرة واحدة وتُحفظ في الحساب. بعد الشراء يمكن تفعيلها من الإعدادات. بدون شراء لا تُفعَّل السمة حتى على جهاز آخر. دون شبكة تبقى السمة المشتراة متاحة.';

  @override
  String get inventoryTitle => 'العناصر';

  @override
  String get inventoryEmpty => 'لا شيء هنا بعد — تصفّح المتجر';

  @override
  String get inventoryFrames => 'إطارات';

  @override
  String get inventoryThemes => 'السمات';

  @override
  String get inventoryClaim => 'استلام';

  @override
  String get inventorySell => 'بيع';

  @override
  String get inventoryGift => 'إهداء';

  @override
  String get messageEdited => 'معدّلة';

  @override
  String get messageDeleted => 'تم حذف الرسالة';

  @override
  String get photo => 'صورة';

  @override
  String get camera => 'الكاميرا';

  @override
  String get gallery => 'المعرض';

  @override
  String get connectionError => 'تعذّر الاتصال بالخادم.';

  @override
  String get serverError => 'خطأ في الخادم. يُرجى المحاولة لاحقًا.';

  @override
  String get sessionExpired => 'انتهت الجلسة. يُرجى تسجيل الدخول مجددًا.';

  @override
  String get errNoInternet => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get errTimeout => 'انتهت مهلة الطلب. يُرجى المحاولة مرة أخرى.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'لم يرد الخادم خلال $seconds ث. تحقق من الإنترنت واضغط «إعادة المحاولة».';
  }

  @override
  String get loadErrorTimeoutUnknown => 'لم يرد الخادم في الوقت المناسب. تحقق من الإنترنت واضغط «إعادة المحاولة».';

  @override
  String get loadErrorNoConnection => 'تعذر الاتصال بالخادم. تحقق من الإنترنت واضغط «إعادة المحاولة».';

  @override
  String get loadErrorUnavailable => 'الخادم غير متاح الآن. انتظر قليلًا واضغط «إعادة المحاولة».';

  @override
  String get loadErrorGeneric => 'لم يكتمل الطلب. اضغط «إعادة المحاولة». إذا استمر الخطأ، تحقق من الإنترنت.';

  @override
  String get errGamesUnavailable => 'الألعاب غير متاحة مؤقتًا';

  @override
  String get errSettingsSaveFailed => 'تعذّر حفظ الإعداد';

  @override
  String get errPushPermission => 'اسمح بالإشعارات في المتصفح أو إعدادات النظام.';

  @override
  String get balanceTitle => 'الرصيد';

  @override
  String get coinBronze => 'برونز';

  @override
  String get coinSilver => 'فضة';

  @override
  String get coinGold => 'ذهب';

  @override
  String get coinDiamond => 'ألماس';

  @override
  String get balanceZeroBronze => '0 برونز';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count برونز',
      one: '$count برونز',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فضة',
      one: '$count فضة',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ذهب',
      one: '$count ذهب',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ألماس',
      one: '$count ألماس',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/يوم';
  }

  @override
  String get balanceAbbrBronze => 'بر';

  @override
  String get balanceAbbrSilver => 'ف.';

  @override
  String get balanceAbbrGold => 'ذ.';

  @override
  String get commonBackHome => 'العودة إلى الرئيسية';

  @override
  String get commonCopied => 'تم النسخ';

  @override
  String get commonClear => 'مسح';

  @override
  String get commonTryLater => 'حاول مرة أخرى لاحقًا.';

  @override
  String get commonTryRefresh => 'جرّب تحديث الصفحة.';

  @override
  String get coinsTitle => 'العملات';

  @override
  String get coinsLoginReward => 'مكافأة تسجيل الدخول';

  @override
  String get coinsLoginAvailableToday => 'مكافأة اليوم متاحة';

  @override
  String get coinsLoginStreak => 'سلسلة تسجيل الدخول اليومية';

  @override
  String get coinsFriendReward => 'مكافأة الصديق';

  @override
  String get coinsTasks => 'المهام';

  @override
  String get coinsTasksSubtitle => 'مكافآت الملف الشخصي والأصدقاء والألعاب';

  @override
  String get coinsTasksRewards => 'هناك مكافآت جاهزة للاستلام';

  @override
  String coinsFriendRewardHint(String amount) {
    return '+$amount للتسجيل عبر رابطك';
  }

  @override
  String get coinsLoadRewardsFailed => 'تعذر تحميل المكافآت';

  @override
  String get coinsClaimReward => 'استلام المكافأة';

  @override
  String get coinsAlreadyClaimed => 'تم الاستلام مسبقًا';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · اليوم';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · يوم واحد متبقٍ';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · متبقٍ $remaining';
  }

  @override
  String get coinsInviteFriend => 'ادعُ صديقًا';

  @override
  String coinsInviteHint(String amount) {
    return '+$amount لكل من يسجّل عبر رابطك';
  }

  @override
  String get coinsCopyLink => 'نسخ الرابط';

  @override
  String get coinsHowItWorks => 'كيف يعمل';

  @override
  String get coinsHowStep1 => 'انسخ الرابط وأرسله إلى صديق';

  @override
  String get coinsHowStep2 => 'يسجّل الصديق عبر هذا الرابط';

  @override
  String coinsHowStep3(String amount) {
    return 'تحصل على $amount';
  }

  @override
  String get achievementsTitle => 'الإنجازات';

  @override
  String achievementsProgress(String progress) {
    return 'التقدم: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'تم الحصول على الإطار';

  @override
  String get achievementsClaimed => 'تم الحصول عليه';

  @override
  String get achievementsOpenFrame => 'فتح الإطار';

  @override
  String friendsRemoveConfirm(String name) {
    return 'هل أنت متأكد أنك تريد إزالة $name من الأصدقاء؟';
  }

  @override
  String get friendsRemoveConfirmAction => 'إزالة';

  @override
  String get friendsRemove => 'إزالة من الأصدقاء';

  @override
  String get friendsAcceptRequest => 'قبول الطلب';

  @override
  String get friendsDeclineRequest => 'رفض الطلب';

  @override
  String get friendsCancelRequest => 'إلغاء الطلب';

  @override
  String get friendsSendRequest => 'إرسال طلب صداقة';

  @override
  String get friendsRequestAlreadySent => 'تم إرسال الطلب مسبقًا';

  @override
  String get friendsIncomingStatus => 'طلب وارد';

  @override
  String get friendsOutgoingStatus => 'طلب صادر';

  @override
  String get friendsNotFriends => 'ليسا صديقين';

  @override
  String get friendsCollapseSearch => 'طي البحث';

  @override
  String get friendsExpandSearch => 'إظهار البحث';

  @override
  String get friendsLoadFailed => 'تعذر تحميل الأصدقاء';

  @override
  String friendsSince(String date) {
    return 'أصدقاء منذ: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'طلب وارد: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'طلب صادر: $date';
  }

  @override
  String get userInfoTitle => 'معلومات المستخدم';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age سنة',
      many: '$age سنة',
      few: '$age سنوات',
      two: 'سنتان',
      one: 'سنة واحدة',
      zero: '$age سنة',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'شراء';

  @override
  String get shopBuyTitle => 'شراء؟';

  @override
  String get shopBuyStakeTitle => 'شراء الرهان؟';

  @override
  String get shopBuyEmojiTitle => 'شراء الرمز التعبيري؟';

  @override
  String get shopBuyCollectionTitle => 'شراء المجموعة؟';

  @override
  String shopPrice(String price) {
    return 'السعر: $price';
  }

  @override
  String get shopOwned => 'تم الشراء';

  @override
  String get shopHave => 'لديك';

  @override
  String get shopEmpty => 'فارغ حتى الآن';

  @override
  String shopPurchased(String title) {
    return 'تم شراء $title';
  }

  @override
  String get shopEmojiUses => 'تحصل على: 10 استخدامات';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 استخدامات';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 استخدامات';
  }

  @override
  String get shopBuyTen => 'شراء · 10 قطع';

  @override
  String shopDailyIncome(String amount) {
    return 'الدخل: $amount';
  }

  @override
  String get shopBuyOnce => 'شراء لمرة واحدة';

  @override
  String get shopSellRefund => 'البيع يعتمد على حالة المجموعة';

  @override
  String get collectionConditionNew => 'جديد';

  @override
  String get collectionConditionWorn => 'بالٍ';

  @override
  String get collectionConditionTired => 'متعب';

  @override
  String get collectionConditionShabby => 'رث';

  @override
  String get collectionConditionVintage => 'عتيق';

  @override
  String shopCollectionAdded(String title) {
    return 'أُضيف $title إلى الملف الشخصي';
  }

  @override
  String shopSetBonus(int percent) {
    return 'مكافأة المجموعة +$percent%';
  }

  @override
  String get shopSetComplete => 'مكتمل';

  @override
  String shopSetProgress(int owned, int total) {
    return 'مجموع · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'بيع؟';

  @override
  String inventorySellDesc(String amount) {
    return 'ستحصل على $amount';
  }

  @override
  String get inventoryCollectionNotSellable => 'يمكن بيع مجموعة جديدة أو عتيقة فقط.';

  @override
  String get inventoryCollectionNotSellableTitle => 'لا يمكن البيع';

  @override
  String get inventoryCollectionNotSellableHint => 'يمكن بيع غرض جديد أو عتيق فقط. استخدم إكسيراً لتغيير حالته.';

  @override
  String inventorySold(String amount) {
    return 'تم البيع: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'أضف أصدقاء أولًا';

  @override
  String get inventoryGiftTitle => 'إهداء المجموعة؟';

  @override
  String inventoryGiftDesc(String title, String name) {
    return 'إهداء «$title» إلى $name؟';
  }

  @override
  String inventoryGifted(String title) {
    return 'تم الإهداء: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'اللاعب يمتلك هذا العنصر بالفعل';

  @override
  String get inventoryGiftSelf => 'لا يمكنك إهداء نفسك';

  @override
  String get inventoryGiftNotOwned => 'هذا العنصر ليس في مخزونك';

  @override
  String get inventoryLoadFailed => 'تعذر تحميل العناصر';

  @override
  String get inventoryNoCollections => 'لا توجد مجموعات — اشترِ من المتجر';

  @override
  String get inventoryNoEmojis => 'لا توجد رموز تعبيرية — اشترِ من المتجر';

  @override
  String get inventoryNoFrames => 'لا توجد إطارات — اربح 10 مباريات دوري (إنجازات)';

  @override
  String get inventoryNoThemes => 'لا توجد سمات مشتراة — راجع المتجر';

  @override
  String get inventoryNoStakes => 'لا رهانات مشتراة';

  @override
  String inventoryEmojiLeft(int count) {
    return 'متبقٍ $count';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'الدخل: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'دخل الغد: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'جاهز';

  @override
  String get inventoryIncomeTomorrowLabel => 'غدًا';

  @override
  String inventoryStakeGold(String amount) {
    return 'يمكنك المراهنة بـ $amount ذهب';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return 'يمكنك المراهنة بـ $amount فضة';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return 'تم الاستلام +$amount';
  }

  @override
  String get chatsLoadFailed => 'تعذر تحميل المحادثات';

  @override
  String get chatsLoadListFailed => 'تعذر تحميل القائمة';

  @override
  String get chatsBlockedEmpty => 'القائمة فارغة';

  @override
  String chatsBlockedAt(String date) {
    return 'محظور: $date';
  }

  @override
  String get chatsCreateFailed => 'تعذر إنشاء المحادثة';

  @override
  String get chatsNeedFriendsFirst => 'أضف أصدقاء أولًا، ثم يمكنك فتح محادثة.';

  @override
  String get chatsFriendsNotFound => 'لم يُعثر على أصدقاء';

  @override
  String get chatsFindFriendHint => 'ابحث عن صديق بالاسم المستعار';

  @override
  String get chatsSelectChat => 'اختر محادثة';

  @override
  String get chatsSelectHint => 'اختر حوارًا من القائمة على اليسار';

  @override
  String get chatEditFailed => 'تعذر تعديل الرسالة';

  @override
  String get chatSendFailed => 'تعذر إرسال الرسالة';

  @override
  String get chatDeleteFailed => 'تعذر حذف الرسالة';

  @override
  String get chatEmojiSendFailed => 'تعذر إرسال الرمز التعبيري';

  @override
  String get chatLoadFailed => 'تعذر تحميل الرسائل';

  @override
  String get chatBackToGame => 'العودة إلى اللعبة';

  @override
  String get chatBackToChats => 'العودة إلى المحادثات';

  @override
  String get chatActions => 'إجراءات المحادثة';

  @override
  String get chatAutoTranslate => 'ترجمة تلقائية';

  @override
  String get chatScrollToEnd => 'إلى نهاية المحادثة';

  @override
  String chatReplyingTo(String name) {
    return 'رد على $name';
  }

  @override
  String get chatGift => 'هدية';

  @override
  String get chatCollection => 'مجموعة';

  @override
  String get chatGiftCollection => 'هدية · مجموعة';

  @override
  String get chatThisUser => 'هذا المستخدم';

  @override
  String get gamesLobbyLoadFailed => 'تعذر تحميل اللوبي.';

  @override
  String get gamesTapChangeStake => 'اضغط لتغيير الرهان';

  @override
  String get gamesTapChangeTurnTime => 'اضغط لتغيير وقت الدور';

  @override
  String get gamesTapChangeGrid => 'اضغط لتغيير حجم الشبكة';

  @override
  String get gamesSwapSidesHint => 'قد يصبح O حرف X بعد الحركة الأولى';

  @override
  String get gamesNoCenterHint => 'الحركة الأولى لا يمكن أن تكون في الوسط';

  @override
  String get lobbyInviteSentShort => 'تم الإرسال';

  @override
  String get lobbySearchShort => 'بحث';

  @override
  String get lobbySearchPlayers => 'البحث عن لاعبين';

  @override
  String get lobbyInviteDeclinedShort => 'مرفوض';

  @override
  String get lobbyInvitesSentWaiting => 'تم إرسال الدعوات. بانتظار الرد.';

  @override
  String get lobbyLinkCopiedHint => 'الصقه في محادثة أو رسالة لصديق';

  @override
  String get lobbyCopyLinkHint => 'نسخ الرابط إلى الحافظة';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name يدعوك للعب $game';
  }

  @override
  String gameOpponentWon(String name) {
    return 'فاز $name';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'انتهى الوقت. فاز $name';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds ث';
  }

  @override
  String get adminTitle => 'الإدارة';

  @override
  String get tournamentsTitle => 'البطولات';

  @override
  String get profileAgeInvalid => 'أدخل عمرًا من 1 إلى 111';

  @override
  String get profileSaveFailed => 'تعذر حفظ الملف الشخصي';

  @override
  String get profileNameHint => 'حروف لاتينية وأرقام و_ حتى 10 أحرف';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => 'من 1 إلى 111';

  @override
  String get profileAboutHint => 'حتى 100 حرف (اختياري)';

  @override
  String get profileProcessingPhoto => 'جاري معالجة الصورة…';

  @override
  String get profileCropTitle => 'اختر منطقة الصورة الرمزية';

  @override
  String get profileCropHint => 'كبّر وحرّك الصورة';

  @override
  String get profileApply => 'تطبيق';

  @override
  String get profilePreparing => 'جاري التحضير…';

  @override
  String get profileGalleryTitle => 'الصور';

  @override
  String get profileGalleryAdd => 'إضافة صورة';

  @override
  String get profileMakePrimary => 'تعيين كصورة رئيسية';

  @override
  String get profilePhotoDelete => 'حذف الصورة';

  @override
  String get profilePhotosLimit => 'يمكنك رفع 3 صور كحد أقصى';

  @override
  String get profilePhotosEmpty => 'لا توجد صور بعد';

  @override
  String get profilePhotoUploadFailed => 'تعذر رفع الصورة';

  @override
  String get profilePhotoDeleteFailed => 'تعذر حذف الصورة';

  @override
  String get profilePhotoTooLarge => 'الصورة كبيرة جداً';

  @override
  String get profileSetPrimaryFailed => 'تعذر تعيينها كصورة رئيسية';

  @override
  String timeSecondsShort(int seconds) {
    return '$seconds ث';
  }

  @override
  String get timeOneMin => '1 د';

  @override
  String get timeTenMin => '10 د';

  @override
  String rulesIntro(String grid) {
    return 'إكس-أو على لوحة $grid. بالتناوب، ويبدأ X.';
  }

  @override
  String rulesWin(int n) {
    return 'الفوز: صفّ $n أفقياً أو عمودياً أو قطرياً.';
  }

  @override
  String get rulesNoTimeLimit => 'لا يوجد حد زمني لكل نقلة.';

  @override
  String rulesTurnTime(String time) {
    return 'وقت النقلة: $time. انتهاء الوقت يعني الخسارة.';
  }

  @override
  String rulesStake(String stake) {
    return 'الرهان: $stake.';
  }

  @override
  String get lossReasonTimeout => 'انتهى الوقت';

  @override
  String get lossReasonSurrender => 'استسلمت';

  @override
  String get lossReasonCheckmate => 'كش ملك';

  @override
  String get lossReasonNoMoves => 'لا حركات';

  @override
  String get lossReasonGiveaway => 'بقيت أحجار';

  @override
  String get lossReasonCorners => 'الزوايا فارغة';

  @override
  String get lossReasonOpponentOut => 'خرج الخصم';

  @override
  String get lossReasonFool => 'أنت الأحمق';

  @override
  String get lossReasonShips => 'غرقت السفن';

  @override
  String get lossReasonLine => 'ثلاثة في صف';

  @override
  String get lossReasonNardy => 'أخرج الخصم أحجاره';

  @override
  String get lossReasonChips => 'نفدت الرقائق';

  @override
  String get rulesSwap => 'تبديل الجوانب: يمكن لـ O التبادل مع X بعد أول نقلة لـ X.';

  @override
  String get rulesNoCenter => 'منع الوسط: لا يمكن لـ X اللعب في الوسط في النقلة الأولى.';

  @override
  String get collectionSetLegends => 'أساطير';

  @override
  String get collectionSetSpace => 'الفضاء';

  @override
  String get collectionSetGems => 'جواهر';

  @override
  String get collectionSetParty => 'احتفال';

  @override
  String get collectionSetNature => 'الطبيعة';

  @override
  String get collectionSetAdventures => 'مغامرات';

  @override
  String collectionCardMeta(String amount) {
    return 'مجموعة · واجهة · هدية · بيع · +$amount';
  }

  @override
  String get coinsDayOne => 'يوم';

  @override
  String get coinsDayFew => 'أيام';

  @override
  String get coinsDayMany => 'أيام';

  @override
  String get giftFriendTitle => 'أهدِ صديقاً';

  @override
  String photoCount(int count) {
    return 'صورة ($count)';
  }

  @override
  String photoCountWithText(int count, String text) {
    return 'صورة ($count): $text';
  }

  @override
  String photoWithText(String text) {
    return 'صورة: $text';
  }

  @override
  String shopEmojiGroupMeta(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count رموز · $price',
      one: '$count رموز · $price',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'توسيع اللوحة';

  @override
  String get chatsCollapsePanel => 'طي اللوحة';

  @override
  String get chatReplySourceMissing => 'لم يتم العثور على الرسالة الأصلية';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'رهان $n فضة',
      one: 'رهان $n فضة',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'رهان $n ذهب',
      one: 'رهان $n ذهب',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يفتح الرهان بـ $n فضة',
      one: 'يفتح الرهان بـ $n فضة',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'يفتح الرهان بـ $n ذهب',
      one: 'يفتح الرهان بـ $n ذهب',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'لنفسك';

  @override
  String get chatReplyPeer => 'للمحاور';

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
  String get statsTitle => 'الإحصائيات';

  @override
  String get statsLoadFailed => 'تعذر تحميل الإحصائيات';

  @override
  String get statsAllGames => 'كل الألعاب';

  @override
  String get statsEmptyTitle => 'لا توجد مباريات بعد';

  @override
  String get statsEmptyHint => 'العب لعبتك الأولى لترى الإحصائيات هنا.';

  @override
  String get statsWins => 'انتصارات';

  @override
  String get statsDraws => 'تعادل';

  @override
  String get statsLosses => 'هزائم';

  @override
  String get statsWinRate => 'نسبة الفوز';

  @override
  String get statsTopWon => 'أكثر الانتصارات ضد';

  @override
  String get statsTopDrawn => 'أكثر التعادلات مع';

  @override
  String get statsTopLost => 'أكثر الهزائم أمام';

  @override
  String get statsTimePlayed => 'وقت اللعب';

  @override
  String get statsYourScore => 'نتيجتك';

  @override
  String get profileShowStats => 'إظهار الإحصائيات';

  @override
  String get statsDurationZeroMinutes => '0 د';

  @override
  String get gameYouWonOpponentForfeit => 'استسلم الخصم. لقد فزت!';

  @override
  String get lobbyLeaveTitle => 'مغادرة الردهة؟';

  @override
  String get lobbyLeaveConfirm => 'سيتم حذف الردهة بعد المغادرة. سيتلقى الأصدقاء المدعوون رفضًا.';

  @override
  String get lobbyLeave => 'مغادرة';

  @override
  String statsDurationHours(int hours) {
    return '$hours س';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours س $minutes د';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'استسلمت. فاز $name';
  }

  @override
  String get supportTitle => 'الدعم';

  @override
  String get supportUnavailable => 'الدعم غير متاح';

  @override
  String get supportOpenFailed => 'تعذر فتح محادثة الدعم';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'تم إضافة $amount عملة إلى رصيدك',
      one: 'تم إضافة $amount عملة إلى رصيدك',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'تم خصم $amount عملة',
      one: 'تم خصم $amount عملة',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'تم إضافة عملات إلى رصيدك';

  @override
  String get coinsClaim => 'استلام';

  @override
  String get durakActionPass => 'تمرير';

  @override
  String get durakRoleTook => 'أخذ';

  @override
  String get durakRoleBeats => 'يرد';

  @override
  String get durakRoleThrowIn => 'إضافة';

  @override
  String get durakRoleTurn => 'دور';

  @override
  String get durakRoleDefends => 'يدافع';

  @override
  String get durakStatusTaking => 'آخذ';

  @override
  String get durakHintDefenderTurn => 'دور المدافع';

  @override
  String get gameYouEliminated => 'تم إقصاؤك';

  @override
  String gameYouPlaced(int place) {
    return 'حلت في المركز $place';
  }

  @override
  String get gameOverNeutral => 'انتهت اللعبة';

  @override
  String gameTurnOf(String name) {
    return 'دور $name';
  }

  @override
  String get chatGroupTooltip => 'دردشة المجموعة';

  @override
  String get lobbyChatNotReady => 'دردشة الردهة غير جاهزة بعد';

  @override
  String get chatsGroupChat => 'دردشة جماعية';

  @override
  String chatsMembersCount(int count) {
    return 'الأعضاء: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count أشخاص';
  }

  @override
  String get chatsYouSuffix => '(أنت)';

  @override
  String get chatTitleDurak3 => 'دوراك · 3 لاعبين';

  @override
  String get chatTitleDurak4 => 'دوراك · 4 لاعبين';

  @override
  String get rulesTttUltimate => 'ألتيميت: تسع لوحات 3×3. النقلة ترسل الخصم إلى تلك اللوحة. الفوز بخط على اللوحة الكبرى.';

  @override
  String get rulesTttMulti3 => '3 لاعبين: لوحة 3×3 وثلاثة لاعبين (X، O، △). أكمل خطًا برموزك للفوز.';

  @override
  String get rulesTttMulti4 => '4 لاعبين: لوحة 4×4 وأربعة لاعبين (X، O، △، □). أكمل خطًا برموزك للفوز.';

  @override
  String get adminUsersTab => 'المستخدمون';

  @override
  String get adminSupportTab => 'الدعم';

  @override
  String get adminSearchHint => 'ابحث بالبريد أو الاسم';

  @override
  String get adminRoleAdmins => 'المسؤولون';

  @override
  String get adminRoleUsers => 'المستخدمون';

  @override
  String get adminRoleAll => 'كل الأدوار';

  @override
  String get adminStatusFrozen => 'مجمّدون';

  @override
  String get adminStatusActive => 'نشطون';

  @override
  String get adminStatusAny => 'أي حالة';

  @override
  String get adminOrderDesc => 'تنازلي';

  @override
  String get adminOrderAsc => 'تصاعدي';

  @override
  String adminLoadFailed(String error) {
    return 'تعذر التحميل: $error';
  }

  @override
  String get adminUsersEmpty => 'لا مستخدمين';

  @override
  String get adminSortLastSeen => 'حسب آخر زيارة';

  @override
  String get adminSortEmail => 'حسب البريد';

  @override
  String get adminSortCreated => 'حسب تاريخ التسجيل';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount برونز';
  }

  @override
  String get adminRevokeAdmin => 'إزالة المسؤول';

  @override
  String get adminGrantAdmin => 'جعله مسؤولاً';

  @override
  String get adminAdminRevoked => 'أُزيلت صلاحيات المسؤول';

  @override
  String get adminAdminGranted => 'مُنحت صلاحيات المسؤول';

  @override
  String get adminGrantCoins => 'منح عملات';

  @override
  String get adminWriteSupport => 'الكتابة كدعم';

  @override
  String get adminUnfreeze => 'إلغاء التجميد';

  @override
  String get adminFreeze => 'تجميد';

  @override
  String get adminUnfrozen => 'أُلغي التجميد';

  @override
  String get adminFrozenDone => 'تم التجميد';

  @override
  String get adminResetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get adminCoinsAmountHint => 'الكمية (السالب = خصم)';

  @override
  String get adminReasonOptional => 'السبب (اختياري)';

  @override
  String get adminGrantSent => 'أُرسلت البطاقة إلى دردشة الدعم';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'خُصم $amount من البرونز',
      one: 'خُصم $amount من البرونز',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'منح';

  @override
  String get adminNewPasswordHint => 'كلمة مرور جديدة (6 على الأقل)';

  @override
  String get adminPasswordReset => 'أُعيد تعيين كلمة المرور';

  @override
  String get adminResetVerb => 'إعادة تعيين';

  @override
  String adminShortError(String error) {
    return 'خطأ: $error';
  }

  @override
  String get adminSupportEmpty => 'لا طلبات دعم';

  @override
  String get adminUserFallback => 'مستخدم';

  @override
  String get apiErrTooManyRequests => 'طلبات كثيرة جدًا. حاول لاحقًا.';

  @override
  String get apiErrMoveConflict => 'تعارض في النقلة. أعد المحاولة.';

  @override
  String get shopElixirs => 'Elixirs';

  @override
  String get shopElixirsSubtitle => 'Rejuvenate, age, or speed up collections';

  @override
  String get shopElixirsHelp => 'Three shelves: rejuvenation, aging, and acceleration. Each has six elixirs, one per collection set. An elixir works only on its own set.\n\nRejuvenation makes a collection one step newer, and never newer than new. Aging makes it one step older, and never older than shabby. Acceleration is only for a shabby item: three months left until vintage, once. An elixir never grants vintage by itself.\n\nA bought elixir stays in Items. Use it from the collection card or from the elixir card. Each use spends one.';

  @override
  String get elixirGroupRejuvenate => 'تجديد';

  @override
  String get elixirGroupAge => 'تقادم';

  @override
  String get elixirGroupAccelerate => 'تسريع';

  @override
  String get elixirEffectRejuvenate => 'تجديد';

  @override
  String get elixirEffectAge => 'تقادم';

  @override
  String get elixirEffectAccelerate => 'تسريع';

  @override
  String get elixirAdjCelebration => 'احتفالي';

  @override
  String get elixirAdjNature => 'طبيعي';

  @override
  String get elixirAdjLegends => 'أسطوري';

  @override
  String get elixirAdjCosmic => 'كوني';

  @override
  String get elixirAdjAdventure => 'مغامرة';

  @override
  String get elixirAdjJewels => 'ثمين';

  @override
  String elixirName(String adjective, String effect) {
    return 'إكسير $effect $adjective';
  }

  @override
  String get elixirHelpRejuvenate => 'Makes the collection one step newer. Not newer than new.';

  @override
  String get elixirHelpAge => 'Makes the collection one step older. Not older than shabby.';

  @override
  String get elixirHelpAccelerate => 'Shabby only. Three months left until vintage, once.';

  @override
  String get elixirUseRejuvenate => 'تجديد';

  @override
  String get elixirUseAge => 'تقادم';

  @override
  String get elixirUseAccelerate => 'تسريع';

  @override
  String get elixirUse => 'استخدام';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      one: '$count يوم',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      one: '$count ساعة',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      one: '$count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String elixirSetOnly(String set) {
    return 'Only the $set set.';
  }

  @override
  String get elixirPickCollection => 'Choose a collection';

  @override
  String get elixirNoTarget => 'No collection in this set can take this elixir';

  @override
  String get elixirApplied => 'Elixir applied';

  @override
  String get elixirConfirmTitle => 'Use this elixir?';

  @override
  String elixirConfirmBody(String elixir, String collection) {
    return '$elixir\n$collection';
  }

  @override
  String get inventoryNoElixirs => 'No elixirs — buy them in the shop';

  @override
  String get elixirNotApplicable => 'This elixir cannot change that collection right now';

  @override
  String get elixirWrongSet => 'This elixir is for another set';

  @override
  String get elixirNotOwned => 'You do not have this elixir';

  @override
  String collectionUntil(String state, String left) {
    return 'Until $state: $left';
  }

  @override
  String get collectionLeftSoon => 'less than a minute';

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
  String get statsRecentTitle => 'آخر المباريات';

  @override
  String get statsOutcomeWin => 'فوز';

  @override
  String get statsOutcomeLoss => 'خسارة';

  @override
  String get statsOutcomeDraw => 'تعادل';

  @override
  String get statsAllModes => 'كل الأوضاع';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'لعبة';

  @override
  String get statsSelectMode => 'الوضع';

  @override
  String get statsRecentEmpty => 'لا توجد مباريات بعد';

  @override
  String rulesPlayers(int players) {
    return 'اللاعبون: $players.';
  }

  @override
  String rulesMode(String mode) {
    return 'الوضع: $mode.';
  }

  @override
  String get gamesModeClassic => 'كلاسيكي';

  @override
  String rulesDeck(String deck) {
    return 'المجموعة: $deck.';
  }

  @override
  String get gamesPokerModeHoldem => 'تكساس هولدم';

  @override
  String get rulesStakeNone => 'بدون رهان.';

  @override
  String get rulesDominoSeaPair => 'دبلان في نقلة واحدة: إذا كان معك دبل كلٍّ من الطرفين المفتوحين، يمكنك وضعهما معاً، واحداً على كل طرف.';

  @override
  String get rulesDominoSeaLone => 'إذا بقيت معك قطعة 0-0 وحدها يُسجَّل 25، وإذا بقيت 6-6 وحدها يُسجَّل 50. إذا بقيت 0-0 و6-6 معاً فقط يُسجَّل 12.';

  @override
  String get rulesDominoSeaFast => 'اليد السريعة: إذا افتُتحت اليد بـ6-6 يُسجَّل لخاسرها 50 بالضبط، وإذا افتُتحت بـ0-0 يُسجَّل 75. لا يجوز الافتتاح بـ6-6 أو 0-0 إلا إذا كان لكل الخصوم رصيد مسجَّل. السمكة في اليد السريعة لا تُحتسب.';

  @override
  String get dominoPlayPair => 'دبلان';

  @override
  String get btEnableTitle => 'البلوتوث بالجوار';

  @override
  String get btIntroText => 'العب وتحدّث مع من حولك دون إنترنت. الهواتف تجد بعضها تلقائيًا.';

  @override
  String get btEnable => 'تشغيل البلوتوث';

  @override
  String get btDisable => 'إيقاف البلوتوث';

  @override
  String get btStarting => 'جارٍ تشغيل البلوتوث…';

  @override
  String get btBlockedPermission => 'يلزم السماح بالوصول إلى البلوتوث. اسمح للتطبيق بالعثور على الأجهزة القريبة، وعلى أندرويد اسمح بالموقع أيضًا: بدونه لا يسمح النظام بالبحث عن الأجهزة المجاورة.';

  @override
  String get btBlockedOff => 'البلوتوث متوقف. شغّله من الهاتف.';

  @override
  String get btBlockedUnsupported => 'البلوتوث غير متاح على هذا الجهاز.';

  @override
  String get btOpenSettings => 'فتح الإعدادات';

  @override
  String get btSearching => 'جارٍ البحث عن أشخاص بالجوار…';

  @override
  String get btSearchingHint => 'اطلب من صديقك فتح التطبيق وتشغيل وضع عدم الاتصال والبلوتوث.';

  @override
  String get btNearby => 'بالجوار';

  @override
  String get btAway => 'ليس بالجوار';

  @override
  String get btRoomEmpty => 'تنتقل الرسائل مباشرة من هاتف إلى هاتف وتُحفظ عليهما فقط.';

  @override
  String get btRoomAway => 'هذا الشخص ليس بالجوار. ستُرسل الرسالة عند ظهوره.';

  @override
  String get btOnLink => 'متصل';

  @override
  String get btRadioOffRoom => 'البلوتوث مغلق. شغّله على الجهاز.';

  @override
  String get btRoomQueued => 'هذا الشخص قريب. ستُرسل الرسالة عند فتح قناة.';

  @override
  String get btFriendWhenOnline => 'سيُرسل الطلب عندما تعود إلى الإنترنت.';

  @override
  String get btDeleteChat => 'حذف المحادثة';

  @override
  String get btPlay => 'عبر البلوتوث';

  @override
  String get btPlayBot => 'مع روبوت';

  @override
  String get btLobbyTitle => 'لعبة عبر البلوتوث';

  @override
  String get btLobbySearching => 'جارٍ البحث عن خصم بالجوار…';

  @override
  String get btLobbyHint => 'على خصمك فتح اللعبة نفسها والضغط على «عبر البلوتوث».';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'اللاعبون: $count من $max';
  }

  @override
  String get btLobbyStart => 'بدء اللعبة';

  @override
  String btLobbyWaitHost(String name) {
    return 'سيبدأ $name اللعبة';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name يبحث عن خصم في لعبة أخرى';
  }

  @override
  String get btLobbyFailed => 'تعذّر بدء اللعبة. حاول مرة أخرى.';

  @override
  String get btYou => 'أنت';

  @override
  String btPlayerLeft(String name) {
    return 'غادر $name اللعبة';
  }

  @override
  String btPlayerWaiting(String name) {
    return 'انقطع الاتصال مع $name. ننتظر…';
  }

  @override
  String btPlayerBack(String name) {
    return 'عاد $name إلى الاتصال';
  }

  @override
  String btHostLeft(String name) {
    return 'أُغلقت اللعبة: غادر $name';
  }

  @override
  String get btOfflineHint => 'مع الأصدقاء القريبين يمكنك اللعب والتحدث عبر البلوتوث.';

  @override
  String get gameNewGame => 'لعبة جديدة';

  @override
  String get onlineOfferTitle => 'وضع عدم الاتصال';

  @override
  String get onlineOfferBody => 'وضع عدم الاتصال مفعّل: بدون إنترنت يتوفر فقط Bluetooth واللعب ضد الروبوتات.';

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
  String get onlineGoOnlineNoServer => 'لا يوجد اتصال بالخادم.';

  @override
  String get petTitle => 'الحيوان الأليف';

  @override
  String get petClassBase => 'أساسي';

  @override
  String get petClassSmart => 'ذكي';

  @override
  String get petClassCheerful => 'مرح';

  @override
  String get petClassCunning => 'ماكر';

  @override
  String get petClassBold => 'جريء';

  @override
  String get petStageChick => 'فرخ';

  @override
  String get petStageAdult => 'بالغ';

  @override
  String get petStageWise => 'حكيم';

  @override
  String petHealthValue(int health) {
    return 'الصحة: $health';
  }

  @override
  String get petMoodHealthy => 'الحيوان نشيط وشبعان';

  @override
  String get petMoodTired => 'الحيوان متعب';

  @override
  String get petMoodWeak => 'ضعف الحيوان بسبب الإهمال';

  @override
  String get petBonusTitle => 'مكافأة الفوز';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'المباريات: $progress من 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'الذهب: $progress من 100 ($gold)';
  }

  @override
  String get petClassHint => 'يتغير الصف حسب الألعاب المفضلة: الشطرنج والداما ذكي، إكس أو وUNO مرح، دوراك والبوكر ماكر، معركة السفن والنرد والدومينو جريء.';

  @override
  String get petFeedTitle => 'الإطعام';

  @override
  String get petFeedBronze => 'برونز';

  @override
  String get petFeedSilver => 'فضة';

  @override
  String get petFeedGold => 'ذهب';

  @override
  String get petFeedAction => 'إطعام';

  @override
  String get petFeedConfirmTitle => 'إطعام الحيوان؟';

  @override
  String get petFeedConfirmBronze => 'إنفاق برونز واحد ورفع الصحة قليلاً؟';

  @override
  String get petFeedConfirmSilver => 'إنفاق فضة واحدة واستعادة الصحة؟';

  @override
  String get petFeedConfirmGold => 'إنفاق ذهب واحد: إيقاف الجوع وزيادة المكافأة؟';

  @override
  String get petFeedSuccess => 'تم إطعام الحيوان';

  @override
  String get petFeedOffline => 'لا يمكن الإطعام دون اتصال';

  @override
  String get petPeerHint => 'صف ومرحلة ومظهر حيوان هذا اللاعب';

  @override
  String petFindBronze(String amount) {
    return 'عثر الحيوان على $amount';
  }

  @override
  String petFindSilver(String amount) {
    return 'عثر الحيوان على $amount';
  }

  @override
  String petFindGold(String amount) {
    return 'عثر الحيوان على $amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'الحيوان: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Seasonal background effects';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => 'رسوم مبسطة';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'شغّله لإخفاء الثلج والجسيمات والعدسة والتأثيرات الثقيلة. أوقفه ليظهر خلفية الموسم مجددًا. يعمل تلقائيًا على الأجهزة الضعيفة';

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
  String get seasonLoadFailed => 'تعذر تحميل الموسم';
}
