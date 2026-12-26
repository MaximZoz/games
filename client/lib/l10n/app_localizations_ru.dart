import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'Главная';

  @override
  String get navProfile => 'Профиль';

  @override
  String get navFriends => 'Друзья';

  @override
  String get navChats => 'Чаты';

  @override
  String get navGames => 'Игры';

  @override
  String get navSettings => 'Настройки';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageSystem => 'Как в системе';

  @override
  String get settingsThemeTitle => 'Тема';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDusk => 'Сумерки';

  @override
  String get settingsThemeNight => 'Ночь';

  @override
  String get settingsThemeLightHint => 'Светлый фон и чёрный текст';

  @override
  String get settingsThemeDuskHint => 'Тёплый тёмный фон';

  @override
  String get settingsThemeNightHint => 'Холодный тёмный фон';

  @override
  String get settingsThemeNeon => 'Неон';

  @override
  String get settingsThemeNeonHint => 'Киберпанк: циан и маджента';

  @override
  String get settingsThemeLocked => 'Закрыто — сначала купите тему';

  @override
  String get settingsThemeNeedPurchase => 'Сначала купите тему «Неон»';

  @override
  String get settingsThemeBuyOffline => 'Купить тему можно только при связи с сервером';

  @override
  String get settingsSoundTitle => 'Звук';

  @override
  String get settingsSoundSubtitle => 'Игры и уведомления';

  @override
  String get settingsSoundGames => 'Игры';

  @override
  String get settingsSoundNotifications => 'Уведомления';

  @override
  String get settingsSoundTurn => 'Ход';

  @override
  String get settingsHapticsTitle => 'Вибрация';

  @override
  String get settingsHapticsSubtitle => 'Нажатие, победа, раздача и уведомления';

  @override
  String get settingsGamepadTitle => 'Контроллер';

  @override
  String get settingsGamepadSubtitle => 'Геймпад для меню и партий';

  @override
  String settingsGamepadConnected(String name) {
    return 'Подключён: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'Геймпад не найден. Подключите контроллер и нажмите любую кнопку.';

  @override
  String get settingsGamepadGenericName => 'Контроллер';

  @override
  String get settingsGamepadHelpNavigate => 'Навигация';

  @override
  String get settingsGamepadHelpConfirm => 'Выбрать';

  @override
  String get settingsGamepadHelpBack => 'Назад';

  @override
  String get settingsGamepadHelpTabs => 'Вкладки';

  @override
  String get settingsGamepadHelpPlay => 'Курсор на поле и в руке: шашки, крестики-нолики, морской бой, дурак, уно, покер и нарды';

  @override
  String get settingsGamepadHelpCards => 'Карты';

  @override
  String get settingsGamepadHelpKeyboard => 'Клавиатура';

  @override
  String get settingsGamepadHelpBalance => 'Баланс';

  @override
  String get settingsGamepadHelpLogout => 'Выход';

  @override
  String get settingsGamepadHelpPage => 'Страница';

  @override
  String get settingsGamepadLayoutXbox => 'Раскладка Xbox';

  @override
  String get settingsGamepadLayoutPlayStation => 'Раскладка PlayStation';

  @override
  String get settingsGamepadLayoutNintendo => 'Раскладка Nintendo';

  @override
  String get gamepadKeyboardTitle => 'Клавиатура';

  @override
  String get gamepadKeyboardSpace => 'Пробел';

  @override
  String get gamepadLegendConfirm => 'Выбрать';

  @override
  String get gamepadLegendBack => 'Назад';

  @override
  String get gamepadLegendTabs => 'Вкладки';

  @override
  String get gamepadLegendCycle => 'Сменить';

  @override
  String gamepadConnectedSnack(String name) {
    return 'Контроллер подключён: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'Режим сети';

  @override
  String get settingsOfflineModeSubtitle => 'Офлайн: игра с ботом сразу, без ставок и наград, без чатов и друзей. Покупки сохраняются и применяются в режиме онлайн. Онлайн — когда есть интернет или по настройке пользователя.';

  @override
  String get settingsModeOnline => 'Онлайн';

  @override
  String get settingsModeOffline => 'Офлайн';

  @override
  String get gamesAlternateStartsHint => 'По очереди кто начинает партию';

  @override
  String get rulesAlternateStarts => 'Кто ходит первым чередуется от партии к партии.';

  @override
  String get offlineBadgeTooltip => 'Офлайн режим';

  @override
  String get offlineBadgeNoLink => 'Нет связи';

  @override
  String get offlineBadgeCanGoOnline => 'Связь есть — можно перейти в онлайн';

  @override
  String get offlineModePopupTitle => 'Офлайн режим';

  @override
  String get offlineModePopupBody => 'Включён офлайн режим. Играйте с ботом без ставок и наград. Чаты, друзья и лобби скрыты. Покупки применятся в режиме онлайн.';

  @override
  String get offlineModePopupSettings => 'Настройки';

  @override
  String get offlineModeOfferBody => 'Нет интернета или связь очень слабая. Можно включить офлайн режим и играть с ботом.';

  @override
  String get offlineModeOfferAction => 'Включить офлайн';

  @override
  String get serverUnreachableTitle => 'Нет связи с сервером';

  @override
  String get serverUnreachableBody => 'Не получается связаться с сервером. Проверьте интернет и повторите попытку или перейдите в офлайн режим.';

  @override
  String get serverUnreachableGoOffline => 'Перейти в офлайн';

  @override
  String get serverUnreachableStillDown => 'Связи всё ещё нет.';

  @override
  String get serverReachableAgain => 'Связь с сервером восстановлена.';

  @override
  String get offlineOnlineOnlyHint => 'Доступно в режиме онлайн';

  @override
  String get gamesPlay => 'Играть';

  @override
  String get offlineGameTitle => 'Игра с ботом';

  @override
  String get offlineGameHint => 'Без ставок и наград · только офлайн';

  @override
  String get offlineBotWon => 'Бот победил';

  @override
  String get offlineBotThinking => 'Ход бота…';

  @override
  String get offlinePlayAgain => 'Новая игра';

  @override
  String offlineBotName(int n) {
    return 'Бот $n';
  }

  @override
  String get durakActionTake => 'Взять';

  @override
  String get durakActionAll => 'Все';

  @override
  String get durakActionDone => 'Готово';

  @override
  String get durakActionBito => 'Бито';

  @override
  String get durakHintDefend => 'Отбивайтесь';

  @override
  String get durakHintDefendOrTransfer => 'Отбивайтесь или переведите';

  @override
  String get durakHintOpponentDefends => 'Соперник отбивается';

  @override
  String get durakHintThrowInFirst => 'Подкиньте карты (макс. 5 в первом отбое)';

  @override
  String get durakHintThrowIn => 'Подкиньте карты или ждите отбоя';

  @override
  String get durakHintOpponentThrows => 'Соперник подкидывает';

  @override
  String get durakHintTakeFollow => 'Подкиньте вдогонку или нажмите «Готово»';

  @override
  String get durakHintOpponentTakeFollow => 'Соперник может подкинуть вдогонку';

  @override
  String get durakHintBito => 'Подкиньте карту или скажите «Бито»';

  @override
  String get durakHintOpponentBito => 'Соперник подкидывает или говорит «Бито»';

  @override
  String get durakHintYourAttack => 'Ваш ход — атакуйте';

  @override
  String get durakHintOpponentAttack => 'Атакует соперник';

  @override
  String get durakHintYouLost => 'Вы проиграли — вы дурак';

  @override
  String get durakHintDrawAllOut => 'Ничья — все вышли';

  @override
  String get durakHintYouFinished => 'Вы вышли — ждём конца партии';

  @override
  String get durakFirstLeadYou => 'Вы ходите';

  @override
  String get durakFirstLeadOpponent => 'Соперник ходит';

  @override
  String get durakFirstLeadBot => 'Бот ходит';

  @override
  String durakFirstLeadOf(String name) {
    return 'Ходит $name';
  }

  @override
  String get durakFirstLeadReason => 'Младший козырь';

  @override
  String get shopPurchaseQueued => 'Покупка сохранена — применится в режиме онлайн';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — покупка применена';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — покупка не применена: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'Сообщения только от друзей';

  @override
  String get settingsFriendsOnlySubtitle => 'Кто не в друзьях, сможет отправлять только смайлики. Если мешает спам — временно заблокируйте пользователя.';

  @override
  String get settingsNotifications => 'Уведомления';

  @override
  String get settingsPushChat => 'Чат';

  @override
  String get settingsPushFriends => 'Друзья';

  @override
  String get settingsPushGames => 'Игры';

  @override
  String get settingsPushRewards => 'Награды';

  @override
  String settingsAppVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get appUpdateTitle => 'Доступно обновление';

  @override
  String get appUpdateBody => 'Вышла новая версия приложения. Обновитесь, чтобы продолжить.';

  @override
  String get appUpdateWhatsNew => 'Что нового';

  @override
  String get appUpdateOk => 'Обновить';

  @override
  String get appUpdateLaterBanner => 'После партии обновим приложение';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Введите email или логин и пароль';

  @override
  String get loginEmailLabel => 'Email или логин';

  @override
  String get loginPasswordLabel => 'Пароль';

  @override
  String get loginSubmit => 'Войти';

  @override
  String get loginNoAccount => 'Нет аккаунта? Зарегистрироваться';

  @override
  String get loginEmailRequired => 'Введите email или логин';

  @override
  String get loginPasswordRequired => 'Введите пароль';

  @override
  String get loginTooltip => 'Войти';

  @override
  String get logoutTooltip => 'Выйти';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get registerSubtitle => 'Создайте аккаунт для игры';

  @override
  String get registerNameLabel => 'Имя (логин)';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'Пароль';

  @override
  String get registerSubmit => 'Зарегистрироваться';

  @override
  String get registerHaveAccount => 'Уже есть аккаунт? Войти';

  @override
  String get registerNameRequired => 'Введите имя';

  @override
  String get registerNameNoSpaces => 'Имя без пробелов';

  @override
  String get registerNameMax => 'Максимум 20 символов';

  @override
  String get registerNameHint => 'До 20 символов';

  @override
  String get registerEmailRequired => 'Введите email';

  @override
  String get registerEmailInvalid => 'Некорректный email';

  @override
  String get registerPasswordHint => 'Минимум 6 символов';

  @override
  String get registerPasswordMin => 'Пароль не короче 6 символов';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonReply => 'Ответить';

  @override
  String get commonSend => 'Отправить';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get openInApp => 'Открыть в приложении';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonLoading => 'Загрузка…';

  @override
  String get commonError => 'Ошибка';

  @override
  String get commonOnline => 'в сети';

  @override
  String get commonOffline => 'не в сети';

  @override
  String get commonOnlineCap => 'Онлайн';

  @override
  String get commonUser => 'Пользователь';

  @override
  String get commonPlayer => 'Игрок';

  @override
  String get commonAboutMe => 'О себе';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonAccept => 'Принять';

  @override
  String get commonDecline => 'Отклонить';

  @override
  String get commonCreating => 'Создание…';

  @override
  String get commonSearching => 'Поиск…';

  @override
  String get commonInsufficientCoins => 'Недостаточно монет';

  @override
  String get commonNotFound => 'Не найдено';

  @override
  String get commonServerErrorShort => 'Ошибка сервера';

  @override
  String get commonForbidden => 'Недостаточно прав';

  @override
  String get commonUserBlocked => 'Пользователь заблокирован';

  @override
  String get commonUserNotFound => 'Пользователь не найден';

  @override
  String get commonGenericError => 'Произошла ошибка. Попробуйте ещё раз.';

  @override
  String get apiErrWrongGameType => 'Неверный тип игры';

  @override
  String get apiErrWrongGameTypeOrState => 'Неверный тип или состояние игры';

  @override
  String get apiErrLobbyFull => 'Лобби заполнено';

  @override
  String get apiErrBadState => 'Ошибка состояния игры';

  @override
  String get apiErrIllegalMove => 'Такой ход нельзя сделать';

  @override
  String get apiErrUnknownMoveType => 'Неизвестный тип хода';

  @override
  String get apiErrNoOpponents => 'Нет соперников';

  @override
  String get apiErrNoOpponentsRematch => 'Нет соперников для реванша';

  @override
  String get apiErrAlreadyInLobby => 'Вы уже в этом лобби';

  @override
  String get apiErrGameNotActive => 'Игра не активна';

  @override
  String get apiErrNotInBattle => 'Сейчас не фаза боя';

  @override
  String get apiErrNotInSetup => 'Сейчас не фаза расстановки';

  @override
  String get apiErrAlreadyReady => 'Вы уже готовы';

  @override
  String get apiErrAlreadyForfeited => 'Вы уже сдались';

  @override
  String get apiErrYouHaveForfeited => 'Вы сдались';

  @override
  String get apiErrNoDrawOffer => 'Нет предложения ничьей';

  @override
  String get apiErrDrawOnlyPvp => 'Ничья доступна только против игрока';

  @override
  String get apiErrDrawOnly1v1 => 'Ничья доступна только в игре 1 на 1';

  @override
  String get apiErrDrawVsBot => 'Ничья недоступна против бота';

  @override
  String get apiErrDrawMultiplayer => 'Ничья недоступна в игре на несколько игроков';

  @override
  String get apiErrDeck24TwoPlayers => 'Колода 24 только для двоих';

  @override
  String get apiErrDeck52ThreeOrFour => 'Колода 52 только для 3 или 4 игроков';

  @override
  String get apiErrAccountFrozen => 'Аккаунт заморожен';

  @override
  String get apiErrTurnTimeInvalid => 'Время на ход должно быть 0, 20, 60 или 600 секунд';

  @override
  String get timeJustNow => 'только что';

  @override
  String get timeYesterday => 'вчера';

  @override
  String timeMinutesAgo(int count) {
    return '$count мин назад';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count ч назад';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count дн. назад';
  }

  @override
  String get timeWeekAgo => 'неделю назад';

  @override
  String timeWeeksAgo(int count) {
    return '$count нед. назад';
  }

  @override
  String get timeMonthAgo => 'месяц назад';

  @override
  String timeMonthsAgo(int count) {
    return '$count мес. назад';
  }

  @override
  String get timeYearAgo => 'год назад';

  @override
  String timeYearsAgo(int count) {
    return '$count г. назад';
  }

  @override
  String get weekdaySun => 'вс';

  @override
  String get weekdayMon => 'пн';

  @override
  String get weekdayTue => 'вт';

  @override
  String get weekdayWed => 'ср';

  @override
  String get weekdayThu => 'чт';

  @override
  String get weekdayFri => 'пт';

  @override
  String get weekdaySat => 'сб';

  @override
  String get monthJan => 'янв';

  @override
  String get monthFeb => 'фев';

  @override
  String get monthMar => 'мар';

  @override
  String get monthApr => 'апр';

  @override
  String get monthMay => 'май';

  @override
  String get monthJun => 'июн';

  @override
  String get monthJul => 'июл';

  @override
  String get monthAug => 'авг';

  @override
  String get monthSep => 'сен';

  @override
  String get monthOct => 'окт';

  @override
  String get monthNov => 'ноя';

  @override
  String get monthDec => 'дек';

  @override
  String get homeAchievements => 'Достижения';

  @override
  String get homeAchievementsSubtitle => 'Ваши игровые результаты';

  @override
  String get homeAchievementsRewards => 'Есть награды к получению';

  @override
  String get homeCoins => 'Монеты';

  @override
  String get homeCoinsSubtitle => 'Баланс и награды';

  @override
  String get homeCoinsDailyReward => 'Доступна награда за вход';

  @override
  String get homeItems => 'Предметы';

  @override
  String get homeItemsInventory => 'Ваш инвентарь';

  @override
  String get homeItemsGifted => 'Вам подарили коллекцию';

  @override
  String get homeItemsIncome => 'Можно забрать доход коллекций';

  @override
  String get homeShop => 'Магазин';

  @override
  String get homeShopSubtitle => 'Смайлы, ставки, коллекции, темы';

  @override
  String get gamesTitle => 'Игры';

  @override
  String get gamesFindMatch => 'Найти игру';

  @override
  String get gamesMyTurn => 'Ваш ход';

  @override
  String get gamesWaiting => 'Ожидание';

  @override
  String get gamesLobbyTab => 'Лобби';

  @override
  String get gamesTicTacToe => 'Крестики-нолики';

  @override
  String get gamesDurak => 'Дурак';

  @override
  String get gamesBattleship => 'Морской бой';

  @override
  String get gamesBattleshipRandomPlace => 'Расставить случайно';

  @override
  String get gamesBattleshipConfirmPlace => 'Готово';

  @override
  String get gamesBattleshipRotate => 'Повернуть';

  @override
  String get gamesBattleshipSetupPhase => 'Расстановка';

  @override
  String get gamesBattleshipBattlePhase => 'Бой';

  @override
  String get gamesBattleshipWaitingOpponentSetup => 'Ожидание соперника…';

  @override
  String get gamesBattleshipYouWon => 'Вы победили!';

  @override
  String get gamesBattleshipYouLost => 'Вы проиграли';

  @override
  String get gamesBattleshipShipsMustNotTouch => 'Корабли не должны соприкасаться';

  @override
  String gamesBattleshipFleetScore(String name, int sunk, int left) {
    return '$name: $sunk сбито, $left осталось';
  }

  @override
  String get rulesBattleshipTitle => 'Морской бой — правила';

  @override
  String get rulesBattleshipPlayers => 'Игроки: 2.';

  @override
  String rulesBattleshipSetupTime(String time) {
    return 'Время на расстановку: $time.';
  }

  @override
  String get rulesBattleshipIntro => 'Поле 10×10. Флот: один четырёхпалубный, два трёхпалубных, три двухпалубных и четыре однопалубных. Корабли нельзя ставить вплотную, в том числе по диагонали.';

  @override
  String get rulesBattleshipSetup => 'Если время на расстановку вышло, остаётся текущая валидная расстановка; если она невалидна — используется стандартная.';

  @override
  String get rulesBattleshipPlay => 'После расстановки первым ходит случайный игрок. Стреляйте по клеткам соперника: попадание даёт ещё один ход, промах передаёт ход. На своём ходе видно поле соперника, на его ходе — ваше.';

  @override
  String get rulesBattleshipWin => 'Побеждает тот, кто первым потопит весь флот противника.';

  @override
  String get gamesPoker => 'Покер';

  @override
  String get gamesUno => 'Уно';

  @override
  String get gamesNardy => 'Нарды';

  @override
  String get gamesNardyModeShort => 'Короткие';

  @override
  String get gamesNardyModeLong => 'Длинные';

  @override
  String get gamesCheckers => 'Шашки';

  @override
  String get gamesCheckersModeRussian => 'Русские';

  @override
  String get gamesCheckersModeEnglish => 'Английские';

  @override
  String get gamesCheckersModeGiveaway => 'Поддавки';

  @override
  String get gamesCheckersModeCorners => 'Уголки';

  @override
  String get gamesChess => 'Шахматы';

  @override
  String get gamesDomino => 'Домино';

  @override
  String get gamesDominoModeKozel => 'Козёл';

  @override
  String get gamesDominoModeClassic => 'Классика';

  @override
  String get gamesDominoModeSea => 'Морской';

  @override
  String get rulesDominoDeal => 'Раздают по 7 костей. При двоих и троих остальные лежат в базаре, при четверых базар пуст.';

  @override
  String get rulesDominoOpen => 'Первый кон начинает младший дубль от 1-1 до 6-6, затем 0-0. Если дублей нет — старшая кость. Её и надо поставить.';

  @override
  String get rulesDominoPlay => 'Кость кладут к открытому концу с тем же числом. Дубль на конце не меняет это число.';

  @override
  String get rulesDominoDraw => 'Если ходить нечем, берут из базара по одной, пока не появится подходящая или базар не кончится. Последнюю кость можно взять. Если ходов всё равно нет — пас.';

  @override
  String get rulesDominoScore => 'В конце кона каждый записывает сумму своих костей. Кто вышел — 0. Партия до 101: кто набрал, тот козёл и проиграл.';

  @override
  String get rulesDominoFish => 'Рыба: базар пуст и никто не может приставить. У кого очков строго меньше всех — 0, остальные пишут свою сумму. Если минимум у всех одинаковый, пишут все.';

  @override
  String get rulesDominoMatch => 'Если несколько перешли 101 за один кон, козёл — у кого больше. Победители — с наименьшим счётом. Если все сравнялись — ничья.';

  @override
  String get rulesDominoOffline => 'Офлайн: вы и боты. Бот считает масти и не подглядывает в чужие руки.';

  @override
  String rulesDominoMode(String mode) {
    return 'Режим: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'Двоим и троим раздают по 7 костей, четверым — по 5. Остальное лежит в базаре.';

  @override
  String get rulesDominoClassicOpen => 'Первый кон начинает дубль 6-6, затем 0-0 и дальше дубли по убыванию. Если дублей нет — старшая кость. Её и надо поставить.';

  @override
  String get rulesDominoClassicScore => 'Кто вышел, записывает сумму костей соперников. Партия до 100: кто первым набрал — выиграл.';

  @override
  String get rulesDominoClassicFish => 'Рыба: у кого очков строго меньше всех, записывает разницу с каждой чужой рукой. Если минимум у нескольких — очки не пишутся.';

  @override
  String get rulesDominoClassicMatch => 'Одинаковый высший счёт делят победу. Если счёт у всех равный — ничья.';

  @override
  String get rulesDominoSeaSame => 'Раздача, первый ход и добор — как в режиме «Козёл». Цепочка на два конца.';

  @override
  String get rulesDominoSeaScore => 'Очки пишет только проигравший кон — тот, у кого на руках больше всех. Если таких двое, не пишут никому. Меньше 25 не записывается.';

  @override
  String get rulesDominoSeaWipe => 'Если 25 и больше сразу у двоих, этот кон никому не пишется.';

  @override
  String get rulesDominoSeaBlank => 'Если кон закрыт костью 0-0, партия сразу заканчивается: козёл — тот, у кого на руках больше очков, какой бы ни был счёт.';

  @override
  String get rulesDominoSeaSix => 'Если кон закрыт последней костью 6-6, проигравшему пишут 100, а у закрывшего счёт партии сбрасывается.';

  @override
  String get rulesDominoSeaMatch => 'Партия до 125. Кто набрал — проиграл.';

  @override
  String get dominoBoneyard => 'Базар';

  @override
  String get dominoChooseEnd => 'Выберите конец';

  @override
  String get dominoFish => 'Рыба';

  @override
  String get dominoYouGoat => 'Вы козёл';

  @override
  String dominoGoatNamed(String name) {
    return 'Козёл — $name';
  }

  @override
  String get dominoLeft => 'Слева';

  @override
  String get dominoRight => 'Справа';

  @override
  String get gamesChessModeClassic => 'Классика';

  @override
  String get gamesChessModeRapid => 'Рапид';

  @override
  String get gamesChessModeBlitz => 'Блиц';

  @override
  String get gamesChessModeBullet => 'Пуля';

  @override
  String get chessPieceQueen => 'Ферзь';

  @override
  String get chessPieceRook => 'Ладья';

  @override
  String get chessPieceBishop => 'Слон';

  @override
  String get chessPieceKnight => 'Конь';

  @override
  String get chessPromotionTitle => 'Превращение пешки';

  @override
  String get chessDrawStalemate => 'Ничья: пат';

  @override
  String get chessDrawInsufficient => 'Ничья: недостаточно материала для мата';

  @override
  String get chessDrawRepetition => 'Ничья: троекратное повторение позиции';

  @override
  String get chessDrawFiftyMove => 'Ничья: правило 50 ходов';

  @override
  String get chessCheck => 'Шах';

  @override
  String get rulesCheckersPlayers => 'Игроки: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'Доска 8×8, у каждого по 12 шашек на тёмных клетках. Простая ходит вперёд по диагонали, бьёт в любую сторону. Дамка летает по диагонали.';

  @override
  String get rulesCheckersPlay => 'Бой обязателен. Дамка и простая обязаны продолжать бой, пока с клетки приземления можно бить дальше — остановиться посередине нельзя. Если направлений несколько, можно выбрать любое, не обязательно самое длинное. Простая, дошедшая до последней линии, становится дамкой.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'Русские шашки: у каждого 12 шашек на тёмных клетках. Простые ходят по диагонали вперёд, а бьют вперёд и назад. Дамка летает на любое число клеток. Бой обязателен: нельзя остановиться, если взятие можно продолжить, но если направлений несколько — выбираете любое, не обязательно самое длинное. Побеждает тот, кто съел все шашки соперника или лишил его ходов.';

  @override
  String get rulesCheckersPlayEnglish => 'Английские шашки: у каждого 12 шашек. Простые ходят и бьют только вперёд по диагонали. Дамка ходит на одну клетку в любую сторону по диагонали. Бой обязателен. Побеждает тот, кто съел все шашки соперника или лишил его ходов.';

  @override
  String get rulesCheckersPlayGiveaway => 'Поддавки: те же ходы, что в русских шашках, но цель обратная — отдать все свои шашки или остаться без хода. Бой по-прежнему обязателен.';

  @override
  String get rulesCheckersPlayCorners => 'Уголки: шашки стоят в противоположных углах. Ходят на соседнюю свободную клетку по горизонтали или вертикали либо перепрыгивают через любую шашку, не снимая её. Цель — перевести все свои шашки в угол соперника.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'Фишка, которая уже покинула свой стартовый угол, не может вернуться в него.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'Фишки, которые ещё не вышли из дома, должны покинуть его за первые 25 ходов игрока.';

  @override
  String get rulesCheckersDrawRussian => 'Ничья, если позиция повторилась трижды или 15 ходов каждой стороны прошли без взятия, хода простой и превращения в дамку.';

  @override
  String get rulesCheckersDrawEnglish => 'Ничья, если позиция повторилась трижды, если 40 ходов каждой стороны не было взятия и хода простой, или если осталось по одной дамке.';

  @override
  String get rulesCheckersDrawGiveaway => 'Ничья, если позиция повторилась трижды или 15 ходов каждой стороны в поддавках прошли без взятия, хода простой и превращения в дамку.';

  @override
  String get rulesCheckersDrawCorners => 'Ничья, если позиция повторилась трижды или 25 ходов каждой стороны не добавили шашку в целевой угол.';

  @override
  String get rulesChessPlayers => 'Игроки: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'Доска 8×8. У каждого король, ферзь, две ладьи, два слона, два коня и восемь пешек. Белые ходят первыми. Король — на одну клетку, ферзь — по вертикали, горизонтали и диагонали, ладья — по прямым, слон — по диагонали, конь — буквой «Г». Пешка идёт вперёд на одну клетку (с начальной — на две), бьёт по диагонали; есть взятие на проходе и превращение на последней линии. Рокировка — если король и ладья не ходили и путь свободен. Побеждает тот, кто поставил мат или соперник сдался.';

  @override
  String get rulesChessDrawClassic => 'Ничья при пате, троекратном повторении позиции, правиле 50 ходов без взятия и хода пешки, недостатке фигур для мата или по соглашению.';

  @override
  String get rulesChessClockClassic => 'Контроль партии: 60+0 — 60 минут на всю партию, без добавления.';

  @override
  String get rulesChessClockRapid => 'Контроль партии: 10+0 — 10 минут на всю партию, без добавления.';

  @override
  String get rulesChessClockBlitz => 'Контроль партии: 5+0 — 5 минут на всю партию, без добавления.';

  @override
  String get rulesChessClockBullet => 'Контроль партии: 3+2 — 3 минуты на партию плюс 2 секунды за каждый ход.';

  @override
  String get checkersDrawRepetition => 'Ничья — позиция повторилась трижды';

  @override
  String get checkersDrawNoProgress => 'Ничья — ходы не ведут к победе';

  @override
  String get checkersDrawInsufficient => 'Ничья — недостаточно сил для победы';

  @override
  String get rulesNardyTitle => 'Нарды — правила';

  @override
  String get rulesNardyPlayers => 'Игроки: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'Режим: $mode.';
  }

  @override
  String get rulesNardyIntro => 'Доска из 24 пунктов, у каждого по 15 шашек. Ходы по двум кубикам: можно сходить одной шашкой на сумму или двумя на очки кубиков.';

  @override
  String get rulesNardyPlayShort => 'Короткие нарды: игроки идут навстречу и могут бить одиночные шашки соперника. Сбитая встаёт на бар и должна войти снова. Когда все шашки в доме — снимаете их с доски.';

  @override
  String get rulesNardyPlayLong => 'Длинные нарды: оба начинают с одной головы и идут в одну сторону. С головы за ход выходит не больше одной шашки. Бить шашки нельзя. Когда все в доме — снимаете их с доски.';

  @override
  String get rulesNardyWin => 'Побеждает тот, кто первым снимет все свои шашки.';

  @override
  String get rulesNardySixPrime => 'Шесть своих пунктов подряд запирать нельзя, пока их не обошла хотя бы одна шашка соперника.';

  @override
  String get nardyRoll => 'Бросить';

  @override
  String get nardySkipTurn => 'Пропустить ход';

  @override
  String get nardyUndoMove => 'Вернуть';

  @override
  String get nardyDoneTurn => 'Готово';

  @override
  String get nardyAutoConfirm => 'Автоподтверждение';

  @override
  String get nardyAutoConfirmHint => 'После всех ходов сразу передать ход сопернику';

  @override
  String get nardyLayoutToggle => 'Поменять раскладку';

  @override
  String get nardyNoMoves => 'Ходов нет';

  @override
  String get nardyYourRoll => 'Ваш бросок';

  @override
  String get nardyPipsShort => 'Осталось:';

  @override
  String get nardyYouWonMars => 'Вы выиграли — марс!';

  @override
  String get nardyYouLostMars => 'Поражение — марс';

  @override
  String get rulesNardyOfflineBot => 'Офлайн: партия против бота.';

  @override
  String rulesUnoPlayers(int players) {
    return 'Игроки: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'Игра против бота, без лимита времени на ход.';

  @override
  String get rulesUnoIntro => 'Каждому раздают по 7 карт. Ходите картой того же цвета или того же номинала (цифра или такой же спецэффект).';

  @override
  String get rulesUnoPlay => 'Пропуск — следующий теряет ход. Смена направления вдвоём работает как пропуск. +2 можно класть только на +2, +4 — только на +4: штраф суммируется (две +2 — следующий берёт 4). +2 на +4 класть нельзя. Кто не отвечает, берёт всю стопку и пропускает ход. Две одинаковые цифровые карты (например, две жёлтые 8) сбрасываются вместе: достаточно кинуть одну — вторая уходит автоматически. +2, пропуск, реверс и чёрные карты парой не кидаются.';

  @override
  String get rulesUnoWild => 'Чёрная карта задаёт новый цвет. После +4 следующий берёт 4 карты или кладёт свою +4.';

  @override
  String get rulesUnoDraw => 'В свой ход можно взять одну карту из колоды, даже если есть подходящая. Если взятая карта подходит, можно сразу сходить ею или оставить и передать ход.';

  @override
  String get rulesUnoWin => 'Вдвоём матч до 100 очков, при трёх и более игроках — до 200. Раунд выигрывает игрок, сбросивший все карты.';

  @override
  String get rulesUnoCall => 'Когда остаётся одна карта, сразу нажмите «Уно!». Соперники могут поймать вас без «Уно» только через секунду — тогда вы берёте 2 карты.';

  @override
  String get rulesUnoScoring => 'Кто первым сбросил все карты, выигрывает раунд и получает очки за руки соперников: цифры — по номиналу, спецкарты — 20, чёрные — 50. Вдвоём матч до 100, при трёх и более игроках — до 200.';

  @override
  String get unoColorRed => 'Красный';

  @override
  String get unoColorYellow => 'Жёлтый';

  @override
  String get unoColorGreen => 'Зелёный';

  @override
  String get unoColorBlue => 'Синий';

  @override
  String get unoDraw => 'Взять';

  @override
  String get unoKeep => 'Оставить';

  @override
  String get unoSayUno => 'Уно!';

  @override
  String get unoChallengeUno => 'Поймать без Уно';

  @override
  String get unoChallengeWd4 => 'Оспорить +4';

  @override
  String get unoChooseColor => 'Выберите цвет';

  @override
  String get unoDrawPile => 'Колода';

  @override
  String get unoDiscardPile => 'Сброс';

  @override
  String unoCardsCount(int count) {
    return 'Карт: $count';
  }

  @override
  String unoScore(int score) {
    return 'Очки: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return 'Раунд $round · до $target';
  }

  @override
  String get unoYourTurn => 'Ваш ход';

  @override
  String get unoWaitingTurn => 'Ход соперника';

  @override
  String get unoChooseColorHint => 'Выберите цвет для чёрной карты';

  @override
  String get unoWd4Hint => 'Возьмите карты штрафа или положите такую же';

  @override
  String get unoDrawnHint => 'Сыграйте взятую карту или оставьте её';

  @override
  String get unoPlayHint => 'Сыграйте карту или возьмите из колоды';

  @override
  String get unoDrawHint => 'Можно взять карту из колоды';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count карт',
      many: '+$count карт',
      few: '+$count карты',
      one: '+$count карта',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'Вы выиграли матч!';

  @override
  String get unoYouLost => 'Матч окончен';

  @override
  String get unoYouLostTimeout => 'Вы проиграли по времени';

  @override
  String unoWinner(String name) {
    return 'Победитель: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name выигрывает раунд';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'Далее';

  @override
  String get unoRoundScoresTitle => 'Очки за раунд';

  @override
  String get unoDirectionClockwise => 'По часовой стрелке';

  @override
  String get unoDirectionCounterclockwise => 'Против часовой стрелки';

  @override
  String get unoErrStackSameOnly => 'На +2 можно ответить только +2, на +4 — только +4. +2 на +4 класть нельзя.';

  @override
  String get unoErrCatchTooEarly => 'Подождите секунду — они ещё могут сказать «Уно».';

  @override
  String get unoErrCallTooLate => 'Сказать «Уно» уже нельзя: следующий игрок уже сходил.';

  @override
  String get gamesInDevelopment => 'В разработке';

  @override
  String rulesPokerPlayers(int players) {
    return 'Игроки: $players.';
  }

  @override
  String get rulesPokerIntro => 'Техасский холдем. Каждому раздают 2 карты в руку; на стол выходят 5 общих карт.';

  @override
  String get rulesPokerPlay => 'Раунды ставок: префлоп, флоп, тёрн и ривер. Можно фолд, колл, бет или рейз.';

  @override
  String get rulesPokerWin => 'Побеждает лучшая комбинация из пяти карт (свои + общие) или тот, кто остался один после фолдов.';

  @override
  String get pokerFold => 'Фолд';

  @override
  String get pokerCheck => 'Чек';

  @override
  String pokerCall(int amount) {
    return 'Колл $amount';
  }

  @override
  String get pokerCallShort => 'Колл';

  @override
  String get pokerRaise => 'Рейз';

  @override
  String pokerRaiseTo(int amount) {
    return 'Рейз до $amount';
  }

  @override
  String get pokerRaiseTitle => 'Рейз';

  @override
  String get pokerAllIn => 'Ва-банк';

  @override
  String get pokerAllInBadge => 'Ва-банк';

  @override
  String get pokerFolded => 'Пас';

  @override
  String pokerPot(int amount) {
    return 'Банк: $amount';
  }

  @override
  String get pokerYourTurn => 'Ваш ход';

  @override
  String pokerToAct(String name) {
    return 'Ходит $name';
  }

  @override
  String pokerWinner(String name) {
    return 'Выиграл $name';
  }

  @override
  String get pokerYouWonHand => 'Вы забрали банк!';

  @override
  String pokerWinners(String names) {
    return 'Выиграли $names';
  }

  @override
  String pokerYouWonHandWith(String names) {
    return 'Вы и $names забрали банк!';
  }

  @override
  String get pokerListAnd => 'и';

  @override
  String get pokerHandOver => 'Раздача окончена';

  @override
  String get pokerStreetPreflop => 'Префлоп';

  @override
  String get pokerStreetFlop => 'Флоп';

  @override
  String get pokerStreetTurn => 'Тёрн';

  @override
  String get pokerStreetRiver => 'Ривер';

  @override
  String get pokerStreetShowdown => 'Вскрытие';

  @override
  String get pokerHandHighCard => 'Старшая карта';

  @override
  String get pokerHandOnePair => 'Пара';

  @override
  String get pokerHandTwoPair => 'Две пары';

  @override
  String get pokerHandThreeOfAKind => 'Тройка';

  @override
  String get pokerHandStraight => 'Стрит';

  @override
  String get pokerHandFlush => 'Флеш';

  @override
  String get pokerHandFullHouse => 'Фулл-хаус';

  @override
  String get pokerHandFourOfAKind => 'Каре';

  @override
  String get pokerHandStraightFlush => 'Стрит-флеш';

  @override
  String get pokerHandRoyalFlush => 'Роял-флеш';

  @override
  String get pokerCombinationsTitle => 'Комбинации';

  @override
  String pokerHandNumber(int n) {
    return 'Раздача $n';
  }

  @override
  String pokerBlinds(int sb, int bb) {
    return 'Блайнды $sb/$bb';
  }

  @override
  String get pokerTableYouWon => 'Вы выиграли стол!';

  @override
  String get pokerNextHandSoon => 'Следующая раздача…';

  @override
  String get pokerShowCards => 'Показать карты';

  @override
  String get rulesPokerTable => 'Стол играется до победителя — кто соберёт все фишки. Блайнды растут каждые 6–8 раздач: вдвоём — 8, втроём — 7, вчетвером — 6. Победитель забирает весь банк ставки, остальные теряют свою ставку.';

  @override
  String get gamesRules => 'Правила';

  @override
  String get gamesRulesTitle => 'Правила игры';

  @override
  String get gamesCreate => 'Создать игру';

  @override
  String get gamesJoin => 'Присоединиться';

  @override
  String get gamesOpponentTurn => 'Ход соперника';

  @override
  String get gamesCurrentGame => 'Текущая игра';

  @override
  String get gamesInvitedYou => 'Вас пригласили';

  @override
  String get gamesTurnTime => 'Время на ход';

  @override
  String get gamesGridSize => 'Размер сетки';

  @override
  String get gamesSwapSides => 'Смена сторон';

  @override
  String get gamesNoCenter => 'Запрет центра';

  @override
  String get gamesObservation => 'Наблюдение';

  @override
  String get gamesObservationHint => 'Можно смотреть до конца партии';

  @override
  String get gamesFinishCurrentFirst => 'Сначала завершите текущую игру';

  @override
  String get gamesVariantClassic => 'Классика';

  @override
  String get gamesVariantGomoku => 'Гомоку';

  @override
  String get gamesVariantUltimate => 'Ультимейт';

  @override
  String get gamesVariantMulti3 => 'На троих';

  @override
  String get gamesVariantMulti4 => 'На четверых';

  @override
  String get gamesDurakModePodkidnoi => 'Подкидной';

  @override
  String get gamesDurakModePerevodnoi => 'Переводной';

  @override
  String get gamesDurakDeck24 => '24 карты';

  @override
  String get gamesDurakDeck36 => '36 карт';

  @override
  String get gamesDurakDeck52 => '52 карты';

  @override
  String rulesDurakMode(String mode) {
    return 'Режим: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'Игроки: $players. Колода: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'Игра против бота, без ставок и лимита времени.';

  @override
  String get rulesDurakAttack => 'Атакующий кладёт карты, защитник бьёт (той же масти старше или козырем). Козырь бьётся только козырем старше.';

  @override
  String get rulesDurakBeat => 'Когда все карты биты — атакующий говорит «Бито», карты уходят в отбой. Иначе защитник берёт всё со стола.';

  @override
  String get rulesDurakLoser => 'Проигравший — у кого в конце партии остались карты, «дурак». Победитель один и забирает банк оставшихся. Если кто-то вышел из партии, его ставка делится поровну между оставшимися. В начале все ставят одинаковую ставку.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'Игроки $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Лобби $name';
  }

  @override
  String get lobbyMatchmake => 'Лобби';

  @override
  String get lobbyPrivateGame => 'Своя игра';

  @override
  String get lobbySearchingOpponent => 'Поиск соперника…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'Ищут эту игру: $count';
  }

  @override
  String get lobbyWaitingJoin => 'Ждём, пока кто-то нажмёт «Найти игру» или «Присоединиться»';

  @override
  String get lobbyInviteTitle => 'Приглашение в игру';

  @override
  String get lobbyInvitedToPlay => 'Вас пригласили сыграть';

  @override
  String get lobbyEnterGame => 'Войти в игру';

  @override
  String get lobbyGone => 'Этой игры уже нет';

  @override
  String get lobbyInvite => 'Пригласить';

  @override
  String get lobbyInviteSent => 'Приглашение отправлено';

  @override
  String get lobbyCopyLink => 'Отправить ссылку на игру';

  @override
  String get lobbyLinkCopied => 'Ссылка скопирована';

  @override
  String get lobbyNoFriendsOnline => 'Нет друзей онлайн. Отправьте ссылку на игру выше или дождитесь, пока друзья появятся в сети.';

  @override
  String get gameBot => 'Бот';

  @override
  String get gameOpponent => 'Соперник';

  @override
  String get gameYou => 'Вы';

  @override
  String get gameYouWon => 'Вы победили!';

  @override
  String get gameYouWonShort => 'Вы выиграли';

  @override
  String get gameYouLost => 'Вы проиграли';

  @override
  String get gameYouWonOpponentLeft => 'Вы победили, соперник вышел';

  @override
  String get gameYouWonOpponentTimeout => 'Вы победили, время соперника вышло';

  @override
  String get gameDraw => 'Ничья';

  @override
  String get gameExitTitle => 'Выход из игры';

  @override
  String get gameExitConfirm => 'Если вы выйдете, то вы проиграете. Выйти?';

  @override
  String get gameStay => 'Остаться';

  @override
  String get gameLeave => 'Выйти';

  @override
  String get gameSurrender => 'Сдаться';

  @override
  String get gameSurrenderTitle => 'Сдаться?';

  @override
  String get gameSurrenderConfirm => 'Если вы сдадитесь, вы проиграете. Сдаться?';

  @override
  String get gameOfferDraw => 'Предложить ничью';

  @override
  String get gameFlipBoard => 'Перевернуть доску';

  @override
  String get gameReviewStart => 'К началу партии';

  @override
  String get gameReviewPrev => 'Ход назад';

  @override
  String get gameReviewNext => 'Ход вперёд';

  @override
  String get gameReviewEnd => 'К текущей позиции';

  @override
  String get gameOfferDrawTitle => 'Предложить ничью?';

  @override
  String get gameOfferDrawConfirm => 'Отправить сопернику предложение ничьей?';

  @override
  String get gameAcceptDrawTitle => 'Принять ничью?';

  @override
  String get gameAcceptDrawConfirm => 'Соперник предлагает ничью. Принять?';

  @override
  String get gameDrawOffered => 'Ожидание ответа';

  @override
  String get gameConnecting => 'Подключение к игре…';

  @override
  String get gameWaitingOpponent => 'Ожидание соперника';

  @override
  String get gameRematchOffer => 'Соперник предлагает реванш';

  @override
  String get gameRematchDeclined => 'Соперник отклонил предложение поиграть';

  @override
  String get gameRematch => 'Новая игра';

  @override
  String get gameOtherOpponent => 'Другой соперник';

  @override
  String get gameSwapSidesAction => 'Сменить стороны';

  @override
  String get gameWriteMessage => 'Написать сообщение';

  @override
  String get chatsTitle => 'Чаты';

  @override
  String get chatsEmpty => 'Пока нет чатов.\nНажмите на иконку справа сверху, чтобы выбрать друга и начать диалог.';

  @override
  String get chatsNewChat => 'Новый чат';

  @override
  String get chatsNoMessages => 'Нет сообщений';

  @override
  String get chatsClearTitle => 'Очистить переписку?';

  @override
  String get chatsClearDesc => 'Диалог будет удалён без возможности восстановления.';

  @override
  String get chatsClearConfirm => 'Очистить';

  @override
  String get chatsBlockTitle => 'Заблокировать пользователя?';

  @override
  String get chatsBlockDesc => 'Вы больше не сможете писать друг другу. Диалог и дружба будут удалены.';

  @override
  String get chatsBlockConfirm => 'Заблокировать';

  @override
  String get chatsBlockedUsers => 'Заблокированные пользователи';

  @override
  String get chatsUnblock => 'Разблокировать';

  @override
  String get chatDialog => 'Диалог';

  @override
  String get chatEmpty => 'Сообщений пока нет.\nНапишите первое сообщение.';

  @override
  String get chatMessageHint => 'Сообщение';

  @override
  String get chatPaste => 'Вставить';

  @override
  String get chatEmoji => 'Смайлики';

  @override
  String get chatBuyEmojiHint => 'Купите смайлики в магазине на главной';

  @override
  String get chatEditing => 'Редактирование';

  @override
  String get chatToday => 'Сегодня';

  @override
  String get chatYesterday => 'Вчера';

  @override
  String get chatFriendsOnly => 'Текст только для друзей';

  @override
  String get emojiGroupEmotions => 'Эмоции';

  @override
  String get emojiGroupGame => 'Игровые';

  @override
  String get emojiGroupFlags => 'Флажки';

  @override
  String get emojiGroupAnimals => 'Животные';

  @override
  String get emojiGroupFood => 'Еда';

  @override
  String get emojiGroupTravel => 'Путешествия';

  @override
  String get emojiGroupParty => 'Праздник';

  @override
  String get emojiGroupObjects => 'Предметы';

  @override
  String get friendsTitle => 'Друзья';

  @override
  String get friendsTabFriends => 'Друзья';

  @override
  String get friendsTabIncoming => 'Входящие';

  @override
  String get friendsTabOutgoing => 'Исходящие';

  @override
  String get friendsAdd => 'Добавить в друзья';

  @override
  String get friendsRequestSent => 'Заявка отправлена';

  @override
  String get friendsFindTab => 'Найти друга';

  @override
  String get friendsSearchHint => 'Поиск по нику';

  @override
  String get friendsSearchPrompt => 'Используйте поиск, чтобы найти новых друзей';

  @override
  String get friendsNothingFound => 'Ничего не найдено';

  @override
  String get friendsEmpty => 'У вас пока нет друзей';

  @override
  String get friendsSearchNoMatches => 'Нет друзей, удовлетворяющих поиску';

  @override
  String get friendsIncomingSearchNoMatches => 'Нет входящих заявок по запросу';

  @override
  String get friendsOutgoingSearchNoMatches => 'Нет исходящих заявок по запросу';

  @override
  String get friendsNoIncoming => 'Нет входящих заявок';

  @override
  String get friendsNoOutgoing => 'Нет исходящих заявок';

  @override
  String get friendsAlreadyFriends => 'Уже в друзьях';

  @override
  String get friendsRemoveTitle => 'Убрать из друзей?';

  @override
  String get friendsRemoved => 'Пользователь удалён из друзей';

  @override
  String get friendsRequestAccepted => 'Заявка принята';

  @override
  String get friendsRequestDeclined => 'Заявка отклонена';

  @override
  String get friendsRequestCancelled => 'Заявка отменена';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileSignInPrompt => 'Войдите в аккаунт';

  @override
  String get profileSignInHint => 'Чтобы настроить личный профиль';

  @override
  String get profileEdit => 'Редактировать';

  @override
  String get profileCollections => 'Коллекции';

  @override
  String get profileAge => 'Возраст';

  @override
  String get profileGender => 'Пол';

  @override
  String get profileGenderUnset => 'Не указан';

  @override
  String get profileGenderMale => 'Мужской';

  @override
  String get profileGenderFemale => 'Женский';

  @override
  String get profileAvatar => 'Аватар';

  @override
  String get profileUploadPhoto => 'Загрузить фото';

  @override
  String get profileChangePhoto => 'Поменять аватар';

  @override
  String get shopTitle => 'Магазин';

  @override
  String get shopEmojis => 'Смайлики';

  @override
  String get shopEmojisSubtitle => 'Анимированные эмодзи для чата';

  @override
  String get shopCollections => 'Коллекции';

  @override
  String get shopCollectionsSubtitle => 'Витрина профиля, подарки и доход';

  @override
  String get shopStakes => 'Ставки';

  @override
  String get shopStakesSubtitle => 'Разблокировка повышенных ставок';

  @override
  String get shopThemes => 'Темы';

  @override
  String get shopThemesSubtitle => 'Платное оформление приложения';

  @override
  String get shopEmojisHelp => 'Анимированные смайлики для чата. Купите набор — и отправляйте его в сообщениях друзьям.';

  @override
  String get shopCollectionsHelp => 'Продать можно только новую или винтажную коллекцию: продажа 80% от стоимости у нового и продажа 300% от стоимости у винтажа. Потрепанное, уставшее и ветхое продать нельзя.\n\nСоберите набор предметов: они появляются в витрине профиля, их можно дарить. Каждый предмет каждый день приносит монеты, а полный набор — ещё и отдельный бонус.\n\nДневной доход предмета зависит от состояния и считается от обычной суммы. Новое приносит 100%. Потрепанное — 60%. Уставшее — 40%. Ветхое — 100%. Винтажный предмет приносит 200%, то есть вдвое больше обычного дохода.\n\nБонус полного набора не меняется, пока набор не станет винтажным. Набор винтажный, когда винтажный каждый его предмет: тогда бонус составляет 300%, втрое больше обычного.\n\nСостояние зависит от того, как давно предмет у вас. Новое — первые 7 дней. Потрепанное — с 8-го дня до 2 месяцев. Уставшее — с 2 до 6 месяцев. Ветхое — с 6 месяцев до года. Винтаж — от года.';

  @override
  String get shopStakesHelp => 'Разблокируйте более высокие ставки в играх. Чем выше ставка, тем больше банк и выигрыш.';

  @override
  String get shopThemesHelp => 'Тема «Неон» покупается один раз и хранится на аккаунте. После покупки её можно включить в настройках. Без покупки тема не включается, в том числе на другом устройстве. Без сети уже купленная тема остаётся доступной.';

  @override
  String get inventoryTitle => 'Предметы';

  @override
  String get inventoryEmpty => 'Пока ничего нет — загляните в магазин';

  @override
  String get inventoryFrames => 'Рамки';

  @override
  String get inventoryThemes => 'Темы';

  @override
  String get inventoryClaim => 'Забрать';

  @override
  String get inventorySell => 'Продать';

  @override
  String get inventoryGift => 'Подарить';

  @override
  String get messageEdited => 'изменено';

  @override
  String get messageDeleted => 'Сообщение удалено';

  @override
  String get photo => 'Фото';

  @override
  String get camera => 'Камера';

  @override
  String get gallery => 'Галерея';

  @override
  String get connectionError => 'Не удалось подключиться к серверу.';

  @override
  String get serverError => 'Ошибка сервера. Попробуйте позже.';

  @override
  String get sessionExpired => 'Сессия истекла. Войдите заново.';

  @override
  String get errNoInternet => 'Нет подключения к интернету.';

  @override
  String get errTimeout => 'Превышено время ожидания. Попробуйте ещё раз.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'Сервер не ответил за $seconds с. Проверьте интернет и нажмите «Повторить».';
  }

  @override
  String get loadErrorTimeoutUnknown => 'Сервер не ответил вовремя. Проверьте интернет и нажмите «Повторить».';

  @override
  String get loadErrorNoConnection => 'Нет связи с сервером. Проверьте интернет и нажмите «Повторить».';

  @override
  String get loadErrorUnavailable => 'Сервер сейчас недоступен. Подождите немного и нажмите «Повторить».';

  @override
  String get loadErrorGeneric => 'Запрос не выполнился. Нажмите «Повторить». Если ошибка останется, проверьте интернет.';

  @override
  String get errGamesUnavailable => 'Игры временно недоступны';

  @override
  String get errSettingsSaveFailed => 'Не удалось сохранить настройку';

  @override
  String get errPushPermission => 'Разрешите уведомления в настройках браузера или системы.';

  @override
  String get balanceTitle => 'Баланс';

  @override
  String get coinBronze => 'Бронза';

  @override
  String get coinSilver => 'Серебро';

  @override
  String get coinGold => 'Золото';

  @override
  String get coinDiamond => 'Бриллиант';

  @override
  String get balanceZeroBronze => '0 бронзовых';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бронзовых',
      many: '$count бронзовых',
      few: '$count бронзовые',
      one: '$count бронзовая',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count серебряных',
      many: '$count серебряных',
      few: '$count серебряные',
      one: '$count серебряная',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count золотых',
      many: '$count золотых',
      few: '$count золотые',
      one: '$count золотая',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бриллиантов',
      many: '$count бриллиантов',
      few: '$count бриллианта',
      one: '$count бриллиант',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/день';
  }

  @override
  String get balanceAbbrBronze => 'бр';

  @override
  String get balanceAbbrSilver => 'с.';

  @override
  String get balanceAbbrGold => 'з.';

  @override
  String get commonBackHome => 'Назад на главную';

  @override
  String get commonCopied => 'Скопировано';

  @override
  String get commonClear => 'Очистить';

  @override
  String get commonTryLater => 'Попробуйте позже.';

  @override
  String get commonTryRefresh => 'Попробуйте обновить страницу.';

  @override
  String get coinsTitle => 'Монеты';

  @override
  String get coinsLoginReward => 'Монеты за вход';

  @override
  String get coinsLoginAvailableToday => 'Доступна награда за сегодня';

  @override
  String get coinsLoginStreak => 'Ежедневная серия входов';

  @override
  String get coinsFriendReward => 'Монеты за друга';

  @override
  String get coinsTasks => 'Задания';

  @override
  String get coinsTasksSubtitle => 'Награды за профиль, друзей и игры';

  @override
  String get coinsTasksRewards => 'Есть награды к получению';

  @override
  String coinsFriendRewardHint(String amount) {
    return '+$amount за регистрацию по ссылке';
  }

  @override
  String get coinsLoadRewardsFailed => 'Не удалось загрузить награды';

  @override
  String get coinsClaimReward => 'Забрать награду';

  @override
  String get coinsAlreadyClaimed => 'Уже получено';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · сегодня';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · ещё 1 день';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · ещё $remaining';
  }

  @override
  String get coinsInviteFriend => 'Пригласи друга';

  @override
  String coinsInviteHint(String amount) {
    return '+$amount за каждого, кто зарегистрируется по вашей ссылке';
  }

  @override
  String get coinsCopyLink => 'Скопировать ссылку';

  @override
  String get coinsHowItWorks => 'Как это работает';

  @override
  String get coinsHowStep1 => 'Скопируйте ссылку и отправьте другу';

  @override
  String get coinsHowStep2 => 'Друг регистрируется по этой ссылке';

  @override
  String coinsHowStep3(String amount) {
    return 'Вам начисляется $amount';
  }

  @override
  String get achievementsTitle => 'Достижения';

  @override
  String achievementsProgress(String progress) {
    return 'Прогресс: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'Рамка получена';

  @override
  String get achievementsClaimed => 'Получено';

  @override
  String get achievementsOpenFrame => 'Открыть рамку';

  @override
  String friendsRemoveConfirm(String name) {
    return 'Вы уверены, что хотите удалить $name из друзей?';
  }

  @override
  String get friendsRemoveConfirmAction => 'Убрать';

  @override
  String get friendsRemove => 'Удалить из друзей';

  @override
  String get friendsAcceptRequest => 'Принять заявку';

  @override
  String get friendsDeclineRequest => 'Отклонить заявку';

  @override
  String get friendsCancelRequest => 'Отменить заявку';

  @override
  String get friendsSendRequest => 'Отправить заявку в друзья';

  @override
  String get friendsRequestAlreadySent => 'Заявка уже отправлена';

  @override
  String get friendsIncomingStatus => 'Входящая заявка';

  @override
  String get friendsOutgoingStatus => 'Исходящая заявка';

  @override
  String get friendsNotFriends => 'Не в друзьях';

  @override
  String get friendsCollapseSearch => 'Свернуть поиск';

  @override
  String get friendsExpandSearch => 'Показать поиск';

  @override
  String get friendsLoadFailed => 'Не удалось загрузить друзей';

  @override
  String friendsSince(String date) {
    return 'Дружите с: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'Входящая заявка: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'Исходящая заявка: $date';
  }

  @override
  String get userInfoTitle => 'Информация о пользователе';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age лет',
      many: '$age лет',
      few: '$age года',
      one: '$age год',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'Купить';

  @override
  String get shopBuyTitle => 'Купить?';

  @override
  String get shopBuyStakeTitle => 'Купить ставку?';

  @override
  String get shopBuyEmojiTitle => 'Купить смайлик?';

  @override
  String get shopBuyCollectionTitle => 'Купить коллекцию?';

  @override
  String shopPrice(String price) {
    return 'Цена: $price';
  }

  @override
  String get shopOwned => 'Куплено';

  @override
  String get shopHave => 'Есть';

  @override
  String get shopEmpty => 'Пока пусто';

  @override
  String shopPurchased(String title) {
    return '$title куплен';
  }

  @override
  String get shopEmojiUses => 'Получите: 10 использований';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 использований';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 использований';
  }

  @override
  String get shopBuyTen => 'Купить · 10 шт.';

  @override
  String shopDailyIncome(String amount) {
    return 'Доход: $amount';
  }

  @override
  String get shopBuyOnce => 'Покупка один раз';

  @override
  String get shopSellRefund => 'Продажа зависит от состояния коллекции';

  @override
  String get collectionConditionNew => 'Новое';

  @override
  String get collectionConditionWorn => 'Потрепанное';

  @override
  String get collectionConditionTired => 'Уставшее';

  @override
  String get collectionConditionShabby => 'Ветхое';

  @override
  String get collectionConditionVintage => 'Винтаж';

  @override
  String shopCollectionAdded(String title) {
    return '$title добавлен в профиль';
  }

  @override
  String shopSetBonus(int percent) {
    return 'бонус группы +$percent%';
  }

  @override
  String get shopSetComplete => 'Собрано';

  @override
  String shopSetProgress(int owned, int total) {
    return 'Собрано · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'Продать?';

  @override
  String inventorySellDesc(String amount) {
    return 'Вы получите $amount';
  }

  @override
  String get inventoryCollectionNotSellable => 'Продать можно только новую или винтажную коллекцию.';

  @override
  String get inventoryCollectionNotSellableTitle => 'Нельзя продать';

  @override
  String get inventoryCollectionNotSellableHint => 'Продать можно только новый предмет или винтажный. Воспользуйтесь эликсиром, чтобы изменить состояние.';

  @override
  String inventorySold(String amount) {
    return 'Продано: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'Сначала добавьте друзей';

  @override
  String get inventoryGiftTitle => 'Подарить коллекцию?';

  @override
  String inventoryGiftDesc(String title, String name) {
    return 'Подарить «$title» пользователю $name?';
  }

  @override
  String inventoryGifted(String title) {
    return 'Подарено: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'У этого пользователя уже есть эта коллекция';

  @override
  String get inventoryGiftSelf => 'Нельзя подарить коллекцию самому себе';

  @override
  String get inventoryGiftNotOwned => 'У вас нет этого предмета';

  @override
  String get inventoryLoadFailed => 'Не удалось загрузить предметы';

  @override
  String get inventoryNoCollections => 'Нет коллекций — купите в магазине';

  @override
  String get inventoryNoEmojis => 'Нет смайликов — купите в магазине';

  @override
  String get inventoryNoFrames => 'Нет рамок — выиграйте 10 игр в лиге (достижения)';

  @override
  String get inventoryNoThemes => 'Нет купленных тем — загляните в магазин';

  @override
  String get inventoryNoStakes => 'Нет купленных ставок';

  @override
  String inventoryEmojiLeft(int count) {
    return 'Осталось $count';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'Доход: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'Доход завтра: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'Доход:';

  @override
  String get inventoryIncomeTomorrowLabel => 'Доход завтра:';

  @override
  String inventoryStakeGold(String amount) {
    return 'Можно ставить $amount золота';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return 'Можно ставить $amount серебра';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return 'Получено +$amount';
  }

  @override
  String get chatsLoadFailed => 'Не удалось загрузить чаты';

  @override
  String get chatsLoadListFailed => 'Не удалось загрузить список';

  @override
  String get chatsBlockedEmpty => 'Список пуст';

  @override
  String chatsBlockedAt(String date) {
    return 'Заблокирован: $date';
  }

  @override
  String get chatsCreateFailed => 'Не удалось создать чат';

  @override
  String get chatsNeedFriendsFirst => 'Сначала добавьте друзей, потом можно открыть чат.';

  @override
  String get chatsFriendsNotFound => 'Друзья не найдены';

  @override
  String get chatsFindFriendHint => 'Найти друга по нику';

  @override
  String get chatsSelectChat => 'Выберите чат';

  @override
  String get chatsSelectHint => 'Выберите диалог из списка слева';

  @override
  String get chatEditFailed => 'Не удалось изменить сообщение';

  @override
  String get chatSendFailed => 'Не удалось отправить сообщение';

  @override
  String get chatDeleteFailed => 'Не удалось удалить сообщение';

  @override
  String get chatEmojiSendFailed => 'Не удалось отправить смайлик';

  @override
  String get chatLoadFailed => 'Не удалось загрузить сообщения';

  @override
  String get chatBackToGame => 'Назад в игру';

  @override
  String get chatBackToChats => 'Назад к чатам';

  @override
  String get chatActions => 'Действия с чатом';

  @override
  String get chatAutoTranslate => 'Автоперевод';

  @override
  String get chatScrollToEnd => 'В конец переписки';

  @override
  String chatReplyingTo(String name) {
    return 'В ответ $name';
  }

  @override
  String get chatGift => 'Подарок';

  @override
  String get chatCollection => 'Коллекция';

  @override
  String get chatGiftCollection => 'Подарок · коллекция';

  @override
  String get chatThisUser => 'этого пользователя';

  @override
  String get gamesLobbyLoadFailed => 'Не удалось загрузить лобби.';

  @override
  String get gamesTapChangeStake => 'Нажмите для смены ставки';

  @override
  String get gamesTapChangeTurnTime => 'Нажмите для смены времени на ход';

  @override
  String get gamesTapChangeGrid => 'Нажмите для смены размера сетки';

  @override
  String get gamesSwapSidesHint => 'O может стать X после 1-го хода';

  @override
  String get gamesNoCenterHint => 'Первый ход не в центр';

  @override
  String get lobbyInviteSentShort => 'Отправлено';

  @override
  String get lobbySearchShort => 'Поиск';

  @override
  String get lobbySearchPlayers => 'Поиск игроков';

  @override
  String get lobbyInviteDeclinedShort => 'Отказ';

  @override
  String get lobbyInvitesSentWaiting => 'Приглашения отправлены. Ожидайте ответа.';

  @override
  String get lobbyLinkCopiedHint => 'Вставьте её в чат или сообщение другу';

  @override
  String get lobbyCopyLinkHint => 'Скопировать ссылку в буфер обмена';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name приглашает вас сыграть в $game';
  }

  @override
  String gameOpponentWon(String name) {
    return 'Победил $name';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'Время вышло. Победил $name';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds с';
  }

  @override
  String get adminTitle => 'Админка';

  @override
  String get tournamentsTitle => 'Турниры';

  @override
  String get profileAgeInvalid => 'Введите возраст от 1 до 111';

  @override
  String get profileSaveFailed => 'Не удалось сохранить профиль';

  @override
  String get profileNameHint => 'Латиница, цифры, _ до 10 символов';

  @override
  String get profileNameLatinOnly => 'Только латинские символы';

  @override
  String get profileAgeHint => 'От 1 до 111';

  @override
  String get profileAboutHint => 'До 100 символов (по желанию)';

  @override
  String get profileProcessingPhoto => 'Обработка фото…';

  @override
  String get profileCropTitle => 'Выбери область аватара';

  @override
  String get profileCropHint => 'Масштабируй и двигай фото';

  @override
  String get profileApply => 'Применить';

  @override
  String get profilePreparing => 'Подготовка…';

  @override
  String get profileGalleryTitle => 'Фото';

  @override
  String get profileGalleryAdd => 'Добавить фото';

  @override
  String get profileMakePrimary => 'Сделать основным';

  @override
  String get profilePhotoDelete => 'Удалить фото';

  @override
  String get profilePhotosLimit => 'Можно загрузить не больше 3 фото';

  @override
  String get profilePhotosEmpty => 'Пока нет фото';

  @override
  String get profilePhotoUploadFailed => 'Не удалось загрузить фото';

  @override
  String get profilePhotoDeleteFailed => 'Не удалось удалить фото';

  @override
  String get profilePhotoTooLarge => 'Фото слишком большое';

  @override
  String get profileSetPrimaryFailed => 'Не удалось сделать основным';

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
    return 'Крестики-нолики на поле $grid. Ходят по очереди, X начинает.';
  }

  @override
  String rulesWin(int n) {
    return 'Победа: нужно выстроить $n в ряд по горизонтали, вертикали или диагонали.';
  }

  @override
  String get rulesNoTimeLimit => 'Без ограничения по времени на ход.';

  @override
  String rulesTurnTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String rulesStake(String stake) {
    return 'Ставка: $stake.';
  }

  @override
  String get lossReasonTimeout => 'Время вышло';

  @override
  String get lossReasonSurrender => 'Вы сдались';

  @override
  String get lossReasonCheckmate => 'Мат';

  @override
  String get lossReasonNoMoves => 'Нет ходов';

  @override
  String get lossReasonGiveaway => 'Не отдали шашки';

  @override
  String get lossReasonCorners => 'Не заняли углы';

  @override
  String get lossReasonOpponentOut => 'Соперник вышел';

  @override
  String get lossReasonFool => 'Вы дурак';

  @override
  String get lossReasonShips => 'Корабли потоплены';

  @override
  String get lossReasonLine => 'Три в ряд';

  @override
  String get lossReasonNardy => 'Соперник вывел фишки';

  @override
  String get lossReasonChips => 'Фишки кончились';

  @override
  String get rulesSwap => 'Смена сторон: O может поменяться местами с X после первого хода X.';

  @override
  String get rulesNoCenter => 'Запрет центра: X не может ходить в центр первым ходом.';

  @override
  String get collectionSetLegends => 'Легенды';

  @override
  String get collectionSetSpace => 'Космос';

  @override
  String get collectionSetGems => 'Драгоценности';

  @override
  String get collectionSetParty => 'Праздник';

  @override
  String get collectionSetNature => 'Природа';

  @override
  String get collectionSetAdventures => 'Приключения';

  @override
  String collectionCardMeta(String amount) {
    return 'Коллекция · витрина · подарок · продажа · +$amount';
  }

  @override
  String get coinsDayOne => 'день';

  @override
  String get coinsDayFew => 'дня';

  @override
  String get coinsDayMany => 'дней';

  @override
  String get giftFriendTitle => 'Подарить другу';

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
      other: '$count смайликов · по $price',
      many: '$count смайликов · по $price',
      few: '$count смайлика · по $price',
      one: '$count смайлик · по $price',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'Развернуть панель';

  @override
  String get chatsCollapsePanel => 'Свернуть панель';

  @override
  String get chatReplySourceMissing => 'Исходное сообщение не найдено';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ставка $n серебра',
      many: 'Ставка $n серебра',
      few: 'Ставка $n серебра',
      one: 'Ставка $n серебро',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ставка $n золота',
      many: 'Ставка $n золота',
      few: 'Ставка $n золота',
      one: 'Ставка $n золото',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Право ставить $n серебра в играх',
      many: 'Право ставить $n серебра в играх',
      few: 'Право ставить $n серебра в играх',
      one: 'Право ставить $n серебро в играх',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Право ставить $n золота в играх',
      many: 'Право ставить $n золота в играх',
      few: 'Право ставить $n золота в играх',
      one: 'Право ставить $n золото в играх',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'себе';

  @override
  String get chatReplyPeer => 'собеседнику';

  @override
  String get verifyEmailTitle => 'Подтверждение email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'Мы отправили код на $email';
  }

  @override
  String get verifyEmailCodeLabel => 'Код из письма';

  @override
  String get verifyEmailCodeRequired => 'Введите код';

  @override
  String get verifyEmailSubmit => 'Подтвердить';

  @override
  String get verifyEmailResend => 'Отправить код ещё раз';

  @override
  String get verifyEmailResent => 'Новый код отправлен';

  @override
  String get oauthOrContinue => 'или войти через';

  @override
  String get oauthGoogle => 'Google';

  @override
  String get oauthApple => 'Apple';

  @override
  String get oauthYandex => 'Яндекс';

  @override
  String get oauthVK => 'VK';

  @override
  String get oauthError => 'Не удалось войти через сервис';

  @override
  String get oauthCallbackTitle => 'Вход…';

  @override
  String verifyEmailResendIn(String time) {
    return 'Отправить код ещё раз через $time';
  }

  @override
  String verifyEmailDevCodeHint(String code) {
    return 'Почта ещё не настроена на сервере. Код для входа: $code';
  }

  @override
  String get loginForgotPassword => 'Забыли пароль?';

  @override
  String get forgotPasswordTitle => 'Сброс пароля';

  @override
  String get forgotPasswordSubtitle => 'Введите email или логин — пришлём код на почту аккаунта';

  @override
  String get forgotPasswordSubmit => 'Отправить код';

  @override
  String get forgotPasswordSent => 'Если аккаунт существует, код отправлен на почту';

  @override
  String get resetPasswordTitle => 'Новый пароль';

  @override
  String resetPasswordSubtitle(String email) {
    return 'Код отправлен на $email';
  }

  @override
  String get resetPasswordCodeLabel => 'Код из письма';

  @override
  String get resetPasswordCodeRequired => 'Введите код';

  @override
  String get resetPasswordNewLabel => 'Новый пароль';

  @override
  String get resetPasswordNewRequired => 'Введите новый пароль';

  @override
  String get resetPasswordNewShort => 'Минимум 6 символов';

  @override
  String get resetPasswordConfirmLabel => 'Повторите пароль';

  @override
  String get resetPasswordConfirmMismatch => 'Пароли не совпадают';

  @override
  String get resetPasswordSubmit => 'Сохранить пароль';

  @override
  String get resetPasswordResend => 'Отправить код ещё раз';

  @override
  String get resetPasswordResent => 'Новый код отправлен';

  @override
  String resetPasswordResendIn(String time) {
    return 'Отправить код ещё раз через $time';
  }

  @override
  String get resetPasswordBackToLogin => 'Вернуться ко входу';

  @override
  String get statsTitle => 'Статистика';

  @override
  String get statsLoadFailed => 'Не удалось загрузить статистику';

  @override
  String get statsAllGames => 'Все игры';

  @override
  String get statsEmptyTitle => 'Пока нет сыгранных партий';

  @override
  String get statsEmptyHint => 'Сыграйте первую игру, чтобы здесь появилась статистика.';

  @override
  String get statsWins => 'Победы';

  @override
  String get statsDraws => 'Ничьи';

  @override
  String get statsLosses => 'Поражения';

  @override
  String get statsWinRate => 'Процент побед';

  @override
  String get statsTopWon => 'Больше всего выиграл у';

  @override
  String get statsTopDrawn => 'Больше всего ничьих с';

  @override
  String get statsTopLost => 'Больше всего проиграл';

  @override
  String get statsTimePlayed => 'Время в игре';

  @override
  String get statsYourScore => 'Ваш счёт';

  @override
  String get profileShowStats => 'Показывать статистику';

  @override
  String get statsDurationZeroMinutes => '0 мин';

  @override
  String get gameYouWonOpponentForfeit => 'Соперник сдался. Вы победили!';

  @override
  String get lobbyLeaveTitle => 'Покинуть лобби?';

  @override
  String get lobbyLeaveConfirm => 'Лобби будет удалено после выхода. Приглашённые друзья получат отказ.';

  @override
  String get lobbyLeave => 'Покинуть';

  @override
  String statsDurationHours(int hours) {
    return '$hours ч';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'Вы сдались. $name победил';
  }

  @override
  String get supportTitle => 'Поддержка';

  @override
  String get supportUnavailable => 'Поддержка недоступна';

  @override
  String get supportOpenFailed => 'Не удалось открыть чат с поддержкой';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Вам начислено $amount монет',
      many: 'Вам начислено $amount монет',
      few: 'Вам начислено $amount монеты',
      one: 'Вам начислена $amount монета',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Списано $amount монет',
      many: 'Списано $amount монет',
      few: 'Списано $amount монеты',
      one: 'Списана $amount монета',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'Вам начислены монеты';

  @override
  String get coinsClaim => 'Забрать';

  @override
  String get durakActionPass => 'Пас';

  @override
  String get durakRoleTook => 'Забрал';

  @override
  String get durakRoleBeats => 'Бьёт';

  @override
  String get durakRoleThrowIn => 'Подкид';

  @override
  String get durakRoleTurn => 'Ход';

  @override
  String get durakRoleDefends => 'Отбивается';

  @override
  String get durakStatusTaking => 'Беру';

  @override
  String get durakHintDefenderTurn => 'Ход защитника';

  @override
  String get gameYouEliminated => 'Вы выбыли';

  @override
  String gameYouPlaced(int place) {
    return 'Вы заняли $place-е место';
  }

  @override
  String get gameOverNeutral => 'Партия окончена';

  @override
  String gameTurnOf(String name) {
    return 'Ход $name';
  }

  @override
  String get chatGroupTooltip => 'Чат группы';

  @override
  String get lobbyChatNotReady => 'Чат лобби ещё не создан';

  @override
  String get chatsGroupChat => 'Групповой чат';

  @override
  String chatsMembersCount(int count) {
    return 'Участники: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count уч.';
  }

  @override
  String get chatsYouSuffix => '(вы)';

  @override
  String get chatTitleDurak3 => 'Дурак на троих';

  @override
  String get chatTitleDurak4 => 'Дурак на четверых';

  @override
  String get rulesTttUltimate => 'Ультимейт: 9 мини-полей 3×3. Ход в клетку отправляет соперника в соответствующее мини-поле. Выигрывает тот, кто собрал линию на мета-поле.';

  @override
  String get rulesTttMulti3 => 'На троих: поле 3×3, трое игроков (X, O, △). Кто собрал линию из своих знаков — побеждает.';

  @override
  String get rulesTttMulti4 => 'На четверых: поле 4×4, четверо игроков (X, O, △, □). Кто собрал линию из своих знаков — побеждает.';

  @override
  String get adminUsersTab => 'Пользователи';

  @override
  String get adminSupportTab => 'Поддержка';

  @override
  String get adminSearchHint => 'Поиск по email или нику';

  @override
  String get adminRoleAdmins => 'Админы';

  @override
  String get adminRoleUsers => 'Пользователи';

  @override
  String get adminRoleAll => 'Все роли';

  @override
  String get adminStatusFrozen => 'Замороженные';

  @override
  String get adminStatusActive => 'Активные';

  @override
  String get adminStatusAny => 'Любой статус';

  @override
  String get adminOrderDesc => 'По убыванию';

  @override
  String get adminOrderAsc => 'По возрастанию';

  @override
  String adminLoadFailed(String error) {
    return 'Ошибка загрузки: $error';
  }

  @override
  String get adminUsersEmpty => 'Пользователи не найдены';

  @override
  String get adminSortLastSeen => 'По последнему визиту';

  @override
  String get adminSortEmail => 'По email';

  @override
  String get adminSortCreated => 'По дате рег.';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount бр.';
  }

  @override
  String get adminRevokeAdmin => 'Убрать админа';

  @override
  String get adminGrantAdmin => 'Сделать админом';

  @override
  String get adminAdminRevoked => 'Права админа сняты';

  @override
  String get adminAdminGranted => 'Права админа выданы';

  @override
  String get adminGrantCoins => 'Начислить монеты';

  @override
  String get adminWriteSupport => 'Написать от поддержки';

  @override
  String get adminUnfreeze => 'Разморозить';

  @override
  String get adminFreeze => 'Заморозить';

  @override
  String get adminUnfrozen => 'Разморожен';

  @override
  String get adminFrozenDone => 'Заморожен';

  @override
  String get adminResetPassword => 'Сбросить пароль';

  @override
  String get adminCoinsAmountHint => 'Количество (отрицательное = списание)';

  @override
  String get adminReasonOptional => 'Причина (необязательно)';

  @override
  String get adminGrantSent => 'Карточка отправлена в чат поддержки';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Списано $amount бронзовых',
      many: 'Списано $amount бронзовых',
      few: 'Списано $amount бронзовые',
      one: 'Списана $amount бронзовая',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'Начислить';

  @override
  String get adminNewPasswordHint => 'Новый пароль (мин. 6)';

  @override
  String get adminPasswordReset => 'Пароль сброшен';

  @override
  String get adminResetVerb => 'Сбросить';

  @override
  String adminShortError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get adminSupportEmpty => 'Нет обращений в поддержку';

  @override
  String get adminUserFallback => 'Пользователь';

  @override
  String get apiErrTooManyRequests => 'Слишком много запросов. Попробуйте позже.';

  @override
  String get apiErrMoveConflict => 'Ход конфликтует. Повторите.';

  @override
  String get shopElixirs => 'Эликсиры';

  @override
  String get shopElixirsSubtitle => 'Омоложение, старение и ускорение коллекций';

  @override
  String get shopElixirsHelp => 'Три полки: омоложение, старение и ускорение. На каждой шесть эликсиров — по одному на набор коллекций. Эликсир действует только на свой набор.\n\nОмоложение делает коллекцию на шаг новее и не новее, чем новое. Старение делает на шаг старше и не старше, чем ветхое. Ускорение только для ветхой: до винтажа остаётся 3 месяца, один раз. Винтаж эликсиром не наступает.\n\nКупленный эликсир лежит в предметах. Его применяют с карточки коллекции или с карточки эликсира. Каждый раз тратится одна штука.';

  @override
  String get elixirGroupRejuvenate => 'Омоложение';

  @override
  String get elixirGroupAge => 'Старение';

  @override
  String get elixirGroupAccelerate => 'Ускорение';

  @override
  String get elixirEffectRejuvenate => 'омоложения';

  @override
  String get elixirEffectAge => 'старения';

  @override
  String get elixirEffectAccelerate => 'ускорения';

  @override
  String get elixirAdjCelebration => 'Праздничный';

  @override
  String get elixirAdjNature => 'Природный';

  @override
  String get elixirAdjLegends => 'Легендарный';

  @override
  String get elixirAdjCosmic => 'Космический';

  @override
  String get elixirAdjAdventure => 'Приключенческий';

  @override
  String get elixirAdjJewels => 'Драгоценный';

  @override
  String elixirName(String adjective, String effect) {
    return '$adjective эликсир $effect';
  }

  @override
  String get elixirHelpRejuvenate => 'Делает коллекцию на шаг новее. Не новее, чем новое.';

  @override
  String get elixirHelpAge => 'Делает коллекцию на шаг старше. Не старше, чем ветхое.';

  @override
  String get elixirHelpAccelerate => 'Только для ветхой. До винтажа остаётся 3 месяца, один раз.';

  @override
  String get elixirUseRejuvenate => 'Омолодить';

  @override
  String get elixirUseAge => 'Состарить';

  @override
  String get elixirUseAccelerate => 'Ускорить';

  @override
  String get elixirUse => 'Использовать';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часов',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минут',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минута',
    );
    return '$_temp0';
  }

  @override
  String elixirSetOnly(String set) {
    return 'Только набор «$set».';
  }

  @override
  String get elixirPickCollection => 'Выберите коллекцию';

  @override
  String get elixirNoTarget => 'Нет коллекции этого набора, на которую эликсир подействует';

  @override
  String get elixirApplied => 'Эликсир применён';

  @override
  String get elixirConfirmTitle => 'Применить эликсир?';

  @override
  String elixirConfirmBody(String elixir, String collection) {
    return '$elixir\n$collection';
  }

  @override
  String get inventoryNoElixirs => 'Нет эликсиров — купите в магазине';

  @override
  String get elixirNotApplicable => 'Сейчас этот эликсир на коллекцию не подействует';

  @override
  String get elixirWrongSet => 'Эликсир от другого набора';

  @override
  String get elixirNotOwned => 'Эликсира нет';

  @override
  String collectionUntil(String state, String left) {
    return 'До $state $left';
  }

  @override
  String get collectionLeftSoon => 'меньше минуты';

  @override
  String get collectionCondGenNew => 'нового';

  @override
  String get collectionCondGenWorn => 'потрепанного';

  @override
  String get collectionCondGenTired => 'уставшего';

  @override
  String get collectionCondGenShabby => 'ветхого';

  @override
  String get collectionCondGenVintage => 'винтажа';

  @override
  String get statsRecentTitle => 'Последние партии';

  @override
  String get statsOutcomeWin => 'Победа';

  @override
  String get statsOutcomeLoss => 'Поражение';

  @override
  String get statsOutcomeDraw => 'Ничья';

  @override
  String get statsAllModes => 'Все режимы';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'Игра';

  @override
  String get statsSelectMode => 'Режим';

  @override
  String get statsRecentEmpty => 'Пока нет партий';

  @override
  String rulesPlayers(int players) {
    return 'Игроки: $players.';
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
  String get gamesPokerModeHoldem => 'Техасский холдем';

  @override
  String get rulesStakeNone => 'Без ставки.';

  @override
  String get rulesDominoSeaPair => 'Два дубля за ход: если у вас есть дубли обоих концов цепочки, их можно положить сразу — по одному на каждый конец.';

  @override
  String get rulesDominoSeaLone => 'Осталась на руках одна кость 0-0 — пишут 25, одна 6-6 — 50. Остались только 0-0 и 6-6 вместе — пишут 12.';

  @override
  String get rulesDominoSeaFast => 'Быстрый кон: если кон начат с 6-6, проигравшему пишут ровно 50, если с 0-0 — 75. Зайти с 6-6 или 0-0 можно, только когда у всех соперников уже есть запись. Рыба в быстром коне не считается.';

  @override
  String get dominoPlayPair => 'Два дубля';

  @override
  String get btEnableTitle => 'Bluetooth рядом';

  @override
  String get btIntroText => 'Играйте и переписывайтесь с теми, кто рядом, без интернета. Телефоны находят друг друга сами.';

  @override
  String get btEnable => 'Включить Bluetooth';

  @override
  String get btDisable => 'Выключить Bluetooth';

  @override
  String get btStarting => 'Включаем Bluetooth…';

  @override
  String get btBlockedPermission => 'Нужен доступ к Bluetooth. Разрешите приложению находить устройства поблизости, а на Android — ещё и геопозицию: без неё система не даёт искать соседей.';

  @override
  String get btBlockedOff => 'Bluetooth выключен. Включите его на телефоне.';

  @override
  String get btBlockedUnsupported => 'На этом устройстве Bluetooth недоступен.';

  @override
  String get btOpenSettings => 'Открыть настройки';

  @override
  String get btSearching => 'Ищем людей рядом…';

  @override
  String get btSearchingHint => 'Попросите друга открыть приложение, включить офлайн режим и Bluetooth.';

  @override
  String get btNearby => 'Рядом';

  @override
  String get btAway => 'Не рядом';

  @override
  String get btRoomEmpty => 'Сообщения идут напрямую с телефона на телефон и хранятся только на них.';

  @override
  String get btRoomAway => 'Собеседник не рядом. Сообщение уйдёт, когда он появится.';

  @override
  String get btOnLink => 'На связи';

  @override
  String get btRadioOffRoom => 'Bluetooth не включён. Включите его на устройстве.';

  @override
  String get btRoomQueued => 'Собеседник рядом. Сообщение уйдёт, когда откроется канал.';

  @override
  String get btFriendWhenOnline => 'Заявка уйдёт, когда вы подключитесь к интернету.';

  @override
  String get btDeleteChat => 'Удалить переписку';

  @override
  String get btPlay => 'По Bluetooth';

  @override
  String get btPlayBot => 'С ботом';

  @override
  String get btLobbyTitle => 'Игра по Bluetooth';

  @override
  String get btLobbySearching => 'Ищем соперника рядом…';

  @override
  String get btLobbyHint => 'Соперник должен открыть эту же игру и нажать «По Bluetooth».';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'Игроки: $count из $max';
  }

  @override
  String get btLobbyStart => 'Начать игру';

  @override
  String btLobbyWaitHost(String name) {
    return 'Игру начнёт $name';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name ищет соперника в другой игре';
  }

  @override
  String get btLobbyFailed => 'Не удалось начать игру. Попробуйте ещё раз.';

  @override
  String get btYou => 'Вы';

  @override
  String btPlayerLeft(String name) {
    return '$name вышел из игры';
  }

  @override
  String btPlayerWaiting(String name) {
    return 'Связь с $name пропала. Ждём…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name снова на связи';
  }

  @override
  String btHostLeft(String name) {
    return 'Игра закрыта: $name вышел';
  }

  @override
  String get btOfflineHint => 'Рядом с друзьями можно играть и переписываться по Bluetooth.';

  @override
  String get gameNewGame => 'Новая игра';

  @override
  String get onlineOfferTitle => 'Офлайн режим';

  @override
  String get onlineOfferBody => 'Сейчас включён офлайн: без интернета доступны только Bluetooth и игры с ботами.';

  @override
  String get onlineOfferGoOnline => 'Перейти в онлайн';

  @override
  String get onlineOfferStayOffline => 'Остаться в офлайне';

  @override
  String get onlineStayOfflineNoInternet => 'Интернета всё ещё нет. Вы остаётесь в офлайне.';

  @override
  String get onlineStayOfflineServer => 'Сервер всё ещё недоступен. Вы остаётесь в офлайне.';

  @override
  String get btLobbySectionTitle => 'Лобби по Bluetooth';

  @override
  String get btLobbyJoin => 'Войти';

  @override
  String btLobbyCreatedBy(String name) {
    return 'Создал $name';
  }

  @override
  String btLobbySettingsDiffer(String name) {
    return 'У $name другие настройки';
  }

  @override
  String get btLobbySettingsDifferHint => 'Партия начнётся только с настройками того лобби, в которое вы войдёте.';

  @override
  String get btLobbyInviteNearby => 'Пригласить рядом';

  @override
  String btLobbyInvite(String name) {
    return 'Пригласить $name';
  }

  @override
  String get btLobbyInviteShort => 'Пригласить';

  @override
  String btLobbyInviteReceived(String name) {
    return '$name приглашает в игру';
  }

  @override
  String get btNearbyPlayerNotifyTitle => 'Рядом игрок';

  @override
  String btNearbyPlayerNotifyBody(String name) {
    return '$name рядом по Bluetooth';
  }

  @override
  String get btLobbyNotifyTitle => 'Лобби по Bluetooth';

  @override
  String btLobbyNotifyBody(String name, String game) {
    return '$name открыл $game';
  }

  @override
  String get btInviteNotifyTitle => 'Приглашение в игру';

  @override
  String btInviteNotifyBody(String name) {
    return '$name приглашает в игру по Bluetooth';
  }

  @override
  String get onlineGoOnlineNoServer => 'Нет связи с сервером.';

  @override
  String get petTitle => 'Питомец';

  @override
  String get petClassBase => 'Базовый';

  @override
  String get petClassSmart => 'Умный';

  @override
  String get petClassCheerful => 'Весёлый';

  @override
  String get petClassCunning => 'Хитрый';

  @override
  String get petClassBold => 'Смелый';

  @override
  String get petStageChick => 'Птенец';

  @override
  String get petStageAdult => 'Взрослый';

  @override
  String get petStageWise => 'Мудрый';

  @override
  String petHealthValue(int health) {
    return 'Здоровье: $health';
  }

  @override
  String get petMoodHealthy => 'Питомец бодрый и сытый';

  @override
  String get petMoodTired => 'Питомец устал';

  @override
  String get petMoodWeak => 'Питомец ослаб без ухода';

  @override
  String get petBonusTitle => 'Бонус к награде';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'Партии: $progress из 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'Золото: $progress из 100 ($gold)';
  }

  @override
  String get petClassHint => 'Класс меняется от любимых игр: шахматы и шашки — умный, крестики-нолики и UNO — весёлый, дурак и покер — хитрый, морской бой, нарды и домино — смелый.';

  @override
  String get petFeedTitle => 'Кормление';

  @override
  String get petFeedBronze => 'Бронза';

  @override
  String get petFeedSilver => 'Серебро';

  @override
  String get petFeedGold => 'Золото';

  @override
  String get petFeedAction => 'Покормить';

  @override
  String get petFeedConfirmTitle => 'Покормить питомца?';

  @override
  String get petFeedConfirmBronze => 'Списать 1 бронзу и немного поднять здоровье?';

  @override
  String get petFeedConfirmSilver => 'Списать 1 серебро и восстановить здоровье?';

  @override
  String get petFeedConfirmGold => 'Списать 1 золото: пауза голода и вклад в рост бонуса?';

  @override
  String get petFeedSuccess => 'Питомец покормлен';

  @override
  String get petFeedOffline => 'Без сети кормить питомца нельзя';

  @override
  String get petPeerHint => 'Класс, стадия и облик питомца этого игрока';

  @override
  String petFindBronze(String amount) {
    return 'Питомец нашёл $amount';
  }

  @override
  String petFindSilver(String amount) {
    return 'Питомец нашёл $amount';
  }

  @override
  String petFindGold(String amount) {
    return 'Питомец нашёл $amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'Питомец: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Сезонные эффекты фона';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Снег, лепестки, блики и листья за интерфейсом';

  @override
  String get settingsSimplifiedGraphicsTitle => 'Упрощённая графика';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'Включите, чтобы убрать снег, частицы, лупу и тяжёлые эффекты. Выключите — сезонный фон снова появится. На слабых устройствах включается сама';

  @override
  String get homeSeasonTitle => 'Сезон';

  @override
  String get homeSeasonSubtitle => 'Победы месяца и сезонная награда';

  @override
  String get homeSeasonRewards => 'Есть сезонные награды к получению';

  @override
  String get seasonScreenTitle => 'Сезон';

  @override
  String get seasonWinter => 'Зима';

  @override
  String get seasonSpring => 'Весна';

  @override
  String get seasonSummer => 'Лето';

  @override
  String get seasonAutumn => 'Осень';

  @override
  String get seasonMonthJanuary => 'Январь';

  @override
  String get seasonMonthFebruary => 'Февраль';

  @override
  String get seasonMonthMarch => 'Март';

  @override
  String get seasonMonthApril => 'Апрель';

  @override
  String get seasonMonthMay => 'Май';

  @override
  String get seasonMonthJune => 'Июнь';

  @override
  String get seasonMonthJuly => 'Июль';

  @override
  String get seasonMonthAugust => 'Август';

  @override
  String get seasonMonthSeptember => 'Сентябрь';

  @override
  String get seasonMonthOctober => 'Октябрь';

  @override
  String get seasonMonthNovember => 'Ноябрь';

  @override
  String get seasonMonthDecember => 'Декабрь';

  @override
  String seasonStageLabel(String season, int stage, String month) {
    return '$season · этап $stage из 3 · $month';
  }

  @override
  String seasonDates(String start, String end) {
    return '$start — $end';
  }

  @override
  String seasonCountdown(int days, int hours) {
    return 'До конца этапа: $days д $hours ч';
  }

  @override
  String seasonWinsProgress(int wins, int target) {
    return '$wins из $target побед';
  }

  @override
  String seasonMilestoneTitle(int wins) {
    return '$wins побед';
  }

  @override
  String get seasonClaimMilestone => 'Забрать';

  @override
  String get seasonClaimed => 'Получено';

  @override
  String get seasonClaimForWins => 'Забрать за победы';

  @override
  String get seasonBuyGold => 'Купить за золото';

  @override
  String get seasonTopUpGold => 'Докупить золотом';

  @override
  String get seasonBuyPast => 'Купить по повышенной цене';

  @override
  String get seasonOwned => 'Уже в коллекции';

  @override
  String get seasonNeedOnline => 'Получить или купить сезонную награду можно только при связи с сервером';

  @override
  String get seasonBuyTitle => 'Сезонная награда';

  @override
  String seasonBuyConfirm(String price) {
    return 'Списать $price?';
  }

  @override
  String get seasonMainReward => 'Сезонная награда месяца';

  @override
  String get seasonUnclaimedPast => 'Незабранные награды прошлых месяцев';

  @override
  String get seasonRewardLocked => 'Эта сезонная награда пока недоступна';

  @override
  String get collectionSetSeasonal => 'Сезонные награды';

  @override
  String collectionCardMetaSeasonal(String amount) {
    return 'Сезонная награда · витрина · +$amount';
  }

  @override
  String profileSeasonalBadge(int owned, int total) {
    return 'Сезонные награды · $owned из $total';
  }

  @override
  String get seasonLoadFailed => 'Не удалось загрузить сезон';
}
