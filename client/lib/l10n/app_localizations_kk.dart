import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'Басты бет';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navFriends => 'Достар';

  @override
  String get navChats => 'Чаттар';

  @override
  String get navGames => 'Ойындар';

  @override
  String get navSettings => 'Параметрлер';

  @override
  String get settingsTitle => 'Параметрлер';

  @override
  String get settingsLanguage => 'Тіл';

  @override
  String get settingsLanguageSystem => 'Жүйе бойынша';

  @override
  String get settingsThemeTitle => 'Тақырып';

  @override
  String get settingsThemeLight => 'Ашық';

  @override
  String get settingsThemeDusk => 'Іңір';

  @override
  String get settingsThemeNight => 'Түн';

  @override
  String get settingsThemeLightHint => 'Ашық фон және қара мәтін';

  @override
  String get settingsThemeDuskHint => 'Жылы қараңғы фон';

  @override
  String get settingsThemeNightHint => 'Салқын қараңғы фон';

  @override
  String get settingsThemeNeon => 'Неон';

  @override
  String get settingsThemeNeonHint => 'Киберпанк: циан және маджента';

  @override
  String get settingsThemeLocked => 'Жабық — алдымен теманы сатып алыңыз';

  @override
  String get settingsThemeNeedPurchase => 'Алдымен «Неон» темасын сатып алыңыз';

  @override
  String get settingsThemeBuyOffline => 'Теманы тек сервермен байланыс барда сатып алуға болады';

  @override
  String get settingsSoundTitle => 'Дыбыс';

  @override
  String get settingsSoundSubtitle => 'Ойындар және хабарландырулар';

  @override
  String get settingsSoundGames => 'Ойындар';

  @override
  String get settingsSoundNotifications => 'Хабарландырулар';

  @override
  String get settingsSoundTurn => 'Жүріс';

  @override
  String get settingsHapticsTitle => 'Діріл';

  @override
  String get settingsHapticsSubtitle => 'Басу, жеңіс, тарату және хабарландырулар';

  @override
  String get settingsGamepadTitle => 'Контроллер';

  @override
  String get settingsGamepadSubtitle => 'Мәзір мен партияларға арналған геймпад';

  @override
  String settingsGamepadConnected(String name) {
    return 'Қосылған: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'Геймпад табылмады. Контроллерді қосып, кез келген батырманы басыңыз.';

  @override
  String get settingsGamepadGenericName => 'Контроллер';

  @override
  String get settingsGamepadHelpNavigate => 'Навигация';

  @override
  String get settingsGamepadHelpConfirm => 'Таңдау';

  @override
  String get settingsGamepadHelpBack => 'Артқа';

  @override
  String get settingsGamepadHelpTabs => 'Қойындылар';

  @override
  String get settingsGamepadHelpPlay => 'Өріс пен қол курсоры: дойбы, крестик-нолик, теңіз шайқасы, дурак, уно, покер және нарды';

  @override
  String get settingsGamepadHelpCards => 'Карталар';

  @override
  String get settingsGamepadHelpKeyboard => 'Пернетақта';

  @override
  String get settingsGamepadHelpBalance => 'Баланс';

  @override
  String get settingsGamepadHelpLogout => 'Шығу';

  @override
  String get settingsGamepadHelpPage => 'Бет';

  @override
  String get settingsGamepadLayoutXbox => 'Xbox орналасуы';

  @override
  String get settingsGamepadLayoutPlayStation => 'PlayStation орналасуы';

  @override
  String get settingsGamepadLayoutNintendo => 'Nintendo орналасуы';

  @override
  String get gamepadKeyboardTitle => 'Пернетақта';

  @override
  String get gamepadKeyboardSpace => 'Бос орын';

  @override
  String get gamepadLegendConfirm => 'Таңдау';

  @override
  String get gamepadLegendBack => 'Артқа';

  @override
  String get gamepadLegendTabs => 'Қойындылар';

  @override
  String get gamepadLegendCycle => 'Өзгерту';

  @override
  String gamepadConnectedSnack(String name) {
    return 'Контроллер қосылды: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'Желі режимі';

  @override
  String get settingsOfflineModeSubtitle => 'Офлайн: ботпен бірден ойнау, ставкалар мен марапаттарсыз, чаттар мен достарсыз. Сатып алулар сақталады және онлайн режимде қолданылады. Онлайн — интернет бар кезде немесе пайдаланушы баптауы бойынша.';

  @override
  String get settingsModeOnline => 'Онлайн';

  @override
  String get settingsModeOffline => 'Офлайн';

  @override
  String get gamesAlternateStartsHint => 'Кезекпен кім партияны бастайды';

  @override
  String get rulesAlternateStarts => 'Кім бірінші жүретіні партиядан партияға ауысады.';

  @override
  String get offlineBadgeTooltip => 'Офлайн режим';

  @override
  String get offlineBadgeNoLink => 'Байланыс жоқ';

  @override
  String get offlineBadgeCanGoOnline => 'Байланыс бар — онлайнға өтуге болады';

  @override
  String get offlineModePopupTitle => 'Офлайн режим';

  @override
  String get offlineModePopupBody => 'Офлайн режим қосулы. Ставкалар мен марапаттарсыз ботпен ойнаңыз. Чаттар, достар және лобби жасырылған. Сатып алулар онлайн режимде қолданылады.';

  @override
  String get offlineModePopupSettings => 'Баптаулар';

  @override
  String get offlineModeOfferBody => 'Интернет жоқ немесе байланыс өте баяу. Офлайн режимді қосып, ботпен ойнауға болады.';

  @override
  String get offlineModeOfferAction => 'Офлайнды қосу';

  @override
  String get serverUnreachableTitle => 'Сервермен байланыс жоқ';

  @override
  String get serverUnreachableBody => 'Сервермен байланысу мүмкін болмай тұр. Интернетті тексеріп, қайталап көріңіз немесе офлайн режимге өтіңіз.';

  @override
  String get serverUnreachableGoOffline => 'Офлайнға өту';

  @override
  String get serverUnreachableStillDown => 'Байланыс әлі жоқ.';

  @override
  String get serverReachableAgain => 'Сервермен байланыс қалпына келді.';

  @override
  String get offlineOnlineOnlyHint => 'Онлайн режимде қолжетімді';

  @override
  String get gamesPlay => 'Ойнау';

  @override
  String get offlineGameTitle => 'Ботпен ойын';

  @override
  String get offlineGameHint => 'Ставкалар мен марапаттарсыз · тек офлайн';

  @override
  String get offlineBotWon => 'Бот жеңді';

  @override
  String get offlineBotThinking => 'Бот жүрісі…';

  @override
  String get offlinePlayAgain => 'Жаңа ойын';

  @override
  String offlineBotName(int n) {
    return 'Бот $n';
  }

  @override
  String get durakActionTake => 'Алу';

  @override
  String get durakActionAll => 'Барлығы';

  @override
  String get durakActionDone => 'Дайын';

  @override
  String get durakActionBito => 'Бита';

  @override
  String get durakHintDefend => 'Қорғаныңыз';

  @override
  String get durakHintDefendOrTransfer => 'Қорғаныңыз немесе ауыстырыңыз';

  @override
  String get durakHintOpponentDefends => 'Қарсылас қорғануда';

  @override
  String get durakHintThrowInFirst => 'Карта тастаңыз (бірінші соққыда макс. 5)';

  @override
  String get durakHintThrowIn => 'Карта тастаңыз немесе қорғанысты күтіңіз';

  @override
  String get durakHintOpponentThrows => 'Қарсылас тастайды';

  @override
  String get durakHintTakeFollow => 'Алғаннан кейін тастаңыз немесе «Дайын» басыңыз';

  @override
  String get durakHintOpponentTakeFollow => 'Қарсылас алғаннан кейін тастай алады';

  @override
  String get durakHintBito => 'Карта тастаңыз немесе «Бита» деңіз';

  @override
  String get durakHintOpponentBito => 'Қарсылас тастайды немесе «Бита» дейді';

  @override
  String get durakHintYourAttack => 'Сіздің жүріс — шабуылдаңыз';

  @override
  String get durakHintOpponentAttack => 'Қарсылас шабуылдауда';

  @override
  String get durakHintYouLost => 'Жеңілдіңіз — сіз дурак';

  @override
  String get durakHintDrawAllOut => 'Тең ойын — барлығы шықты';

  @override
  String get durakHintYouFinished => 'Сіз шықтыңыз — соңын күтеміз';

  @override
  String get durakFirstLeadYou => 'Сіз жүресіз';

  @override
  String get durakFirstLeadOpponent => 'Қарсылас жүреді';

  @override
  String get durakFirstLeadBot => 'Бот жүреді';

  @override
  String durakFirstLeadOf(String name) {
    return '$name жүреді';
  }

  @override
  String get durakFirstLeadReason => 'Кіші козырь';

  @override
  String get shopPurchaseQueued => 'Сатып алу сақталды — онлайн режимде қолданылады';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — сатып алу қолданылды';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — сатып алу қолданылмады: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'Тек достардан хабарлама';

  @override
  String get settingsFriendsOnlySubtitle => 'Достар емес адамдар тек эмодзи жібере алады. Спам кедергі жасаса, пайдаланушыны уақытша бұғаттаңыз.';

  @override
  String get settingsNotifications => 'Хабарландырулар';

  @override
  String get settingsPushChat => 'Чат';

  @override
  String get settingsPushFriends => 'Достар';

  @override
  String get settingsPushGames => 'Ойындар';

  @override
  String get settingsPushRewards => 'Марапаттар';

  @override
  String settingsAppVersion(String version) {
    return 'Нұсқа $version';
  }

  @override
  String get appUpdateTitle => 'Жаңарту қолжетімді';

  @override
  String get appUpdateBody => 'Қолданбаның жаңа нұсқасы қолжетімді. Жалғастыру үшін жаңартыңыз.';

  @override
  String get appUpdateWhatsNew => 'Жаңалықтар';

  @override
  String get appUpdateOk => 'Жаңарту';

  @override
  String get appUpdateLaterBanner => 'Осы ойыннан кейін қолданбаны жаңартамыз';

  @override
  String get loginTitle => 'Кіру';

  @override
  String get loginSubtitle => 'Email немесе логин мен құпия сөзді енгізіңіз';

  @override
  String get loginEmailLabel => 'Email немесе логин';

  @override
  String get loginPasswordLabel => 'Құпия сөз';

  @override
  String get loginSubmit => 'Кіру';

  @override
  String get loginNoAccount => 'Аккаунт жоқ па? Тіркелу';

  @override
  String get loginEmailRequired => 'Email немесе логин енгізіңіз';

  @override
  String get loginPasswordRequired => 'Құпия сөзді енгізіңіз';

  @override
  String get loginTooltip => 'Кіру';

  @override
  String get logoutTooltip => 'Шығу';

  @override
  String get registerTitle => 'Тіркелу';

  @override
  String get registerSubtitle => 'Ойнау үшін аккаунт жасаңыз';

  @override
  String get registerNameLabel => 'Аты (логин)';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'Құпия сөз';

  @override
  String get registerSubmit => 'Тіркелу';

  @override
  String get registerHaveAccount => 'Аккаунт бар ма? Кіру';

  @override
  String get registerNameRequired => 'Атын енгізіңіз';

  @override
  String get registerNameNoSpaces => 'Атта бос орын болмауы керек';

  @override
  String get registerNameMax => 'Ең көбі 20 таңба';

  @override
  String get registerNameHint => '20 таңбаға дейін';

  @override
  String get registerEmailRequired => 'Email енгізіңіз';

  @override
  String get registerEmailInvalid => 'Жарамсыз email';

  @override
  String get registerPasswordHint => 'Кемінде 6 таңба';

  @override
  String get registerPasswordMin => 'Құпия сөз кемінде 6 таңба болуы керек';

  @override
  String get commonCancel => 'Бас тарту';

  @override
  String get commonSave => 'Сақтау';

  @override
  String get commonDelete => 'Жою';

  @override
  String get commonEdit => 'Өңдеу';

  @override
  String get commonReply => 'Жауап беру';

  @override
  String get commonSend => 'Жіберу';

  @override
  String get commonClose => 'Жабу';

  @override
  String get openInApp => 'Қолданбада ашу';

  @override
  String get commonRetry => 'Қайталау';

  @override
  String get commonLoading => 'Жүктелуде…';

  @override
  String get commonError => 'Қате';

  @override
  String get commonOnline => 'желіде';

  @override
  String get commonOffline => 'желіде емес';

  @override
  String get commonOnlineCap => 'Онлайн';

  @override
  String get commonUser => 'Пайдаланушы';

  @override
  String get commonPlayer => 'Ойыншы';

  @override
  String get commonAboutMe => 'Өзім туралы';

  @override
  String get commonBack => 'Артқа';

  @override
  String get commonAccept => 'Қабылдау';

  @override
  String get commonDecline => 'Қабылдамау';

  @override
  String get commonCreating => 'Жасалуда…';

  @override
  String get commonSearching => 'Іздеу…';

  @override
  String get commonInsufficientCoins => 'Монета жеткіліксіз';

  @override
  String get commonNotFound => 'Табылмады';

  @override
  String get commonServerErrorShort => 'Сервер қатесі';

  @override
  String get commonForbidden => 'Қолжетімділік жоқ';

  @override
  String get commonUserBlocked => 'Пайдаланушы бұғатталған';

  @override
  String get commonUserNotFound => 'Пайдаланушы табылмады';

  @override
  String get commonGenericError => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get apiErrWrongGameType => 'Ойын түрі қате';

  @override
  String get apiErrWrongGameTypeOrState => 'Ойын түрі немесе күйі қате';

  @override
  String get apiErrLobbyFull => 'Лобби толы';

  @override
  String get apiErrBadState => 'Ойын күйі жарамсыз';

  @override
  String get apiErrIllegalMove => 'Мұндай жүріс жасалмайды';

  @override
  String get apiErrUnknownMoveType => 'Белгісіз жүріс түрі';

  @override
  String get apiErrNoOpponents => 'Қарсылас жоқ';

  @override
  String get apiErrNoOpponentsRematch => 'Реваншқа қарсылас жоқ';

  @override
  String get apiErrAlreadyInLobby => 'Сіз бұл лоббидесіз';

  @override
  String get apiErrGameNotActive => 'Ойын белсенді емес';

  @override
  String get apiErrNotInBattle => 'Қазір шайқас кезеңі емес';

  @override
  String get apiErrNotInSetup => 'Қазір орналастыру кезеңі емес';

  @override
  String get apiErrAlreadyReady => 'Сіз әлдеқашан дайынсыз';

  @override
  String get apiErrAlreadyForfeited => 'Сіз әлдеқашан берілдіңіз';

  @override
  String get apiErrYouHaveForfeited => 'Сіз берілдіңіз';

  @override
  String get apiErrNoDrawOffer => 'Теңдік ұсынысы жоқ';

  @override
  String get apiErrDrawOnlyPvp => 'Теңдік тек ойыншыға қарсы';

  @override
  String get apiErrDrawOnly1v1 => 'Теңдік тек 1-ге 1-де';

  @override
  String get apiErrDrawVsBot => 'Ботқа қарсы теңдік жоқ';

  @override
  String get apiErrDrawMultiplayer => 'Көп ойыншыда теңдік қолжетімсіз';

  @override
  String get apiErrDeck24TwoPlayers => '24 карталық колода тек 2 ойыншыға';

  @override
  String get apiErrDeck52ThreeOrFour => '52 карталық колода 3 немесе 4 ойыншыға';

  @override
  String get apiErrAccountFrozen => 'Аккаунт қатырылған';

  @override
  String get apiErrTurnTimeInvalid => 'Жүріс уақыты 0, 20, 60 немесе 600 секунд болуы керек';

  @override
  String get timeJustNow => 'жаңа ғана';

  @override
  String get timeYesterday => 'кеше';

  @override
  String timeMinutesAgo(int count) {
    return '$count мин бұрын';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count сағ бұрын';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count күн бұрын';
  }

  @override
  String get timeWeekAgo => 'бір апта бұрын';

  @override
  String timeWeeksAgo(int count) {
    return '$count апт. бұрын';
  }

  @override
  String get timeMonthAgo => 'бір ай бұрын';

  @override
  String timeMonthsAgo(int count) {
    return '$count ай бұрын';
  }

  @override
  String get timeYearAgo => 'бір жыл бұрын';

  @override
  String timeYearsAgo(int count) {
    return '$count ж. бұрын';
  }

  @override
  String get weekdaySun => 'жс';

  @override
  String get weekdayMon => 'дс';

  @override
  String get weekdayTue => 'сс';

  @override
  String get weekdayWed => 'ср';

  @override
  String get weekdayThu => 'бс';

  @override
  String get weekdayFri => 'жм';

  @override
  String get weekdaySat => 'сб';

  @override
  String get monthJan => 'қаң';

  @override
  String get monthFeb => 'ақп';

  @override
  String get monthMar => 'нау';

  @override
  String get monthApr => 'сәу';

  @override
  String get monthMay => 'мам';

  @override
  String get monthJun => 'мау';

  @override
  String get monthJul => 'шіл';

  @override
  String get monthAug => 'там';

  @override
  String get monthSep => 'қыр';

  @override
  String get monthOct => 'қаз';

  @override
  String get monthNov => 'қар';

  @override
  String get monthDec => 'жел';

  @override
  String get homeAchievements => 'Жетістіктер';

  @override
  String get homeAchievementsSubtitle => 'Ойын нәтижелеріңіз';

  @override
  String get homeAchievementsRewards => 'Алынатын марапаттар бар';

  @override
  String get homeCoins => 'Монеталар';

  @override
  String get homeCoinsSubtitle => 'Баланс және марапаттар';

  @override
  String get homeCoinsDailyReward => 'Кіру марапаты қолжетімді';

  @override
  String get homeItems => 'Заттар';

  @override
  String get homeItemsInventory => 'Инвентарыңыз';

  @override
  String get homeItemsGifted => 'Сізге коллекция сыйлады';

  @override
  String get homeItemsIncome => 'Коллекция кірісін алуға болады';

  @override
  String get homeShop => 'Дүкен';

  @override
  String get homeShopSubtitle => 'Смайлдар, ставкалар, коллекциялар, темалар';

  @override
  String get gamesTitle => 'Ойындар';

  @override
  String get gamesFindMatch => 'Ойын табу';

  @override
  String get gamesMyTurn => 'Сіздің жүрісіңіз';

  @override
  String get gamesWaiting => 'Күту';

  @override
  String get gamesLobbyTab => 'Лобби';

  @override
  String get gamesTicTacToe => 'Крестики-нолики';

  @override
  String get gamesDurak => 'Дурак';

  @override
  String get gamesBattleship => 'Теңіз шайқасы';

  @override
  String get gamesBattleshipRandomPlace => 'Кездейсоқ орналастыру';

  @override
  String get gamesBattleshipConfirmPlace => 'Дайын';

  @override
  String get gamesBattleshipRotate => 'Бұру';

  @override
  String get gamesBattleshipSetupPhase => 'Орналастыру';

  @override
  String get gamesBattleshipBattlePhase => 'Шайқас';

  @override
  String get gamesBattleshipWaitingOpponentSetup => 'Қарсыласты күту…';

  @override
  String get gamesBattleshipYouWon => 'Сіз жеңдіңіз!';

  @override
  String get gamesBattleshipYouLost => 'Сіз жеңілдіңіз';

  @override
  String get gamesBattleshipShipsMustNotTouch => 'Кемелер бір-біріне тиіспеуі керек';

  @override
  String gamesBattleshipFleetScore(String name, int sunk, int left) {
    return '$name: $sunk батырылды, $left қалды';
  }

  @override
  String get rulesBattleshipTitle => 'Теңіз шайқасы — ережелер';

  @override
  String get rulesBattleshipPlayers => 'Ойыншылар: 2.';

  @override
  String rulesBattleshipSetupTime(String time) {
    return 'Орналастыру уақыты: $time.';
  }

  @override
  String get rulesBattleshipIntro => 'Өріс 10×10. Флот: бір 4 палубалы, екі 3 палубалы, үш 2 палубалы және төрт 1 палубалы. Кемелер бір-біріне тиіспеуі керек, диагональ бойынша да.';

  @override
  String get rulesBattleshipSetup => 'Орналастыру уақыты бітсе, ағымдағы жарамды орналасу сақталады; жарамсыз болса — әдепкі орналасу қолданылады.';

  @override
  String get rulesBattleshipPlay => 'Орналастырудан кейін бірінші болып кездейсоқ ойыншы жүреді. Қарсыластың ұяшықтарына атыңыз: тию қосымша жүріс береді, өткізу жүрісті ауыстырады. Өз жүрісіңізде қарсыластың өрісі, оның жүрісінде — сіздікі көрінеді.';

  @override
  String get rulesBattleshipWin => 'Қарсы флотты толығымен батырған бірінші ойыншы жеңеді.';

  @override
  String get gamesPoker => 'Покер';

  @override
  String get gamesUno => 'Уно';

  @override
  String get gamesNardy => 'Нарды';

  @override
  String get gamesNardyModeShort => 'Қысқа';

  @override
  String get gamesNardyModeLong => 'Ұзын';

  @override
  String get gamesCheckers => 'Дойбы';

  @override
  String get gamesCheckersModeRussian => 'Орысша';

  @override
  String get gamesCheckersModeEnglish => 'Ағылшын';

  @override
  String get gamesCheckersModeGiveaway => 'Берілмелі';

  @override
  String get gamesCheckersModeCorners => 'Бұрыштар';

  @override
  String get gamesChess => 'Шахмат';

  @override
  String get gamesDomino => 'Домино';

  @override
  String get gamesDominoModeKozel => 'Козёл';

  @override
  String get gamesDominoModeClassic => 'Классика';

  @override
  String get gamesDominoModeSea => 'Теңіз';

  @override
  String get rulesDominoDeal => 'Әркімге 7 сүйек. Екеу мен үшеуде қалғаны базарда, төртеуде базар бос.';

  @override
  String get rulesDominoOpen => 'Бірінші конды 1-1-ден 6-6-ға дейінгі кіші дубль, содан кейін 0-0 бастайды. Дубль болмаса — ең үлкен сүйек. Соны қою керек.';

  @override
  String get rulesDominoPlay => 'Сүйекті ашық ұшындағы санға қояды. Ұштағы дубль сол санды өзгертпейді.';

  @override
  String get rulesDominoDraw => 'Жүре алмасаңыз, базардан бір-бірлеп алыңыз, қойылатын сүйек шыққанша немесе базар біткенше. Соңғы сүйекті алуға болады. Сонда да жүріс болмаса — пас.';

  @override
  String get rulesDominoScore => 'Кон соңында әркім өз сүйектерінің қосындысын жазады. Шыққан адам — 0. 101-ге дейін: кім жетсе, сол козёл және жеңіледі.';

  @override
  String get rulesDominoFish => 'Балық: базар бос және ешкім қоя алмайды. Ұпайы бәрінен аз біреу — 0, қалғаны өз сомасын жазады. Минимум бәрінде бірдей болса, бәрі жазады.';

  @override
  String get rulesDominoMatch => 'Бір конда бірнешеу 101-ден өтсе, козёл — ең жоғары ұпай. Жеңімпаздар — ең төмен ұпай. Бәрі тең болса — тең ойын.';

  @override
  String get rulesDominoOffline => 'Офлайн: сіз және боттар. Бот масть санайды және бөтен қолды қарамайды.';

  @override
  String rulesDominoMode(String mode) {
    return 'Режим: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'Екеу мен үшеуге 7-ден, төртеуге 5-тен сүйек беріледі. Қалғаны базарда.';

  @override
  String get rulesDominoClassicOpen => 'Алғашқы қонды 6-6 дублі бастайды, содан 0-0 және кіші дубльдер. Дубль жоқ болса — ең үлкен сүйек. Соны қою керек.';

  @override
  String get rulesDominoClassicScore => 'Шыққан ойыншы қарсыластардың ұпайын жазады. 100-ге дейін: бірінші жинаған жеңеді.';

  @override
  String get rulesDominoClassicFish => 'Балық: ұпайы бәрінен аз адам әр бөтен қолмен айырмасын жазады. Минимум бірнешеуде болса, ұпай жазылмайды.';

  @override
  String get rulesDominoClassicMatch => 'Бірдей ең жоғары есеп жеңісті бөліседі. Барлығының есебі тең болса — тең ойын.';

  @override
  String get rulesDominoSeaSame => 'Тарату, алғашқы жүріс және алу — «Козёл» режиміндегідей. Тізбек екі ұшынан.';

  @override
  String get rulesDominoSeaScore => 'Ұпайды тек қонда жеңілген ойыншы жазады — қолында ең көбі қалған адам. Ондайлар екеу болса, ешкімге жазылмайды. 25-тен аз жазылмайды.';

  @override
  String get rulesDominoSeaWipe => 'Екеуінде бірден 25 және одан көп болса, бұл қон ешкімге жазылмайды.';

  @override
  String get rulesDominoSeaBlank => 'Қон 0-0 сүйегімен жабылса, партия бірден аяқталады: есепке қарамастан, қолында ең көп ұпай қалған ойыншы — козёл.';

  @override
  String get rulesDominoSeaSix => 'Қон соңғы 6-6 сүйегімен жабылса, жеңілгенге 100 жазылады, жапқанның партиялық есебі нөлденеді.';

  @override
  String get rulesDominoSeaMatch => 'Партия 125-ке дейін. Жинаған ұтылады.';

  @override
  String get dominoBoneyard => 'Базар';

  @override
  String get dominoChooseEnd => 'Ұшын таңдаңыз';

  @override
  String get dominoFish => 'Балық';

  @override
  String get dominoYouGoat => 'Сіз козёлсыз';

  @override
  String dominoGoatNamed(String name) {
    return 'Козёл — $name';
  }

  @override
  String get dominoLeft => 'Сол жақ';

  @override
  String get dominoRight => 'Оң жақ';

  @override
  String get gamesChessModeClassic => 'Классика';

  @override
  String get gamesChessModeRapid => 'Рапид';

  @override
  String get gamesChessModeBlitz => 'Блиц';

  @override
  String get gamesChessModeBullet => 'Оқ';

  @override
  String get chessPieceQueen => 'Ферзь';

  @override
  String get chessPieceRook => 'Ладья';

  @override
  String get chessPieceBishop => 'Піл';

  @override
  String get chessPieceKnight => 'Ат';

  @override
  String get chessPromotionTitle => 'Пешканы түрлендіру';

  @override
  String get chessDrawStalemate => 'Тең ойын: пат';

  @override
  String get chessDrawInsufficient => 'Тең ойын: мат үшін материал жеткіліксіз';

  @override
  String get chessDrawRepetition => 'Тең ойын: позицияның үш рет қайталануы';

  @override
  String get chessDrawFiftyMove => 'Тең ойын: 50 жүріс ережесі';

  @override
  String get chessCheck => 'Шах';

  @override
  String get rulesCheckersPlayers => 'Ойыншылар: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'Тақта 8×8. Екі ойыншы.';

  @override
  String get rulesCheckersPlay => 'Ұру міндетті. Дамка мен жәй тас қону ұяшығынан әрі қарай ұруға болса, тоқтамай жалғастыруы керек. Бағыт бірнеше болса, кез келгенін таңдауға болады, ең ұзын жол міндетті емес. Соңғы қатарға жеткен жәй тас дамка болады.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'Орыс дойбысы: әрқайсысында қара ұяшықтарда 12 тас. Жәй тастар қиғаш алға жүреді, алдыға да артқа да ұрады. Дамка кез келген ұяшыққа ұшады. Ұру міндетті: жалғастыруға болса тоқтауға болмайды, бірақ бағыт бірнеше болса кез келгенін таңдайсыз, ең ұзыны міндетті емес. Жеңу үшін қарсыластың барлық тасын алу немесе жүріссіз қалдыру керек.';

  @override
  String get rulesCheckersPlayEnglish => 'Ағылшын дойбысы: әрқайсысында 12 тас. Жәй тастар тек қиғаш алға жүреді және ұрады. Дамка кез келген бағытта бір ұяшық жүреді. Ұру міндетті. Жеңу үшін қарсыластың барлық тасын алу немесе жүріссіз қалдыру керек.';

  @override
  String get rulesCheckersPlayGiveaway => 'Берілмелі: жүрістер орыс дойбысындағыдай, бірақ мақсат кері — барлық тасты беру немесе жүріссіз қалу. Ұру әлі де міндетті.';

  @override
  String get rulesCheckersPlayCorners => 'Бұрыштар: тастар қарама-қарсы бұрыштарда тұрады. Көрші бос ұяшыққа көлденең не тігінен жүреді немесе кез келген тастан секіріп өтеді, оны алмайды. Мақсат — барлық тасты қарсыластың бұрышына жеткізу.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'Өз бастапқы бұрышынан шыққан тас оған қайта орала алмайды.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'Үйде қалған тастар ойыншының алғашқы 25 жүрісінде шығуы тиіс.';

  @override
  String get rulesCheckersDrawRussian => 'Ничья: позиция үш рет қайталанса немесе әр жақтың 15 жүрісі ілгерілеусіз өтсе: алу, қарапайым жүріс және дамкаға айналу жоқ.';

  @override
  String get rulesCheckersDrawEnglish => 'Ничья: позиция үш рет қайталанса, әр жақтың 40 жүрісінде алу мен қарапайым жүріс болмаса, немесе әр жақта бір дамка қалса.';

  @override
  String get rulesCheckersDrawGiveaway => 'Ничья: позиция үш рет қайталанса немесе поддавкиде әр жақтың 15 жүрісі ілгерілеусіз өтсе: алу, қарапайым жүріс және дамкаға айналу жоқ.';

  @override
  String get rulesCheckersDrawCorners => 'Ничья: позиция үш рет қайталанса немесе әр жақтың 25 жүрісі мақсат бұрышына шашка қоспаса.';

  @override
  String get rulesChessPlayers => 'Ойыншылар: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'Тақта 8×8. Әр жақта патша, уәзір, екі тура, екі піл, екі ат және сегіз пешка. Ақтар бастайды. Қалыпты жүрістер, өтуде алу, айналдыру және рокировка бар. Мат немесе берілу — жеңіс.';

  @override
  String get rulesChessDrawClassic => 'Ничья: пат, үш рет қайталау, 50 жүріс, матқа фигура жетпесе немесе келісім.';

  @override
  String get rulesChessClockClassic => 'Партия контролі: 60+0 — бүкіл партияға 60 минут, қосымша жоқ.';

  @override
  String get rulesChessClockRapid => 'Партия контролі: 10+0 — бүкіл партияға 10 минут, қосымша жоқ.';

  @override
  String get rulesChessClockBlitz => 'Партия контролі: 5+0 — бүкіл партияға 5 минут, қосымша жоқ.';

  @override
  String get rulesChessClockBullet => 'Партия контролі: 3+2 — партияға 3 минут плюс әр жүріске 2 секунд.';

  @override
  String get checkersDrawRepetition => 'Ничья — позиция үш рет қайталанды';

  @override
  String get checkersDrawNoProgress => 'Ничья — жүрістер жеңіске апармайды';

  @override
  String get checkersDrawInsufficient => 'Ничья — жеңіске күш жетпейді';

  @override
  String get rulesNardyTitle => 'Нарды — ережелер';

  @override
  String get rulesNardyPlayers => 'Ойыншылар: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String get rulesNardyIntro => 'Тақтада 24 пункт, әркімде 15 тас. Екі сүйек бойынша жүресіз: бір таспен қосындыға немесе екеуімен ұпайларға.';

  @override
  String get rulesNardyPlayShort => 'Қысқа нарды: қарсы жүресіз және жалғыз тастарды ұра аласыз. Ұрылған тас барға шығады да қайта кіруі керек. Барлық тас үйде болғанда оларды тақтадан аласыз.';

  @override
  String get rulesNardyPlayLong => 'Ұзын нарды: екеуі де бір бастан бастап бір бағытта жүреді. Бастан бір жүрісте бір ғана тас шығады. Ұруға болмайды. Барлығы үйде болғанда тастарды аласыз.';

  @override
  String get rulesNardyWin => 'Барлық тасын бірінші алған жеңеді.';

  @override
  String get rulesNardySixPrime => 'Қарсыластың бірде-бір тасы өтпейінше, қатарынан алты пунктті бекітуге болмайды.';

  @override
  String get nardyRoll => 'Лақтыру';

  @override
  String get nardySkipTurn => 'Жүрісті өткізу';

  @override
  String get nardyUndoMove => 'Қайтару';

  @override
  String get nardyDoneTurn => 'Дайын';

  @override
  String get nardyAutoConfirm => 'Авторастау';

  @override
  String get nardyAutoConfirmHint => 'Барлық жүрістен кейін жүріс бірден қарсыласқа өтеді';

  @override
  String get nardyLayoutToggle => 'Орналастыруды ауыстыру';

  @override
  String get nardyNoMoves => 'Жүріс жоқ';

  @override
  String get nardyYourRoll => 'Сіздің лақтыруыңыз';

  @override
  String get nardyPipsShort => 'Қалды:';

  @override
  String get nardyYouWonMars => 'Сіз жеңдіңіз — марс!';

  @override
  String get nardyYouLostMars => 'Жеңіліс — марс';

  @override
  String get rulesNardyOfflineBot => 'Офлайн: ботпен ойын.';

  @override
  String rulesUnoPlayers(int players) {
    return 'Ойыншылар: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'Ботқа қарсы ойын, жүріс уақыты шектелмейді.';

  @override
  String get rulesUnoIntro => 'Әркімге 7 карта үлестіріледі. Сол түсті немесе сол номиналды (сан не сол спецкарта) картамен жүріңіз.';

  @override
  String get rulesUnoPlay => 'Өткізу — келесі ойыншы жүрісін жоғалтады. Екеу болғанда бағыт ауыстыру өткізу сияқты. +2-ні тек +2-нің үстіне, +4-ті тек +4-тің үстіне қоюға болады: айыппұл қосылады (екі +2 — келесісі 4 алады). +2-ні +4-тің үстіне қоюға болмайды. Жауап бермеген бүкіл үйіндіні алып, жүрісін өткізеді.Бірдей екі жабайы емес карта (мысалы, екі сары 8) бірге тасталады: біреуін тастасаңыз, екіншісі өзі кетеді.';

  @override
  String get rulesUnoWild => 'Қара карта жаңа түс тағайындайды. +4-тен кейін келесі 4 карта алады немесе өз +4 картасын қояды.';

  @override
  String get rulesUnoDraw => 'Өз жүрісіңізде сәйкес карта болса да колодадан бір карта алуға болады. Алынған карта сәйкес келсе, бірден жүріңіз немесе қалдырып жүрісті беріңіз.';

  @override
  String get rulesUnoWin => 'Екеуара 100, 3+ ойыншыда 200. Раундты барлық картасын тастаған ұтады.';

  @override
  String get rulesUnoCall => 'Бір карта қалғанда бірден «Уно!» басыңыз. Қарсыластар сізді Уносыз тек бір секундтан кейін ұстай алады — сонда 2 карта аласыз.';

  @override
  String get rulesUnoScoring => 'Карталарын бірінші тастаған раундты ұтып, қарсыластар қолынан ұпай алады: сандар — номинал, арнайылар — 20, қаралар — 50. Екеуара 100, 3+ ойыншыда 200.';

  @override
  String get unoColorRed => 'Қызыл';

  @override
  String get unoColorYellow => 'Сары';

  @override
  String get unoColorGreen => 'Жасыл';

  @override
  String get unoColorBlue => 'Көк';

  @override
  String get unoDraw => 'Алу';

  @override
  String get unoKeep => 'Қалдыру';

  @override
  String get unoSayUno => 'Уно!';

  @override
  String get unoChallengeUno => 'Уноны даулау';

  @override
  String get unoChallengeWd4 => '+4 даулау';

  @override
  String get unoChooseColor => 'Түсті таңдаңыз';

  @override
  String get unoDrawPile => 'Колода';

  @override
  String get unoDiscardPile => 'Тастау';

  @override
  String unoCardsCount(int count) {
    return 'Карталар: $count';
  }

  @override
  String unoScore(int score) {
    return 'Ұпай: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return '$round-раунд · $target дейін';
  }

  @override
  String get unoYourTurn => 'Сіздің жүрісіңіз';

  @override
  String get unoWaitingTurn => 'Қарсыластың жүрісі';

  @override
  String get unoChooseColorHint => 'Қара карта үшін түс таңдаңыз';

  @override
  String get unoWd4Hint => 'Айып карталарын алыңыз немесе дәл сондайын қойыңыз';

  @override
  String get unoDrawnHint => 'Алынған картаны ойнаңыз немесе қалдырыңыз';

  @override
  String get unoPlayHint => 'Карта ойнаңыз немесе колодадан алыңыз';

  @override
  String get unoDrawHint => 'Колодадан карта алуға болады';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count карта',
      one: '+$count карта',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'Сіз матчты жеңдіңіз!';

  @override
  String get unoYouLost => 'Матч аяқталды';

  @override
  String get unoYouLostTimeout => 'Уақыт біткендіктен ұтылдыңыз';

  @override
  String unoWinner(String name) {
    return 'Жеңімпаз: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name раундты ұтады';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'Келесі';

  @override
  String get unoRoundScoresTitle => 'Раунд ұпайы';

  @override
  String get unoDirectionClockwise => 'Сағат тілімен';

  @override
  String get unoDirectionCounterclockwise => 'Сағат тіліне қарсы';

  @override
  String get unoErrStackSameOnly => '+2-ге тек +2, +4-ке тек +4 қоюға болады. +2-ні +4-тің үстіне қоюға болмайды.';

  @override
  String get unoErrCatchTooEarly => 'Бір секунд күтіңіз — олар әлі «Uno» айта алады.';

  @override
  String get unoErrCallTooLate => '«Uno» айтуға енді болмайды. Келесі ойыншы жүріп қойды.';

  @override
  String get gamesInDevelopment => 'Әзірленуде';

  @override
  String rulesPokerPlayers(int players) {
    return 'Ойыншылар: $players.';
  }

  @override
  String get rulesPokerIntro => 'Texas Hold’em. Әр ойыншыға 2 қол картасы беріледі; үстелге 5 ортақ карта шығады.';

  @override
  String get rulesPokerPlay => 'Ставка раундтары: префлоп, флоп, терн және ривер. Фолд, колл, бет немесе рейз жасауға болады.';

  @override
  String get rulesPokerWin => 'Жеңімпаз — бес картаның ең жақсы комбинациясы (қол + ортақ) немесе фолдтан кейін жалғыз қалған ойыншы.';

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
  String get pokerCombinationsTitle => 'Комбинациялар';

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
  String get rulesPokerTable => 'Үстел бір жеңімпаз барлық фишканы жинағанша ойналады. Блайндтар әр 6–8 таратылымда өседі: екеуара — 8, үшеу — 7, төртеу — 6. Жеңімпаз бүкіл ставка банкін алады, қалғандары өз ставкасынан айырылады.';

  @override
  String get gamesRules => 'Ережелер';

  @override
  String get gamesRulesTitle => 'Ойын ережелері';

  @override
  String get gamesCreate => 'Ойын жасау';

  @override
  String get gamesJoin => 'Қосылу';

  @override
  String get gamesOpponentTurn => 'Қарсыластың жүрісі';

  @override
  String get gamesCurrentGame => 'Ағымдағы ойын';

  @override
  String get gamesInvitedYou => 'Сізді шақырды';

  @override
  String get gamesTurnTime => 'Жүріс уақыты';

  @override
  String get gamesGridSize => 'Тор өлшемі';

  @override
  String get gamesSwapSides => 'Жақтарды ауыстыру';

  @override
  String get gamesNoCenter => 'Ортадан бастау жоқ';

  @override
  String get gamesObservation => 'Бақылау';

  @override
  String get gamesObservationHint => 'Ойын соңына дейін бақылауға болады';

  @override
  String get gamesFinishCurrentFirst => 'Алдымен ағымдағы ойынды аяқтаңыз';

  @override
  String get gamesVariantClassic => 'Классикалық';

  @override
  String get gamesVariantGomoku => 'Гомоку';

  @override
  String get gamesVariantUltimate => 'Ультимейт';

  @override
  String get gamesVariantMulti3 => '3 ойыншы';

  @override
  String get gamesVariantMulti4 => '4 ойыншы';

  @override
  String get gamesDurakModePodkidnoi => 'Тастамалы';

  @override
  String get gamesDurakModePerevodnoi => 'Аударылмалы';

  @override
  String get gamesDurakDeck24 => '24 карта';

  @override
  String get gamesDurakDeck36 => '36 карта';

  @override
  String get gamesDurakDeck52 => '52 карта';

  @override
  String rulesDurakMode(String mode) {
    return 'Режим: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'Ойыншылар: $players. Колода: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'Ботқа қарсы ойын, ставка мен уақыт шектеуінсіз.';

  @override
  String get rulesDurakAttack => 'Шабуылшы карта салады, қорғаушы ұрады (сол масть жоғарырақ немесе козырь). Козырь тек жоғарырақ козырьмен ұрылады.';

  @override
  String get rulesDurakBeat => 'Барлық карта ұрылғанда шабуылшы «Бита» дейді, карталар отбойға кетеді. Әйтпесе қорғаушы үстелдегінің бәрін алады.';

  @override
  String get rulesDurakLoser => 'Жеңілген — партия соңында карталары қалған ойыншы, «дурак». Жеңімпаз біреу және қалғандардың банкін алады. Егер біреу партиядан шықса, оның ставкасы қалғандарға тең бөлінеді. Басында бәрі бірдей ставка қояды.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'Ойыншылар $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Лобби $name';
  }

  @override
  String get lobbyMatchmake => 'Лобби';

  @override
  String get lobbyPrivateGame => 'Жеке ойын';

  @override
  String get lobbySearchingOpponent => 'Қарсылас ізделуде…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'Осы ойынды іздеп жүр: $count';
  }

  @override
  String get lobbyWaitingJoin => 'Біреу «Ойын табу» немесе «Қосылу» басқанша күтеміз';

  @override
  String get lobbyInviteTitle => 'Ойынға шақыру';

  @override
  String get lobbyInvitedToPlay => 'Сізді ойнауға шақырды';

  @override
  String get lobbyEnterGame => 'Ойынға кіру';

  @override
  String get lobbyGone => 'Лобби енді қолжетімсіз';

  @override
  String get lobbyInvite => 'Шақыру';

  @override
  String get lobbyInviteSent => 'Шақыру жіберілді';

  @override
  String get lobbyCopyLink => 'Ойын сілтемесін бөлісу';

  @override
  String get lobbyLinkCopied => 'Сілтеме көшірілді';

  @override
  String get lobbyNoFriendsOnline => 'Онлайн достар жоқ. Жоғарыдағы ойын сілтемесін бөлісіңіз немесе достарыңыз желіге шыққанша күтіңіз.';

  @override
  String get gameBot => 'Бот';

  @override
  String get gameOpponent => 'Қарсылас';

  @override
  String get gameYou => 'Сіз';

  @override
  String get gameYouWon => 'Сіз жеңдіңіз!';

  @override
  String get gameYouWonShort => 'Сіз жеңдіңіз';

  @override
  String get gameYouLost => 'Сіз жеңілдіңіз';

  @override
  String get gameYouWonOpponentLeft => 'Сіз жеңдіңіз — қарсылас шығып кетті';

  @override
  String get gameYouWonOpponentTimeout => 'Сіз жеңдіңіз — қарсыластың уақыты бітті';

  @override
  String get gameDraw => 'Тең ойын';

  @override
  String get gameExitTitle => 'Ойыннан шығу';

  @override
  String get gameExitConfirm => 'Шықсаңыз, ұтыласыз. Бәрібір шығасыз ба?';

  @override
  String get gameStay => 'Қалу';

  @override
  String get gameLeave => 'Шығу';

  @override
  String get gameSurrender => 'Берілу';

  @override
  String get gameSurrenderTitle => 'Берілу керек пе?';

  @override
  String get gameSurrenderConfirm => 'Сіз партияны және ставка тиындарын жоғалтасыз.';

  @override
  String get gameOfferDraw => 'Тең ойын ұсыну';

  @override
  String get gameFlipBoard => 'Тақтаны аудару';

  @override
  String get gameReviewStart => 'Ойын басына';

  @override
  String get gameReviewPrev => 'Бір жүріс артқа';

  @override
  String get gameReviewNext => 'Бір жүріс алға';

  @override
  String get gameReviewEnd => 'Ағымдағы жағдайға';

  @override
  String get gameOfferDrawTitle => 'Тең ойын ұсыну керек пе?';

  @override
  String get gameOfferDrawConfirm => 'Қарсылас тең ойынды қабылдай немесе бас тарта алады.';

  @override
  String get gameAcceptDrawTitle => 'Тең ойынды қабылдау керек пе?';

  @override
  String get gameAcceptDrawConfirm => 'Партия тең ойынмен аяқталады.';

  @override
  String get gameDrawOffered => 'Қарсылас тең ойын ұсынады';

  @override
  String get gameConnecting => 'Ойынға қосылуда…';

  @override
  String get gameWaitingOpponent => 'Қарсылас күтілуде';

  @override
  String get gameRematchOffer => 'Қарсылас қайта ойнауды ұсынады';

  @override
  String get gameRematchDeclined => 'Қарсылас қайта ойнаудан бас тартты';

  @override
  String get gameRematch => 'Жаңа ойын';

  @override
  String get gameOtherOpponent => 'Басқа қарсылас';

  @override
  String get gameSwapSidesAction => 'Жақтарды ауыстыру';

  @override
  String get gameWriteMessage => 'Хабарлама жазу';

  @override
  String get chatsTitle => 'Чаттар';

  @override
  String get chatsEmpty => 'Әзірге чат жоқ.\nЖоғары оң жақтағы белгішені басып, дос таңдап сөйлесуді бастаңыз.';

  @override
  String get chatsNewChat => 'Жаңа чат';

  @override
  String get chatsNoMessages => 'Хабарлама жоқ';

  @override
  String get chatsClearTitle => 'Сөйлесуді тазалау керек пе?';

  @override
  String get chatsClearDesc => 'Чат біржола жойылады.';

  @override
  String get chatsClearConfirm => 'Тазалау';

  @override
  String get chatsBlockTitle => 'Бұл пайдаланушыны бұғаттау керек пе?';

  @override
  String get chatsBlockDesc => 'Енді бір-біріңізге жаза алмайсыз. Чат пен достық жойылады.';

  @override
  String get chatsBlockConfirm => 'Бұғаттау';

  @override
  String get chatsBlockedUsers => 'Бұғатталған пайдаланушылар';

  @override
  String get chatsUnblock => 'Бұғаттан шығару';

  @override
  String get chatDialog => 'Чат';

  @override
  String get chatEmpty => 'Әзірге хабарлама жоқ.\nБіріншісін жіберіңіз.';

  @override
  String get chatMessageHint => 'Хабарлама';

  @override
  String get chatPaste => 'Қою';

  @override
  String get chatEmoji => 'Эмодзи';

  @override
  String get chatBuyEmojiHint => 'Басты экрандағы дүкеннен эмодзи сатып алыңыз';

  @override
  String get chatEditing => 'Өңдеу';

  @override
  String get chatToday => 'Бүгін';

  @override
  String get chatYesterday => 'Кеше';

  @override
  String get chatFriendsOnly => 'Мәтін тек достарға';

  @override
  String get emojiGroupEmotions => 'Эмоциялар';

  @override
  String get emojiGroupGame => 'Ойындық';

  @override
  String get emojiGroupFlags => 'Тулар';

  @override
  String get emojiGroupAnimals => 'Жануарлар';

  @override
  String get emojiGroupFood => 'Тағам';

  @override
  String get emojiGroupTravel => 'Саяхат';

  @override
  String get emojiGroupParty => 'Мереке';

  @override
  String get emojiGroupObjects => 'Заттар';

  @override
  String get friendsTitle => 'Достар';

  @override
  String get friendsTabFriends => 'Достар';

  @override
  String get friendsTabIncoming => 'Кіріс';

  @override
  String get friendsTabOutgoing => 'Шығыс';

  @override
  String get friendsAdd => 'Дос қосу';

  @override
  String get friendsRequestSent => 'Өтінім жіберілді';

  @override
  String get friendsFindTab => 'Дос табу';

  @override
  String get friendsSearchHint => 'Ник бойынша іздеу';

  @override
  String get friendsSearchPrompt => 'Жаңа достар табу үшін іздеуді пайдаланыңыз';

  @override
  String get friendsNothingFound => 'Ештеңе табылмады';

  @override
  String get friendsEmpty => 'Әзірге достарыңыз жоқ';

  @override
  String get friendsSearchNoMatches => 'Іздеуге сәйкес достар жоқ';

  @override
  String get friendsIncomingSearchNoMatches => 'Іздеуге сәйкес кіріс өтінімдер жоқ';

  @override
  String get friendsOutgoingSearchNoMatches => 'Іздеуге сәйкес шығыс өтінімдер жоқ';

  @override
  String get friendsNoIncoming => 'Кіріс өтінім жоқ';

  @override
  String get friendsNoOutgoing => 'Шығыс өтінім жоқ';

  @override
  String get friendsAlreadyFriends => 'Қазірдің өзінде доссыз';

  @override
  String get friendsRemoveTitle => 'Достардан алып тастау керек пе?';

  @override
  String get friendsRemoved => 'Достардан алынды';

  @override
  String get friendsRequestAccepted => 'Өтінім қабылданды';

  @override
  String get friendsRequestDeclined => 'Өтінім қабылданбады';

  @override
  String get friendsRequestCancelled => 'Өтінімден бас тартылды';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileSignInPrompt => 'Аккаунтыңызға кіріңіз';

  @override
  String get profileSignInHint => 'Жеке профиліңізді баптау үшін';

  @override
  String get profileEdit => 'Өңдеу';

  @override
  String get profileCollections => 'Коллекциялар';

  @override
  String get profileAge => 'Жасы';

  @override
  String get profileGender => 'Жынысы';

  @override
  String get profileGenderUnset => 'Көрсетілмеген';

  @override
  String get profileGenderMale => 'Ер';

  @override
  String get profileGenderFemale => 'Әйел';

  @override
  String get profileAvatar => 'Аватар';

  @override
  String get profileUploadPhoto => 'Фото жүктеу';

  @override
  String get profileChangePhoto => 'Аватарды өзгерту';

  @override
  String get shopTitle => 'Дүкен';

  @override
  String get shopEmojis => 'Эмодзи';

  @override
  String get shopEmojisSubtitle => 'Чатқа арналған анимациялық эмодзи';

  @override
  String get shopCollections => 'Коллекциялар';

  @override
  String get shopCollectionsSubtitle => 'Профиль витринасы, сыйлықтар және кіріс';

  @override
  String get shopStakes => 'Ставкалар';

  @override
  String get shopStakesSubtitle => 'Жоғары ставкаларды ашу';

  @override
  String get shopThemes => 'Темалар';

  @override
  String get shopThemesSubtitle => 'Қолданбаның ақылы безендірілуі';

  @override
  String get shopEmojisHelp => 'Чатқа арналған анимациялық смайликтер. Жиынтықты сатып алып, достарыңызға жіберіңіз.';

  @override
  String get shopCollectionsHelp => 'Тек жаңа немесе винтаж коллекцияны сатуға болады: жаңа құнның 80%-ы, винтаж құнның 300%-ы. Тозған, шаршаған және ескі сатылмайды.\n\nЗаттар жиынтығын жинаңыз: олар профиль сөресінде көрінеді, сыйлауға болады. Әр зат күн сайын тиын әкеледі, ал толық жиынтық тағы бөлек бонус береді.\n\nЗаттың күнделікті табысы күйіне байланысты және әдеттегі сомадан есептеледі. Жаңа 100% әкеледі. Тозған — 60%. Шаршаған — 40%. Ескі — 100%. Винтаждық зат 200% әкеледі, яғни әдеттегі табыстан екі есе көп.\n\nТолық жиынтық бонусы жиынтықтың өзі винтаж болғанша өзгермейді. Жиынтық винтаж, егер ондағы әр зат винтаж болса: сонда бонус 300%, әдеттегіден үш есе көп.\n\nКүй зат сізде қанша уақыт болғанына байланысты. Жаңа — алғашқы 7 күн. Тозған — 8-күннен 2 айға дейін. Шаршаған — 2 айдан 6 айға дейін. Ескі — 6 айдан бір жылға дейін. Винтаж — бір жылдан кейін.';

  @override
  String get shopStakesHelp => 'Ойындарда жоғары ставкаларды ашыңыз. Ставка неғұрлым жоғары болса, банк пен ұтыс соғұрлым үлкен.';

  @override
  String get shopThemesHelp => '«Неон» темасы бір рет сатып алынады және аккаунтта сақталады. Сатып алғаннан кейін оны баптаулардан қосуға болады. Сатып алмасаңыз, тема басқа құрылғыда да қосылмайды. Желісіз бұрын сатып алынған тема қолжетімді болып қалады.';

  @override
  String get inventoryTitle => 'Заттар';

  @override
  String get inventoryEmpty => 'Әзірге ештеңе жоқ — дүкенге қараңыз';

  @override
  String get inventoryFrames => 'Жақтаулар';

  @override
  String get inventoryThemes => 'Темалар';

  @override
  String get inventoryClaim => 'Алу';

  @override
  String get inventorySell => 'Сату';

  @override
  String get inventoryGift => 'Сыйлау';

  @override
  String get messageEdited => 'өзгертілді';

  @override
  String get messageDeleted => 'Хабарлама жойылды';

  @override
  String get photo => 'Фото';

  @override
  String get camera => 'Камера';

  @override
  String get gallery => 'Галерея';

  @override
  String get connectionError => 'Серверге қосылу мүмкін болмады.';

  @override
  String get serverError => 'Сервер қатесі. Кейінірек қайталап көріңіз.';

  @override
  String get sessionExpired => 'Сессия аяқталды. Қайта кіріңіз.';

  @override
  String get errNoInternet => 'Интернет байланысы жоқ.';

  @override
  String get errTimeout => 'Күту уақыты аяқталды. Қайталап көріңіз.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'Сервер $seconds с ішінде жауап бермеді. Интернетті тексеріп, «Қайталау» түймесін басыңыз.';
  }

  @override
  String get loadErrorTimeoutUnknown => 'Сервер уақытында жауап бермеді. Интернетті тексеріп, «Қайталау» түймесін басыңыз.';

  @override
  String get loadErrorNoConnection => 'Сервермен байланыс жоқ. Интернетті тексеріп, «Қайталау» түймесін басыңыз.';

  @override
  String get loadErrorUnavailable => 'Сервер қазір қолжетімсіз. Сәл күтіп, «Қайталау» түймесін басыңыз.';

  @override
  String get loadErrorGeneric => 'Сұрау орындалмады. «Қайталау» түймесін басыңыз. Қате қайталанса, интернетті тексеріңіз.';

  @override
  String get errGamesUnavailable => 'Ойындар уақытша қолжетімсіз';

  @override
  String get errSettingsSaveFailed => 'Параметрді сақтау мүмкін болмады';

  @override
  String get errPushPermission => 'Браузер немесе жүйе параметрлерінде хабарландыруларға рұқсат беріңіз.';

  @override
  String get balanceTitle => 'Баланс';

  @override
  String get coinBronze => 'Қола';

  @override
  String get coinSilver => 'Күміс';

  @override
  String get coinGold => 'Алтын';

  @override
  String get coinDiamond => 'Гауһар';

  @override
  String get balanceZeroBronze => '0 қола';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count қола',
      one: '$count қола',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күміс',
      one: '$count күміс',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count алтын',
      one: '$count алтын',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count гауһар',
      one: '$count гауһар',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/күн';
  }

  @override
  String get balanceAbbrBronze => 'қл';

  @override
  String get balanceAbbrSilver => 'км.';

  @override
  String get balanceAbbrGold => 'ал.';

  @override
  String get commonBackHome => 'Басты бетке оралу';

  @override
  String get commonCopied => 'Көшірілді';

  @override
  String get commonClear => 'Тазалау';

  @override
  String get commonTryLater => 'Кейінірек қайта көріңіз.';

  @override
  String get commonTryRefresh => 'Бетті жаңартып көріңіз.';

  @override
  String get coinsTitle => 'Тиындар';

  @override
  String get coinsLoginReward => 'Кіру сыйлығы';

  @override
  String get coinsLoginAvailableToday => 'Бүгінгі сыйлық қолжетімді';

  @override
  String get coinsLoginStreak => 'Күнделікті кіру сериясы';

  @override
  String get coinsFriendReward => 'Дос сыйлығы';

  @override
  String get coinsTasks => 'Тапсырмалар';

  @override
  String get coinsTasksSubtitle => 'Профиль, достар және ойын марапаттары';

  @override
  String get coinsTasksRewards => 'Алынатын марапаттар бар';

  @override
  String coinsFriendRewardHint(String amount) {
    return 'Сілтемеңіз арқылы тіркелу үшін +$amount';
  }

  @override
  String get coinsLoadRewardsFailed => 'Сыйлықтарды жүктеу мүмкін болмады';

  @override
  String get coinsClaimReward => 'Сыйлықты алу';

  @override
  String get coinsAlreadyClaimed => 'Алынған';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · бүгін';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · тағы 1 күн';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · тағы $remaining';
  }

  @override
  String get coinsInviteFriend => 'Досты шақыру';

  @override
  String coinsInviteHint(String amount) {
    return 'Сілтемеңіз арқылы тіркелген әркім үшін +$amount';
  }

  @override
  String get coinsCopyLink => 'Сілтемені көшіру';

  @override
  String get coinsHowItWorks => 'Қалай жұмыс істейді';

  @override
  String get coinsHowStep1 => 'Сілтемені көшіріп, досыңызға жіберіңіз';

  @override
  String get coinsHowStep2 => 'Дос сол сілтеме арқылы тіркеледі';

  @override
  String coinsHowStep3(String amount) {
    return 'Сізге $amount есептеледі';
  }

  @override
  String get achievementsTitle => 'Жетістіктер';

  @override
  String achievementsProgress(String progress) {
    return 'Прогресс: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'Жақтау алынды';

  @override
  String get achievementsClaimed => 'Алынды';

  @override
  String get achievementsOpenFrame => 'Жақтауды ашу';

  @override
  String friendsRemoveConfirm(String name) {
    return '$name пайдаланушысын достардан шынымен жойғыңыз келе ме?';
  }

  @override
  String get friendsRemoveConfirmAction => 'Алып тастау';

  @override
  String get friendsRemove => 'Достардан жою';

  @override
  String get friendsAcceptRequest => 'Өтінімді қабылдау';

  @override
  String get friendsDeclineRequest => 'Өтінімді қабылдамау';

  @override
  String get friendsCancelRequest => 'Өтінімді болдырмау';

  @override
  String get friendsSendRequest => 'Достық өтінімін жіберу';

  @override
  String get friendsRequestAlreadySent => 'Өтінім жіберілген';

  @override
  String get friendsIncomingStatus => 'Кіріс өтінім';

  @override
  String get friendsOutgoingStatus => 'Шығыс өтінім';

  @override
  String get friendsNotFriends => 'Достар емес';

  @override
  String get friendsCollapseSearch => 'Іздеуді жию';

  @override
  String get friendsExpandSearch => 'Іздеуді көрсету';

  @override
  String get friendsLoadFailed => 'Достарды жүктеу мүмкін болмады';

  @override
  String friendsSince(String date) {
    return 'Дос болған күні: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'Кіріс өтінім: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'Шығыс өтінім: $date';
  }

  @override
  String get userInfoTitle => 'Пайдаланушы туралы';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age жас',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'Сатып алу';

  @override
  String get shopBuyTitle => 'Сатып алу?';

  @override
  String get shopBuyStakeTitle => 'Ставканы сатып алу?';

  @override
  String get shopBuyEmojiTitle => 'Смайлды сатып алу?';

  @override
  String get shopBuyCollectionTitle => 'Коллекцияны сатып алу?';

  @override
  String shopPrice(String price) {
    return 'Бағасы: $price';
  }

  @override
  String get shopOwned => 'Сатып алынған';

  @override
  String get shopHave => 'Бар';

  @override
  String get shopEmpty => 'Әзірге бос';

  @override
  String shopPurchased(String title) {
    return '$title сатып алынды';
  }

  @override
  String get shopEmojiUses => 'Аласыз: 10 қолдану';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 қолдану';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 қолдану';
  }

  @override
  String get shopBuyTen => 'Сатып алу · 10 дана';

  @override
  String shopDailyIncome(String amount) {
    return 'Табыс: $amount';
  }

  @override
  String get shopBuyOnce => 'Бір рет сатып алу';

  @override
  String get shopSellRefund => 'Сату коллекция күйіне байланысты';

  @override
  String get collectionConditionNew => 'Жаңа';

  @override
  String get collectionConditionWorn => 'Тозған';

  @override
  String get collectionConditionTired => 'Шаршаған';

  @override
  String get collectionConditionShabby => 'Ескі';

  @override
  String get collectionConditionVintage => 'Винтаж';

  @override
  String shopCollectionAdded(String title) {
    return '$title профильге қосылды';
  }

  @override
  String shopSetBonus(int percent) {
    return 'жинақ бонусы +$percent%';
  }

  @override
  String get shopSetComplete => 'Жиналды';

  @override
  String shopSetProgress(int owned, int total) {
    return 'Жиналды · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'Сату?';

  @override
  String inventorySellDesc(String amount) {
    return 'Сіз $amount аласыз';
  }

  @override
  String get inventoryCollectionNotSellable => 'Тек жаңа немесе винтаж коллекцияны сатуға болады.';

  @override
  String get inventoryCollectionNotSellableTitle => 'Сатуға болмайды';

  @override
  String get inventoryCollectionNotSellableHint => 'Тек жаңа немесе винтаж затты сатуға болады. Күйін өзгерту үшін эликсирді пайдаланыңыз.';

  @override
  String inventorySold(String amount) {
    return 'Сатылды: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'Алдымен достар қосыңыз';

  @override
  String get inventoryGiftTitle => 'Коллекцияны сыйлау?';

  @override
  String inventoryGiftDesc(String title, String name) {
    return '«$title» коллекциясын $name пайдаланушысына сыйлау?';
  }

  @override
  String inventoryGifted(String title) {
    return 'Сыйланды: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'Ойыншыда бұл зат бар';

  @override
  String get inventoryGiftSelf => 'Өзіңізге сыйлауға болмайды';

  @override
  String get inventoryGiftNotOwned => 'Бұл зат сіздің инвентарыңызда жоқ';

  @override
  String get inventoryLoadFailed => 'Заттарды жүктеу мүмкін болмады';

  @override
  String get inventoryNoCollections => 'Коллекция жоқ — дүкеннен сатып алыңыз';

  @override
  String get inventoryNoEmojis => 'Смайл жоқ — дүкеннен сатып алыңыз';

  @override
  String get inventoryNoFrames => 'Жақтау жоқ — лигада 10 ойын ұтыңыз (жетістіктер)';

  @override
  String get inventoryNoThemes => 'Сатып алынған тема жоқ — дүкенге кіріңіз';

  @override
  String get inventoryNoStakes => 'Сатып алынған ставкалар жоқ';

  @override
  String inventoryEmojiLeft(int count) {
    return '$count қалды';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'Табыс: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'Ертеңгі табыс: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'Дайын';

  @override
  String get inventoryIncomeTomorrowLabel => 'Ертең';

  @override
  String inventoryStakeGold(String amount) {
    return '$amount алтын қоюға болады';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return '$amount күміс қоюға болады';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return '+$amount алынды';
  }

  @override
  String get chatsLoadFailed => 'Чаттарды жүктеу мүмкін болмады';

  @override
  String get chatsLoadListFailed => 'Тізімді жүктеу мүмкін болмады';

  @override
  String get chatsBlockedEmpty => 'Тізім бос';

  @override
  String chatsBlockedAt(String date) {
    return 'Бұғатталған: $date';
  }

  @override
  String get chatsCreateFailed => 'Чат құру мүмкін болмады';

  @override
  String get chatsNeedFriendsFirst => 'Алдымен достар қосыңыз, содан кейін чат ашуға болады.';

  @override
  String get chatsFriendsNotFound => 'Достар табылмады';

  @override
  String get chatsFindFriendHint => 'Ник бойынша дос іздеу';

  @override
  String get chatsSelectChat => 'Чатты таңдаңыз';

  @override
  String get chatsSelectHint => 'Сол жақтағы тізімнен диалогты таңдаңыз';

  @override
  String get chatEditFailed => 'Хабарламаны өзгерту мүмкін болмады';

  @override
  String get chatSendFailed => 'Хабарламаны жіберу мүмкін болмады';

  @override
  String get chatDeleteFailed => 'Хабарламаны жою мүмкін болмады';

  @override
  String get chatEmojiSendFailed => 'Смайлды жіберу мүмкін болмады';

  @override
  String get chatLoadFailed => 'Хабарламаларды жүктеу мүмкін болмады';

  @override
  String get chatBackToGame => 'Ойынға оралу';

  @override
  String get chatBackToChats => 'Чаттарға оралу';

  @override
  String get chatActions => 'Чат әрекеттері';

  @override
  String get chatAutoTranslate => 'Автоаударма';

  @override
  String get chatScrollToEnd => 'Сөйлесу соңына';

  @override
  String chatReplyingTo(String name) {
    return '$name жауабы';
  }

  @override
  String get chatGift => 'Сыйлық';

  @override
  String get chatCollection => 'Коллекция';

  @override
  String get chatGiftCollection => 'Сыйлық · коллекция';

  @override
  String get chatThisUser => 'осы пайдаланушы';

  @override
  String get gamesLobbyLoadFailed => 'Лоббиді жүктеу мүмкін болмады.';

  @override
  String get gamesTapChangeStake => 'Ставканы өзгерту үшін басыңыз';

  @override
  String get gamesTapChangeTurnTime => 'Жүріс уақытын өзгерту үшін басыңыз';

  @override
  String get gamesTapChangeGrid => 'Тор өлшемін өзгерту үшін басыңыз';

  @override
  String get gamesSwapSidesHint => 'O 1-жүрістен кейін X болуы мүмкін';

  @override
  String get gamesNoCenterHint => 'Бірінші жүріс ортаға болмайды';

  @override
  String get lobbyInviteSentShort => 'Жіберілді';

  @override
  String get lobbySearchShort => 'Іздеу';

  @override
  String get lobbySearchPlayers => 'Ойыншы іздеу';

  @override
  String get lobbyInviteDeclinedShort => 'Бас тарту';

  @override
  String get lobbyInvitesSentWaiting => 'Шақырулар жіберілді. Жауап күтілуде.';

  @override
  String get lobbyLinkCopiedHint => 'Оны чатқа немесе досқа хабарламаға қойыңыз';

  @override
  String get lobbyCopyLinkHint => 'Сілтемені алмасу буферіне көшіру';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name сізді $game ойнауға шақырады';
  }

  @override
  String gameOpponentWon(String name) {
    return '$name жеңді';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'Уақыт бітті. $name жеңді';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds с';
  }

  @override
  String get adminTitle => 'Әкімшілік';

  @override
  String get tournamentsTitle => 'Турнирлер';

  @override
  String get profileAgeInvalid => '1-ден 111-ге дейін жасты енгізіңіз';

  @override
  String get profileSaveFailed => 'Профильді сақтау мүмкін болмады';

  @override
  String get profileNameHint => 'Латын әріптері, цифрлар, _ 10 таңбаға дейін';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => '1-ден 111-ге дейін';

  @override
  String get profileAboutHint => '100 таңбаға дейін (қалауы бойынша)';

  @override
  String get profileProcessingPhoto => 'Фото өңделуде…';

  @override
  String get profileCropTitle => 'Аватар аймағын таңдаңыз';

  @override
  String get profileCropHint => 'Фотоны масштабтаңыз және жылжытыңыз';

  @override
  String get profileApply => 'Қолдану';

  @override
  String get profilePreparing => 'Дайындалуда…';

  @override
  String get profileGalleryTitle => 'Фото';

  @override
  String get profileGalleryAdd => 'Фото қосу';

  @override
  String get profileMakePrimary => 'Негізгі ету';

  @override
  String get profilePhotoDelete => 'Фотоны жою';

  @override
  String get profilePhotosLimit => 'Ең көбі 3 фото жүктеуге болады';

  @override
  String get profilePhotosEmpty => 'Әзірге фото жоқ';

  @override
  String get profilePhotoUploadFailed => 'Фото жүктелмеді';

  @override
  String get profilePhotoDeleteFailed => 'Фото жойылмады';

  @override
  String get profilePhotoTooLarge => 'Фото тым үлкен';

  @override
  String get profileSetPrimaryFailed => 'Негізгі ету мүмкін болмады';

  @override
  String timeSecondsShort(int seconds) {
    return '$seconds с';
  }

  @override
  String get timeOneMin => '1 мин';

  @override
  String get timeTenMin => '10 мин';

  @override
  String rulesIntro(String grid) {
    return 'X-O ойыны $grid өрісінде. Кезекпен жүреді, X бастайды.';
  }

  @override
  String rulesWin(int n) {
    return 'Жеңіс: көлденең, тік немесе диагональ бойынша $n қатарға тізу керек.';
  }

  @override
  String get rulesNoTimeLimit => 'Жүріске уақыт шектеуі жоқ.';

  @override
  String rulesTurnTime(String time) {
    return 'Жүріс уақыты: $time. Уақыт бітсе — жеңіліс.';
  }

  @override
  String rulesStake(String stake) {
    return 'Ставка: $stake.';
  }

  @override
  String get lossReasonTimeout => 'Уақыт бітті';

  @override
  String get lossReasonSurrender => 'Сіз берілдіңіз';

  @override
  String get lossReasonCheckmate => 'Мат';

  @override
  String get lossReasonNoMoves => 'Жүріс жоқ';

  @override
  String get lossReasonGiveaway => 'Шашкалар қалды';

  @override
  String get lossReasonCorners => 'Бұрыштар бос';

  @override
  String get lossReasonOpponentOut => 'Қарсылас шықты';

  @override
  String get lossReasonFool => 'Сіз дураксыз';

  @override
  String get lossReasonShips => 'Кемелер батырылды';

  @override
  String get lossReasonLine => 'Үш қатар';

  @override
  String get lossReasonNardy => 'Қарсылас фишкаларын шығарды';

  @override
  String get lossReasonChips => 'Фишкалар бітті';

  @override
  String get rulesSwap => 'Жақтарды ауыстыру: X-тің бірінші жүрісінен кейін O X-пен орын алмасуы мүмкін.';

  @override
  String get rulesNoCenter => 'Ортаға тыйым: X бірінші жүрісте ортаға жүре алмайды.';

  @override
  String get collectionSetLegends => 'Аңыздар';

  @override
  String get collectionSetSpace => 'Ғарыш';

  @override
  String get collectionSetGems => 'Асыл тастар';

  @override
  String get collectionSetParty => 'Мейрам';

  @override
  String get collectionSetNature => 'Табиғат';

  @override
  String get collectionSetAdventures => 'Шытырман оқиғалар';

  @override
  String collectionCardMeta(String amount) {
    return 'Жинақ · витрина · сыйлық · сату · +$amount';
  }

  @override
  String get coinsDayOne => 'күн';

  @override
  String get coinsDayFew => 'күн';

  @override
  String get coinsDayMany => 'күн';

  @override
  String get giftFriendTitle => 'Досыңа сыйлау';

  @override
  String photoCount(int count) {
    return 'Фото ($count)';
  }

  @override
  String photoCountWithText(int count, String text) {
    return 'Фото ($count): $text';
  }

  @override
  String photoWithText(String text) {
    return 'Фото: $text';
  }

  @override
  String shopEmojiGroupMeta(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count эмодзи · $price',
      one: '$count эмодзи · $price',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'Панельді жазу';

  @override
  String get chatsCollapsePanel => 'Панельді жию';

  @override
  String get chatReplySourceMissing => 'Бастапқы хабар табылмады';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n күміс ставкасы',
      one: '$n күміс ставкасы',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n алтын ставкасы',
      one: '$n алтын ставкасы',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ойындарда $n күміс қою құқығы',
      one: 'Ойындарда $n күміс қою құқығы',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ойындарда $n алтын қою құқығы',
      one: 'Ойындарда $n алтын қою құқығы',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'өзіңізге';

  @override
  String get chatReplyPeer => 'әңгімелесушіге';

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
  String get statsTitle => 'Статистика';

  @override
  String get statsLoadFailed => 'Статистиканы жүктеу мүмкін болмады';

  @override
  String get statsAllGames => 'Барлық ойындар';

  @override
  String get statsEmptyTitle => 'Әзірге ойнаған партия жоқ';

  @override
  String get statsEmptyHint => 'Статистика көрінуі үшін алғашқы ойынды ойнаңыз.';

  @override
  String get statsWins => 'Жеңістер';

  @override
  String get statsDraws => 'Тең ойындар';

  @override
  String get statsLosses => 'Жеңілістер';

  @override
  String get statsWinRate => 'Жеңіс пайызы';

  @override
  String get statsTopWon => 'Ең көп жеңген ойыншылар';

  @override
  String get statsTopDrawn => 'Ең көп тең ойындар';

  @override
  String get statsTopLost => 'Ең көп жеңілген ойыншылар';

  @override
  String get statsTimePlayed => 'Ойын уақыты';

  @override
  String get statsYourScore => 'Сіздің есебіңіз';

  @override
  String get profileShowStats => 'Статистиканы көрсету';

  @override
  String get statsDurationZeroMinutes => '0 мин';

  @override
  String get gameYouWonOpponentForfeit => 'Қарсылас берілді. Сіз жеңдіңіз!';

  @override
  String get lobbyLeaveTitle => 'Лоббиден шығу?';

  @override
  String get lobbyLeaveConfirm => 'Шыққаннан кейін лобби жойылады. Шақырылған достар бас тарту алады.';

  @override
  String get lobbyLeave => 'Шығу';

  @override
  String statsDurationHours(int hours) {
    return '$hours сағ';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours сағ $minutes мин';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'Сіз берілдіңіз. $name жеңді';
  }

  @override
  String get supportTitle => 'Қолдау';

  @override
  String get supportUnavailable => 'Қолдау қолжетімсіз';

  @override
  String get supportOpenFailed => 'Қолдау чатын ашу мүмкін болмады';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Сізге $amount тиын есептелді',
      one: 'Сізге $amount тиын есептелді',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount тиын шегерілді',
      one: '$amount тиын шегерілді',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'Сізге тиындар есептелді';

  @override
  String get coinsClaim => 'Алу';

  @override
  String get durakActionPass => 'Пас';

  @override
  String get durakRoleTook => 'Алды';

  @override
  String get durakRoleBeats => 'Ұрады';

  @override
  String get durakRoleThrowIn => 'Тастау';

  @override
  String get durakRoleTurn => 'Жүріс';

  @override
  String get durakRoleDefends => 'Қорғанады';

  @override
  String get durakStatusTaking => 'Аламын';

  @override
  String get durakHintDefenderTurn => 'Қорғаушының жүрісі';

  @override
  String get gameYouEliminated => 'Сіз шықтыңыз';

  @override
  String gameYouPlaced(int place) {
    return 'Сіз $place-орын алдыңыз';
  }

  @override
  String get gameOverNeutral => 'Ойын аяқталды';

  @override
  String gameTurnOf(String name) {
    return '$name жүрісі';
  }

  @override
  String get chatGroupTooltip => 'Топ чаты';

  @override
  String get lobbyChatNotReady => 'Лобби чаты әлі жасалмаған';

  @override
  String get chatsGroupChat => 'Топтық чат';

  @override
  String chatsMembersCount(int count) {
    return 'Қатысушылар: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count қат.';
  }

  @override
  String get chatsYouSuffix => '(сіз)';

  @override
  String get chatTitleDurak3 => 'Дурак · 3 ойыншы';

  @override
  String get chatTitleDurak4 => 'Дурак · 4 ойыншы';

  @override
  String get rulesTttUltimate => 'Ultimate: тоғыз 3×3 мини-тақта. Жүріс қарсыласты сол мини-тақтаға жібереді. Мета-тақтадағы сызық жеңеді.';

  @override
  String get rulesTttMulti3 => '3 ойыншы: 3×3 тақта, үш ойыншы (X, O, △). Өз белгілеріңізбен сызық жинасаңыз — жеңесіз.';

  @override
  String get rulesTttMulti4 => '4 ойыншы: 4×4 тақта, төрт ойыншы (X, O, △, □). Өз белгілеріңізбен сызық жинасаңыз — жеңесіз.';

  @override
  String get adminUsersTab => 'Пайдаланушылар';

  @override
  String get adminSupportTab => 'Қолдау';

  @override
  String get adminSearchHint => 'Email немесе лақап ат бойынша іздеу';

  @override
  String get adminRoleAdmins => 'Әкімшілер';

  @override
  String get adminRoleUsers => 'Пайдаланушылар';

  @override
  String get adminRoleAll => 'Барлық рөлдер';

  @override
  String get adminStatusFrozen => 'Мұздатылған';

  @override
  String get adminStatusActive => 'Белсенді';

  @override
  String get adminStatusAny => 'Кез келген күй';

  @override
  String get adminOrderDesc => 'Кемуі бойынша';

  @override
  String get adminOrderAsc => 'Өсуі бойынша';

  @override
  String adminLoadFailed(String error) {
    return 'Жүктеу қатесі: $error';
  }

  @override
  String get adminUsersEmpty => 'Пайдаланушылар табылмады';

  @override
  String get adminSortLastSeen => 'Соңғы кіру бойынша';

  @override
  String get adminSortEmail => 'Email бойынша';

  @override
  String get adminSortCreated => 'Тіркелген күні бойынша';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount бр.';
  }

  @override
  String get adminRevokeAdmin => 'Әкімшіні алу';

  @override
  String get adminGrantAdmin => 'Әкімші ету';

  @override
  String get adminAdminRevoked => 'Әкімші құқығы алынды';

  @override
  String get adminAdminGranted => 'Әкімші құқығы берілді';

  @override
  String get adminGrantCoins => 'Монета есептеу';

  @override
  String get adminWriteSupport => 'Қолдау атынан жазу';

  @override
  String get adminUnfreeze => 'Еріту';

  @override
  String get adminFreeze => 'Мұздату';

  @override
  String get adminUnfrozen => 'Ерітілді';

  @override
  String get adminFrozenDone => 'Мұздатылды';

  @override
  String get adminResetPassword => 'Құпиясөзді қалпына келтіру';

  @override
  String get adminCoinsAmountHint => 'Саны (теріс = шегеру)';

  @override
  String get adminReasonOptional => 'Себебі (міндетті емес)';

  @override
  String get adminGrantSent => 'Карточка қолдау чатына жіберілді';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount қола шегерілді',
      one: '$amount қола шегерілді',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'Есептеу';

  @override
  String get adminNewPasswordHint => 'Жаңа құпиясөз (кемі 6)';

  @override
  String get adminPasswordReset => 'Құпиясөз қалпына келтірілді';

  @override
  String get adminResetVerb => 'Қалпына келтіру';

  @override
  String adminShortError(String error) {
    return 'Қате: $error';
  }

  @override
  String get adminSupportEmpty => 'Қолдау өтініштері жоқ';

  @override
  String get adminUserFallback => 'Пайдаланушы';

  @override
  String get apiErrTooManyRequests => 'Сұраулар тым көп. Кейінірек көріңіз.';

  @override
  String get apiErrMoveConflict => 'Жүріс қақтығысты. Қайталаңыз.';

  @override
  String get shopElixirs => 'Elixirs';

  @override
  String get shopElixirsSubtitle => 'Rejuvenate, age, or speed up collections';

  @override
  String get shopElixirsHelp => 'Three shelves: rejuvenation, aging, and acceleration. Each has six elixirs, one per collection set. An elixir works only on its own set.\n\nRejuvenation makes a collection one step newer, and never newer than new. Aging makes it one step older, and never older than shabby. Acceleration is only for a shabby item: three months left until vintage, once. An elixir never grants vintage by itself.\n\nA bought elixir stays in Items. Use it from the collection card or from the elixir card. Each use spends one.';

  @override
  String get elixirGroupRejuvenate => 'Жасарту';

  @override
  String get elixirGroupAge => 'Қартаю';

  @override
  String get elixirGroupAccelerate => 'Жеделдету';

  @override
  String get elixirEffectRejuvenate => 'жасарту';

  @override
  String get elixirEffectAge => 'қартаю';

  @override
  String get elixirEffectAccelerate => 'жеделдету';

  @override
  String get elixirAdjCelebration => 'Мерекелік';

  @override
  String get elixirAdjNature => 'Табиғи';

  @override
  String get elixirAdjLegends => 'Аңыздық';

  @override
  String get elixirAdjCosmic => 'Ғарыштық';

  @override
  String get elixirAdjAdventure => 'Шытырман';

  @override
  String get elixirAdjJewels => 'Асыл';

  @override
  String elixirName(String adjective, String effect) {
    return '$adjective $effect эликсирі';
  }

  @override
  String get elixirHelpRejuvenate => 'Makes the collection one step newer. Not newer than new.';

  @override
  String get elixirHelpAge => 'Makes the collection one step older. Not older than shabby.';

  @override
  String get elixirHelpAccelerate => 'Shabby only. Three months left until vintage, once.';

  @override
  String get elixirUseRejuvenate => 'Жасарту';

  @override
  String get elixirUseAge => 'Қартаю';

  @override
  String get elixirUseAccelerate => 'Жеделдету';

  @override
  String get elixirUse => 'Қолдану';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күн',
      one: '$count күн',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сағат',
      one: '$count сағат',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минут',
      one: '$count минут',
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
  String get statsRecentTitle => 'Соңғы партиялар';

  @override
  String get statsOutcomeWin => 'Жеңіс';

  @override
  String get statsOutcomeLoss => 'Жеңіліс';

  @override
  String get statsOutcomeDraw => 'Тең';

  @override
  String get statsAllModes => 'Барлық режимдер';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'Ойын';

  @override
  String get statsSelectMode => 'Режим';

  @override
  String get statsRecentEmpty => 'Әзірге партия жоқ';

  @override
  String rulesPlayers(int players) {
    return 'Ойыншылар: $players.';
  }

  @override
  String rulesMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String get gamesModeClassic => 'Классика';

  @override
  String rulesDeck(String deck) {
    return 'Колода: $deck.';
  }

  @override
  String get gamesPokerModeHoldem => 'Texas Hold’em';

  @override
  String get rulesStakeNone => 'Ставкасыз.';

  @override
  String get rulesDominoSeaPair => 'Бір жүрісте екі дубль: қолыңызда тізбектің екі ұшының да дубльдері болса, оларды бірден қоюға болады — әр ұшқа біреуден.';

  @override
  String get rulesDominoSeaLone => 'Қолда жалғыз 0-0 сүйегі қалса — 25, жалғыз 6-6 қалса — 50 жазылады. Тек 0-0 мен 6-6 бірге қалса — 12 жазылады.';

  @override
  String get rulesDominoSeaFast => 'Жылдам қон: қон 6-6-дан басталса, жеңілгенге тура 50, 0-0-ден басталса — 75 жазылады. 6-6 немесе 0-0-ден тек барлық қарсыластарда жазба болғанда ғана бастауға болады. Жылдам қондағы балық есептелмейді.';

  @override
  String get dominoPlayPair => 'Екі дубль';

  @override
  String get btEnableTitle => 'Bluetooth жақын жерде';

  @override
  String get btIntroText => 'Жаныңыздағы адамдармен интернетсіз ойнаңыз және хат алмасыңыз. Телефондар бір-бірін өзі табады.';

  @override
  String get btEnable => 'Bluetooth қосу';

  @override
  String get btDisable => 'Bluetooth өшіру';

  @override
  String get btStarting => 'Bluetooth қосылуда…';

  @override
  String get btBlockedPermission => 'Bluetooth рұқсаты қажет. Қолданбаға жақын құрылғыларды табуға, ал Android-та геолокацияға да рұқсат беріңіз: онсыз жүйе көршілерді іздеуге мүмкіндік бермейді.';

  @override
  String get btBlockedOff => 'Bluetooth өшірулі. Оны телефонда қосыңыз.';

  @override
  String get btBlockedUnsupported => 'Бұл құрылғыда Bluetooth қолжетімсіз.';

  @override
  String get btOpenSettings => 'Параметрлерді ашу';

  @override
  String get btSearching => 'Жақын жердегі адамдарды іздеп жатырмыз…';

  @override
  String get btSearchingHint => 'Досыңыздан қолданбаны ашып, офлайн режим мен Bluetooth қосуды сұраңыз.';

  @override
  String get btNearby => 'Жақында';

  @override
  String get btAway => 'Жақында емес';

  @override
  String get btRoomEmpty => 'Хабарлар телефоннан телефонға тікелей барады және тек соларда сақталады.';

  @override
  String get btRoomAway => 'Әңгімелесуші жақында емес. Ол пайда болғанда хабар жіберіледі.';

  @override
  String get btOnLink => 'Байланыста';

  @override
  String get btRadioOffRoom => 'Bluetooth өшірулі. Оны құрылғыда қосыңыз.';

  @override
  String get btRoomQueued => 'Әңгімелесуші жақын. Хабар арна ашылғанда кетеді.';

  @override
  String get btFriendWhenOnline => 'Өтінім интернетке қосылғанда жіберіледі.';

  @override
  String get btDeleteChat => 'Хат алмасуды жою';

  @override
  String get btPlay => 'Bluetooth арқылы';

  @override
  String get btPlayBot => 'Ботпен';

  @override
  String get btLobbyTitle => 'Bluetooth арқылы ойын';

  @override
  String get btLobbySearching => 'Жақын жерден қарсылас іздеп жатырмыз…';

  @override
  String get btLobbyHint => 'Қарсылас осы ойынды ашып, «Bluetooth арқылы» түймесін басуы керек.';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'Ойыншылар: $count / $max';
  }

  @override
  String get btLobbyStart => 'Ойынды бастау';

  @override
  String btLobbyWaitHost(String name) {
    return 'Ойынды $name бастайды';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name басқа ойында қарсылас іздеп жатыр';
  }

  @override
  String get btLobbyFailed => 'Ойынды бастау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get btYou => 'Сіз';

  @override
  String btPlayerLeft(String name) {
    return '$name ойыннан шықты';
  }

  @override
  String btPlayerWaiting(String name) {
    return '$name байланысы үзілді. Күтеміз…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name қайта байланыста';
  }

  @override
  String btHostLeft(String name) {
    return 'Ойын жабылды: $name шықты';
  }

  @override
  String get btOfflineHint => 'Жаныңыздағы достармен Bluetooth арқылы ойнап, хат алмасуға болады.';

  @override
  String get gameNewGame => 'Жаңа ойын';

  @override
  String get onlineOfferTitle => 'Офлайн режимі';

  @override
  String get onlineOfferBody => 'Қазір офлайн қосулы: интернетсіз тек Bluetooth және боттармен ойындар қолжетімді.';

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
  String get onlineGoOnlineNoServer => 'Сервермен байланыс жоқ.';

  @override
  String get petTitle => 'Үй жануары';

  @override
  String get petClassBase => 'Негізгі';

  @override
  String get petClassSmart => 'Ақылды';

  @override
  String get petClassCheerful => 'Көңілді';

  @override
  String get petClassCunning => 'Қу';

  @override
  String get petClassBold => 'Батыл';

  @override
  String get petStageChick => 'Балапан';

  @override
  String get petStageAdult => 'Ересек';

  @override
  String get petStageWise => 'Дана';

  @override
  String petHealthValue(int health) {
    return 'Денсаулық: $health';
  }

  @override
  String get petMoodHealthy => 'Үй жануары сергек және тоқ';

  @override
  String get petMoodTired => 'Үй жануары шаршады';

  @override
  String get petMoodWeak => 'Күтімсіз үй жануары әлсіреді';

  @override
  String get petBonusTitle => 'Жеңіс бонусы';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'Ойындар: $progress / 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'Алтын: $progress / 100 ($gold)';
  }

  @override
  String get petClassHint => 'Сынып сүйікті ойындарға байланысты: шахмат пен дойбы — ақылды, крестиктер мен UNO — көңілді, дурак пен покер — қу, теңіз шайқасы, нард және домино — батыл.';

  @override
  String get petFeedTitle => 'Тамақтандыру';

  @override
  String get petFeedBronze => 'Қола';

  @override
  String get petFeedSilver => 'Күміс';

  @override
  String get petFeedGold => 'Алтын';

  @override
  String get petFeedAction => 'Тамақтандыру';

  @override
  String get petFeedConfirmTitle => 'Үй жануарын тамақтандыру керек пе?';

  @override
  String get petFeedConfirmBronze => '1 қола жұмсап, денсаулықты сәл көтеру керек пе?';

  @override
  String get petFeedConfirmSilver => '1 күміс жұмсап, денсаулықты қалпына келтіру керек пе?';

  @override
  String get petFeedConfirmGold => '1 алтын жұмсау: аштық үзілісі және бонус өсімі?';

  @override
  String get petFeedSuccess => 'Үй жануары тамақтандырылды';

  @override
  String get petFeedOffline => 'Желісіз тамақтандыруға болмайды';

  @override
  String get petPeerHint => 'Осы ойыншының үй жануарының сыныбы, кезеңі және келбеті';

  @override
  String petFindBronze(String amount) {
    return 'Үй жануары $amount тапты';
  }

  @override
  String petFindSilver(String amount) {
    return 'Үй жануары $amount тапты';
  }

  @override
  String petFindGold(String amount) {
    return 'Үй жануары $amount тапты';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'Үй жануары: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Seasonal background effects';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => 'Жеңілдетілген графика';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'Қарды, бөлшектерді, лупаны және ауыр әсерлерді өшіру үшін қосыңыз. Өшірсеңіз — маусымдық фон қайта шығады. Әлсіз құрылғыларда өзі қосылады';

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
  String get seasonLoadFailed => 'Маусымды жүктеу мүмкін болмады';
}
