import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_be.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_uz.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('en'),
    Locale('uk'),
    Locale('be'),
    Locale('kk'),
    Locale('uz'),
    Locale('de'),
    Locale('fr'),
    Locale('es'),
    Locale('it'),
    Locale('pt'),
    Locale('pl'),
    Locale('nl'),
    Locale('tr'),
    Locale('zh'),
    Locale('ja'),
    Locale('ko'),
    Locale('hi'),
    Locale('ar'),
    Locale('he'),
    Locale('th'),
    Locale('vi'),
    Locale('id'),
    Locale('cs'),
    Locale('el'),
    Locale('sv'),
    Locale('nb'),
    Locale('da'),
    Locale('fi')
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Zozu Games'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navProfile;

  /// No description provided for @navFriends.
  ///
  /// In ru, this message translates to:
  /// **'Друзья'**
  String get navFriends;

  /// No description provided for @navChats.
  ///
  /// In ru, this message translates to:
  /// **'Чаты'**
  String get navChats;

  /// No description provided for @navGames.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get navGames;

  /// No description provided for @navSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingsThemeTitle;

  /// No description provided for @settingsThemeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDusk.
  ///
  /// In ru, this message translates to:
  /// **'Сумерки'**
  String get settingsThemeDusk;

  /// No description provided for @settingsThemeNight.
  ///
  /// In ru, this message translates to:
  /// **'Ночь'**
  String get settingsThemeNight;

  /// No description provided for @settingsThemeLightHint.
  ///
  /// In ru, this message translates to:
  /// **'Светлый фон и чёрный текст'**
  String get settingsThemeLightHint;

  /// No description provided for @settingsThemeDuskHint.
  ///
  /// In ru, this message translates to:
  /// **'Тёплый тёмный фон'**
  String get settingsThemeDuskHint;

  /// No description provided for @settingsThemeNightHint.
  ///
  /// In ru, this message translates to:
  /// **'Холодный тёмный фон'**
  String get settingsThemeNightHint;

  /// No description provided for @settingsThemeNeon.
  ///
  /// In ru, this message translates to:
  /// **'Неон'**
  String get settingsThemeNeon;

  /// No description provided for @settingsThemeNeonHint.
  ///
  /// In ru, this message translates to:
  /// **'Киберпанк: циан и маджента'**
  String get settingsThemeNeonHint;

  /// No description provided for @settingsThemeLocked.
  ///
  /// In ru, this message translates to:
  /// **'Закрыто — сначала купите тему'**
  String get settingsThemeLocked;

  /// No description provided for @settingsThemeNeedPurchase.
  ///
  /// In ru, this message translates to:
  /// **'Сначала купите тему «Неон»'**
  String get settingsThemeNeedPurchase;

  /// No description provided for @settingsThemeBuyOffline.
  ///
  /// In ru, this message translates to:
  /// **'Купить тему можно только при связи с сервером'**
  String get settingsThemeBuyOffline;

  /// No description provided for @settingsSoundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Звук'**
  String get settingsSoundTitle;

  /// No description provided for @settingsSoundSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Игры и уведомления'**
  String get settingsSoundSubtitle;

  /// No description provided for @settingsSoundGames.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get settingsSoundGames;

  /// No description provided for @settingsSoundNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get settingsSoundNotifications;

  /// No description provided for @settingsSoundTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ход'**
  String get settingsSoundTurn;

  /// No description provided for @settingsHapticsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вибрация'**
  String get settingsHapticsTitle;

  /// No description provided for @settingsHapticsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Нажатие, победа, раздача и уведомления'**
  String get settingsHapticsSubtitle;

  /// No description provided for @settingsGamepadTitle.
  ///
  /// In ru, this message translates to:
  /// **'Контроллер'**
  String get settingsGamepadTitle;

  /// No description provided for @settingsGamepadSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Геймпад для меню и партий'**
  String get settingsGamepadSubtitle;

  /// No description provided for @settingsGamepadConnected.
  ///
  /// In ru, this message translates to:
  /// **'Подключён: {name}'**
  String settingsGamepadConnected(String name);

  /// No description provided for @settingsGamepadDisconnected.
  ///
  /// In ru, this message translates to:
  /// **'Геймпад не найден. Подключите контроллер и нажмите любую кнопку.'**
  String get settingsGamepadDisconnected;

  /// No description provided for @settingsGamepadGenericName.
  ///
  /// In ru, this message translates to:
  /// **'Контроллер'**
  String get settingsGamepadGenericName;

  /// No description provided for @settingsGamepadHelpNavigate.
  ///
  /// In ru, this message translates to:
  /// **'Навигация'**
  String get settingsGamepadHelpNavigate;

  /// No description provided for @settingsGamepadHelpConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get settingsGamepadHelpConfirm;

  /// No description provided for @settingsGamepadHelpBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get settingsGamepadHelpBack;

  /// No description provided for @settingsGamepadHelpTabs.
  ///
  /// In ru, this message translates to:
  /// **'Вкладки'**
  String get settingsGamepadHelpTabs;

  /// No description provided for @settingsGamepadHelpPlay.
  ///
  /// In ru, this message translates to:
  /// **'Курсор на поле и в руке: шашки, крестики-нолики, морской бой, дурак, уно, покер и нарды'**
  String get settingsGamepadHelpPlay;

  /// No description provided for @settingsGamepadHelpCards.
  ///
  /// In ru, this message translates to:
  /// **'Карты'**
  String get settingsGamepadHelpCards;

  /// No description provided for @settingsGamepadHelpKeyboard.
  ///
  /// In ru, this message translates to:
  /// **'Клавиатура'**
  String get settingsGamepadHelpKeyboard;

  /// No description provided for @settingsGamepadHelpBalance.
  ///
  /// In ru, this message translates to:
  /// **'Баланс'**
  String get settingsGamepadHelpBalance;

  /// No description provided for @settingsGamepadHelpLogout.
  ///
  /// In ru, this message translates to:
  /// **'Выход'**
  String get settingsGamepadHelpLogout;

  /// No description provided for @settingsGamepadHelpPage.
  ///
  /// In ru, this message translates to:
  /// **'Страница'**
  String get settingsGamepadHelpPage;

  /// No description provided for @settingsGamepadLayoutXbox.
  ///
  /// In ru, this message translates to:
  /// **'Раскладка Xbox'**
  String get settingsGamepadLayoutXbox;

  /// No description provided for @settingsGamepadLayoutPlayStation.
  ///
  /// In ru, this message translates to:
  /// **'Раскладка PlayStation'**
  String get settingsGamepadLayoutPlayStation;

  /// No description provided for @settingsGamepadLayoutNintendo.
  ///
  /// In ru, this message translates to:
  /// **'Раскладка Nintendo'**
  String get settingsGamepadLayoutNintendo;

  /// No description provided for @gamepadKeyboardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Клавиатура'**
  String get gamepadKeyboardTitle;

  /// No description provided for @gamepadKeyboardSpace.
  ///
  /// In ru, this message translates to:
  /// **'Пробел'**
  String get gamepadKeyboardSpace;

  /// No description provided for @gamepadLegendConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get gamepadLegendConfirm;

  /// No description provided for @gamepadLegendBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get gamepadLegendBack;

  /// No description provided for @gamepadLegendTabs.
  ///
  /// In ru, this message translates to:
  /// **'Вкладки'**
  String get gamepadLegendTabs;

  /// No description provided for @gamepadLegendCycle.
  ///
  /// In ru, this message translates to:
  /// **'Сменить'**
  String get gamepadLegendCycle;

  /// No description provided for @gamepadConnectedSnack.
  ///
  /// In ru, this message translates to:
  /// **'Контроллер подключён: {name}'**
  String gamepadConnectedSnack(String name);

  /// No description provided for @settingsOfflineModeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Режим сети'**
  String get settingsOfflineModeTitle;

  /// No description provided for @settingsOfflineModeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн: игра с ботом сразу, без ставок и наград, без чатов и друзей. Покупки сохраняются и применяются в режиме онлайн. Онлайн — когда есть интернет или по настройке пользователя.'**
  String get settingsOfflineModeSubtitle;

  /// No description provided for @settingsModeOnline.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн'**
  String get settingsModeOnline;

  /// No description provided for @settingsModeOffline.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн'**
  String get settingsModeOffline;

  /// No description provided for @gamesAlternateStartsHint.
  ///
  /// In ru, this message translates to:
  /// **'По очереди кто начинает партию'**
  String get gamesAlternateStartsHint;

  /// No description provided for @rulesAlternateStarts.
  ///
  /// In ru, this message translates to:
  /// **'Кто ходит первым чередуется от партии к партии.'**
  String get rulesAlternateStarts;

  /// No description provided for @offlineBadgeTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн режим'**
  String get offlineBadgeTooltip;

  /// No description provided for @offlineBadgeNoLink.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи'**
  String get offlineBadgeNoLink;

  /// No description provided for @offlineBadgeCanGoOnline.
  ///
  /// In ru, this message translates to:
  /// **'Связь есть — можно перейти в онлайн'**
  String get offlineBadgeCanGoOnline;

  /// No description provided for @offlineModePopupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн режим'**
  String get offlineModePopupTitle;

  /// No description provided for @offlineModePopupBody.
  ///
  /// In ru, this message translates to:
  /// **'Включён офлайн режим. Играйте с ботом без ставок и наград. Чаты, друзья и лобби скрыты. Покупки применятся в режиме онлайн.'**
  String get offlineModePopupBody;

  /// No description provided for @offlineModePopupSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get offlineModePopupSettings;

  /// No description provided for @offlineModeOfferBody.
  ///
  /// In ru, this message translates to:
  /// **'Нет интернета или связь очень слабая. Можно включить офлайн режим и играть с ботом.'**
  String get offlineModeOfferBody;

  /// No description provided for @offlineModeOfferAction.
  ///
  /// In ru, this message translates to:
  /// **'Включить офлайн'**
  String get offlineModeOfferAction;

  /// No description provided for @serverUnreachableTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером'**
  String get serverUnreachableTitle;

  /// No description provided for @serverUnreachableBody.
  ///
  /// In ru, this message translates to:
  /// **'Не получается связаться с сервером. Проверьте интернет и повторите попытку или перейдите в офлайн режим.'**
  String get serverUnreachableBody;

  /// No description provided for @serverUnreachableGoOffline.
  ///
  /// In ru, this message translates to:
  /// **'Перейти в офлайн'**
  String get serverUnreachableGoOffline;

  /// No description provided for @serverUnreachableStillDown.
  ///
  /// In ru, this message translates to:
  /// **'Связи всё ещё нет.'**
  String get serverUnreachableStillDown;

  /// No description provided for @serverReachableAgain.
  ///
  /// In ru, this message translates to:
  /// **'Связь с сервером восстановлена.'**
  String get serverReachableAgain;

  /// No description provided for @offlineOnlineOnlyHint.
  ///
  /// In ru, this message translates to:
  /// **'Доступно в режиме онлайн'**
  String get offlineOnlineOnlyHint;

  /// No description provided for @gamesPlay.
  ///
  /// In ru, this message translates to:
  /// **'Играть'**
  String get gamesPlay;

  /// No description provided for @offlineGameTitle.
  ///
  /// In ru, this message translates to:
  /// **'Игра с ботом'**
  String get offlineGameTitle;

  /// No description provided for @offlineGameHint.
  ///
  /// In ru, this message translates to:
  /// **'Без ставок и наград · только офлайн'**
  String get offlineGameHint;

  /// No description provided for @offlineBotWon.
  ///
  /// In ru, this message translates to:
  /// **'Бот победил'**
  String get offlineBotWon;

  /// No description provided for @offlineBotThinking.
  ///
  /// In ru, this message translates to:
  /// **'Ход бота…'**
  String get offlineBotThinking;

  /// No description provided for @offlinePlayAgain.
  ///
  /// In ru, this message translates to:
  /// **'Новая игра'**
  String get offlinePlayAgain;

  /// No description provided for @offlineBotName.
  ///
  /// In ru, this message translates to:
  /// **'Бот {n}'**
  String offlineBotName(int n);

  /// No description provided for @durakActionTake.
  ///
  /// In ru, this message translates to:
  /// **'Взять'**
  String get durakActionTake;

  /// No description provided for @durakActionAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get durakActionAll;

  /// No description provided for @durakActionDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get durakActionDone;

  /// No description provided for @durakActionBito.
  ///
  /// In ru, this message translates to:
  /// **'Бито'**
  String get durakActionBito;

  /// No description provided for @durakHintDefend.
  ///
  /// In ru, this message translates to:
  /// **'Отбивайтесь'**
  String get durakHintDefend;

  /// No description provided for @durakHintDefendOrTransfer.
  ///
  /// In ru, this message translates to:
  /// **'Отбивайтесь или переведите'**
  String get durakHintDefendOrTransfer;

  /// No description provided for @durakHintOpponentDefends.
  ///
  /// In ru, this message translates to:
  /// **'Соперник отбивается'**
  String get durakHintOpponentDefends;

  /// No description provided for @durakHintThrowInFirst.
  ///
  /// In ru, this message translates to:
  /// **'Подкиньте карты (макс. 5 в первом отбое)'**
  String get durakHintThrowInFirst;

  /// No description provided for @durakHintThrowIn.
  ///
  /// In ru, this message translates to:
  /// **'Подкиньте карты или ждите отбоя'**
  String get durakHintThrowIn;

  /// No description provided for @durakHintOpponentThrows.
  ///
  /// In ru, this message translates to:
  /// **'Соперник подкидывает'**
  String get durakHintOpponentThrows;

  /// No description provided for @durakHintTakeFollow.
  ///
  /// In ru, this message translates to:
  /// **'Подкиньте вдогонку или нажмите «Готово»'**
  String get durakHintTakeFollow;

  /// No description provided for @durakHintOpponentTakeFollow.
  ///
  /// In ru, this message translates to:
  /// **'Соперник может подкинуть вдогонку'**
  String get durakHintOpponentTakeFollow;

  /// No description provided for @durakHintBito.
  ///
  /// In ru, this message translates to:
  /// **'Подкиньте карту или скажите «Бито»'**
  String get durakHintBito;

  /// No description provided for @durakHintOpponentBito.
  ///
  /// In ru, this message translates to:
  /// **'Соперник подкидывает или говорит «Бито»'**
  String get durakHintOpponentBito;

  /// No description provided for @durakHintYourAttack.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ход — атакуйте'**
  String get durakHintYourAttack;

  /// No description provided for @durakHintOpponentAttack.
  ///
  /// In ru, this message translates to:
  /// **'Атакует соперник'**
  String get durakHintOpponentAttack;

  /// No description provided for @durakHintYouLost.
  ///
  /// In ru, this message translates to:
  /// **'Вы проиграли — вы дурак'**
  String get durakHintYouLost;

  /// No description provided for @durakHintDrawAllOut.
  ///
  /// In ru, this message translates to:
  /// **'Ничья — все вышли'**
  String get durakHintDrawAllOut;

  /// No description provided for @durakHintYouFinished.
  ///
  /// In ru, this message translates to:
  /// **'Вы вышли — ждём конца партии'**
  String get durakHintYouFinished;

  /// No description provided for @durakFirstLeadYou.
  ///
  /// In ru, this message translates to:
  /// **'Вы ходите'**
  String get durakFirstLeadYou;

  /// No description provided for @durakFirstLeadOpponent.
  ///
  /// In ru, this message translates to:
  /// **'Соперник ходит'**
  String get durakFirstLeadOpponent;

  /// No description provided for @durakFirstLeadBot.
  ///
  /// In ru, this message translates to:
  /// **'Бот ходит'**
  String get durakFirstLeadBot;

  /// No description provided for @durakFirstLeadOf.
  ///
  /// In ru, this message translates to:
  /// **'Ходит {name}'**
  String durakFirstLeadOf(String name);

  /// No description provided for @durakFirstLeadReason.
  ///
  /// In ru, this message translates to:
  /// **'Младший козырь'**
  String get durakFirstLeadReason;

  /// No description provided for @shopPurchaseQueued.
  ///
  /// In ru, this message translates to:
  /// **'Покупка сохранена — применится в режиме онлайн'**
  String get shopPurchaseQueued;

  /// No description provided for @shopPurchaseApplied.
  ///
  /// In ru, this message translates to:
  /// **'{title} — покупка применена'**
  String shopPurchaseApplied(String title);

  /// No description provided for @shopPurchaseRejected.
  ///
  /// In ru, this message translates to:
  /// **'{title} — покупка не применена: {reason}'**
  String shopPurchaseRejected(String title, String reason);

  /// No description provided for @settingsFriendsOnlyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения только от друзей'**
  String get settingsFriendsOnlyTitle;

  /// No description provided for @settingsFriendsOnlySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Кто не в друзьях, сможет отправлять только смайлики. Если мешает спам — временно заблокируйте пользователя.'**
  String get settingsFriendsOnlySubtitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get settingsNotifications;

  /// No description provided for @settingsPushChat.
  ///
  /// In ru, this message translates to:
  /// **'Чат'**
  String get settingsPushChat;

  /// No description provided for @settingsPushFriends.
  ///
  /// In ru, this message translates to:
  /// **'Друзья'**
  String get settingsPushFriends;

  /// No description provided for @settingsPushGames.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get settingsPushGames;

  /// No description provided for @settingsPushRewards.
  ///
  /// In ru, this message translates to:
  /// **'Награды'**
  String get settingsPushRewards;

  /// No description provided for @settingsAppVersion.
  ///
  /// In ru, this message translates to:
  /// **'Версия {version}'**
  String settingsAppVersion(String version);

  /// No description provided for @appUpdateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Доступно обновление'**
  String get appUpdateTitle;

  /// No description provided for @appUpdateBody.
  ///
  /// In ru, this message translates to:
  /// **'Вышла новая версия приложения. Обновитесь, чтобы продолжить.'**
  String get appUpdateBody;

  /// No description provided for @appUpdateWhatsNew.
  ///
  /// In ru, this message translates to:
  /// **'Что нового'**
  String get appUpdateWhatsNew;

  /// No description provided for @appUpdateOk.
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get appUpdateOk;

  /// No description provided for @appUpdateLaterBanner.
  ///
  /// In ru, this message translates to:
  /// **'После партии обновим приложение'**
  String get appUpdateLaterBanner;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите email или логин и пароль'**
  String get loginSubtitle;

  /// No description provided for @loginEmailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Email или логин'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get loginPasswordLabel;

  /// No description provided for @loginSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get loginSubmit;

  /// No description provided for @loginNoAccount.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта? Зарегистрироваться'**
  String get loginNoAccount;

  /// No description provided for @loginEmailRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите email или логин'**
  String get loginEmailRequired;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль'**
  String get loginPasswordRequired;

  /// No description provided for @loginTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get loginTooltip;

  /// No description provided for @logoutTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logoutTooltip;

  /// No description provided for @registerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Создайте аккаунт для игры'**
  String get registerSubtitle;

  /// No description provided for @registerNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя (логин)'**
  String get registerNameLabel;

  /// No description provided for @registerEmailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Email'**
  String get registerEmailLabel;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get registerPasswordLabel;

  /// No description provided for @registerSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get registerSubmit;

  /// No description provided for @registerHaveAccount.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт? Войти'**
  String get registerHaveAccount;

  /// No description provided for @registerNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите имя'**
  String get registerNameRequired;

  /// No description provided for @registerNameNoSpaces.
  ///
  /// In ru, this message translates to:
  /// **'Имя без пробелов'**
  String get registerNameNoSpaces;

  /// No description provided for @registerNameMax.
  ///
  /// In ru, this message translates to:
  /// **'Максимум 20 символов'**
  String get registerNameMax;

  /// No description provided for @registerNameHint.
  ///
  /// In ru, this message translates to:
  /// **'До 20 символов'**
  String get registerNameHint;

  /// No description provided for @registerEmailRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите email'**
  String get registerEmailRequired;

  /// No description provided for @registerEmailInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Некорректный email'**
  String get registerEmailInvalid;

  /// No description provided for @registerPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 6 символов'**
  String get registerPasswordHint;

  /// No description provided for @registerPasswordMin.
  ///
  /// In ru, this message translates to:
  /// **'Пароль не короче 6 символов'**
  String get registerPasswordMin;

  /// No description provided for @commonCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get commonEdit;

  /// No description provided for @commonReply.
  ///
  /// In ru, this message translates to:
  /// **'Ответить'**
  String get commonReply;

  /// No description provided for @commonSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get commonSend;

  /// No description provided for @commonClose.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get commonClose;

  /// No description provided for @openInApp.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в приложении'**
  String get openInApp;

  /// No description provided for @commonRetry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get commonRetry;

  /// No description provided for @commonLoading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка…'**
  String get commonLoading;

  /// No description provided for @commonError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка'**
  String get commonError;

  /// No description provided for @commonOnline.
  ///
  /// In ru, this message translates to:
  /// **'в сети'**
  String get commonOnline;

  /// No description provided for @commonOffline.
  ///
  /// In ru, this message translates to:
  /// **'не в сети'**
  String get commonOffline;

  /// No description provided for @commonOnlineCap.
  ///
  /// In ru, this message translates to:
  /// **'Онлайн'**
  String get commonOnlineCap;

  /// No description provided for @commonUser.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь'**
  String get commonUser;

  /// No description provided for @commonPlayer.
  ///
  /// In ru, this message translates to:
  /// **'Игрок'**
  String get commonPlayer;

  /// No description provided for @commonAboutMe.
  ///
  /// In ru, this message translates to:
  /// **'О себе'**
  String get commonAboutMe;

  /// No description provided for @commonBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get commonBack;

  /// No description provided for @commonAccept.
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get commonAccept;

  /// No description provided for @commonDecline.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get commonDecline;

  /// No description provided for @commonCreating.
  ///
  /// In ru, this message translates to:
  /// **'Создание…'**
  String get commonCreating;

  /// No description provided for @commonSearching.
  ///
  /// In ru, this message translates to:
  /// **'Поиск…'**
  String get commonSearching;

  /// No description provided for @commonInsufficientCoins.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно монет'**
  String get commonInsufficientCoins;

  /// No description provided for @commonNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Не найдено'**
  String get commonNotFound;

  /// No description provided for @commonServerErrorShort.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сервера'**
  String get commonServerErrorShort;

  /// No description provided for @commonForbidden.
  ///
  /// In ru, this message translates to:
  /// **'Недостаточно прав'**
  String get commonForbidden;

  /// No description provided for @commonUserBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь заблокирован'**
  String get commonUserBlocked;

  /// No description provided for @commonUserNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь не найден'**
  String get commonUserNotFound;

  /// No description provided for @commonGenericError.
  ///
  /// In ru, this message translates to:
  /// **'Произошла ошибка. Попробуйте ещё раз.'**
  String get commonGenericError;

  /// No description provided for @apiErrWrongGameType.
  ///
  /// In ru, this message translates to:
  /// **'Неверный тип игры'**
  String get apiErrWrongGameType;

  /// No description provided for @apiErrWrongGameTypeOrState.
  ///
  /// In ru, this message translates to:
  /// **'Неверный тип или состояние игры'**
  String get apiErrWrongGameTypeOrState;

  /// No description provided for @apiErrLobbyFull.
  ///
  /// In ru, this message translates to:
  /// **'Лобби заполнено'**
  String get apiErrLobbyFull;

  /// No description provided for @apiErrBadState.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка состояния игры'**
  String get apiErrBadState;

  /// No description provided for @apiErrIllegalMove.
  ///
  /// In ru, this message translates to:
  /// **'Такой ход нельзя сделать'**
  String get apiErrIllegalMove;

  /// No description provided for @apiErrUnknownMoveType.
  ///
  /// In ru, this message translates to:
  /// **'Неизвестный тип хода'**
  String get apiErrUnknownMoveType;

  /// No description provided for @apiErrNoOpponents.
  ///
  /// In ru, this message translates to:
  /// **'Нет соперников'**
  String get apiErrNoOpponents;

  /// No description provided for @apiErrNoOpponentsRematch.
  ///
  /// In ru, this message translates to:
  /// **'Нет соперников для реванша'**
  String get apiErrNoOpponentsRematch;

  /// No description provided for @apiErrAlreadyInLobby.
  ///
  /// In ru, this message translates to:
  /// **'Вы уже в этом лобби'**
  String get apiErrAlreadyInLobby;

  /// No description provided for @apiErrGameNotActive.
  ///
  /// In ru, this message translates to:
  /// **'Игра не активна'**
  String get apiErrGameNotActive;

  /// No description provided for @apiErrNotInBattle.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас не фаза боя'**
  String get apiErrNotInBattle;

  /// No description provided for @apiErrNotInSetup.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас не фаза расстановки'**
  String get apiErrNotInSetup;

  /// No description provided for @apiErrAlreadyReady.
  ///
  /// In ru, this message translates to:
  /// **'Вы уже готовы'**
  String get apiErrAlreadyReady;

  /// No description provided for @apiErrAlreadyForfeited.
  ///
  /// In ru, this message translates to:
  /// **'Вы уже сдались'**
  String get apiErrAlreadyForfeited;

  /// No description provided for @apiErrYouHaveForfeited.
  ///
  /// In ru, this message translates to:
  /// **'Вы сдались'**
  String get apiErrYouHaveForfeited;

  /// No description provided for @apiErrNoDrawOffer.
  ///
  /// In ru, this message translates to:
  /// **'Нет предложения ничьей'**
  String get apiErrNoDrawOffer;

  /// No description provided for @apiErrDrawOnlyPvp.
  ///
  /// In ru, this message translates to:
  /// **'Ничья доступна только против игрока'**
  String get apiErrDrawOnlyPvp;

  /// No description provided for @apiErrDrawOnly1v1.
  ///
  /// In ru, this message translates to:
  /// **'Ничья доступна только в игре 1 на 1'**
  String get apiErrDrawOnly1v1;

  /// No description provided for @apiErrDrawVsBot.
  ///
  /// In ru, this message translates to:
  /// **'Ничья недоступна против бота'**
  String get apiErrDrawVsBot;

  /// No description provided for @apiErrDrawMultiplayer.
  ///
  /// In ru, this message translates to:
  /// **'Ничья недоступна в игре на несколько игроков'**
  String get apiErrDrawMultiplayer;

  /// No description provided for @apiErrDeck24TwoPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Колода 24 только для двоих'**
  String get apiErrDeck24TwoPlayers;

  /// No description provided for @apiErrDeck52ThreeOrFour.
  ///
  /// In ru, this message translates to:
  /// **'Колода 52 только для 3 или 4 игроков'**
  String get apiErrDeck52ThreeOrFour;

  /// No description provided for @apiErrAccountFrozen.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт заморожен'**
  String get apiErrAccountFrozen;

  /// No description provided for @apiErrTurnTimeInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Время на ход должно быть 0, 20, 60 или 600 секунд'**
  String get apiErrTurnTimeInvalid;

  /// No description provided for @timeJustNow.
  ///
  /// In ru, this message translates to:
  /// **'только что'**
  String get timeJustNow;

  /// No description provided for @timeYesterday.
  ///
  /// In ru, this message translates to:
  /// **'вчера'**
  String get timeYesterday;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} мин назад'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} ч назад'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} дн. назад'**
  String timeDaysAgo(int count);

  /// No description provided for @timeWeekAgo.
  ///
  /// In ru, this message translates to:
  /// **'неделю назад'**
  String get timeWeekAgo;

  /// No description provided for @timeWeeksAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} нед. назад'**
  String timeWeeksAgo(int count);

  /// No description provided for @timeMonthAgo.
  ///
  /// In ru, this message translates to:
  /// **'месяц назад'**
  String get timeMonthAgo;

  /// No description provided for @timeMonthsAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} мес. назад'**
  String timeMonthsAgo(int count);

  /// No description provided for @timeYearAgo.
  ///
  /// In ru, this message translates to:
  /// **'год назад'**
  String get timeYearAgo;

  /// No description provided for @timeYearsAgo.
  ///
  /// In ru, this message translates to:
  /// **'{count} г. назад'**
  String timeYearsAgo(int count);

  /// No description provided for @weekdaySun.
  ///
  /// In ru, this message translates to:
  /// **'вс'**
  String get weekdaySun;

  /// No description provided for @weekdayMon.
  ///
  /// In ru, this message translates to:
  /// **'пн'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In ru, this message translates to:
  /// **'вт'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In ru, this message translates to:
  /// **'ср'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In ru, this message translates to:
  /// **'чт'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In ru, this message translates to:
  /// **'пт'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In ru, this message translates to:
  /// **'сб'**
  String get weekdaySat;

  /// No description provided for @monthJan.
  ///
  /// In ru, this message translates to:
  /// **'янв'**
  String get monthJan;

  /// No description provided for @monthFeb.
  ///
  /// In ru, this message translates to:
  /// **'фев'**
  String get monthFeb;

  /// No description provided for @monthMar.
  ///
  /// In ru, this message translates to:
  /// **'мар'**
  String get monthMar;

  /// No description provided for @monthApr.
  ///
  /// In ru, this message translates to:
  /// **'апр'**
  String get monthApr;

  /// No description provided for @monthMay.
  ///
  /// In ru, this message translates to:
  /// **'май'**
  String get monthMay;

  /// No description provided for @monthJun.
  ///
  /// In ru, this message translates to:
  /// **'июн'**
  String get monthJun;

  /// No description provided for @monthJul.
  ///
  /// In ru, this message translates to:
  /// **'июл'**
  String get monthJul;

  /// No description provided for @monthAug.
  ///
  /// In ru, this message translates to:
  /// **'авг'**
  String get monthAug;

  /// No description provided for @monthSep.
  ///
  /// In ru, this message translates to:
  /// **'сен'**
  String get monthSep;

  /// No description provided for @monthOct.
  ///
  /// In ru, this message translates to:
  /// **'окт'**
  String get monthOct;

  /// No description provided for @monthNov.
  ///
  /// In ru, this message translates to:
  /// **'ноя'**
  String get monthNov;

  /// No description provided for @monthDec.
  ///
  /// In ru, this message translates to:
  /// **'дек'**
  String get monthDec;

  /// No description provided for @homeAchievements.
  ///
  /// In ru, this message translates to:
  /// **'Достижения'**
  String get homeAchievements;

  /// No description provided for @homeAchievementsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваши игровые результаты'**
  String get homeAchievementsSubtitle;

  /// No description provided for @homeAchievementsRewards.
  ///
  /// In ru, this message translates to:
  /// **'Есть награды к получению'**
  String get homeAchievementsRewards;

  /// No description provided for @homeCoins.
  ///
  /// In ru, this message translates to:
  /// **'Монеты'**
  String get homeCoins;

  /// No description provided for @homeCoinsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Баланс и награды'**
  String get homeCoinsSubtitle;

  /// No description provided for @homeCoinsDailyReward.
  ///
  /// In ru, this message translates to:
  /// **'Доступна награда за вход'**
  String get homeCoinsDailyReward;

  /// No description provided for @homeItems.
  ///
  /// In ru, this message translates to:
  /// **'Предметы'**
  String get homeItems;

  /// No description provided for @homeItemsInventory.
  ///
  /// In ru, this message translates to:
  /// **'Ваш инвентарь'**
  String get homeItemsInventory;

  /// No description provided for @homeItemsGifted.
  ///
  /// In ru, this message translates to:
  /// **'Вам подарили коллекцию'**
  String get homeItemsGifted;

  /// No description provided for @homeItemsIncome.
  ///
  /// In ru, this message translates to:
  /// **'Можно забрать доход коллекций'**
  String get homeItemsIncome;

  /// No description provided for @homeShop.
  ///
  /// In ru, this message translates to:
  /// **'Магазин'**
  String get homeShop;

  /// No description provided for @homeShopSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Смайлы, ставки, коллекции, темы'**
  String get homeShopSubtitle;

  /// No description provided for @gamesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Игры'**
  String get gamesTitle;

  /// No description provided for @gamesFindMatch.
  ///
  /// In ru, this message translates to:
  /// **'Найти игру'**
  String get gamesFindMatch;

  /// No description provided for @gamesMyTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ход'**
  String get gamesMyTurn;

  /// No description provided for @gamesWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ожидание'**
  String get gamesWaiting;

  /// No description provided for @gamesLobbyTab.
  ///
  /// In ru, this message translates to:
  /// **'Лобби'**
  String get gamesLobbyTab;

  /// No description provided for @gamesTicTacToe.
  ///
  /// In ru, this message translates to:
  /// **'Крестики-нолики'**
  String get gamesTicTacToe;

  /// No description provided for @gamesDurak.
  ///
  /// In ru, this message translates to:
  /// **'Дурак'**
  String get gamesDurak;

  /// No description provided for @gamesBattleship.
  ///
  /// In ru, this message translates to:
  /// **'Морской бой'**
  String get gamesBattleship;

  /// No description provided for @gamesBattleshipRandomPlace.
  ///
  /// In ru, this message translates to:
  /// **'Расставить случайно'**
  String get gamesBattleshipRandomPlace;

  /// No description provided for @gamesBattleshipConfirmPlace.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get gamesBattleshipConfirmPlace;

  /// No description provided for @gamesBattleshipRotate.
  ///
  /// In ru, this message translates to:
  /// **'Повернуть'**
  String get gamesBattleshipRotate;

  /// No description provided for @gamesBattleshipSetupPhase.
  ///
  /// In ru, this message translates to:
  /// **'Расстановка'**
  String get gamesBattleshipSetupPhase;

  /// No description provided for @gamesBattleshipBattlePhase.
  ///
  /// In ru, this message translates to:
  /// **'Бой'**
  String get gamesBattleshipBattlePhase;

  /// No description provided for @gamesBattleshipWaitingOpponentSetup.
  ///
  /// In ru, this message translates to:
  /// **'Ожидание соперника…'**
  String get gamesBattleshipWaitingOpponentSetup;

  /// No description provided for @gamesBattleshipYouWon.
  ///
  /// In ru, this message translates to:
  /// **'Вы победили!'**
  String get gamesBattleshipYouWon;

  /// No description provided for @gamesBattleshipYouLost.
  ///
  /// In ru, this message translates to:
  /// **'Вы проиграли'**
  String get gamesBattleshipYouLost;

  /// No description provided for @gamesBattleshipShipsMustNotTouch.
  ///
  /// In ru, this message translates to:
  /// **'Корабли не должны соприкасаться'**
  String get gamesBattleshipShipsMustNotTouch;

  /// No description provided for @gamesBattleshipFleetScore.
  ///
  /// In ru, this message translates to:
  /// **'{name}: {sunk} сбито, {left} осталось'**
  String gamesBattleshipFleetScore(String name, int sunk, int left);

  /// No description provided for @rulesBattleshipTitle.
  ///
  /// In ru, this message translates to:
  /// **'Морской бой — правила'**
  String get rulesBattleshipTitle;

  /// No description provided for @rulesBattleshipPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: 2.'**
  String get rulesBattleshipPlayers;

  /// No description provided for @rulesBattleshipSetupTime.
  ///
  /// In ru, this message translates to:
  /// **'Время на расстановку: {time}.'**
  String rulesBattleshipSetupTime(String time);

  /// No description provided for @rulesBattleshipIntro.
  ///
  /// In ru, this message translates to:
  /// **'Поле 10×10. Флот: один четырёхпалубный, два трёхпалубных, три двухпалубных и четыре однопалубных. Корабли нельзя ставить вплотную, в том числе по диагонали.'**
  String get rulesBattleshipIntro;

  /// No description provided for @rulesBattleshipSetup.
  ///
  /// In ru, this message translates to:
  /// **'Если время на расстановку вышло, остаётся текущая валидная расстановка; если она невалидна — используется стандартная.'**
  String get rulesBattleshipSetup;

  /// No description provided for @rulesBattleshipPlay.
  ///
  /// In ru, this message translates to:
  /// **'После расстановки первым ходит случайный игрок. Стреляйте по клеткам соперника: попадание даёт ещё один ход, промах передаёт ход. На своём ходе видно поле соперника, на его ходе — ваше.'**
  String get rulesBattleshipPlay;

  /// No description provided for @rulesBattleshipWin.
  ///
  /// In ru, this message translates to:
  /// **'Побеждает тот, кто первым потопит весь флот противника.'**
  String get rulesBattleshipWin;

  /// No description provided for @gamesPoker.
  ///
  /// In ru, this message translates to:
  /// **'Покер'**
  String get gamesPoker;

  /// No description provided for @gamesUno.
  ///
  /// In ru, this message translates to:
  /// **'Уно'**
  String get gamesUno;

  /// No description provided for @gamesNardy.
  ///
  /// In ru, this message translates to:
  /// **'Нарды'**
  String get gamesNardy;

  /// No description provided for @gamesNardyModeShort.
  ///
  /// In ru, this message translates to:
  /// **'Короткие'**
  String get gamesNardyModeShort;

  /// No description provided for @gamesNardyModeLong.
  ///
  /// In ru, this message translates to:
  /// **'Длинные'**
  String get gamesNardyModeLong;

  /// No description provided for @gamesCheckers.
  ///
  /// In ru, this message translates to:
  /// **'Шашки'**
  String get gamesCheckers;

  /// No description provided for @gamesCheckersModeRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русские'**
  String get gamesCheckersModeRussian;

  /// No description provided for @gamesCheckersModeEnglish.
  ///
  /// In ru, this message translates to:
  /// **'Английские'**
  String get gamesCheckersModeEnglish;

  /// No description provided for @gamesCheckersModeGiveaway.
  ///
  /// In ru, this message translates to:
  /// **'Поддавки'**
  String get gamesCheckersModeGiveaway;

  /// No description provided for @gamesCheckersModeCorners.
  ///
  /// In ru, this message translates to:
  /// **'Уголки'**
  String get gamesCheckersModeCorners;

  /// No description provided for @gamesChess.
  ///
  /// In ru, this message translates to:
  /// **'Шахматы'**
  String get gamesChess;

  /// No description provided for @gamesDomino.
  ///
  /// In ru, this message translates to:
  /// **'Домино'**
  String get gamesDomino;

  /// No description provided for @gamesDominoModeKozel.
  ///
  /// In ru, this message translates to:
  /// **'Козёл'**
  String get gamesDominoModeKozel;

  /// No description provided for @gamesDominoModeClassic.
  ///
  /// In ru, this message translates to:
  /// **'Классика'**
  String get gamesDominoModeClassic;

  /// No description provided for @gamesDominoModeSea.
  ///
  /// In ru, this message translates to:
  /// **'Морской'**
  String get gamesDominoModeSea;

  /// No description provided for @rulesDominoDeal.
  ///
  /// In ru, this message translates to:
  /// **'Раздают по 7 костей. При двоих и троих остальные лежат в базаре, при четверых базар пуст.'**
  String get rulesDominoDeal;

  /// No description provided for @rulesDominoOpen.
  ///
  /// In ru, this message translates to:
  /// **'Первый кон начинает младший дубль от 1-1 до 6-6, затем 0-0. Если дублей нет — старшая кость. Её и надо поставить.'**
  String get rulesDominoOpen;

  /// No description provided for @rulesDominoPlay.
  ///
  /// In ru, this message translates to:
  /// **'Кость кладут к открытому концу с тем же числом. Дубль на конце не меняет это число.'**
  String get rulesDominoPlay;

  /// No description provided for @rulesDominoDraw.
  ///
  /// In ru, this message translates to:
  /// **'Если ходить нечем, берут из базара по одной, пока не появится подходящая или базар не кончится. Последнюю кость можно взять. Если ходов всё равно нет — пас.'**
  String get rulesDominoDraw;

  /// No description provided for @rulesDominoScore.
  ///
  /// In ru, this message translates to:
  /// **'В конце кона каждый записывает сумму своих костей. Кто вышел — 0. Партия до 101: кто набрал, тот козёл и проиграл.'**
  String get rulesDominoScore;

  /// No description provided for @rulesDominoFish.
  ///
  /// In ru, this message translates to:
  /// **'Рыба: базар пуст и никто не может приставить. У кого очков строго меньше всех — 0, остальные пишут свою сумму. Если минимум у всех одинаковый, пишут все.'**
  String get rulesDominoFish;

  /// No description provided for @rulesDominoMatch.
  ///
  /// In ru, this message translates to:
  /// **'Если несколько перешли 101 за один кон, козёл — у кого больше. Победители — с наименьшим счётом. Если все сравнялись — ничья.'**
  String get rulesDominoMatch;

  /// No description provided for @rulesDominoOffline.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн: вы и боты. Бот считает масти и не подглядывает в чужие руки.'**
  String get rulesDominoOffline;

  /// No description provided for @rulesDominoMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}'**
  String rulesDominoMode(String mode);

  /// No description provided for @rulesDominoClassicDeal.
  ///
  /// In ru, this message translates to:
  /// **'Двоим и троим раздают по 7 костей, четверым — по 5. Остальное лежит в базаре.'**
  String get rulesDominoClassicDeal;

  /// No description provided for @rulesDominoClassicOpen.
  ///
  /// In ru, this message translates to:
  /// **'Первый кон начинает дубль 6-6, затем 0-0 и дальше дубли по убыванию. Если дублей нет — старшая кость. Её и надо поставить.'**
  String get rulesDominoClassicOpen;

  /// No description provided for @rulesDominoClassicScore.
  ///
  /// In ru, this message translates to:
  /// **'Кто вышел, записывает сумму костей соперников. Партия до 100: кто первым набрал — выиграл.'**
  String get rulesDominoClassicScore;

  /// No description provided for @rulesDominoClassicFish.
  ///
  /// In ru, this message translates to:
  /// **'Рыба: у кого очков строго меньше всех, записывает разницу с каждой чужой рукой. Если минимум у нескольких — очки не пишутся.'**
  String get rulesDominoClassicFish;

  /// No description provided for @rulesDominoClassicMatch.
  ///
  /// In ru, this message translates to:
  /// **'Одинаковый высший счёт делят победу. Если счёт у всех равный — ничья.'**
  String get rulesDominoClassicMatch;

  /// No description provided for @rulesDominoSeaSame.
  ///
  /// In ru, this message translates to:
  /// **'Раздача, первый ход и добор — как в режиме «Козёл». Цепочка на два конца.'**
  String get rulesDominoSeaSame;

  /// No description provided for @rulesDominoSeaScore.
  ///
  /// In ru, this message translates to:
  /// **'Очки пишет только проигравший кон — тот, у кого на руках больше всех. Если таких двое, не пишут никому. Меньше 25 не записывается.'**
  String get rulesDominoSeaScore;

  /// No description provided for @rulesDominoSeaWipe.
  ///
  /// In ru, this message translates to:
  /// **'Если 25 и больше сразу у двоих, этот кон никому не пишется.'**
  String get rulesDominoSeaWipe;

  /// No description provided for @rulesDominoSeaBlank.
  ///
  /// In ru, this message translates to:
  /// **'Если кон закрыт костью 0-0, партия сразу заканчивается: козёл — тот, у кого на руках больше очков, какой бы ни был счёт.'**
  String get rulesDominoSeaBlank;

  /// No description provided for @rulesDominoSeaSix.
  ///
  /// In ru, this message translates to:
  /// **'Если кон закрыт последней костью 6-6, проигравшему пишут 100, а у закрывшего счёт партии сбрасывается.'**
  String get rulesDominoSeaSix;

  /// No description provided for @rulesDominoSeaMatch.
  ///
  /// In ru, this message translates to:
  /// **'Партия до 125. Кто набрал — проиграл.'**
  String get rulesDominoSeaMatch;

  /// No description provided for @dominoBoneyard.
  ///
  /// In ru, this message translates to:
  /// **'Базар'**
  String get dominoBoneyard;

  /// No description provided for @dominoChooseEnd.
  ///
  /// In ru, this message translates to:
  /// **'Выберите конец'**
  String get dominoChooseEnd;

  /// No description provided for @dominoFish.
  ///
  /// In ru, this message translates to:
  /// **'Рыба'**
  String get dominoFish;

  /// No description provided for @dominoYouGoat.
  ///
  /// In ru, this message translates to:
  /// **'Вы козёл'**
  String get dominoYouGoat;

  /// No description provided for @dominoGoatNamed.
  ///
  /// In ru, this message translates to:
  /// **'Козёл — {name}'**
  String dominoGoatNamed(String name);

  /// No description provided for @dominoLeft.
  ///
  /// In ru, this message translates to:
  /// **'Слева'**
  String get dominoLeft;

  /// No description provided for @dominoRight.
  ///
  /// In ru, this message translates to:
  /// **'Справа'**
  String get dominoRight;

  /// No description provided for @gamesChessModeClassic.
  ///
  /// In ru, this message translates to:
  /// **'Классика'**
  String get gamesChessModeClassic;

  /// No description provided for @gamesChessModeRapid.
  ///
  /// In ru, this message translates to:
  /// **'Рапид'**
  String get gamesChessModeRapid;

  /// No description provided for @gamesChessModeBlitz.
  ///
  /// In ru, this message translates to:
  /// **'Блиц'**
  String get gamesChessModeBlitz;

  /// No description provided for @gamesChessModeBullet.
  ///
  /// In ru, this message translates to:
  /// **'Пуля'**
  String get gamesChessModeBullet;

  /// No description provided for @chessPieceQueen.
  ///
  /// In ru, this message translates to:
  /// **'Ферзь'**
  String get chessPieceQueen;

  /// No description provided for @chessPieceRook.
  ///
  /// In ru, this message translates to:
  /// **'Ладья'**
  String get chessPieceRook;

  /// No description provided for @chessPieceBishop.
  ///
  /// In ru, this message translates to:
  /// **'Слон'**
  String get chessPieceBishop;

  /// No description provided for @chessPieceKnight.
  ///
  /// In ru, this message translates to:
  /// **'Конь'**
  String get chessPieceKnight;

  /// No description provided for @chessPromotionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Превращение пешки'**
  String get chessPromotionTitle;

  /// No description provided for @chessDrawStalemate.
  ///
  /// In ru, this message translates to:
  /// **'Ничья: пат'**
  String get chessDrawStalemate;

  /// No description provided for @chessDrawInsufficient.
  ///
  /// In ru, this message translates to:
  /// **'Ничья: недостаточно материала для мата'**
  String get chessDrawInsufficient;

  /// No description provided for @chessDrawRepetition.
  ///
  /// In ru, this message translates to:
  /// **'Ничья: троекратное повторение позиции'**
  String get chessDrawRepetition;

  /// No description provided for @chessDrawFiftyMove.
  ///
  /// In ru, this message translates to:
  /// **'Ничья: правило 50 ходов'**
  String get chessDrawFiftyMove;

  /// No description provided for @chessCheck.
  ///
  /// In ru, this message translates to:
  /// **'Шах'**
  String get chessCheck;

  /// No description provided for @rulesCheckersPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: 2.'**
  String get rulesCheckersPlayers;

  /// No description provided for @rulesCheckersMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}.'**
  String rulesCheckersMode(String mode);

  /// No description provided for @rulesCheckersTime.
  ///
  /// In ru, this message translates to:
  /// **'Время на ход: {time}. Если время вышло — проигрыш.'**
  String rulesCheckersTime(String time);

  /// No description provided for @rulesCheckersIntro.
  ///
  /// In ru, this message translates to:
  /// **'Доска 8×8, у каждого по 12 шашек на тёмных клетках. Простая ходит вперёд по диагонали, бьёт в любую сторону. Дамка летает по диагонали.'**
  String get rulesCheckersIntro;

  /// No description provided for @rulesCheckersPlay.
  ///
  /// In ru, this message translates to:
  /// **'Бой обязателен. Дамка и простая обязаны продолжать бой, пока с клетки приземления можно бить дальше — остановиться посередине нельзя. Если направлений несколько, можно выбрать любое, не обязательно самое длинное. Простая, дошедшая до последней линии, становится дамкой.'**
  String get rulesCheckersPlay;

  /// No description provided for @rulesCheckersWin.
  ///
  /// In ru, this message translates to:
  /// **'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.'**
  String get rulesCheckersWin;

  /// No description provided for @rulesCheckersOfflineBot.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн: партия против бота.'**
  String get rulesCheckersOfflineBot;

  /// No description provided for @rulesCheckersPlayRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русские шашки: у каждого 12 шашек на тёмных клетках. Простые ходят по диагонали вперёд, а бьют вперёд и назад. Дамка летает на любое число клеток. Бой обязателен: нельзя остановиться, если взятие можно продолжить, но если направлений несколько — выбираете любое, не обязательно самое длинное. Побеждает тот, кто съел все шашки соперника или лишил его ходов.'**
  String get rulesCheckersPlayRussian;

  /// No description provided for @rulesCheckersPlayEnglish.
  ///
  /// In ru, this message translates to:
  /// **'Английские шашки: у каждого 12 шашек. Простые ходят и бьют только вперёд по диагонали. Дамка ходит на одну клетку в любую сторону по диагонали. Бой обязателен. Побеждает тот, кто съел все шашки соперника или лишил его ходов.'**
  String get rulesCheckersPlayEnglish;

  /// No description provided for @rulesCheckersPlayGiveaway.
  ///
  /// In ru, this message translates to:
  /// **'Поддавки: те же ходы, что в русских шашках, но цель обратная — отдать все свои шашки или остаться без хода. Бой по-прежнему обязателен.'**
  String get rulesCheckersPlayGiveaway;

  /// No description provided for @rulesCheckersPlayCorners.
  ///
  /// In ru, this message translates to:
  /// **'Уголки: шашки стоят в противоположных углах. Ходят на соседнюю свободную клетку по горизонтали или вертикали либо перепрыгивают через любую шашку, не снимая её. Цель — перевести все свои шашки в угол соперника.'**
  String get rulesCheckersPlayCorners;

  /// No description provided for @rulesCheckersPlayCornersNoReturn.
  ///
  /// In ru, this message translates to:
  /// **'Фишка, которая уже покинула свой стартовый угол, не может вернуться в него.'**
  String get rulesCheckersPlayCornersNoReturn;

  /// No description provided for @rulesCheckersPlayCornersLeaveHome.
  ///
  /// In ru, this message translates to:
  /// **'Фишки, которые ещё не вышли из дома, должны покинуть его за первые 25 ходов игрока.'**
  String get rulesCheckersPlayCornersLeaveHome;

  /// No description provided for @rulesCheckersDrawRussian.
  ///
  /// In ru, this message translates to:
  /// **'Ничья, если позиция повторилась трижды или 15 ходов каждой стороны прошли без взятия, хода простой и превращения в дамку.'**
  String get rulesCheckersDrawRussian;

  /// No description provided for @rulesCheckersDrawEnglish.
  ///
  /// In ru, this message translates to:
  /// **'Ничья, если позиция повторилась трижды, если 40 ходов каждой стороны не было взятия и хода простой, или если осталось по одной дамке.'**
  String get rulesCheckersDrawEnglish;

  /// No description provided for @rulesCheckersDrawGiveaway.
  ///
  /// In ru, this message translates to:
  /// **'Ничья, если позиция повторилась трижды или 15 ходов каждой стороны в поддавках прошли без взятия, хода простой и превращения в дамку.'**
  String get rulesCheckersDrawGiveaway;

  /// No description provided for @rulesCheckersDrawCorners.
  ///
  /// In ru, this message translates to:
  /// **'Ничья, если позиция повторилась трижды или 25 ходов каждой стороны не добавили шашку в целевой угол.'**
  String get rulesCheckersDrawCorners;

  /// No description provided for @rulesChessPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: 2.'**
  String get rulesChessPlayers;

  /// No description provided for @rulesChessMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}.'**
  String rulesChessMode(String mode);

  /// No description provided for @rulesChessPlayClassic.
  ///
  /// In ru, this message translates to:
  /// **'Доска 8×8. У каждого король, ферзь, две ладьи, два слона, два коня и восемь пешек. Белые ходят первыми. Король — на одну клетку, ферзь — по вертикали, горизонтали и диагонали, ладья — по прямым, слон — по диагонали, конь — буквой «Г». Пешка идёт вперёд на одну клетку (с начальной — на две), бьёт по диагонали; есть взятие на проходе и превращение на последней линии. Рокировка — если король и ладья не ходили и путь свободен. Побеждает тот, кто поставил мат или соперник сдался.'**
  String get rulesChessPlayClassic;

  /// No description provided for @rulesChessDrawClassic.
  ///
  /// In ru, this message translates to:
  /// **'Ничья при пате, троекратном повторении позиции, правиле 50 ходов без взятия и хода пешки, недостатке фигур для мата или по соглашению.'**
  String get rulesChessDrawClassic;

  /// No description provided for @rulesChessClockClassic.
  ///
  /// In ru, this message translates to:
  /// **'Контроль партии: 60+0 — 60 минут на всю партию, без добавления.'**
  String get rulesChessClockClassic;

  /// No description provided for @rulesChessClockRapid.
  ///
  /// In ru, this message translates to:
  /// **'Контроль партии: 10+0 — 10 минут на всю партию, без добавления.'**
  String get rulesChessClockRapid;

  /// No description provided for @rulesChessClockBlitz.
  ///
  /// In ru, this message translates to:
  /// **'Контроль партии: 5+0 — 5 минут на всю партию, без добавления.'**
  String get rulesChessClockBlitz;

  /// No description provided for @rulesChessClockBullet.
  ///
  /// In ru, this message translates to:
  /// **'Контроль партии: 3+2 — 3 минуты на партию плюс 2 секунды за каждый ход.'**
  String get rulesChessClockBullet;

  /// No description provided for @checkersDrawRepetition.
  ///
  /// In ru, this message translates to:
  /// **'Ничья — позиция повторилась трижды'**
  String get checkersDrawRepetition;

  /// No description provided for @checkersDrawNoProgress.
  ///
  /// In ru, this message translates to:
  /// **'Ничья — ходы не ведут к победе'**
  String get checkersDrawNoProgress;

  /// No description provided for @checkersDrawInsufficient.
  ///
  /// In ru, this message translates to:
  /// **'Ничья — недостаточно сил для победы'**
  String get checkersDrawInsufficient;

  /// No description provided for @rulesNardyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нарды — правила'**
  String get rulesNardyTitle;

  /// No description provided for @rulesNardyPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: 2.'**
  String get rulesNardyPlayers;

  /// No description provided for @rulesNardyMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}.'**
  String rulesNardyMode(String mode);

  /// No description provided for @rulesNardyIntro.
  ///
  /// In ru, this message translates to:
  /// **'Доска из 24 пунктов, у каждого по 15 шашек. Ходы по двум кубикам: можно сходить одной шашкой на сумму или двумя на очки кубиков.'**
  String get rulesNardyIntro;

  /// No description provided for @rulesNardyPlayShort.
  ///
  /// In ru, this message translates to:
  /// **'Короткие нарды: игроки идут навстречу и могут бить одиночные шашки соперника. Сбитая встаёт на бар и должна войти снова. Когда все шашки в доме — снимаете их с доски.'**
  String get rulesNardyPlayShort;

  /// No description provided for @rulesNardyPlayLong.
  ///
  /// In ru, this message translates to:
  /// **'Длинные нарды: оба начинают с одной головы и идут в одну сторону. С головы за ход выходит не больше одной шашки. Бить шашки нельзя. Когда все в доме — снимаете их с доски.'**
  String get rulesNardyPlayLong;

  /// No description provided for @rulesNardyWin.
  ///
  /// In ru, this message translates to:
  /// **'Побеждает тот, кто первым снимет все свои шашки.'**
  String get rulesNardyWin;

  /// No description provided for @rulesNardySixPrime.
  ///
  /// In ru, this message translates to:
  /// **'Шесть своих пунктов подряд запирать нельзя, пока их не обошла хотя бы одна шашка соперника.'**
  String get rulesNardySixPrime;

  /// No description provided for @nardyRoll.
  ///
  /// In ru, this message translates to:
  /// **'Бросить'**
  String get nardyRoll;

  /// No description provided for @nardySkipTurn.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить ход'**
  String get nardySkipTurn;

  /// No description provided for @nardyUndoMove.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть'**
  String get nardyUndoMove;

  /// No description provided for @nardyDoneTurn.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get nardyDoneTurn;

  /// No description provided for @nardyAutoConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Автоподтверждение'**
  String get nardyAutoConfirm;

  /// No description provided for @nardyAutoConfirmHint.
  ///
  /// In ru, this message translates to:
  /// **'После всех ходов сразу передать ход сопернику'**
  String get nardyAutoConfirmHint;

  /// No description provided for @nardyLayoutToggle.
  ///
  /// In ru, this message translates to:
  /// **'Поменять раскладку'**
  String get nardyLayoutToggle;

  /// No description provided for @nardyNoMoves.
  ///
  /// In ru, this message translates to:
  /// **'Ходов нет'**
  String get nardyNoMoves;

  /// No description provided for @nardyYourRoll.
  ///
  /// In ru, this message translates to:
  /// **'Ваш бросок'**
  String get nardyYourRoll;

  /// No description provided for @nardyPipsShort.
  ///
  /// In ru, this message translates to:
  /// **'Осталось:'**
  String get nardyPipsShort;

  /// No description provided for @nardyYouWonMars.
  ///
  /// In ru, this message translates to:
  /// **'Вы выиграли — марс!'**
  String get nardyYouWonMars;

  /// No description provided for @nardyYouLostMars.
  ///
  /// In ru, this message translates to:
  /// **'Поражение — марс'**
  String get nardyYouLostMars;

  /// No description provided for @rulesNardyOfflineBot.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн: партия против бота.'**
  String get rulesNardyOfflineBot;

  /// No description provided for @rulesUnoPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: {players}.'**
  String rulesUnoPlayers(int players);

  /// No description provided for @rulesUnoOfflineBot.
  ///
  /// In ru, this message translates to:
  /// **'Игра против бота, без лимита времени на ход.'**
  String get rulesUnoOfflineBot;

  /// No description provided for @rulesUnoIntro.
  ///
  /// In ru, this message translates to:
  /// **'Каждому раздают по 7 карт. Ходите картой того же цвета или того же номинала (цифра или такой же спецэффект).'**
  String get rulesUnoIntro;

  /// No description provided for @rulesUnoPlay.
  ///
  /// In ru, this message translates to:
  /// **'Пропуск — следующий теряет ход. Смена направления вдвоём работает как пропуск. +2 можно класть только на +2, +4 — только на +4: штраф суммируется (две +2 — следующий берёт 4). +2 на +4 класть нельзя. Кто не отвечает, берёт всю стопку и пропускает ход. Две одинаковые цифровые карты (например, две жёлтые 8) сбрасываются вместе: достаточно кинуть одну — вторая уходит автоматически. +2, пропуск, реверс и чёрные карты парой не кидаются.'**
  String get rulesUnoPlay;

  /// No description provided for @rulesUnoWild.
  ///
  /// In ru, this message translates to:
  /// **'Чёрная карта задаёт новый цвет. После +4 следующий берёт 4 карты или кладёт свою +4.'**
  String get rulesUnoWild;

  /// No description provided for @rulesUnoDraw.
  ///
  /// In ru, this message translates to:
  /// **'В свой ход можно взять одну карту из колоды, даже если есть подходящая. Если взятая карта подходит, можно сразу сходить ею или оставить и передать ход.'**
  String get rulesUnoDraw;

  /// No description provided for @rulesUnoWin.
  ///
  /// In ru, this message translates to:
  /// **'Вдвоём матч до 100 очков, при трёх и более игроках — до 200. Раунд выигрывает игрок, сбросивший все карты.'**
  String get rulesUnoWin;

  /// No description provided for @rulesUnoCall.
  ///
  /// In ru, this message translates to:
  /// **'Когда остаётся одна карта, сразу нажмите «Уно!». Соперники могут поймать вас без «Уно» только через секунду — тогда вы берёте 2 карты.'**
  String get rulesUnoCall;

  /// No description provided for @rulesUnoScoring.
  ///
  /// In ru, this message translates to:
  /// **'Кто первым сбросил все карты, выигрывает раунд и получает очки за руки соперников: цифры — по номиналу, спецкарты — 20, чёрные — 50. Вдвоём матч до 100, при трёх и более игроках — до 200.'**
  String get rulesUnoScoring;

  /// No description provided for @unoColorRed.
  ///
  /// In ru, this message translates to:
  /// **'Красный'**
  String get unoColorRed;

  /// No description provided for @unoColorYellow.
  ///
  /// In ru, this message translates to:
  /// **'Жёлтый'**
  String get unoColorYellow;

  /// No description provided for @unoColorGreen.
  ///
  /// In ru, this message translates to:
  /// **'Зелёный'**
  String get unoColorGreen;

  /// No description provided for @unoColorBlue.
  ///
  /// In ru, this message translates to:
  /// **'Синий'**
  String get unoColorBlue;

  /// No description provided for @unoDraw.
  ///
  /// In ru, this message translates to:
  /// **'Взять'**
  String get unoDraw;

  /// No description provided for @unoKeep.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get unoKeep;

  /// No description provided for @unoSayUno.
  ///
  /// In ru, this message translates to:
  /// **'Уно!'**
  String get unoSayUno;

  /// No description provided for @unoChallengeUno.
  ///
  /// In ru, this message translates to:
  /// **'Поймать без Уно'**
  String get unoChallengeUno;

  /// No description provided for @unoChallengeWd4.
  ///
  /// In ru, this message translates to:
  /// **'Оспорить +4'**
  String get unoChallengeWd4;

  /// No description provided for @unoChooseColor.
  ///
  /// In ru, this message translates to:
  /// **'Выберите цвет'**
  String get unoChooseColor;

  /// No description provided for @unoDrawPile.
  ///
  /// In ru, this message translates to:
  /// **'Колода'**
  String get unoDrawPile;

  /// No description provided for @unoDiscardPile.
  ///
  /// In ru, this message translates to:
  /// **'Сброс'**
  String get unoDiscardPile;

  /// No description provided for @unoCardsCount.
  ///
  /// In ru, this message translates to:
  /// **'Карт: {count}'**
  String unoCardsCount(int count);

  /// No description provided for @unoScore.
  ///
  /// In ru, this message translates to:
  /// **'Очки: {score}'**
  String unoScore(int score);

  /// No description provided for @unoRoundProgress.
  ///
  /// In ru, this message translates to:
  /// **'Раунд {round} · до {target}'**
  String unoRoundProgress(int round, int target);

  /// No description provided for @unoYourTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ход'**
  String get unoYourTurn;

  /// No description provided for @unoWaitingTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ход соперника'**
  String get unoWaitingTurn;

  /// No description provided for @unoChooseColorHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите цвет для чёрной карты'**
  String get unoChooseColorHint;

  /// No description provided for @unoWd4Hint.
  ///
  /// In ru, this message translates to:
  /// **'Возьмите карты штрафа или положите такую же'**
  String get unoWd4Hint;

  /// No description provided for @unoDrawnHint.
  ///
  /// In ru, this message translates to:
  /// **'Сыграйте взятую карту или оставьте её'**
  String get unoDrawnHint;

  /// No description provided for @unoPlayHint.
  ///
  /// In ru, this message translates to:
  /// **'Сыграйте карту или возьмите из колоды'**
  String get unoPlayHint;

  /// No description provided for @unoDrawHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно взять карту из колоды'**
  String get unoDrawHint;

  /// No description provided for @unoPendingDraw.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{+{count} карта} few{+{count} карты} many{+{count} карт} other{+{count} карт}}'**
  String unoPendingDraw(int count);

  /// No description provided for @unoYouWon.
  ///
  /// In ru, this message translates to:
  /// **'Вы выиграли матч!'**
  String get unoYouWon;

  /// No description provided for @unoYouLost.
  ///
  /// In ru, this message translates to:
  /// **'Матч окончен'**
  String get unoYouLost;

  /// No description provided for @unoYouLostTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Вы проиграли по времени'**
  String get unoYouLostTimeout;

  /// No description provided for @unoWinner.
  ///
  /// In ru, this message translates to:
  /// **'Победитель: {name}'**
  String unoWinner(String name);

  /// No description provided for @unoRoundWonBy.
  ///
  /// In ru, this message translates to:
  /// **'{name} выигрывает раунд'**
  String unoRoundWonBy(String name);

  /// No description provided for @unoRoundPointsAwarded.
  ///
  /// In ru, this message translates to:
  /// **'+{points}'**
  String unoRoundPointsAwarded(int points);

  /// No description provided for @unoRoundContinue.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get unoRoundContinue;

  /// No description provided for @unoRoundScoresTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очки за раунд'**
  String get unoRoundScoresTitle;

  /// No description provided for @unoDirectionClockwise.
  ///
  /// In ru, this message translates to:
  /// **'По часовой стрелке'**
  String get unoDirectionClockwise;

  /// No description provided for @unoDirectionCounterclockwise.
  ///
  /// In ru, this message translates to:
  /// **'Против часовой стрелки'**
  String get unoDirectionCounterclockwise;

  /// No description provided for @unoErrStackSameOnly.
  ///
  /// In ru, this message translates to:
  /// **'На +2 можно ответить только +2, на +4 — только +4. +2 на +4 класть нельзя.'**
  String get unoErrStackSameOnly;

  /// No description provided for @unoErrCatchTooEarly.
  ///
  /// In ru, this message translates to:
  /// **'Подождите секунду — они ещё могут сказать «Уно».'**
  String get unoErrCatchTooEarly;

  /// No description provided for @unoErrCallTooLate.
  ///
  /// In ru, this message translates to:
  /// **'Сказать «Уно» уже нельзя: следующий игрок уже сходил.'**
  String get unoErrCallTooLate;

  /// No description provided for @gamesInDevelopment.
  ///
  /// In ru, this message translates to:
  /// **'В разработке'**
  String get gamesInDevelopment;

  /// No description provided for @rulesPokerPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: {players}.'**
  String rulesPokerPlayers(int players);

  /// No description provided for @rulesPokerIntro.
  ///
  /// In ru, this message translates to:
  /// **'Техасский холдем. Каждому раздают 2 карты в руку; на стол выходят 5 общих карт.'**
  String get rulesPokerIntro;

  /// No description provided for @rulesPokerPlay.
  ///
  /// In ru, this message translates to:
  /// **'Раунды ставок: префлоп, флоп, тёрн и ривер. Можно фолд, колл, бет или рейз.'**
  String get rulesPokerPlay;

  /// No description provided for @rulesPokerWin.
  ///
  /// In ru, this message translates to:
  /// **'Побеждает лучшая комбинация из пяти карт (свои + общие) или тот, кто остался один после фолдов.'**
  String get rulesPokerWin;

  /// No description provided for @pokerFold.
  ///
  /// In ru, this message translates to:
  /// **'Фолд'**
  String get pokerFold;

  /// No description provided for @pokerCheck.
  ///
  /// In ru, this message translates to:
  /// **'Чек'**
  String get pokerCheck;

  /// No description provided for @pokerCall.
  ///
  /// In ru, this message translates to:
  /// **'Колл {amount}'**
  String pokerCall(int amount);

  /// No description provided for @pokerCallShort.
  ///
  /// In ru, this message translates to:
  /// **'Колл'**
  String get pokerCallShort;

  /// No description provided for @pokerRaise.
  ///
  /// In ru, this message translates to:
  /// **'Рейз'**
  String get pokerRaise;

  /// No description provided for @pokerRaiseTo.
  ///
  /// In ru, this message translates to:
  /// **'Рейз до {amount}'**
  String pokerRaiseTo(int amount);

  /// No description provided for @pokerRaiseTitle.
  ///
  /// In ru, this message translates to:
  /// **'Рейз'**
  String get pokerRaiseTitle;

  /// No description provided for @pokerAllIn.
  ///
  /// In ru, this message translates to:
  /// **'Ва-банк'**
  String get pokerAllIn;

  /// No description provided for @pokerAllInBadge.
  ///
  /// In ru, this message translates to:
  /// **'Ва-банк'**
  String get pokerAllInBadge;

  /// No description provided for @pokerFolded.
  ///
  /// In ru, this message translates to:
  /// **'Пас'**
  String get pokerFolded;

  /// No description provided for @pokerPot.
  ///
  /// In ru, this message translates to:
  /// **'Банк: {amount}'**
  String pokerPot(int amount);

  /// No description provided for @pokerYourTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ход'**
  String get pokerYourTurn;

  /// No description provided for @pokerToAct.
  ///
  /// In ru, this message translates to:
  /// **'Ходит {name}'**
  String pokerToAct(String name);

  /// No description provided for @pokerWinner.
  ///
  /// In ru, this message translates to:
  /// **'Выиграл {name}'**
  String pokerWinner(String name);

  /// No description provided for @pokerYouWonHand.
  ///
  /// In ru, this message translates to:
  /// **'Вы забрали банк!'**
  String get pokerYouWonHand;

  /// No description provided for @pokerWinners.
  ///
  /// In ru, this message translates to:
  /// **'Выиграли {names}'**
  String pokerWinners(String names);

  /// No description provided for @pokerYouWonHandWith.
  ///
  /// In ru, this message translates to:
  /// **'Вы и {names} забрали банк!'**
  String pokerYouWonHandWith(String names);

  /// No description provided for @pokerListAnd.
  ///
  /// In ru, this message translates to:
  /// **'и'**
  String get pokerListAnd;

  /// No description provided for @pokerHandOver.
  ///
  /// In ru, this message translates to:
  /// **'Раздача окончена'**
  String get pokerHandOver;

  /// No description provided for @pokerStreetPreflop.
  ///
  /// In ru, this message translates to:
  /// **'Префлоп'**
  String get pokerStreetPreflop;

  /// No description provided for @pokerStreetFlop.
  ///
  /// In ru, this message translates to:
  /// **'Флоп'**
  String get pokerStreetFlop;

  /// No description provided for @pokerStreetTurn.
  ///
  /// In ru, this message translates to:
  /// **'Тёрн'**
  String get pokerStreetTurn;

  /// No description provided for @pokerStreetRiver.
  ///
  /// In ru, this message translates to:
  /// **'Ривер'**
  String get pokerStreetRiver;

  /// No description provided for @pokerStreetShowdown.
  ///
  /// In ru, this message translates to:
  /// **'Вскрытие'**
  String get pokerStreetShowdown;

  /// No description provided for @pokerHandHighCard.
  ///
  /// In ru, this message translates to:
  /// **'Старшая карта'**
  String get pokerHandHighCard;

  /// No description provided for @pokerHandOnePair.
  ///
  /// In ru, this message translates to:
  /// **'Пара'**
  String get pokerHandOnePair;

  /// No description provided for @pokerHandTwoPair.
  ///
  /// In ru, this message translates to:
  /// **'Две пары'**
  String get pokerHandTwoPair;

  /// No description provided for @pokerHandThreeOfAKind.
  ///
  /// In ru, this message translates to:
  /// **'Тройка'**
  String get pokerHandThreeOfAKind;

  /// No description provided for @pokerHandStraight.
  ///
  /// In ru, this message translates to:
  /// **'Стрит'**
  String get pokerHandStraight;

  /// No description provided for @pokerHandFlush.
  ///
  /// In ru, this message translates to:
  /// **'Флеш'**
  String get pokerHandFlush;

  /// No description provided for @pokerHandFullHouse.
  ///
  /// In ru, this message translates to:
  /// **'Фулл-хаус'**
  String get pokerHandFullHouse;

  /// No description provided for @pokerHandFourOfAKind.
  ///
  /// In ru, this message translates to:
  /// **'Каре'**
  String get pokerHandFourOfAKind;

  /// No description provided for @pokerHandStraightFlush.
  ///
  /// In ru, this message translates to:
  /// **'Стрит-флеш'**
  String get pokerHandStraightFlush;

  /// No description provided for @pokerHandRoyalFlush.
  ///
  /// In ru, this message translates to:
  /// **'Роял-флеш'**
  String get pokerHandRoyalFlush;

  /// No description provided for @pokerCombinationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Комбинации'**
  String get pokerCombinationsTitle;

  /// No description provided for @pokerHandNumber.
  ///
  /// In ru, this message translates to:
  /// **'Раздача {n}'**
  String pokerHandNumber(int n);

  /// No description provided for @pokerBlinds.
  ///
  /// In ru, this message translates to:
  /// **'Блайнды {sb}/{bb}'**
  String pokerBlinds(int sb, int bb);

  /// No description provided for @pokerTableYouWon.
  ///
  /// In ru, this message translates to:
  /// **'Вы выиграли стол!'**
  String get pokerTableYouWon;

  /// No description provided for @pokerNextHandSoon.
  ///
  /// In ru, this message translates to:
  /// **'Следующая раздача…'**
  String get pokerNextHandSoon;

  /// No description provided for @pokerShowCards.
  ///
  /// In ru, this message translates to:
  /// **'Показать карты'**
  String get pokerShowCards;

  /// No description provided for @rulesPokerTable.
  ///
  /// In ru, this message translates to:
  /// **'Стол играется до победителя — кто соберёт все фишки. Блайнды растут каждые 6–8 раздач: вдвоём — 8, втроём — 7, вчетвером — 6. Победитель забирает весь банк ставки, остальные теряют свою ставку.'**
  String get rulesPokerTable;

  /// No description provided for @gamesRules.
  ///
  /// In ru, this message translates to:
  /// **'Правила'**
  String get gamesRules;

  /// No description provided for @gamesRulesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Правила игры'**
  String get gamesRulesTitle;

  /// No description provided for @gamesCreate.
  ///
  /// In ru, this message translates to:
  /// **'Создать игру'**
  String get gamesCreate;

  /// No description provided for @gamesJoin.
  ///
  /// In ru, this message translates to:
  /// **'Присоединиться'**
  String get gamesJoin;

  /// No description provided for @gamesOpponentTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ход соперника'**
  String get gamesOpponentTurn;

  /// No description provided for @gamesCurrentGame.
  ///
  /// In ru, this message translates to:
  /// **'Текущая игра'**
  String get gamesCurrentGame;

  /// No description provided for @gamesInvitedYou.
  ///
  /// In ru, this message translates to:
  /// **'Вас пригласили'**
  String get gamesInvitedYou;

  /// No description provided for @gamesTurnTime.
  ///
  /// In ru, this message translates to:
  /// **'Время на ход'**
  String get gamesTurnTime;

  /// No description provided for @gamesGridSize.
  ///
  /// In ru, this message translates to:
  /// **'Размер сетки'**
  String get gamesGridSize;

  /// No description provided for @gamesSwapSides.
  ///
  /// In ru, this message translates to:
  /// **'Смена сторон'**
  String get gamesSwapSides;

  /// No description provided for @gamesNoCenter.
  ///
  /// In ru, this message translates to:
  /// **'Запрет центра'**
  String get gamesNoCenter;

  /// No description provided for @gamesObservation.
  ///
  /// In ru, this message translates to:
  /// **'Наблюдение'**
  String get gamesObservation;

  /// No description provided for @gamesObservationHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно смотреть до конца партии'**
  String get gamesObservationHint;

  /// No description provided for @gamesFinishCurrentFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала завершите текущую игру'**
  String get gamesFinishCurrentFirst;

  /// No description provided for @gamesVariantClassic.
  ///
  /// In ru, this message translates to:
  /// **'Классика'**
  String get gamesVariantClassic;

  /// No description provided for @gamesVariantGomoku.
  ///
  /// In ru, this message translates to:
  /// **'Гомоку'**
  String get gamesVariantGomoku;

  /// No description provided for @gamesVariantUltimate.
  ///
  /// In ru, this message translates to:
  /// **'Ультимейт'**
  String get gamesVariantUltimate;

  /// No description provided for @gamesVariantMulti3.
  ///
  /// In ru, this message translates to:
  /// **'На троих'**
  String get gamesVariantMulti3;

  /// No description provided for @gamesVariantMulti4.
  ///
  /// In ru, this message translates to:
  /// **'На четверых'**
  String get gamesVariantMulti4;

  /// No description provided for @gamesDurakModePodkidnoi.
  ///
  /// In ru, this message translates to:
  /// **'Подкидной'**
  String get gamesDurakModePodkidnoi;

  /// No description provided for @gamesDurakModePerevodnoi.
  ///
  /// In ru, this message translates to:
  /// **'Переводной'**
  String get gamesDurakModePerevodnoi;

  /// No description provided for @gamesDurakDeck24.
  ///
  /// In ru, this message translates to:
  /// **'24 карты'**
  String get gamesDurakDeck24;

  /// No description provided for @gamesDurakDeck36.
  ///
  /// In ru, this message translates to:
  /// **'36 карт'**
  String get gamesDurakDeck36;

  /// No description provided for @gamesDurakDeck52.
  ///
  /// In ru, this message translates to:
  /// **'52 карты'**
  String get gamesDurakDeck52;

  /// No description provided for @rulesDurakMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}'**
  String rulesDurakMode(String mode);

  /// No description provided for @rulesDurakPlayersDeck.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: {players}. Колода: {deck}.'**
  String rulesDurakPlayersDeck(int players, String deck);

  /// No description provided for @rulesDurakOfflineBot.
  ///
  /// In ru, this message translates to:
  /// **'Игра против бота, без ставок и лимита времени.'**
  String get rulesDurakOfflineBot;

  /// No description provided for @rulesDurakAttack.
  ///
  /// In ru, this message translates to:
  /// **'Атакующий кладёт карты, защитник бьёт (той же масти старше или козырем). Козырь бьётся только козырем старше.'**
  String get rulesDurakAttack;

  /// No description provided for @rulesDurakBeat.
  ///
  /// In ru, this message translates to:
  /// **'Когда все карты биты — атакующий говорит «Бито», карты уходят в отбой. Иначе защитник берёт всё со стола.'**
  String get rulesDurakBeat;

  /// No description provided for @rulesDurakLoser.
  ///
  /// In ru, this message translates to:
  /// **'Проигравший — у кого в конце партии остались карты, «дурак». Победитель один и забирает банк оставшихся. Если кто-то вышел из партии, его ставка делится поровну между оставшимися. В начале все ставят одинаковую ставку.'**
  String get rulesDurakLoser;

  /// No description provided for @lobbyPlayersCount.
  ///
  /// In ru, this message translates to:
  /// **'Игроки {count}/{maxPlayers}'**
  String lobbyPlayersCount(int count, int maxPlayers);

  /// No description provided for @lobbyNamed.
  ///
  /// In ru, this message translates to:
  /// **'Лобби {name}'**
  String lobbyNamed(String name);

  /// No description provided for @lobbyMatchmake.
  ///
  /// In ru, this message translates to:
  /// **'Лобби'**
  String get lobbyMatchmake;

  /// No description provided for @lobbyPrivateGame.
  ///
  /// In ru, this message translates to:
  /// **'Своя игра'**
  String get lobbyPrivateGame;

  /// No description provided for @lobbySearchingOpponent.
  ///
  /// In ru, this message translates to:
  /// **'Поиск соперника…'**
  String get lobbySearchingOpponent;

  /// No description provided for @lobbyPlayersSearching.
  ///
  /// In ru, this message translates to:
  /// **'Ищут эту игру: {count}'**
  String lobbyPlayersSearching(int count);

  /// No description provided for @lobbyWaitingJoin.
  ///
  /// In ru, this message translates to:
  /// **'Ждём, пока кто-то нажмёт «Найти игру» или «Присоединиться»'**
  String get lobbyWaitingJoin;

  /// No description provided for @lobbyInviteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Приглашение в игру'**
  String get lobbyInviteTitle;

  /// No description provided for @lobbyInvitedToPlay.
  ///
  /// In ru, this message translates to:
  /// **'Вас пригласили сыграть'**
  String get lobbyInvitedToPlay;

  /// No description provided for @lobbyEnterGame.
  ///
  /// In ru, this message translates to:
  /// **'Войти в игру'**
  String get lobbyEnterGame;

  /// No description provided for @lobbyGone.
  ///
  /// In ru, this message translates to:
  /// **'Этой игры уже нет'**
  String get lobbyGone;

  /// No description provided for @lobbyInvite.
  ///
  /// In ru, this message translates to:
  /// **'Пригласить'**
  String get lobbyInvite;

  /// No description provided for @lobbyInviteSent.
  ///
  /// In ru, this message translates to:
  /// **'Приглашение отправлено'**
  String get lobbyInviteSent;

  /// No description provided for @lobbyCopyLink.
  ///
  /// In ru, this message translates to:
  /// **'Отправить ссылку на игру'**
  String get lobbyCopyLink;

  /// No description provided for @lobbyLinkCopied.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка скопирована'**
  String get lobbyLinkCopied;

  /// No description provided for @lobbyNoFriendsOnline.
  ///
  /// In ru, this message translates to:
  /// **'Нет друзей онлайн. Отправьте ссылку на игру выше или дождитесь, пока друзья появятся в сети.'**
  String get lobbyNoFriendsOnline;

  /// No description provided for @gameBot.
  ///
  /// In ru, this message translates to:
  /// **'Бот'**
  String get gameBot;

  /// No description provided for @gameOpponent.
  ///
  /// In ru, this message translates to:
  /// **'Соперник'**
  String get gameOpponent;

  /// No description provided for @gameYou.
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get gameYou;

  /// No description provided for @gameYouWon.
  ///
  /// In ru, this message translates to:
  /// **'Вы победили!'**
  String get gameYouWon;

  /// No description provided for @gameYouWonShort.
  ///
  /// In ru, this message translates to:
  /// **'Вы выиграли'**
  String get gameYouWonShort;

  /// No description provided for @gameYouLost.
  ///
  /// In ru, this message translates to:
  /// **'Вы проиграли'**
  String get gameYouLost;

  /// No description provided for @gameYouWonOpponentLeft.
  ///
  /// In ru, this message translates to:
  /// **'Вы победили, соперник вышел'**
  String get gameYouWonOpponentLeft;

  /// No description provided for @gameYouWonOpponentTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Вы победили, время соперника вышло'**
  String get gameYouWonOpponentTimeout;

  /// No description provided for @gameDraw.
  ///
  /// In ru, this message translates to:
  /// **'Ничья'**
  String get gameDraw;

  /// No description provided for @gameExitTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выход из игры'**
  String get gameExitTitle;

  /// No description provided for @gameExitConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Если вы выйдете, то вы проиграете. Выйти?'**
  String get gameExitConfirm;

  /// No description provided for @gameStay.
  ///
  /// In ru, this message translates to:
  /// **'Остаться'**
  String get gameStay;

  /// No description provided for @gameLeave.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get gameLeave;

  /// No description provided for @gameSurrender.
  ///
  /// In ru, this message translates to:
  /// **'Сдаться'**
  String get gameSurrender;

  /// No description provided for @gameSurrenderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сдаться?'**
  String get gameSurrenderTitle;

  /// No description provided for @gameSurrenderConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Если вы сдадитесь, вы проиграете. Сдаться?'**
  String get gameSurrenderConfirm;

  /// No description provided for @gameOfferDraw.
  ///
  /// In ru, this message translates to:
  /// **'Предложить ничью'**
  String get gameOfferDraw;

  /// No description provided for @gameFlipBoard.
  ///
  /// In ru, this message translates to:
  /// **'Перевернуть доску'**
  String get gameFlipBoard;

  /// No description provided for @gameReviewStart.
  ///
  /// In ru, this message translates to:
  /// **'К началу партии'**
  String get gameReviewStart;

  /// No description provided for @gameReviewPrev.
  ///
  /// In ru, this message translates to:
  /// **'Ход назад'**
  String get gameReviewPrev;

  /// No description provided for @gameReviewNext.
  ///
  /// In ru, this message translates to:
  /// **'Ход вперёд'**
  String get gameReviewNext;

  /// No description provided for @gameReviewEnd.
  ///
  /// In ru, this message translates to:
  /// **'К текущей позиции'**
  String get gameReviewEnd;

  /// No description provided for @gameOfferDrawTitle.
  ///
  /// In ru, this message translates to:
  /// **'Предложить ничью?'**
  String get gameOfferDrawTitle;

  /// No description provided for @gameOfferDrawConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Отправить сопернику предложение ничьей?'**
  String get gameOfferDrawConfirm;

  /// No description provided for @gameAcceptDrawTitle.
  ///
  /// In ru, this message translates to:
  /// **'Принять ничью?'**
  String get gameAcceptDrawTitle;

  /// No description provided for @gameAcceptDrawConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Соперник предлагает ничью. Принять?'**
  String get gameAcceptDrawConfirm;

  /// No description provided for @gameDrawOffered.
  ///
  /// In ru, this message translates to:
  /// **'Ожидание ответа'**
  String get gameDrawOffered;

  /// No description provided for @gameConnecting.
  ///
  /// In ru, this message translates to:
  /// **'Подключение к игре…'**
  String get gameConnecting;

  /// No description provided for @gameWaitingOpponent.
  ///
  /// In ru, this message translates to:
  /// **'Ожидание соперника'**
  String get gameWaitingOpponent;

  /// No description provided for @gameRematchOffer.
  ///
  /// In ru, this message translates to:
  /// **'Соперник предлагает реванш'**
  String get gameRematchOffer;

  /// No description provided for @gameRematchDeclined.
  ///
  /// In ru, this message translates to:
  /// **'Соперник отклонил предложение поиграть'**
  String get gameRematchDeclined;

  /// No description provided for @gameRematch.
  ///
  /// In ru, this message translates to:
  /// **'Новая игра'**
  String get gameRematch;

  /// No description provided for @gameOtherOpponent.
  ///
  /// In ru, this message translates to:
  /// **'Другой соперник'**
  String get gameOtherOpponent;

  /// No description provided for @gameSwapSidesAction.
  ///
  /// In ru, this message translates to:
  /// **'Сменить стороны'**
  String get gameSwapSidesAction;

  /// No description provided for @gameWriteMessage.
  ///
  /// In ru, this message translates to:
  /// **'Написать сообщение'**
  String get gameWriteMessage;

  /// No description provided for @chatsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Чаты'**
  String get chatsTitle;

  /// No description provided for @chatsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет чатов.\nНажмите на иконку справа сверху, чтобы выбрать друга и начать диалог.'**
  String get chatsEmpty;

  /// No description provided for @chatsNewChat.
  ///
  /// In ru, this message translates to:
  /// **'Новый чат'**
  String get chatsNewChat;

  /// No description provided for @chatsNoMessages.
  ///
  /// In ru, this message translates to:
  /// **'Нет сообщений'**
  String get chatsNoMessages;

  /// No description provided for @chatsClearTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очистить переписку?'**
  String get chatsClearTitle;

  /// No description provided for @chatsClearDesc.
  ///
  /// In ru, this message translates to:
  /// **'Диалог будет удалён без возможности восстановления.'**
  String get chatsClearDesc;

  /// No description provided for @chatsClearConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get chatsClearConfirm;

  /// No description provided for @chatsBlockTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать пользователя?'**
  String get chatsBlockTitle;

  /// No description provided for @chatsBlockDesc.
  ///
  /// In ru, this message translates to:
  /// **'Вы больше не сможете писать друг другу. Диалог и дружба будут удалены.'**
  String get chatsBlockDesc;

  /// No description provided for @chatsBlockConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать'**
  String get chatsBlockConfirm;

  /// No description provided for @chatsBlockedUsers.
  ///
  /// In ru, this message translates to:
  /// **'Заблокированные пользователи'**
  String get chatsBlockedUsers;

  /// No description provided for @chatsUnblock.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get chatsUnblock;

  /// No description provided for @chatDialog.
  ///
  /// In ru, this message translates to:
  /// **'Диалог'**
  String get chatDialog;

  /// No description provided for @chatEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Сообщений пока нет.\nНапишите первое сообщение.'**
  String get chatEmpty;

  /// No description provided for @chatMessageHint.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение'**
  String get chatMessageHint;

  /// No description provided for @chatPaste.
  ///
  /// In ru, this message translates to:
  /// **'Вставить'**
  String get chatPaste;

  /// No description provided for @chatEmoji.
  ///
  /// In ru, this message translates to:
  /// **'Смайлики'**
  String get chatEmoji;

  /// No description provided for @chatBuyEmojiHint.
  ///
  /// In ru, this message translates to:
  /// **'Купите смайлики в магазине на главной'**
  String get chatBuyEmojiHint;

  /// No description provided for @chatEditing.
  ///
  /// In ru, this message translates to:
  /// **'Редактирование'**
  String get chatEditing;

  /// No description provided for @chatToday.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In ru, this message translates to:
  /// **'Вчера'**
  String get chatYesterday;

  /// No description provided for @chatFriendsOnly.
  ///
  /// In ru, this message translates to:
  /// **'Текст только для друзей'**
  String get chatFriendsOnly;

  /// No description provided for @emojiGroupEmotions.
  ///
  /// In ru, this message translates to:
  /// **'Эмоции'**
  String get emojiGroupEmotions;

  /// No description provided for @emojiGroupGame.
  ///
  /// In ru, this message translates to:
  /// **'Игровые'**
  String get emojiGroupGame;

  /// No description provided for @emojiGroupFlags.
  ///
  /// In ru, this message translates to:
  /// **'Флажки'**
  String get emojiGroupFlags;

  /// No description provided for @emojiGroupAnimals.
  ///
  /// In ru, this message translates to:
  /// **'Животные'**
  String get emojiGroupAnimals;

  /// No description provided for @emojiGroupFood.
  ///
  /// In ru, this message translates to:
  /// **'Еда'**
  String get emojiGroupFood;

  /// No description provided for @emojiGroupTravel.
  ///
  /// In ru, this message translates to:
  /// **'Путешествия'**
  String get emojiGroupTravel;

  /// No description provided for @emojiGroupParty.
  ///
  /// In ru, this message translates to:
  /// **'Праздник'**
  String get emojiGroupParty;

  /// No description provided for @emojiGroupObjects.
  ///
  /// In ru, this message translates to:
  /// **'Предметы'**
  String get emojiGroupObjects;

  /// No description provided for @friendsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Друзья'**
  String get friendsTitle;

  /// No description provided for @friendsTabFriends.
  ///
  /// In ru, this message translates to:
  /// **'Друзья'**
  String get friendsTabFriends;

  /// No description provided for @friendsTabIncoming.
  ///
  /// In ru, this message translates to:
  /// **'Входящие'**
  String get friendsTabIncoming;

  /// No description provided for @friendsTabOutgoing.
  ///
  /// In ru, this message translates to:
  /// **'Исходящие'**
  String get friendsTabOutgoing;

  /// No description provided for @friendsAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в друзья'**
  String get friendsAdd;

  /// No description provided for @friendsRequestSent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отправлена'**
  String get friendsRequestSent;

  /// No description provided for @friendsFindTab.
  ///
  /// In ru, this message translates to:
  /// **'Найти друга'**
  String get friendsFindTab;

  /// No description provided for @friendsSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по нику'**
  String get friendsSearchHint;

  /// No description provided for @friendsSearchPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Используйте поиск, чтобы найти новых друзей'**
  String get friendsSearchPrompt;

  /// No description provided for @friendsNothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get friendsNothingFound;

  /// No description provided for @friendsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'У вас пока нет друзей'**
  String get friendsEmpty;

  /// No description provided for @friendsSearchNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Нет друзей, удовлетворяющих поиску'**
  String get friendsSearchNoMatches;

  /// No description provided for @friendsIncomingSearchNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Нет входящих заявок по запросу'**
  String get friendsIncomingSearchNoMatches;

  /// No description provided for @friendsOutgoingSearchNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Нет исходящих заявок по запросу'**
  String get friendsOutgoingSearchNoMatches;

  /// No description provided for @friendsNoIncoming.
  ///
  /// In ru, this message translates to:
  /// **'Нет входящих заявок'**
  String get friendsNoIncoming;

  /// No description provided for @friendsNoOutgoing.
  ///
  /// In ru, this message translates to:
  /// **'Нет исходящих заявок'**
  String get friendsNoOutgoing;

  /// No description provided for @friendsAlreadyFriends.
  ///
  /// In ru, this message translates to:
  /// **'Уже в друзьях'**
  String get friendsAlreadyFriends;

  /// No description provided for @friendsRemoveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из друзей?'**
  String get friendsRemoveTitle;

  /// No description provided for @friendsRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь удалён из друзей'**
  String get friendsRemoved;

  /// No description provided for @friendsRequestAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Заявка принята'**
  String get friendsRequestAccepted;

  /// No description provided for @friendsRequestDeclined.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отклонена'**
  String get friendsRequestDeclined;

  /// No description provided for @friendsRequestCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Заявка отменена'**
  String get friendsRequestCancelled;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileTitle;

  /// No description provided for @profileSignInPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт'**
  String get profileSignInPrompt;

  /// No description provided for @profileSignInHint.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы настроить личный профиль'**
  String get profileSignInHint;

  /// No description provided for @profileEdit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get profileEdit;

  /// No description provided for @profileCollections.
  ///
  /// In ru, this message translates to:
  /// **'Коллекции'**
  String get profileCollections;

  /// No description provided for @profileAge.
  ///
  /// In ru, this message translates to:
  /// **'Возраст'**
  String get profileAge;

  /// No description provided for @profileGender.
  ///
  /// In ru, this message translates to:
  /// **'Пол'**
  String get profileGender;

  /// No description provided for @profileGenderUnset.
  ///
  /// In ru, this message translates to:
  /// **'Не указан'**
  String get profileGenderUnset;

  /// No description provided for @profileGenderMale.
  ///
  /// In ru, this message translates to:
  /// **'Мужской'**
  String get profileGenderMale;

  /// No description provided for @profileGenderFemale.
  ///
  /// In ru, this message translates to:
  /// **'Женский'**
  String get profileGenderFemale;

  /// No description provided for @profileAvatar.
  ///
  /// In ru, this message translates to:
  /// **'Аватар'**
  String get profileAvatar;

  /// No description provided for @profileUploadPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Загрузить фото'**
  String get profileUploadPhoto;

  /// No description provided for @profileChangePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Поменять аватар'**
  String get profileChangePhoto;

  /// No description provided for @shopTitle.
  ///
  /// In ru, this message translates to:
  /// **'Магазин'**
  String get shopTitle;

  /// No description provided for @shopEmojis.
  ///
  /// In ru, this message translates to:
  /// **'Смайлики'**
  String get shopEmojis;

  /// No description provided for @shopEmojisSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Анимированные эмодзи для чата'**
  String get shopEmojisSubtitle;

  /// No description provided for @shopCollections.
  ///
  /// In ru, this message translates to:
  /// **'Коллекции'**
  String get shopCollections;

  /// No description provided for @shopCollectionsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Витрина профиля, подарки и доход'**
  String get shopCollectionsSubtitle;

  /// No description provided for @shopStakes.
  ///
  /// In ru, this message translates to:
  /// **'Ставки'**
  String get shopStakes;

  /// No description provided for @shopStakesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировка повышенных ставок'**
  String get shopStakesSubtitle;

  /// No description provided for @shopThemes.
  ///
  /// In ru, this message translates to:
  /// **'Темы'**
  String get shopThemes;

  /// No description provided for @shopThemesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Платное оформление приложения'**
  String get shopThemesSubtitle;

  /// No description provided for @shopEmojisHelp.
  ///
  /// In ru, this message translates to:
  /// **'Анимированные смайлики для чата. Купите набор — и отправляйте его в сообщениях друзьям.'**
  String get shopEmojisHelp;

  /// No description provided for @shopCollectionsHelp.
  ///
  /// In ru, this message translates to:
  /// **'Продать можно только новую или винтажную коллекцию: продажа 80% от стоимости у нового и продажа 300% от стоимости у винтажа. Потрепанное, уставшее и ветхое продать нельзя.\n\nСоберите набор предметов: они появляются в витрине профиля, их можно дарить. Каждый предмет каждый день приносит монеты, а полный набор — ещё и отдельный бонус.\n\nДневной доход предмета зависит от состояния и считается от обычной суммы. Новое приносит 100%. Потрепанное — 60%. Уставшее — 40%. Ветхое — 100%. Винтажный предмет приносит 200%, то есть вдвое больше обычного дохода.\n\nБонус полного набора не меняется, пока набор не станет винтажным. Набор винтажный, когда винтажный каждый его предмет: тогда бонус составляет 300%, втрое больше обычного.\n\nСостояние зависит от того, как давно предмет у вас. Новое — первые 7 дней. Потрепанное — с 8-го дня до 2 месяцев. Уставшее — с 2 до 6 месяцев. Ветхое — с 6 месяцев до года. Винтаж — от года.'**
  String get shopCollectionsHelp;

  /// No description provided for @shopStakesHelp.
  ///
  /// In ru, this message translates to:
  /// **'Разблокируйте более высокие ставки в играх. Чем выше ставка, тем больше банк и выигрыш.'**
  String get shopStakesHelp;

  /// No description provided for @shopThemesHelp.
  ///
  /// In ru, this message translates to:
  /// **'Тема «Неон» покупается один раз и хранится на аккаунте. После покупки её можно включить в настройках. Без покупки тема не включается, в том числе на другом устройстве. Без сети уже купленная тема остаётся доступной.'**
  String get shopThemesHelp;

  /// No description provided for @inventoryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Предметы'**
  String get inventoryTitle;

  /// No description provided for @inventoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока ничего нет — загляните в магазин'**
  String get inventoryEmpty;

  /// No description provided for @inventoryFrames.
  ///
  /// In ru, this message translates to:
  /// **'Рамки'**
  String get inventoryFrames;

  /// No description provided for @inventoryThemes.
  ///
  /// In ru, this message translates to:
  /// **'Темы'**
  String get inventoryThemes;

  /// No description provided for @inventoryClaim.
  ///
  /// In ru, this message translates to:
  /// **'Забрать'**
  String get inventoryClaim;

  /// No description provided for @inventorySell.
  ///
  /// In ru, this message translates to:
  /// **'Продать'**
  String get inventorySell;

  /// No description provided for @inventoryGift.
  ///
  /// In ru, this message translates to:
  /// **'Подарить'**
  String get inventoryGift;

  /// No description provided for @messageEdited.
  ///
  /// In ru, this message translates to:
  /// **'изменено'**
  String get messageEdited;

  /// No description provided for @messageDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение удалено'**
  String get messageDeleted;

  /// No description provided for @photo.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get photo;

  /// No description provided for @camera.
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get gallery;

  /// No description provided for @connectionError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подключиться к серверу.'**
  String get connectionError;

  /// No description provided for @serverError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка сервера. Попробуйте позже.'**
  String get serverError;

  /// No description provided for @sessionExpired.
  ///
  /// In ru, this message translates to:
  /// **'Сессия истекла. Войдите заново.'**
  String get sessionExpired;

  /// No description provided for @errNoInternet.
  ///
  /// In ru, this message translates to:
  /// **'Нет подключения к интернету.'**
  String get errNoInternet;

  /// No description provided for @errTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Превышено время ожидания. Попробуйте ещё раз.'**
  String get errTimeout;

  /// No description provided for @loadErrorTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер не ответил за {seconds} с. Проверьте интернет и нажмите «Повторить».'**
  String loadErrorTimeout(int seconds);

  /// No description provided for @loadErrorTimeoutUnknown.
  ///
  /// In ru, this message translates to:
  /// **'Сервер не ответил вовремя. Проверьте интернет и нажмите «Повторить».'**
  String get loadErrorTimeoutUnknown;

  /// No description provided for @loadErrorNoConnection.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером. Проверьте интернет и нажмите «Повторить».'**
  String get loadErrorNoConnection;

  /// No description provided for @loadErrorUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Сервер сейчас недоступен. Подождите немного и нажмите «Повторить».'**
  String get loadErrorUnavailable;

  /// No description provided for @loadErrorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Запрос не выполнился. Нажмите «Повторить». Если ошибка останется, проверьте интернет.'**
  String get loadErrorGeneric;

  /// No description provided for @errGamesUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Игры временно недоступны'**
  String get errGamesUnavailable;

  /// No description provided for @errSettingsSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить настройку'**
  String get errSettingsSaveFailed;

  /// No description provided for @errPushPermission.
  ///
  /// In ru, this message translates to:
  /// **'Разрешите уведомления в настройках браузера или системы.'**
  String get errPushPermission;

  /// No description provided for @balanceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Баланс'**
  String get balanceTitle;

  /// No description provided for @coinBronze.
  ///
  /// In ru, this message translates to:
  /// **'Бронза'**
  String get coinBronze;

  /// No description provided for @coinSilver.
  ///
  /// In ru, this message translates to:
  /// **'Серебро'**
  String get coinSilver;

  /// No description provided for @coinGold.
  ///
  /// In ru, this message translates to:
  /// **'Золото'**
  String get coinGold;

  /// No description provided for @coinDiamond.
  ///
  /// In ru, this message translates to:
  /// **'Бриллиант'**
  String get coinDiamond;

  /// No description provided for @balanceZeroBronze.
  ///
  /// In ru, this message translates to:
  /// **'0 бронзовых'**
  String get balanceZeroBronze;

  /// No description provided for @balanceBronzes.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} бронзовая} few{{count} бронзовые} many{{count} бронзовых} other{{count} бронзовых}}'**
  String balanceBronzes(int count);

  /// No description provided for @balanceSilvers.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} серебряная} few{{count} серебряные} many{{count} серебряных} other{{count} серебряных}}'**
  String balanceSilvers(int count);

  /// No description provided for @balanceGolds.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} золотая} few{{count} золотые} many{{count} золотых} other{{count} золотых}}'**
  String balanceGolds(int count);

  /// No description provided for @balanceDiamonds.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} бриллиант} few{{count} бриллианта} many{{count} бриллиантов} other{{count} бриллиантов}}'**
  String balanceDiamonds(int count);

  /// No description provided for @balancePerDay.
  ///
  /// In ru, this message translates to:
  /// **'{amount}/день'**
  String balancePerDay(String amount);

  /// No description provided for @balanceAbbrBronze.
  ///
  /// In ru, this message translates to:
  /// **'бр'**
  String get balanceAbbrBronze;

  /// No description provided for @balanceAbbrSilver.
  ///
  /// In ru, this message translates to:
  /// **'с.'**
  String get balanceAbbrSilver;

  /// No description provided for @balanceAbbrGold.
  ///
  /// In ru, this message translates to:
  /// **'з.'**
  String get balanceAbbrGold;

  /// No description provided for @commonBackHome.
  ///
  /// In ru, this message translates to:
  /// **'Назад на главную'**
  String get commonBackHome;

  /// No description provided for @commonCopied.
  ///
  /// In ru, this message translates to:
  /// **'Скопировано'**
  String get commonCopied;

  /// No description provided for @commonClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get commonClear;

  /// No description provided for @commonTryLater.
  ///
  /// In ru, this message translates to:
  /// **'Попробуйте позже.'**
  String get commonTryLater;

  /// No description provided for @commonTryRefresh.
  ///
  /// In ru, this message translates to:
  /// **'Попробуйте обновить страницу.'**
  String get commonTryRefresh;

  /// No description provided for @coinsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Монеты'**
  String get coinsTitle;

  /// No description provided for @coinsLoginReward.
  ///
  /// In ru, this message translates to:
  /// **'Монеты за вход'**
  String get coinsLoginReward;

  /// No description provided for @coinsLoginAvailableToday.
  ///
  /// In ru, this message translates to:
  /// **'Доступна награда за сегодня'**
  String get coinsLoginAvailableToday;

  /// No description provided for @coinsLoginStreak.
  ///
  /// In ru, this message translates to:
  /// **'Ежедневная серия входов'**
  String get coinsLoginStreak;

  /// No description provided for @coinsFriendReward.
  ///
  /// In ru, this message translates to:
  /// **'Монеты за друга'**
  String get coinsFriendReward;

  /// No description provided for @coinsTasks.
  ///
  /// In ru, this message translates to:
  /// **'Задания'**
  String get coinsTasks;

  /// No description provided for @coinsTasksSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Награды за профиль, друзей и игры'**
  String get coinsTasksSubtitle;

  /// No description provided for @coinsTasksRewards.
  ///
  /// In ru, this message translates to:
  /// **'Есть награды к получению'**
  String get coinsTasksRewards;

  /// No description provided for @coinsFriendRewardHint.
  ///
  /// In ru, this message translates to:
  /// **'+{amount} за регистрацию по ссылке'**
  String coinsFriendRewardHint(String amount);

  /// No description provided for @coinsLoadRewardsFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить награды'**
  String get coinsLoadRewardsFailed;

  /// No description provided for @coinsClaimReward.
  ///
  /// In ru, this message translates to:
  /// **'Забрать награду'**
  String get coinsClaimReward;

  /// No description provided for @coinsAlreadyClaimed.
  ///
  /// In ru, this message translates to:
  /// **'Уже получено'**
  String get coinsAlreadyClaimed;

  /// No description provided for @coinsStreakToday.
  ///
  /// In ru, this message translates to:
  /// **'{done}/{target} · сегодня'**
  String coinsStreakToday(int done, int target);

  /// No description provided for @coinsStreakOneDayLeft.
  ///
  /// In ru, this message translates to:
  /// **'{done}/{target} · ещё 1 день'**
  String coinsStreakOneDayLeft(int done, int target);

  /// No description provided for @coinsStreakDaysLeft.
  ///
  /// In ru, this message translates to:
  /// **'{done}/{target} · ещё {remaining}'**
  String coinsStreakDaysLeft(int done, int target, int remaining);

  /// No description provided for @coinsInviteFriend.
  ///
  /// In ru, this message translates to:
  /// **'Пригласи друга'**
  String get coinsInviteFriend;

  /// No description provided for @coinsInviteHint.
  ///
  /// In ru, this message translates to:
  /// **'+{amount} за каждого, кто зарегистрируется по вашей ссылке'**
  String coinsInviteHint(String amount);

  /// No description provided for @coinsCopyLink.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ссылку'**
  String get coinsCopyLink;

  /// No description provided for @coinsHowItWorks.
  ///
  /// In ru, this message translates to:
  /// **'Как это работает'**
  String get coinsHowItWorks;

  /// No description provided for @coinsHowStep1.
  ///
  /// In ru, this message translates to:
  /// **'Скопируйте ссылку и отправьте другу'**
  String get coinsHowStep1;

  /// No description provided for @coinsHowStep2.
  ///
  /// In ru, this message translates to:
  /// **'Друг регистрируется по этой ссылке'**
  String get coinsHowStep2;

  /// No description provided for @coinsHowStep3.
  ///
  /// In ru, this message translates to:
  /// **'Вам начисляется {amount}'**
  String coinsHowStep3(String amount);

  /// No description provided for @achievementsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Достижения'**
  String get achievementsTitle;

  /// No description provided for @achievementsProgress.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс: {progress}'**
  String achievementsProgress(String progress);

  /// No description provided for @achievementsFrameClaimed.
  ///
  /// In ru, this message translates to:
  /// **'Рамка получена'**
  String get achievementsFrameClaimed;

  /// No description provided for @achievementsClaimed.
  ///
  /// In ru, this message translates to:
  /// **'Получено'**
  String get achievementsClaimed;

  /// No description provided for @achievementsOpenFrame.
  ///
  /// In ru, this message translates to:
  /// **'Открыть рамку'**
  String get achievementsOpenFrame;

  /// No description provided for @friendsRemoveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Вы уверены, что хотите удалить {name} из друзей?'**
  String friendsRemoveConfirm(String name);

  /// No description provided for @friendsRemoveConfirmAction.
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get friendsRemoveConfirmAction;

  /// No description provided for @friendsRemove.
  ///
  /// In ru, this message translates to:
  /// **'Удалить из друзей'**
  String get friendsRemove;

  /// No description provided for @friendsAcceptRequest.
  ///
  /// In ru, this message translates to:
  /// **'Принять заявку'**
  String get friendsAcceptRequest;

  /// No description provided for @friendsDeclineRequest.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить заявку'**
  String get friendsDeclineRequest;

  /// No description provided for @friendsCancelRequest.
  ///
  /// In ru, this message translates to:
  /// **'Отменить заявку'**
  String get friendsCancelRequest;

  /// No description provided for @friendsSendRequest.
  ///
  /// In ru, this message translates to:
  /// **'Отправить заявку в друзья'**
  String get friendsSendRequest;

  /// No description provided for @friendsRequestAlreadySent.
  ///
  /// In ru, this message translates to:
  /// **'Заявка уже отправлена'**
  String get friendsRequestAlreadySent;

  /// No description provided for @friendsIncomingStatus.
  ///
  /// In ru, this message translates to:
  /// **'Входящая заявка'**
  String get friendsIncomingStatus;

  /// No description provided for @friendsOutgoingStatus.
  ///
  /// In ru, this message translates to:
  /// **'Исходящая заявка'**
  String get friendsOutgoingStatus;

  /// No description provided for @friendsNotFriends.
  ///
  /// In ru, this message translates to:
  /// **'Не в друзьях'**
  String get friendsNotFriends;

  /// No description provided for @friendsCollapseSearch.
  ///
  /// In ru, this message translates to:
  /// **'Свернуть поиск'**
  String get friendsCollapseSearch;

  /// No description provided for @friendsExpandSearch.
  ///
  /// In ru, this message translates to:
  /// **'Показать поиск'**
  String get friendsExpandSearch;

  /// No description provided for @friendsLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить друзей'**
  String get friendsLoadFailed;

  /// No description provided for @friendsSince.
  ///
  /// In ru, this message translates to:
  /// **'Дружите с: {date}'**
  String friendsSince(String date);

  /// No description provided for @friendsIncomingAt.
  ///
  /// In ru, this message translates to:
  /// **'Входящая заявка: {date}'**
  String friendsIncomingAt(String date);

  /// No description provided for @friendsOutgoingAt.
  ///
  /// In ru, this message translates to:
  /// **'Исходящая заявка: {date}'**
  String friendsOutgoingAt(String date);

  /// No description provided for @userInfoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Информация о пользователе'**
  String get userInfoTitle;

  /// No description provided for @profileAgeYears.
  ///
  /// In ru, this message translates to:
  /// **'{age, plural, one{{age} год} few{{age} года} many{{age} лет} other{{age} лет}}'**
  String profileAgeYears(int age);

  /// No description provided for @shopBuy.
  ///
  /// In ru, this message translates to:
  /// **'Купить'**
  String get shopBuy;

  /// No description provided for @shopBuyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Купить?'**
  String get shopBuyTitle;

  /// No description provided for @shopBuyStakeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Купить ставку?'**
  String get shopBuyStakeTitle;

  /// No description provided for @shopBuyEmojiTitle.
  ///
  /// In ru, this message translates to:
  /// **'Купить смайлик?'**
  String get shopBuyEmojiTitle;

  /// No description provided for @shopBuyCollectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Купить коллекцию?'**
  String get shopBuyCollectionTitle;

  /// No description provided for @shopPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена: {price}'**
  String shopPrice(String price);

  /// No description provided for @shopOwned.
  ///
  /// In ru, this message translates to:
  /// **'Куплено'**
  String get shopOwned;

  /// No description provided for @shopHave.
  ///
  /// In ru, this message translates to:
  /// **'Есть'**
  String get shopHave;

  /// No description provided for @shopEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока пусто'**
  String get shopEmpty;

  /// No description provided for @shopPurchased.
  ///
  /// In ru, this message translates to:
  /// **'{title} куплен'**
  String shopPurchased(String title);

  /// No description provided for @shopEmojiUses.
  ///
  /// In ru, this message translates to:
  /// **'Получите: 10 использований'**
  String get shopEmojiUses;

  /// No description provided for @shopEmojiBought.
  ///
  /// In ru, this message translates to:
  /// **'{title}: +10 использований'**
  String shopEmojiBought(String title);

  /// No description provided for @shopEmojiPriceUses.
  ///
  /// In ru, this message translates to:
  /// **'{price} · 10 использований'**
  String shopEmojiPriceUses(String price);

  /// No description provided for @shopBuyTen.
  ///
  /// In ru, this message translates to:
  /// **'Купить · 10 шт.'**
  String get shopBuyTen;

  /// No description provided for @shopDailyIncome.
  ///
  /// In ru, this message translates to:
  /// **'Доход: {amount}'**
  String shopDailyIncome(String amount);

  /// No description provided for @shopBuyOnce.
  ///
  /// In ru, this message translates to:
  /// **'Покупка один раз'**
  String get shopBuyOnce;

  /// No description provided for @shopSellRefund.
  ///
  /// In ru, this message translates to:
  /// **'Продажа зависит от состояния коллекции'**
  String get shopSellRefund;

  /// No description provided for @collectionConditionNew.
  ///
  /// In ru, this message translates to:
  /// **'Новое'**
  String get collectionConditionNew;

  /// No description provided for @collectionConditionWorn.
  ///
  /// In ru, this message translates to:
  /// **'Потрепанное'**
  String get collectionConditionWorn;

  /// No description provided for @collectionConditionTired.
  ///
  /// In ru, this message translates to:
  /// **'Уставшее'**
  String get collectionConditionTired;

  /// No description provided for @collectionConditionShabby.
  ///
  /// In ru, this message translates to:
  /// **'Ветхое'**
  String get collectionConditionShabby;

  /// No description provided for @collectionConditionVintage.
  ///
  /// In ru, this message translates to:
  /// **'Винтаж'**
  String get collectionConditionVintage;

  /// No description provided for @shopCollectionAdded.
  ///
  /// In ru, this message translates to:
  /// **'{title} добавлен в профиль'**
  String shopCollectionAdded(String title);

  /// No description provided for @shopSetBonus.
  ///
  /// In ru, this message translates to:
  /// **'бонус группы +{percent}%'**
  String shopSetBonus(int percent);

  /// No description provided for @shopSetComplete.
  ///
  /// In ru, this message translates to:
  /// **'Собрано'**
  String get shopSetComplete;

  /// No description provided for @shopSetProgress.
  ///
  /// In ru, this message translates to:
  /// **'Собрано · {owned}/{total}'**
  String shopSetProgress(int owned, int total);

  /// No description provided for @inventorySellTitle.
  ///
  /// In ru, this message translates to:
  /// **'Продать?'**
  String get inventorySellTitle;

  /// No description provided for @inventorySellDesc.
  ///
  /// In ru, this message translates to:
  /// **'Вы получите {amount}'**
  String inventorySellDesc(String amount);

  /// No description provided for @inventoryCollectionNotSellable.
  ///
  /// In ru, this message translates to:
  /// **'Продать можно только новую или винтажную коллекцию.'**
  String get inventoryCollectionNotSellable;

  /// No description provided for @inventoryCollectionNotSellableTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя продать'**
  String get inventoryCollectionNotSellableTitle;

  /// No description provided for @inventoryCollectionNotSellableHint.
  ///
  /// In ru, this message translates to:
  /// **'Продать можно только новый предмет или винтажный. Воспользуйтесь эликсиром, чтобы изменить состояние.'**
  String get inventoryCollectionNotSellableHint;

  /// No description provided for @inventorySold.
  ///
  /// In ru, this message translates to:
  /// **'Продано: +{amount}'**
  String inventorySold(String amount);

  /// No description provided for @inventoryNeedFriends.
  ///
  /// In ru, this message translates to:
  /// **'Сначала добавьте друзей'**
  String get inventoryNeedFriends;

  /// No description provided for @inventoryGiftTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подарить коллекцию?'**
  String get inventoryGiftTitle;

  /// No description provided for @inventoryGiftDesc.
  ///
  /// In ru, this message translates to:
  /// **'Подарить «{title}» пользователю {name}?'**
  String inventoryGiftDesc(String title, String name);

  /// No description provided for @inventoryGifted.
  ///
  /// In ru, this message translates to:
  /// **'Подарено: {title}'**
  String inventoryGifted(String title);

  /// No description provided for @inventoryGiftAlreadyOwns.
  ///
  /// In ru, this message translates to:
  /// **'У этого пользователя уже есть эта коллекция'**
  String get inventoryGiftAlreadyOwns;

  /// No description provided for @inventoryGiftSelf.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя подарить коллекцию самому себе'**
  String get inventoryGiftSelf;

  /// No description provided for @inventoryGiftNotOwned.
  ///
  /// In ru, this message translates to:
  /// **'У вас нет этого предмета'**
  String get inventoryGiftNotOwned;

  /// No description provided for @inventoryLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить предметы'**
  String get inventoryLoadFailed;

  /// No description provided for @inventoryNoCollections.
  ///
  /// In ru, this message translates to:
  /// **'Нет коллекций — купите в магазине'**
  String get inventoryNoCollections;

  /// No description provided for @inventoryNoEmojis.
  ///
  /// In ru, this message translates to:
  /// **'Нет смайликов — купите в магазине'**
  String get inventoryNoEmojis;

  /// No description provided for @inventoryNoFrames.
  ///
  /// In ru, this message translates to:
  /// **'Нет рамок — выиграйте 10 игр в лиге (достижения)'**
  String get inventoryNoFrames;

  /// No description provided for @inventoryNoThemes.
  ///
  /// In ru, this message translates to:
  /// **'Нет купленных тем — загляните в магазин'**
  String get inventoryNoThemes;

  /// No description provided for @inventoryNoStakes.
  ///
  /// In ru, this message translates to:
  /// **'Нет купленных ставок'**
  String get inventoryNoStakes;

  /// No description provided for @inventoryEmojiLeft.
  ///
  /// In ru, this message translates to:
  /// **'Осталось {count}'**
  String inventoryEmojiLeft(int count);

  /// No description provided for @inventoryIncomeReady.
  ///
  /// In ru, this message translates to:
  /// **'Доход: +{amount}'**
  String inventoryIncomeReady(String amount);

  /// No description provided for @inventoryIncomeTomorrow.
  ///
  /// In ru, this message translates to:
  /// **'Доход завтра: {amount}'**
  String inventoryIncomeTomorrow(String amount);

  /// No description provided for @inventoryIncomeReadyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Доход:'**
  String get inventoryIncomeReadyLabel;

  /// No description provided for @inventoryIncomeTomorrowLabel.
  ///
  /// In ru, this message translates to:
  /// **'Доход завтра:'**
  String get inventoryIncomeTomorrowLabel;

  /// No description provided for @inventoryStakeGold.
  ///
  /// In ru, this message translates to:
  /// **'Можно ставить {amount} золота'**
  String inventoryStakeGold(String amount);

  /// No description provided for @inventoryStakeSilver.
  ///
  /// In ru, this message translates to:
  /// **'Можно ставить {amount} серебра'**
  String inventoryStakeSilver(String amount);

  /// No description provided for @inventoryClaimedAmount.
  ///
  /// In ru, this message translates to:
  /// **'Получено +{amount}'**
  String inventoryClaimedAmount(String amount);

  /// No description provided for @chatsLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить чаты'**
  String get chatsLoadFailed;

  /// No description provided for @chatsLoadListFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить список'**
  String get chatsLoadListFailed;

  /// No description provided for @chatsBlockedEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Список пуст'**
  String get chatsBlockedEmpty;

  /// No description provided for @chatsBlockedAt.
  ///
  /// In ru, this message translates to:
  /// **'Заблокирован: {date}'**
  String chatsBlockedAt(String date);

  /// No description provided for @chatsCreateFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось создать чат'**
  String get chatsCreateFailed;

  /// No description provided for @chatsNeedFriendsFirst.
  ///
  /// In ru, this message translates to:
  /// **'Сначала добавьте друзей, потом можно открыть чат.'**
  String get chatsNeedFriendsFirst;

  /// No description provided for @chatsFriendsNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Друзья не найдены'**
  String get chatsFriendsNotFound;

  /// No description provided for @chatsFindFriendHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти друга по нику'**
  String get chatsFindFriendHint;

  /// No description provided for @chatsSelectChat.
  ///
  /// In ru, this message translates to:
  /// **'Выберите чат'**
  String get chatsSelectChat;

  /// No description provided for @chatsSelectHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите диалог из списка слева'**
  String get chatsSelectHint;

  /// No description provided for @chatEditFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось изменить сообщение'**
  String get chatEditFailed;

  /// No description provided for @chatSendFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить сообщение'**
  String get chatSendFailed;

  /// No description provided for @chatDeleteFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось удалить сообщение'**
  String get chatDeleteFailed;

  /// No description provided for @chatEmojiSendFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить смайлик'**
  String get chatEmojiSendFailed;

  /// No description provided for @chatLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить сообщения'**
  String get chatLoadFailed;

  /// No description provided for @chatBackToGame.
  ///
  /// In ru, this message translates to:
  /// **'Назад в игру'**
  String get chatBackToGame;

  /// No description provided for @chatBackToChats.
  ///
  /// In ru, this message translates to:
  /// **'Назад к чатам'**
  String get chatBackToChats;

  /// No description provided for @chatActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия с чатом'**
  String get chatActions;

  /// No description provided for @chatAutoTranslate.
  ///
  /// In ru, this message translates to:
  /// **'Автоперевод'**
  String get chatAutoTranslate;

  /// No description provided for @chatScrollToEnd.
  ///
  /// In ru, this message translates to:
  /// **'В конец переписки'**
  String get chatScrollToEnd;

  /// No description provided for @chatReplyingTo.
  ///
  /// In ru, this message translates to:
  /// **'В ответ {name}'**
  String chatReplyingTo(String name);

  /// No description provided for @chatGift.
  ///
  /// In ru, this message translates to:
  /// **'Подарок'**
  String get chatGift;

  /// No description provided for @chatCollection.
  ///
  /// In ru, this message translates to:
  /// **'Коллекция'**
  String get chatCollection;

  /// No description provided for @chatGiftCollection.
  ///
  /// In ru, this message translates to:
  /// **'Подарок · коллекция'**
  String get chatGiftCollection;

  /// No description provided for @chatThisUser.
  ///
  /// In ru, this message translates to:
  /// **'этого пользователя'**
  String get chatThisUser;

  /// No description provided for @gamesLobbyLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить лобби.'**
  String get gamesLobbyLoadFailed;

  /// No description provided for @gamesTapChangeStake.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите для смены ставки'**
  String get gamesTapChangeStake;

  /// No description provided for @gamesTapChangeTurnTime.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите для смены времени на ход'**
  String get gamesTapChangeTurnTime;

  /// No description provided for @gamesTapChangeGrid.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите для смены размера сетки'**
  String get gamesTapChangeGrid;

  /// No description provided for @gamesSwapSidesHint.
  ///
  /// In ru, this message translates to:
  /// **'O может стать X после 1-го хода'**
  String get gamesSwapSidesHint;

  /// No description provided for @gamesNoCenterHint.
  ///
  /// In ru, this message translates to:
  /// **'Первый ход не в центр'**
  String get gamesNoCenterHint;

  /// No description provided for @lobbyInviteSentShort.
  ///
  /// In ru, this message translates to:
  /// **'Отправлено'**
  String get lobbyInviteSentShort;

  /// No description provided for @lobbySearchShort.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get lobbySearchShort;

  /// No description provided for @lobbySearchPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Поиск игроков'**
  String get lobbySearchPlayers;

  /// No description provided for @lobbyInviteDeclinedShort.
  ///
  /// In ru, this message translates to:
  /// **'Отказ'**
  String get lobbyInviteDeclinedShort;

  /// No description provided for @lobbyInvitesSentWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Приглашения отправлены. Ожидайте ответа.'**
  String get lobbyInvitesSentWaiting;

  /// No description provided for @lobbyLinkCopiedHint.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте её в чат или сообщение другу'**
  String get lobbyLinkCopiedHint;

  /// No description provided for @lobbyCopyLinkHint.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ссылку в буфер обмена'**
  String get lobbyCopyLinkHint;

  /// No description provided for @lobbyCreatorInvites.
  ///
  /// In ru, this message translates to:
  /// **'{name} приглашает вас сыграть в {game}'**
  String lobbyCreatorInvites(String name, String game);

  /// No description provided for @gameOpponentWon.
  ///
  /// In ru, this message translates to:
  /// **'Победил {name}'**
  String gameOpponentWon(String name);

  /// No description provided for @gameOpponentWonTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Время вышло. Победил {name}'**
  String gameOpponentWonTimeout(String name);

  /// No description provided for @gameSecondsLeft.
  ///
  /// In ru, this message translates to:
  /// **'{seconds} с'**
  String gameSecondsLeft(int seconds);

  /// No description provided for @adminTitle.
  ///
  /// In ru, this message translates to:
  /// **'Админка'**
  String get adminTitle;

  /// No description provided for @tournamentsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Турниры'**
  String get tournamentsTitle;

  /// No description provided for @profileAgeInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Введите возраст от 1 до 111'**
  String get profileAgeInvalid;

  /// No description provided for @profileSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить профиль'**
  String get profileSaveFailed;

  /// No description provided for @profileNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Латиница, цифры, _ до 10 символов'**
  String get profileNameHint;

  /// No description provided for @profileNameLatinOnly.
  ///
  /// In ru, this message translates to:
  /// **'Только латинские символы'**
  String get profileNameLatinOnly;

  /// No description provided for @profileAgeHint.
  ///
  /// In ru, this message translates to:
  /// **'От 1 до 111'**
  String get profileAgeHint;

  /// No description provided for @profileAboutHint.
  ///
  /// In ru, this message translates to:
  /// **'До 100 символов (по желанию)'**
  String get profileAboutHint;

  /// No description provided for @profileProcessingPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Обработка фото…'**
  String get profileProcessingPhoto;

  /// No description provided for @profileCropTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выбери область аватара'**
  String get profileCropTitle;

  /// No description provided for @profileCropHint.
  ///
  /// In ru, this message translates to:
  /// **'Масштабируй и двигай фото'**
  String get profileCropHint;

  /// No description provided for @profileApply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get profileApply;

  /// No description provided for @profilePreparing.
  ///
  /// In ru, this message translates to:
  /// **'Подготовка…'**
  String get profilePreparing;

  /// No description provided for @profileGalleryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get profileGalleryTitle;

  /// No description provided for @profileGalleryAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get profileGalleryAdd;

  /// No description provided for @profileMakePrimary.
  ///
  /// In ru, this message translates to:
  /// **'Сделать основным'**
  String get profileMakePrimary;

  /// No description provided for @profilePhotoDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить фото'**
  String get profilePhotoDelete;

  /// No description provided for @profilePhotosLimit.
  ///
  /// In ru, this message translates to:
  /// **'Можно загрузить не больше 3 фото'**
  String get profilePhotosLimit;

  /// No description provided for @profilePhotosEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет фото'**
  String get profilePhotosEmpty;

  /// No description provided for @profilePhotoUploadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить фото'**
  String get profilePhotoUploadFailed;

  /// No description provided for @profilePhotoDeleteFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось удалить фото'**
  String get profilePhotoDeleteFailed;

  /// No description provided for @profilePhotoTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Фото слишком большое'**
  String get profilePhotoTooLarge;

  /// No description provided for @profileSetPrimaryFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сделать основным'**
  String get profileSetPrimaryFailed;

  /// No description provided for @timeSecondsShort.
  ///
  /// In ru, this message translates to:
  /// **'{seconds} с'**
  String timeSecondsShort(int seconds);

  /// No description provided for @timeOneMin.
  ///
  /// In ru, this message translates to:
  /// **'1 мин'**
  String get timeOneMin;

  /// No description provided for @timeTenMin.
  ///
  /// In ru, this message translates to:
  /// **'10 мин'**
  String get timeTenMin;

  /// No description provided for @rulesIntro.
  ///
  /// In ru, this message translates to:
  /// **'Крестики-нолики на поле {grid}. Ходят по очереди, X начинает.'**
  String rulesIntro(String grid);

  /// No description provided for @rulesWin.
  ///
  /// In ru, this message translates to:
  /// **'Победа: нужно выстроить {n} в ряд по горизонтали, вертикали или диагонали.'**
  String rulesWin(int n);

  /// No description provided for @rulesNoTimeLimit.
  ///
  /// In ru, this message translates to:
  /// **'Без ограничения по времени на ход.'**
  String get rulesNoTimeLimit;

  /// No description provided for @rulesTurnTime.
  ///
  /// In ru, this message translates to:
  /// **'Время на ход: {time}. Если время вышло — проигрыш.'**
  String rulesTurnTime(String time);

  /// No description provided for @rulesStake.
  ///
  /// In ru, this message translates to:
  /// **'Ставка: {stake}.'**
  String rulesStake(String stake);

  /// No description provided for @lossReasonTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Время вышло'**
  String get lossReasonTimeout;

  /// No description provided for @lossReasonSurrender.
  ///
  /// In ru, this message translates to:
  /// **'Вы сдались'**
  String get lossReasonSurrender;

  /// No description provided for @lossReasonCheckmate.
  ///
  /// In ru, this message translates to:
  /// **'Мат'**
  String get lossReasonCheckmate;

  /// No description provided for @lossReasonNoMoves.
  ///
  /// In ru, this message translates to:
  /// **'Нет ходов'**
  String get lossReasonNoMoves;

  /// No description provided for @lossReasonGiveaway.
  ///
  /// In ru, this message translates to:
  /// **'Не отдали шашки'**
  String get lossReasonGiveaway;

  /// No description provided for @lossReasonCorners.
  ///
  /// In ru, this message translates to:
  /// **'Не заняли углы'**
  String get lossReasonCorners;

  /// No description provided for @lossReasonOpponentOut.
  ///
  /// In ru, this message translates to:
  /// **'Соперник вышел'**
  String get lossReasonOpponentOut;

  /// No description provided for @lossReasonFool.
  ///
  /// In ru, this message translates to:
  /// **'Вы дурак'**
  String get lossReasonFool;

  /// No description provided for @lossReasonShips.
  ///
  /// In ru, this message translates to:
  /// **'Корабли потоплены'**
  String get lossReasonShips;

  /// No description provided for @lossReasonLine.
  ///
  /// In ru, this message translates to:
  /// **'Три в ряд'**
  String get lossReasonLine;

  /// No description provided for @lossReasonNardy.
  ///
  /// In ru, this message translates to:
  /// **'Соперник вывел фишки'**
  String get lossReasonNardy;

  /// No description provided for @lossReasonChips.
  ///
  /// In ru, this message translates to:
  /// **'Фишки кончились'**
  String get lossReasonChips;

  /// No description provided for @rulesSwap.
  ///
  /// In ru, this message translates to:
  /// **'Смена сторон: O может поменяться местами с X после первого хода X.'**
  String get rulesSwap;

  /// No description provided for @rulesNoCenter.
  ///
  /// In ru, this message translates to:
  /// **'Запрет центра: X не может ходить в центр первым ходом.'**
  String get rulesNoCenter;

  /// No description provided for @collectionSetLegends.
  ///
  /// In ru, this message translates to:
  /// **'Легенды'**
  String get collectionSetLegends;

  /// No description provided for @collectionSetSpace.
  ///
  /// In ru, this message translates to:
  /// **'Космос'**
  String get collectionSetSpace;

  /// No description provided for @collectionSetGems.
  ///
  /// In ru, this message translates to:
  /// **'Драгоценности'**
  String get collectionSetGems;

  /// No description provided for @collectionSetParty.
  ///
  /// In ru, this message translates to:
  /// **'Праздник'**
  String get collectionSetParty;

  /// No description provided for @collectionSetNature.
  ///
  /// In ru, this message translates to:
  /// **'Природа'**
  String get collectionSetNature;

  /// No description provided for @collectionSetAdventures.
  ///
  /// In ru, this message translates to:
  /// **'Приключения'**
  String get collectionSetAdventures;

  /// No description provided for @collectionCardMeta.
  ///
  /// In ru, this message translates to:
  /// **'Коллекция · витрина · подарок · продажа · +{amount}'**
  String collectionCardMeta(String amount);

  /// No description provided for @coinsDayOne.
  ///
  /// In ru, this message translates to:
  /// **'день'**
  String get coinsDayOne;

  /// No description provided for @coinsDayFew.
  ///
  /// In ru, this message translates to:
  /// **'дня'**
  String get coinsDayFew;

  /// No description provided for @coinsDayMany.
  ///
  /// In ru, this message translates to:
  /// **'дней'**
  String get coinsDayMany;

  /// No description provided for @giftFriendTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подарить другу'**
  String get giftFriendTitle;

  /// No description provided for @photoCount.
  ///
  /// In ru, this message translates to:
  /// **'Фото ({count})'**
  String photoCount(int count);

  /// No description provided for @photoCountWithText.
  ///
  /// In ru, this message translates to:
  /// **'Фото ({count}): {text}'**
  String photoCountWithText(int count, String text);

  /// No description provided for @photoWithText.
  ///
  /// In ru, this message translates to:
  /// **'Фото: {text}'**
  String photoWithText(String text);

  /// No description provided for @shopEmojiGroupMeta.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} смайлик · по {price}} few{{count} смайлика · по {price}} many{{count} смайликов · по {price}} other{{count} смайликов · по {price}}}'**
  String shopEmojiGroupMeta(int count, String price);

  /// No description provided for @chatsExpandPanel.
  ///
  /// In ru, this message translates to:
  /// **'Развернуть панель'**
  String get chatsExpandPanel;

  /// No description provided for @chatsCollapsePanel.
  ///
  /// In ru, this message translates to:
  /// **'Свернуть панель'**
  String get chatsCollapsePanel;

  /// No description provided for @chatReplySourceMissing.
  ///
  /// In ru, this message translates to:
  /// **'Исходное сообщение не найдено'**
  String get chatReplySourceMissing;

  /// No description provided for @shopStakeTitleSilver.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Ставка {n} серебро} few{Ставка {n} серебра} many{Ставка {n} серебра} other{Ставка {n} серебра}}'**
  String shopStakeTitleSilver(int n);

  /// No description provided for @shopStakeTitleGold.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Ставка {n} золото} few{Ставка {n} золота} many{Ставка {n} золота} other{Ставка {n} золота}}'**
  String shopStakeTitleGold(int n);

  /// No description provided for @shopStakeDescSilver.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Право ставить {n} серебро в играх} few{Право ставить {n} серебра в играх} many{Право ставить {n} серебра в играх} other{Право ставить {n} серебра в играх}}'**
  String shopStakeDescSilver(int n);

  /// No description provided for @shopStakeDescGold.
  ///
  /// In ru, this message translates to:
  /// **'{n, plural, one{Право ставить {n} золото в играх} few{Право ставить {n} золота в играх} many{Право ставить {n} золота в играх} other{Право ставить {n} золота в играх}}'**
  String shopStakeDescGold(int n);

  /// No description provided for @chatReplySelf.
  ///
  /// In ru, this message translates to:
  /// **'себе'**
  String get chatReplySelf;

  /// No description provided for @chatReplyPeer.
  ///
  /// In ru, this message translates to:
  /// **'собеседнику'**
  String get chatReplyPeer;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Мы отправили код на {email}'**
  String verifyEmailSubtitle(String email);

  /// No description provided for @verifyEmailCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код из письма'**
  String get verifyEmailCodeLabel;

  /// No description provided for @verifyEmailCodeRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите код'**
  String get verifyEmailCodeRequired;

  /// No description provided for @verifyEmailSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get verifyEmailSubmit;

  /// No description provided for @verifyEmailResend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код ещё раз'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailResent.
  ///
  /// In ru, this message translates to:
  /// **'Новый код отправлен'**
  String get verifyEmailResent;

  /// No description provided for @oauthOrContinue.
  ///
  /// In ru, this message translates to:
  /// **'или войти через'**
  String get oauthOrContinue;

  /// No description provided for @oauthGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Google'**
  String get oauthGoogle;

  /// No description provided for @oauthApple.
  ///
  /// In ru, this message translates to:
  /// **'Apple'**
  String get oauthApple;

  /// No description provided for @oauthYandex.
  ///
  /// In ru, this message translates to:
  /// **'Яндекс'**
  String get oauthYandex;

  /// No description provided for @oauthVK.
  ///
  /// In ru, this message translates to:
  /// **'VK'**
  String get oauthVK;

  /// No description provided for @oauthError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти через сервис'**
  String get oauthError;

  /// No description provided for @oauthCallbackTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход…'**
  String get oauthCallbackTitle;

  /// No description provided for @verifyEmailResendIn.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код ещё раз через {time}'**
  String verifyEmailResendIn(String time);

  /// No description provided for @verifyEmailDevCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'Почта ещё не настроена на сервере. Код для входа: {code}'**
  String verifyEmailDevCodeHint(String code);

  /// No description provided for @loginForgotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Забыли пароль?'**
  String get loginForgotPassword;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сброс пароля'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Введите email или логин — пришлём код на почту аккаунта'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код'**
  String get forgotPasswordSubmit;

  /// No description provided for @forgotPasswordSent.
  ///
  /// In ru, this message translates to:
  /// **'Если аккаунт существует, код отправлен на почту'**
  String get forgotPasswordSent;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен на {email}'**
  String resetPasswordSubtitle(String email);

  /// No description provided for @resetPasswordCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Код из письма'**
  String get resetPasswordCodeLabel;

  /// No description provided for @resetPasswordCodeRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите код'**
  String get resetPasswordCodeRequired;

  /// No description provided for @resetPasswordNewLabel.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль'**
  String get resetPasswordNewLabel;

  /// No description provided for @resetPasswordNewRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите новый пароль'**
  String get resetPasswordNewRequired;

  /// No description provided for @resetPasswordNewShort.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 6 символов'**
  String get resetPasswordNewShort;

  /// No description provided for @resetPasswordConfirmLabel.
  ///
  /// In ru, this message translates to:
  /// **'Повторите пароль'**
  String get resetPasswordConfirmLabel;

  /// No description provided for @resetPasswordConfirmMismatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get resetPasswordConfirmMismatch;

  /// No description provided for @resetPasswordSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить пароль'**
  String get resetPasswordSubmit;

  /// No description provided for @resetPasswordResend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код ещё раз'**
  String get resetPasswordResend;

  /// No description provided for @resetPasswordResent.
  ///
  /// In ru, this message translates to:
  /// **'Новый код отправлен'**
  String get resetPasswordResent;

  /// No description provided for @resetPasswordResendIn.
  ///
  /// In ru, this message translates to:
  /// **'Отправить код ещё раз через {time}'**
  String resetPasswordResendIn(String time);

  /// No description provided for @resetPasswordBackToLogin.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться ко входу'**
  String get resetPasswordBackToLogin;

  /// No description provided for @statsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get statsTitle;

  /// No description provided for @statsLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить статистику'**
  String get statsLoadFailed;

  /// No description provided for @statsAllGames.
  ///
  /// In ru, this message translates to:
  /// **'Все игры'**
  String get statsAllGames;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет сыгранных партий'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyHint.
  ///
  /// In ru, this message translates to:
  /// **'Сыграйте первую игру, чтобы здесь появилась статистика.'**
  String get statsEmptyHint;

  /// No description provided for @statsWins.
  ///
  /// In ru, this message translates to:
  /// **'Победы'**
  String get statsWins;

  /// No description provided for @statsDraws.
  ///
  /// In ru, this message translates to:
  /// **'Ничьи'**
  String get statsDraws;

  /// No description provided for @statsLosses.
  ///
  /// In ru, this message translates to:
  /// **'Поражения'**
  String get statsLosses;

  /// No description provided for @statsWinRate.
  ///
  /// In ru, this message translates to:
  /// **'Процент побед'**
  String get statsWinRate;

  /// No description provided for @statsTopWon.
  ///
  /// In ru, this message translates to:
  /// **'Больше всего выиграл у'**
  String get statsTopWon;

  /// No description provided for @statsTopDrawn.
  ///
  /// In ru, this message translates to:
  /// **'Больше всего ничьих с'**
  String get statsTopDrawn;

  /// No description provided for @statsTopLost.
  ///
  /// In ru, this message translates to:
  /// **'Больше всего проиграл'**
  String get statsTopLost;

  /// No description provided for @statsTimePlayed.
  ///
  /// In ru, this message translates to:
  /// **'Время в игре'**
  String get statsTimePlayed;

  /// No description provided for @statsYourScore.
  ///
  /// In ru, this message translates to:
  /// **'Ваш счёт'**
  String get statsYourScore;

  /// No description provided for @profileShowStats.
  ///
  /// In ru, this message translates to:
  /// **'Показывать статистику'**
  String get profileShowStats;

  /// No description provided for @statsDurationZeroMinutes.
  ///
  /// In ru, this message translates to:
  /// **'0 мин'**
  String get statsDurationZeroMinutes;

  /// No description provided for @gameYouWonOpponentForfeit.
  ///
  /// In ru, this message translates to:
  /// **'Соперник сдался. Вы победили!'**
  String get gameYouWonOpponentForfeit;

  /// No description provided for @lobbyLeaveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Покинуть лобби?'**
  String get lobbyLeaveTitle;

  /// No description provided for @lobbyLeaveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Лобби будет удалено после выхода. Приглашённые друзья получат отказ.'**
  String get lobbyLeaveConfirm;

  /// No description provided for @lobbyLeave.
  ///
  /// In ru, this message translates to:
  /// **'Покинуть'**
  String get lobbyLeave;

  /// No description provided for @statsDurationHours.
  ///
  /// In ru, this message translates to:
  /// **'{hours} ч'**
  String statsDurationHours(int hours);

  /// No description provided for @statsDurationHoursMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{hours} ч {minutes} мин'**
  String statsDurationHoursMinutes(int hours, int minutes);

  /// No description provided for @statsDurationMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{minutes} мин'**
  String statsDurationMinutes(int minutes);

  /// No description provided for @gameYouForfeitOpponentWon.
  ///
  /// In ru, this message translates to:
  /// **'Вы сдались. {name} победил'**
  String gameYouForfeitOpponentWon(String name);

  /// No description provided for @supportTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get supportTitle;

  /// No description provided for @supportUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка недоступна'**
  String get supportUnavailable;

  /// No description provided for @supportOpenFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть чат с поддержкой'**
  String get supportOpenFailed;

  /// No description provided for @coinsGrantedTitle.
  ///
  /// In ru, this message translates to:
  /// **'{amount, plural, one{Вам начислена {amount} монета} few{Вам начислено {amount} монеты} many{Вам начислено {amount} монет} other{Вам начислено {amount} монет}}'**
  String coinsGrantedTitle(int amount);

  /// No description provided for @coinsDeductedTitle.
  ///
  /// In ru, this message translates to:
  /// **'{amount, plural, one{Списана {amount} монета} few{Списано {amount} монеты} many{Списано {amount} монет} other{Списано {amount} монет}}'**
  String coinsDeductedTitle(int amount);

  /// No description provided for @coinsCreditCardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вам начислены монеты'**
  String get coinsCreditCardTitle;

  /// No description provided for @coinsClaim.
  ///
  /// In ru, this message translates to:
  /// **'Забрать'**
  String get coinsClaim;

  /// No description provided for @durakActionPass.
  ///
  /// In ru, this message translates to:
  /// **'Пас'**
  String get durakActionPass;

  /// No description provided for @durakRoleTook.
  ///
  /// In ru, this message translates to:
  /// **'Забрал'**
  String get durakRoleTook;

  /// No description provided for @durakRoleBeats.
  ///
  /// In ru, this message translates to:
  /// **'Бьёт'**
  String get durakRoleBeats;

  /// No description provided for @durakRoleThrowIn.
  ///
  /// In ru, this message translates to:
  /// **'Подкид'**
  String get durakRoleThrowIn;

  /// No description provided for @durakRoleTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ход'**
  String get durakRoleTurn;

  /// No description provided for @durakRoleDefends.
  ///
  /// In ru, this message translates to:
  /// **'Отбивается'**
  String get durakRoleDefends;

  /// No description provided for @durakStatusTaking.
  ///
  /// In ru, this message translates to:
  /// **'Беру'**
  String get durakStatusTaking;

  /// No description provided for @durakHintDefenderTurn.
  ///
  /// In ru, this message translates to:
  /// **'Ход защитника'**
  String get durakHintDefenderTurn;

  /// No description provided for @gameYouEliminated.
  ///
  /// In ru, this message translates to:
  /// **'Вы выбыли'**
  String get gameYouEliminated;

  /// No description provided for @gameYouPlaced.
  ///
  /// In ru, this message translates to:
  /// **'Вы заняли {place}-е место'**
  String gameYouPlaced(int place);

  /// No description provided for @gameOverNeutral.
  ///
  /// In ru, this message translates to:
  /// **'Партия окончена'**
  String get gameOverNeutral;

  /// No description provided for @gameTurnOf.
  ///
  /// In ru, this message translates to:
  /// **'Ход {name}'**
  String gameTurnOf(String name);

  /// No description provided for @chatGroupTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Чат группы'**
  String get chatGroupTooltip;

  /// No description provided for @lobbyChatNotReady.
  ///
  /// In ru, this message translates to:
  /// **'Чат лобби ещё не создан'**
  String get lobbyChatNotReady;

  /// No description provided for @chatsGroupChat.
  ///
  /// In ru, this message translates to:
  /// **'Групповой чат'**
  String get chatsGroupChat;

  /// No description provided for @chatsMembersCount.
  ///
  /// In ru, this message translates to:
  /// **'Участники: {count}'**
  String chatsMembersCount(int count);

  /// No description provided for @chatsMembersShort.
  ///
  /// In ru, this message translates to:
  /// **'{count} уч.'**
  String chatsMembersShort(int count);

  /// No description provided for @chatsYouSuffix.
  ///
  /// In ru, this message translates to:
  /// **'(вы)'**
  String get chatsYouSuffix;

  /// No description provided for @chatTitleDurak3.
  ///
  /// In ru, this message translates to:
  /// **'Дурак на троих'**
  String get chatTitleDurak3;

  /// No description provided for @chatTitleDurak4.
  ///
  /// In ru, this message translates to:
  /// **'Дурак на четверых'**
  String get chatTitleDurak4;

  /// No description provided for @rulesTttUltimate.
  ///
  /// In ru, this message translates to:
  /// **'Ультимейт: 9 мини-полей 3×3. Ход в клетку отправляет соперника в соответствующее мини-поле. Выигрывает тот, кто собрал линию на мета-поле.'**
  String get rulesTttUltimate;

  /// No description provided for @rulesTttMulti3.
  ///
  /// In ru, this message translates to:
  /// **'На троих: поле 3×3, трое игроков (X, O, △). Кто собрал линию из своих знаков — побеждает.'**
  String get rulesTttMulti3;

  /// No description provided for @rulesTttMulti4.
  ///
  /// In ru, this message translates to:
  /// **'На четверых: поле 4×4, четверо игроков (X, O, △, □). Кто собрал линию из своих знаков — побеждает.'**
  String get rulesTttMulti4;

  /// No description provided for @adminUsersTab.
  ///
  /// In ru, this message translates to:
  /// **'Пользователи'**
  String get adminUsersTab;

  /// No description provided for @adminSupportTab.
  ///
  /// In ru, this message translates to:
  /// **'Поддержка'**
  String get adminSupportTab;

  /// No description provided for @adminSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по email или нику'**
  String get adminSearchHint;

  /// No description provided for @adminRoleAdmins.
  ///
  /// In ru, this message translates to:
  /// **'Админы'**
  String get adminRoleAdmins;

  /// No description provided for @adminRoleUsers.
  ///
  /// In ru, this message translates to:
  /// **'Пользователи'**
  String get adminRoleUsers;

  /// No description provided for @adminRoleAll.
  ///
  /// In ru, this message translates to:
  /// **'Все роли'**
  String get adminRoleAll;

  /// No description provided for @adminStatusFrozen.
  ///
  /// In ru, this message translates to:
  /// **'Замороженные'**
  String get adminStatusFrozen;

  /// No description provided for @adminStatusActive.
  ///
  /// In ru, this message translates to:
  /// **'Активные'**
  String get adminStatusActive;

  /// No description provided for @adminStatusAny.
  ///
  /// In ru, this message translates to:
  /// **'Любой статус'**
  String get adminStatusAny;

  /// No description provided for @adminOrderDesc.
  ///
  /// In ru, this message translates to:
  /// **'По убыванию'**
  String get adminOrderDesc;

  /// No description provided for @adminOrderAsc.
  ///
  /// In ru, this message translates to:
  /// **'По возрастанию'**
  String get adminOrderAsc;

  /// No description provided for @adminLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка загрузки: {error}'**
  String adminLoadFailed(String error);

  /// No description provided for @adminUsersEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пользователи не найдены'**
  String get adminUsersEmpty;

  /// No description provided for @adminSortLastSeen.
  ///
  /// In ru, this message translates to:
  /// **'По последнему визиту'**
  String get adminSortLastSeen;

  /// No description provided for @adminSortEmail.
  ///
  /// In ru, this message translates to:
  /// **'По email'**
  String get adminSortEmail;

  /// No description provided for @adminSortCreated.
  ///
  /// In ru, this message translates to:
  /// **'По дате рег.'**
  String get adminSortCreated;

  /// No description provided for @adminBronzeBalance.
  ///
  /// In ru, this message translates to:
  /// **'{amount} бр.'**
  String adminBronzeBalance(int amount);

  /// No description provided for @adminRevokeAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Убрать админа'**
  String get adminRevokeAdmin;

  /// No description provided for @adminGrantAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Сделать админом'**
  String get adminGrantAdmin;

  /// No description provided for @adminAdminRevoked.
  ///
  /// In ru, this message translates to:
  /// **'Права админа сняты'**
  String get adminAdminRevoked;

  /// No description provided for @adminAdminGranted.
  ///
  /// In ru, this message translates to:
  /// **'Права админа выданы'**
  String get adminAdminGranted;

  /// No description provided for @adminGrantCoins.
  ///
  /// In ru, this message translates to:
  /// **'Начислить монеты'**
  String get adminGrantCoins;

  /// No description provided for @adminWriteSupport.
  ///
  /// In ru, this message translates to:
  /// **'Написать от поддержки'**
  String get adminWriteSupport;

  /// No description provided for @adminUnfreeze.
  ///
  /// In ru, this message translates to:
  /// **'Разморозить'**
  String get adminUnfreeze;

  /// No description provided for @adminFreeze.
  ///
  /// In ru, this message translates to:
  /// **'Заморозить'**
  String get adminFreeze;

  /// No description provided for @adminUnfrozen.
  ///
  /// In ru, this message translates to:
  /// **'Разморожен'**
  String get adminUnfrozen;

  /// No description provided for @adminFrozenDone.
  ///
  /// In ru, this message translates to:
  /// **'Заморожен'**
  String get adminFrozenDone;

  /// No description provided for @adminResetPassword.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить пароль'**
  String get adminResetPassword;

  /// No description provided for @adminCoinsAmountHint.
  ///
  /// In ru, this message translates to:
  /// **'Количество (отрицательное = списание)'**
  String get adminCoinsAmountHint;

  /// No description provided for @adminReasonOptional.
  ///
  /// In ru, this message translates to:
  /// **'Причина (необязательно)'**
  String get adminReasonOptional;

  /// No description provided for @adminGrantSent.
  ///
  /// In ru, this message translates to:
  /// **'Карточка отправлена в чат поддержки'**
  String get adminGrantSent;

  /// No description provided for @adminCoinsDebited.
  ///
  /// In ru, this message translates to:
  /// **'{amount, plural, one{Списана {amount} бронзовая} few{Списано {amount} бронзовые} many{Списано {amount} бронзовых} other{Списано {amount} бронзовых}}'**
  String adminCoinsDebited(int amount);

  /// No description provided for @adminGrantVerb.
  ///
  /// In ru, this message translates to:
  /// **'Начислить'**
  String get adminGrantVerb;

  /// No description provided for @adminNewPasswordHint.
  ///
  /// In ru, this message translates to:
  /// **'Новый пароль (мин. 6)'**
  String get adminNewPasswordHint;

  /// No description provided for @adminPasswordReset.
  ///
  /// In ru, this message translates to:
  /// **'Пароль сброшен'**
  String get adminPasswordReset;

  /// No description provided for @adminResetVerb.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get adminResetVerb;

  /// No description provided for @adminShortError.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка: {error}'**
  String adminShortError(String error);

  /// No description provided for @adminSupportEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Нет обращений в поддержку'**
  String get adminSupportEmpty;

  /// No description provided for @adminUserFallback.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь'**
  String get adminUserFallback;

  /// No description provided for @apiErrTooManyRequests.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много запросов. Попробуйте позже.'**
  String get apiErrTooManyRequests;

  /// No description provided for @apiErrMoveConflict.
  ///
  /// In ru, this message translates to:
  /// **'Ход конфликтует. Повторите.'**
  String get apiErrMoveConflict;

  /// No description provided for @shopElixirs.
  ///
  /// In ru, this message translates to:
  /// **'Эликсиры'**
  String get shopElixirs;

  /// No description provided for @shopElixirsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Омоложение, старение и ускорение коллекций'**
  String get shopElixirsSubtitle;

  /// No description provided for @shopElixirsHelp.
  ///
  /// In ru, this message translates to:
  /// **'Три полки: омоложение, старение и ускорение. На каждой шесть эликсиров — по одному на набор коллекций. Эликсир действует только на свой набор.\n\nОмоложение делает коллекцию на шаг новее и не новее, чем новое. Старение делает на шаг старше и не старше, чем ветхое. Ускорение только для ветхой: до винтажа остаётся 3 месяца, один раз. Винтаж эликсиром не наступает.\n\nКупленный эликсир лежит в предметах. Его применяют с карточки коллекции или с карточки эликсира. Каждый раз тратится одна штука.'**
  String get shopElixirsHelp;

  /// No description provided for @elixirGroupRejuvenate.
  ///
  /// In ru, this message translates to:
  /// **'Омоложение'**
  String get elixirGroupRejuvenate;

  /// No description provided for @elixirGroupAge.
  ///
  /// In ru, this message translates to:
  /// **'Старение'**
  String get elixirGroupAge;

  /// No description provided for @elixirGroupAccelerate.
  ///
  /// In ru, this message translates to:
  /// **'Ускорение'**
  String get elixirGroupAccelerate;

  /// No description provided for @elixirEffectRejuvenate.
  ///
  /// In ru, this message translates to:
  /// **'омоложения'**
  String get elixirEffectRejuvenate;

  /// No description provided for @elixirEffectAge.
  ///
  /// In ru, this message translates to:
  /// **'старения'**
  String get elixirEffectAge;

  /// No description provided for @elixirEffectAccelerate.
  ///
  /// In ru, this message translates to:
  /// **'ускорения'**
  String get elixirEffectAccelerate;

  /// No description provided for @elixirAdjCelebration.
  ///
  /// In ru, this message translates to:
  /// **'Праздничный'**
  String get elixirAdjCelebration;

  /// No description provided for @elixirAdjNature.
  ///
  /// In ru, this message translates to:
  /// **'Природный'**
  String get elixirAdjNature;

  /// No description provided for @elixirAdjLegends.
  ///
  /// In ru, this message translates to:
  /// **'Легендарный'**
  String get elixirAdjLegends;

  /// No description provided for @elixirAdjCosmic.
  ///
  /// In ru, this message translates to:
  /// **'Космический'**
  String get elixirAdjCosmic;

  /// No description provided for @elixirAdjAdventure.
  ///
  /// In ru, this message translates to:
  /// **'Приключенческий'**
  String get elixirAdjAdventure;

  /// No description provided for @elixirAdjJewels.
  ///
  /// In ru, this message translates to:
  /// **'Драгоценный'**
  String get elixirAdjJewels;

  /// No description provided for @elixirName.
  ///
  /// In ru, this message translates to:
  /// **'{adjective} эликсир {effect}'**
  String elixirName(String adjective, String effect);

  /// No description provided for @elixirHelpRejuvenate.
  ///
  /// In ru, this message translates to:
  /// **'Делает коллекцию на шаг новее. Не новее, чем новое.'**
  String get elixirHelpRejuvenate;

  /// No description provided for @elixirHelpAge.
  ///
  /// In ru, this message translates to:
  /// **'Делает коллекцию на шаг старше. Не старше, чем ветхое.'**
  String get elixirHelpAge;

  /// No description provided for @elixirHelpAccelerate.
  ///
  /// In ru, this message translates to:
  /// **'Только для ветхой. До винтажа остаётся 3 месяца, один раз.'**
  String get elixirHelpAccelerate;

  /// No description provided for @elixirUseRejuvenate.
  ///
  /// In ru, this message translates to:
  /// **'Омолодить'**
  String get elixirUseRejuvenate;

  /// No description provided for @elixirUseAge.
  ///
  /// In ru, this message translates to:
  /// **'Состарить'**
  String get elixirUseAge;

  /// No description provided for @elixirUseAccelerate.
  ///
  /// In ru, this message translates to:
  /// **'Ускорить'**
  String get elixirUseAccelerate;

  /// No description provided for @elixirUse.
  ///
  /// In ru, this message translates to:
  /// **'Использовать'**
  String get elixirUse;

  /// No description provided for @collectionLeftDays.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} день} few{{count} дня} many{{count} дней} other{{count} дней}}'**
  String collectionLeftDays(int count);

  /// No description provided for @collectionLeftHours.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} час} few{{count} часа} many{{count} часов} other{{count} часов}}'**
  String collectionLeftHours(int count);

  /// No description provided for @collectionLeftMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} минута} few{{count} минуты} many{{count} минут} other{{count} минут}}'**
  String collectionLeftMinutes(int count);

  /// No description provided for @elixirSetOnly.
  ///
  /// In ru, this message translates to:
  /// **'Только набор «{set}».'**
  String elixirSetOnly(String set);

  /// No description provided for @elixirPickCollection.
  ///
  /// In ru, this message translates to:
  /// **'Выберите коллекцию'**
  String get elixirPickCollection;

  /// No description provided for @elixirNoTarget.
  ///
  /// In ru, this message translates to:
  /// **'Нет коллекции этого набора, на которую эликсир подействует'**
  String get elixirNoTarget;

  /// No description provided for @elixirApplied.
  ///
  /// In ru, this message translates to:
  /// **'Эликсир применён'**
  String get elixirApplied;

  /// No description provided for @elixirConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Применить эликсир?'**
  String get elixirConfirmTitle;

  /// No description provided for @elixirConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'{elixir}\n{collection}'**
  String elixirConfirmBody(String elixir, String collection);

  /// No description provided for @inventoryNoElixirs.
  ///
  /// In ru, this message translates to:
  /// **'Нет эликсиров — купите в магазине'**
  String get inventoryNoElixirs;

  /// No description provided for @elixirNotApplicable.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас этот эликсир на коллекцию не подействует'**
  String get elixirNotApplicable;

  /// No description provided for @elixirWrongSet.
  ///
  /// In ru, this message translates to:
  /// **'Эликсир от другого набора'**
  String get elixirWrongSet;

  /// No description provided for @elixirNotOwned.
  ///
  /// In ru, this message translates to:
  /// **'Эликсира нет'**
  String get elixirNotOwned;

  /// No description provided for @collectionUntil.
  ///
  /// In ru, this message translates to:
  /// **'До {state} {left}'**
  String collectionUntil(String state, String left);

  /// No description provided for @collectionLeftSoon.
  ///
  /// In ru, this message translates to:
  /// **'меньше минуты'**
  String get collectionLeftSoon;

  /// No description provided for @collectionCondGenNew.
  ///
  /// In ru, this message translates to:
  /// **'нового'**
  String get collectionCondGenNew;

  /// No description provided for @collectionCondGenWorn.
  ///
  /// In ru, this message translates to:
  /// **'потрепанного'**
  String get collectionCondGenWorn;

  /// No description provided for @collectionCondGenTired.
  ///
  /// In ru, this message translates to:
  /// **'уставшего'**
  String get collectionCondGenTired;

  /// No description provided for @collectionCondGenShabby.
  ///
  /// In ru, this message translates to:
  /// **'ветхого'**
  String get collectionCondGenShabby;

  /// No description provided for @collectionCondGenVintage.
  ///
  /// In ru, this message translates to:
  /// **'винтажа'**
  String get collectionCondGenVintage;

  /// No description provided for @statsRecentTitle.
  ///
  /// In ru, this message translates to:
  /// **'Последние партии'**
  String get statsRecentTitle;

  /// No description provided for @statsOutcomeWin.
  ///
  /// In ru, this message translates to:
  /// **'Победа'**
  String get statsOutcomeWin;

  /// No description provided for @statsOutcomeLoss.
  ///
  /// In ru, this message translates to:
  /// **'Поражение'**
  String get statsOutcomeLoss;

  /// No description provided for @statsOutcomeDraw.
  ///
  /// In ru, this message translates to:
  /// **'Ничья'**
  String get statsOutcomeDraw;

  /// No description provided for @statsAllModes.
  ///
  /// In ru, this message translates to:
  /// **'Все режимы'**
  String get statsAllModes;

  /// No description provided for @statsDurakChip.
  ///
  /// In ru, this message translates to:
  /// **'{players} · {deck}'**
  String statsDurakChip(int players, String deck);

  /// No description provided for @statsSelectGame.
  ///
  /// In ru, this message translates to:
  /// **'Игра'**
  String get statsSelectGame;

  /// No description provided for @statsSelectMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим'**
  String get statsSelectMode;

  /// No description provided for @statsRecentEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет партий'**
  String get statsRecentEmpty;

  /// No description provided for @rulesPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: {players}.'**
  String rulesPlayers(int players);

  /// No description provided for @rulesMode.
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}.'**
  String rulesMode(String mode);

  /// No description provided for @gamesModeClassic.
  ///
  /// In ru, this message translates to:
  /// **'Классика'**
  String get gamesModeClassic;

  /// No description provided for @rulesDeck.
  ///
  /// In ru, this message translates to:
  /// **'Колода: {deck}.'**
  String rulesDeck(String deck);

  /// No description provided for @gamesPokerModeHoldem.
  ///
  /// In ru, this message translates to:
  /// **'Техасский холдем'**
  String get gamesPokerModeHoldem;

  /// No description provided for @rulesStakeNone.
  ///
  /// In ru, this message translates to:
  /// **'Без ставки.'**
  String get rulesStakeNone;

  /// No description provided for @rulesDominoSeaPair.
  ///
  /// In ru, this message translates to:
  /// **'Два дубля за ход: если у вас есть дубли обоих концов цепочки, их можно положить сразу — по одному на каждый конец.'**
  String get rulesDominoSeaPair;

  /// No description provided for @rulesDominoSeaLone.
  ///
  /// In ru, this message translates to:
  /// **'Осталась на руках одна кость 0-0 — пишут 25, одна 6-6 — 50. Остались только 0-0 и 6-6 вместе — пишут 12.'**
  String get rulesDominoSeaLone;

  /// No description provided for @rulesDominoSeaFast.
  ///
  /// In ru, this message translates to:
  /// **'Быстрый кон: если кон начат с 6-6, проигравшему пишут ровно 50, если с 0-0 — 75. Зайти с 6-6 или 0-0 можно, только когда у всех соперников уже есть запись. Рыба в быстром коне не считается.'**
  String get rulesDominoSeaFast;

  /// No description provided for @dominoPlayPair.
  ///
  /// In ru, this message translates to:
  /// **'Два дубля'**
  String get dominoPlayPair;

  /// No description provided for @btEnableTitle.
  ///
  /// In ru, this message translates to:
  /// **'Bluetooth рядом'**
  String get btEnableTitle;

  /// No description provided for @btIntroText.
  ///
  /// In ru, this message translates to:
  /// **'Играйте и переписывайтесь с теми, кто рядом, без интернета. Телефоны находят друг друга сами.'**
  String get btIntroText;

  /// No description provided for @btEnable.
  ///
  /// In ru, this message translates to:
  /// **'Включить Bluetooth'**
  String get btEnable;

  /// No description provided for @btDisable.
  ///
  /// In ru, this message translates to:
  /// **'Выключить Bluetooth'**
  String get btDisable;

  /// No description provided for @btStarting.
  ///
  /// In ru, this message translates to:
  /// **'Включаем Bluetooth…'**
  String get btStarting;

  /// No description provided for @btBlockedPermission.
  ///
  /// In ru, this message translates to:
  /// **'Нужен доступ к Bluetooth. Разрешите приложению находить устройства поблизости, а на Android — ещё и геопозицию: без неё система не даёт искать соседей.'**
  String get btBlockedPermission;

  /// No description provided for @btBlockedOff.
  ///
  /// In ru, this message translates to:
  /// **'Bluetooth выключен. Включите его на телефоне.'**
  String get btBlockedOff;

  /// No description provided for @btBlockedUnsupported.
  ///
  /// In ru, this message translates to:
  /// **'На этом устройстве Bluetooth недоступен.'**
  String get btBlockedUnsupported;

  /// No description provided for @btOpenSettings.
  ///
  /// In ru, this message translates to:
  /// **'Открыть настройки'**
  String get btOpenSettings;

  /// No description provided for @btSearching.
  ///
  /// In ru, this message translates to:
  /// **'Ищем людей рядом…'**
  String get btSearching;

  /// No description provided for @btSearchingHint.
  ///
  /// In ru, this message translates to:
  /// **'Попросите друга открыть приложение, включить офлайн режим и Bluetooth.'**
  String get btSearchingHint;

  /// No description provided for @btNearby.
  ///
  /// In ru, this message translates to:
  /// **'Рядом'**
  String get btNearby;

  /// No description provided for @btAway.
  ///
  /// In ru, this message translates to:
  /// **'Не рядом'**
  String get btAway;

  /// No description provided for @btRoomEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения идут напрямую с телефона на телефон и хранятся только на них.'**
  String get btRoomEmpty;

  /// No description provided for @btRoomAway.
  ///
  /// In ru, this message translates to:
  /// **'Собеседник не рядом. Сообщение уйдёт, когда он появится.'**
  String get btRoomAway;

  /// No description provided for @btOnLink.
  ///
  /// In ru, this message translates to:
  /// **'На связи'**
  String get btOnLink;

  /// No description provided for @btRadioOffRoom.
  ///
  /// In ru, this message translates to:
  /// **'Bluetooth не включён. Включите его на устройстве.'**
  String get btRadioOffRoom;

  /// No description provided for @btRoomQueued.
  ///
  /// In ru, this message translates to:
  /// **'Собеседник рядом. Сообщение уйдёт, когда откроется канал.'**
  String get btRoomQueued;

  /// No description provided for @btFriendWhenOnline.
  ///
  /// In ru, this message translates to:
  /// **'Заявка уйдёт, когда вы подключитесь к интернету.'**
  String get btFriendWhenOnline;

  /// No description provided for @btDeleteChat.
  ///
  /// In ru, this message translates to:
  /// **'Удалить переписку'**
  String get btDeleteChat;

  /// No description provided for @btPlay.
  ///
  /// In ru, this message translates to:
  /// **'По Bluetooth'**
  String get btPlay;

  /// No description provided for @btPlayBot.
  ///
  /// In ru, this message translates to:
  /// **'С ботом'**
  String get btPlayBot;

  /// No description provided for @btLobbyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Игра по Bluetooth'**
  String get btLobbyTitle;

  /// No description provided for @btLobbySearching.
  ///
  /// In ru, this message translates to:
  /// **'Ищем соперника рядом…'**
  String get btLobbySearching;

  /// No description provided for @btLobbyHint.
  ///
  /// In ru, this message translates to:
  /// **'Соперник должен открыть эту же игру и нажать «По Bluetooth».'**
  String get btLobbyHint;

  /// No description provided for @btLobbyPlayers.
  ///
  /// In ru, this message translates to:
  /// **'Игроки: {count} из {max}'**
  String btLobbyPlayers(int count, int max);

  /// No description provided for @btLobbyStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать игру'**
  String get btLobbyStart;

  /// No description provided for @btLobbyWaitHost.
  ///
  /// In ru, this message translates to:
  /// **'Игру начнёт {name}'**
  String btLobbyWaitHost(String name);

  /// No description provided for @btLobbyOtherGame.
  ///
  /// In ru, this message translates to:
  /// **'{name} ищет соперника в другой игре'**
  String btLobbyOtherGame(String name);

  /// No description provided for @btLobbyFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось начать игру. Попробуйте ещё раз.'**
  String get btLobbyFailed;

  /// No description provided for @btYou.
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get btYou;

  /// No description provided for @btPlayerLeft.
  ///
  /// In ru, this message translates to:
  /// **'{name} вышел из игры'**
  String btPlayerLeft(String name);

  /// No description provided for @btPlayerWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Связь с {name} пропала. Ждём…'**
  String btPlayerWaiting(String name);

  /// No description provided for @btPlayerBack.
  ///
  /// In ru, this message translates to:
  /// **'{name} снова на связи'**
  String btPlayerBack(String name);

  /// No description provided for @btHostLeft.
  ///
  /// In ru, this message translates to:
  /// **'Игра закрыта: {name} вышел'**
  String btHostLeft(String name);

  /// No description provided for @btOfflineHint.
  ///
  /// In ru, this message translates to:
  /// **'Рядом с друзьями можно играть и переписываться по Bluetooth.'**
  String get btOfflineHint;

  /// No description provided for @gameNewGame.
  ///
  /// In ru, this message translates to:
  /// **'Новая игра'**
  String get gameNewGame;

  /// No description provided for @onlineOfferTitle.
  ///
  /// In ru, this message translates to:
  /// **'Офлайн режим'**
  String get onlineOfferTitle;

  /// No description provided for @onlineOfferBody.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас включён офлайн: без интернета доступны только Bluetooth и игры с ботами.'**
  String get onlineOfferBody;

  /// No description provided for @onlineOfferGoOnline.
  ///
  /// In ru, this message translates to:
  /// **'Перейти в онлайн'**
  String get onlineOfferGoOnline;

  /// No description provided for @onlineOfferStayOffline.
  ///
  /// In ru, this message translates to:
  /// **'Остаться в офлайне'**
  String get onlineOfferStayOffline;

  /// No description provided for @onlineStayOfflineNoInternet.
  ///
  /// In ru, this message translates to:
  /// **'Интернета всё ещё нет. Вы остаётесь в офлайне.'**
  String get onlineStayOfflineNoInternet;

  /// No description provided for @onlineStayOfflineServer.
  ///
  /// In ru, this message translates to:
  /// **'Сервер всё ещё недоступен. Вы остаётесь в офлайне.'**
  String get onlineStayOfflineServer;

  /// No description provided for @btLobbySectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Лобби по Bluetooth'**
  String get btLobbySectionTitle;

  /// No description provided for @btLobbyJoin.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get btLobbyJoin;

  /// No description provided for @btLobbyCreatedBy.
  ///
  /// In ru, this message translates to:
  /// **'Создал {name}'**
  String btLobbyCreatedBy(String name);

  /// No description provided for @btLobbySettingsDiffer.
  ///
  /// In ru, this message translates to:
  /// **'У {name} другие настройки'**
  String btLobbySettingsDiffer(String name);

  /// No description provided for @btLobbySettingsDifferHint.
  ///
  /// In ru, this message translates to:
  /// **'Партия начнётся только с настройками того лобби, в которое вы войдёте.'**
  String get btLobbySettingsDifferHint;

  /// No description provided for @btLobbyInviteNearby.
  ///
  /// In ru, this message translates to:
  /// **'Пригласить рядом'**
  String get btLobbyInviteNearby;

  /// No description provided for @btLobbyInvite.
  ///
  /// In ru, this message translates to:
  /// **'Пригласить {name}'**
  String btLobbyInvite(String name);

  /// No description provided for @btLobbyInviteShort.
  ///
  /// In ru, this message translates to:
  /// **'Пригласить'**
  String get btLobbyInviteShort;

  /// No description provided for @btLobbyInviteReceived.
  ///
  /// In ru, this message translates to:
  /// **'{name} приглашает в игру'**
  String btLobbyInviteReceived(String name);

  /// No description provided for @btNearbyPlayerNotifyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Рядом игрок'**
  String get btNearbyPlayerNotifyTitle;

  /// No description provided for @btNearbyPlayerNotifyBody.
  ///
  /// In ru, this message translates to:
  /// **'{name} рядом по Bluetooth'**
  String btNearbyPlayerNotifyBody(String name);

  /// No description provided for @btLobbyNotifyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Лобби по Bluetooth'**
  String get btLobbyNotifyTitle;

  /// No description provided for @btLobbyNotifyBody.
  ///
  /// In ru, this message translates to:
  /// **'{name} открыл {game}'**
  String btLobbyNotifyBody(String name, String game);

  /// No description provided for @btInviteNotifyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Приглашение в игру'**
  String get btInviteNotifyTitle;

  /// No description provided for @btInviteNotifyBody.
  ///
  /// In ru, this message translates to:
  /// **'{name} приглашает в игру по Bluetooth'**
  String btInviteNotifyBody(String name);

  /// No description provided for @onlineGoOnlineNoServer.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с сервером.'**
  String get onlineGoOnlineNoServer;

  /// No description provided for @petTitle.
  ///
  /// In ru, this message translates to:
  /// **'Питомец'**
  String get petTitle;

  /// No description provided for @petClassBase.
  ///
  /// In ru, this message translates to:
  /// **'Базовый'**
  String get petClassBase;

  /// No description provided for @petClassSmart.
  ///
  /// In ru, this message translates to:
  /// **'Умный'**
  String get petClassSmart;

  /// No description provided for @petClassCheerful.
  ///
  /// In ru, this message translates to:
  /// **'Весёлый'**
  String get petClassCheerful;

  /// No description provided for @petClassCunning.
  ///
  /// In ru, this message translates to:
  /// **'Хитрый'**
  String get petClassCunning;

  /// No description provided for @petClassBold.
  ///
  /// In ru, this message translates to:
  /// **'Смелый'**
  String get petClassBold;

  /// No description provided for @petStageChick.
  ///
  /// In ru, this message translates to:
  /// **'Птенец'**
  String get petStageChick;

  /// No description provided for @petStageAdult.
  ///
  /// In ru, this message translates to:
  /// **'Взрослый'**
  String get petStageAdult;

  /// No description provided for @petStageWise.
  ///
  /// In ru, this message translates to:
  /// **'Мудрый'**
  String get petStageWise;

  /// No description provided for @petHealthValue.
  ///
  /// In ru, this message translates to:
  /// **'Здоровье: {health}'**
  String petHealthValue(int health);

  /// No description provided for @petMoodHealthy.
  ///
  /// In ru, this message translates to:
  /// **'Питомец бодрый и сытый'**
  String get petMoodHealthy;

  /// No description provided for @petMoodTired.
  ///
  /// In ru, this message translates to:
  /// **'Питомец устал'**
  String get petMoodTired;

  /// No description provided for @petMoodWeak.
  ///
  /// In ru, this message translates to:
  /// **'Питомец ослаб без ухода'**
  String get petMoodWeak;

  /// No description provided for @petBonusTitle.
  ///
  /// In ru, this message translates to:
  /// **'Бонус к награде'**
  String get petBonusTitle;

  /// No description provided for @petBonusValue.
  ///
  /// In ru, this message translates to:
  /// **'+{percent}%'**
  String petBonusValue(int percent);

  /// No description provided for @petProgressGames.
  ///
  /// In ru, this message translates to:
  /// **'Партии: {progress} из 100 ({games})'**
  String petProgressGames(int progress, int games);

  /// No description provided for @petProgressGold.
  ///
  /// In ru, this message translates to:
  /// **'Золото: {progress} из 100 ({gold})'**
  String petProgressGold(int progress, int gold);

  /// No description provided for @petClassHint.
  ///
  /// In ru, this message translates to:
  /// **'Класс меняется от любимых игр: шахматы и шашки — умный, крестики-нолики и UNO — весёлый, дурак и покер — хитрый, морской бой, нарды и домино — смелый.'**
  String get petClassHint;

  /// No description provided for @petFeedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Кормление'**
  String get petFeedTitle;

  /// No description provided for @petFeedBronze.
  ///
  /// In ru, this message translates to:
  /// **'Бронза'**
  String get petFeedBronze;

  /// No description provided for @petFeedSilver.
  ///
  /// In ru, this message translates to:
  /// **'Серебро'**
  String get petFeedSilver;

  /// No description provided for @petFeedGold.
  ///
  /// In ru, this message translates to:
  /// **'Золото'**
  String get petFeedGold;

  /// No description provided for @petFeedAction.
  ///
  /// In ru, this message translates to:
  /// **'Покормить'**
  String get petFeedAction;

  /// No description provided for @petFeedConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Покормить питомца?'**
  String get petFeedConfirmTitle;

  /// No description provided for @petFeedConfirmBronze.
  ///
  /// In ru, this message translates to:
  /// **'Списать 1 бронзу и немного поднять здоровье?'**
  String get petFeedConfirmBronze;

  /// No description provided for @petFeedConfirmSilver.
  ///
  /// In ru, this message translates to:
  /// **'Списать 1 серебро и восстановить здоровье?'**
  String get petFeedConfirmSilver;

  /// No description provided for @petFeedConfirmGold.
  ///
  /// In ru, this message translates to:
  /// **'Списать 1 золото: пауза голода и вклад в рост бонуса?'**
  String get petFeedConfirmGold;

  /// No description provided for @petFeedSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Питомец покормлен'**
  String get petFeedSuccess;

  /// No description provided for @petFeedOffline.
  ///
  /// In ru, this message translates to:
  /// **'Без сети кормить питомца нельзя'**
  String get petFeedOffline;

  /// No description provided for @petPeerHint.
  ///
  /// In ru, this message translates to:
  /// **'Класс, стадия и облик питомца этого игрока'**
  String get petPeerHint;

  /// No description provided for @petFindBronze.
  ///
  /// In ru, this message translates to:
  /// **'Питомец нашёл {amount}'**
  String petFindBronze(String amount);

  /// No description provided for @petFindSilver.
  ///
  /// In ru, this message translates to:
  /// **'Питомец нашёл {amount}'**
  String petFindSilver(String amount);

  /// No description provided for @petFindGold.
  ///
  /// In ru, this message translates to:
  /// **'Питомец нашёл {amount}'**
  String petFindGold(String amount);

  /// No description provided for @petWinBonusLine.
  ///
  /// In ru, this message translates to:
  /// **'Питомец: +{amount}'**
  String petWinBonusLine(String amount);

  /// No description provided for @settingsSeasonalEffectsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сезонные эффекты фона'**
  String get settingsSeasonalEffectsTitle;

  /// No description provided for @settingsSeasonalEffectsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Снег, лепестки, блики и листья за интерфейсом'**
  String get settingsSeasonalEffectsSubtitle;

  /// No description provided for @settingsSimplifiedGraphicsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Упрощённая графика'**
  String get settingsSimplifiedGraphicsTitle;

  /// No description provided for @settingsSimplifiedGraphicsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Включите, чтобы убрать снег, частицы, лупу и тяжёлые эффекты. Выключите — сезонный фон снова появится. На слабых устройствах включается сама'**
  String get settingsSimplifiedGraphicsSubtitle;

  /// No description provided for @homeSeasonTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сезон'**
  String get homeSeasonTitle;

  /// No description provided for @homeSeasonSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Победы месяца и сезонная награда'**
  String get homeSeasonSubtitle;

  /// No description provided for @homeSeasonRewards.
  ///
  /// In ru, this message translates to:
  /// **'Есть сезонные награды к получению'**
  String get homeSeasonRewards;

  /// No description provided for @seasonScreenTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сезон'**
  String get seasonScreenTitle;

  /// No description provided for @seasonWinter.
  ///
  /// In ru, this message translates to:
  /// **'Зима'**
  String get seasonWinter;

  /// No description provided for @seasonSpring.
  ///
  /// In ru, this message translates to:
  /// **'Весна'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In ru, this message translates to:
  /// **'Лето'**
  String get seasonSummer;

  /// No description provided for @seasonAutumn.
  ///
  /// In ru, this message translates to:
  /// **'Осень'**
  String get seasonAutumn;

  /// No description provided for @seasonMonthJanuary.
  ///
  /// In ru, this message translates to:
  /// **'Январь'**
  String get seasonMonthJanuary;

  /// No description provided for @seasonMonthFebruary.
  ///
  /// In ru, this message translates to:
  /// **'Февраль'**
  String get seasonMonthFebruary;

  /// No description provided for @seasonMonthMarch.
  ///
  /// In ru, this message translates to:
  /// **'Март'**
  String get seasonMonthMarch;

  /// No description provided for @seasonMonthApril.
  ///
  /// In ru, this message translates to:
  /// **'Апрель'**
  String get seasonMonthApril;

  /// No description provided for @seasonMonthMay.
  ///
  /// In ru, this message translates to:
  /// **'Май'**
  String get seasonMonthMay;

  /// No description provided for @seasonMonthJune.
  ///
  /// In ru, this message translates to:
  /// **'Июнь'**
  String get seasonMonthJune;

  /// No description provided for @seasonMonthJuly.
  ///
  /// In ru, this message translates to:
  /// **'Июль'**
  String get seasonMonthJuly;

  /// No description provided for @seasonMonthAugust.
  ///
  /// In ru, this message translates to:
  /// **'Август'**
  String get seasonMonthAugust;

  /// No description provided for @seasonMonthSeptember.
  ///
  /// In ru, this message translates to:
  /// **'Сентябрь'**
  String get seasonMonthSeptember;

  /// No description provided for @seasonMonthOctober.
  ///
  /// In ru, this message translates to:
  /// **'Октябрь'**
  String get seasonMonthOctober;

  /// No description provided for @seasonMonthNovember.
  ///
  /// In ru, this message translates to:
  /// **'Ноябрь'**
  String get seasonMonthNovember;

  /// No description provided for @seasonMonthDecember.
  ///
  /// In ru, this message translates to:
  /// **'Декабрь'**
  String get seasonMonthDecember;

  /// No description provided for @seasonStageLabel.
  ///
  /// In ru, this message translates to:
  /// **'{season} · этап {stage} из 3 · {month}'**
  String seasonStageLabel(String season, int stage, String month);

  /// No description provided for @seasonDates.
  ///
  /// In ru, this message translates to:
  /// **'{start} — {end}'**
  String seasonDates(String start, String end);

  /// No description provided for @seasonCountdown.
  ///
  /// In ru, this message translates to:
  /// **'До конца этапа: {days} д {hours} ч'**
  String seasonCountdown(int days, int hours);

  /// No description provided for @seasonWinsProgress.
  ///
  /// In ru, this message translates to:
  /// **'{wins} из {target} побед'**
  String seasonWinsProgress(int wins, int target);

  /// No description provided for @seasonMilestoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'{wins} побед'**
  String seasonMilestoneTitle(int wins);

  /// No description provided for @seasonClaimMilestone.
  ///
  /// In ru, this message translates to:
  /// **'Забрать'**
  String get seasonClaimMilestone;

  /// No description provided for @seasonClaimed.
  ///
  /// In ru, this message translates to:
  /// **'Получено'**
  String get seasonClaimed;

  /// No description provided for @seasonClaimForWins.
  ///
  /// In ru, this message translates to:
  /// **'Забрать за победы'**
  String get seasonClaimForWins;

  /// No description provided for @seasonBuyGold.
  ///
  /// In ru, this message translates to:
  /// **'Купить за золото'**
  String get seasonBuyGold;

  /// No description provided for @seasonTopUpGold.
  ///
  /// In ru, this message translates to:
  /// **'Докупить золотом'**
  String get seasonTopUpGold;

  /// No description provided for @seasonBuyPast.
  ///
  /// In ru, this message translates to:
  /// **'Купить по повышенной цене'**
  String get seasonBuyPast;

  /// No description provided for @seasonOwned.
  ///
  /// In ru, this message translates to:
  /// **'Уже в коллекции'**
  String get seasonOwned;

  /// No description provided for @seasonNeedOnline.
  ///
  /// In ru, this message translates to:
  /// **'Получить или купить сезонную награду можно только при связи с сервером'**
  String get seasonNeedOnline;

  /// No description provided for @seasonBuyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сезонная награда'**
  String get seasonBuyTitle;

  /// No description provided for @seasonBuyConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Списать {price}?'**
  String seasonBuyConfirm(String price);

  /// No description provided for @seasonMainReward.
  ///
  /// In ru, this message translates to:
  /// **'Сезонная награда месяца'**
  String get seasonMainReward;

  /// No description provided for @seasonUnclaimedPast.
  ///
  /// In ru, this message translates to:
  /// **'Незабранные награды прошлых месяцев'**
  String get seasonUnclaimedPast;

  /// No description provided for @seasonRewardLocked.
  ///
  /// In ru, this message translates to:
  /// **'Эта сезонная награда пока недоступна'**
  String get seasonRewardLocked;

  /// No description provided for @collectionSetSeasonal.
  ///
  /// In ru, this message translates to:
  /// **'Сезонные награды'**
  String get collectionSetSeasonal;

  /// No description provided for @collectionCardMetaSeasonal.
  ///
  /// In ru, this message translates to:
  /// **'Сезонная награда · витрина · +{amount}'**
  String collectionCardMetaSeasonal(String amount);

  /// No description provided for @profileSeasonalBadge.
  ///
  /// In ru, this message translates to:
  /// **'Сезонные награды · {owned} из {total}'**
  String profileSeasonalBadge(int owned, int total);

  /// No description provided for @seasonLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить сезон'**
  String get seasonLoadFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'be', 'cs', 'da', 'de', 'el', 'en', 'es', 'fi', 'fr', 'he', 'hi', 'id', 'it', 'ja', 'kk', 'ko', 'nb', 'nl', 'pl', 'pt', 'ru', 'sv', 'th', 'tr', 'uk', 'uz', 'vi', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'be': return AppLocalizationsBe();
    case 'cs': return AppLocalizationsCs();
    case 'da': return AppLocalizationsDa();
    case 'de': return AppLocalizationsDe();
    case 'el': return AppLocalizationsEl();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fi': return AppLocalizationsFi();
    case 'fr': return AppLocalizationsFr();
    case 'he': return AppLocalizationsHe();
    case 'hi': return AppLocalizationsHi();
    case 'id': return AppLocalizationsId();
    case 'it': return AppLocalizationsIt();
    case 'ja': return AppLocalizationsJa();
    case 'kk': return AppLocalizationsKk();
    case 'ko': return AppLocalizationsKo();
    case 'nb': return AppLocalizationsNb();
    case 'nl': return AppLocalizationsNl();
    case 'pl': return AppLocalizationsPl();
    case 'pt': return AppLocalizationsPt();
    case 'ru': return AppLocalizationsRu();
    case 'sv': return AppLocalizationsSv();
    case 'th': return AppLocalizationsTh();
    case 'tr': return AppLocalizationsTr();
    case 'uk': return AppLocalizationsUk();
    case 'uz': return AppLocalizationsUz();
    case 'vi': return AppLocalizationsVi();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
