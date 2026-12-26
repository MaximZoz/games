import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'Główna';

  @override
  String get navProfile => 'Profil';

  @override
  String get navFriends => 'Znajomi';

  @override
  String get navChats => 'Czaty';

  @override
  String get navGames => 'Gry';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLanguageSystem => 'Jak w systemie';

  @override
  String get settingsThemeTitle => 'Motyw';

  @override
  String get settingsThemeLight => 'Jasny';

  @override
  String get settingsThemeDusk => 'Zmierzch';

  @override
  String get settingsThemeNight => 'Noc';

  @override
  String get settingsThemeLightHint => 'Jasne tło, czarny tekst';

  @override
  String get settingsThemeDuskHint => 'Ciepłe ciemne tło';

  @override
  String get settingsThemeNightHint => 'Chłodne ciemne tło';

  @override
  String get settingsThemeNeon => 'Neon';

  @override
  String get settingsThemeNeonHint => 'Cyberpunk: cyjan i magenta';

  @override
  String get settingsThemeLocked => 'Zablokowane — najpierw kup motyw';

  @override
  String get settingsThemeNeedPurchase => 'Najpierw kup motyw Neon';

  @override
  String get settingsThemeBuyOffline => 'Motyw można kupić tylko online';

  @override
  String get settingsSoundTitle => 'Dźwięk';

  @override
  String get settingsSoundSubtitle => 'Gry i powiadomienia';

  @override
  String get settingsSoundGames => 'Gry';

  @override
  String get settingsSoundNotifications => 'Powiadomienia';

  @override
  String get settingsSoundTurn => 'Tura';

  @override
  String get settingsHapticsTitle => 'Wibracje';

  @override
  String get settingsHapticsSubtitle => 'Dotknięcia, wygrana, rozdanie i powiadomienia';

  @override
  String get settingsGamepadTitle => 'Kontroler';

  @override
  String get settingsGamepadSubtitle => 'Gamepad do menu i partii';

  @override
  String settingsGamepadConnected(String name) {
    return 'Połączono: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'Nie znaleziono gamepada. Podłącz kontroler i naciśnij dowolny przycisk.';

  @override
  String get settingsGamepadGenericName => 'Kontroler';

  @override
  String get settingsGamepadHelpNavigate => 'Nawigacja';

  @override
  String get settingsGamepadHelpConfirm => 'Wybierz';

  @override
  String get settingsGamepadHelpBack => 'Wstecz';

  @override
  String get settingsGamepadHelpTabs => 'Karty';

  @override
  String get settingsGamepadHelpPlay => 'Kursor na planszy i w ręce: warcaby, kółko i krzyżyk, statki, durak, uno, poker i tryktrak';

  @override
  String get settingsGamepadHelpCards => 'Karty';

  @override
  String get settingsGamepadHelpKeyboard => 'Klawiatura';

  @override
  String get settingsGamepadHelpBalance => 'Saldo';

  @override
  String get settingsGamepadHelpLogout => 'Wyloguj';

  @override
  String get settingsGamepadHelpPage => 'Strona';

  @override
  String get settingsGamepadLayoutXbox => 'Układ Xbox';

  @override
  String get settingsGamepadLayoutPlayStation => 'Układ PlayStation';

  @override
  String get settingsGamepadLayoutNintendo => 'Układ Nintendo';

  @override
  String get gamepadKeyboardTitle => 'Klawiatura';

  @override
  String get gamepadKeyboardSpace => 'Spacja';

  @override
  String get gamepadLegendConfirm => 'Wybierz';

  @override
  String get gamepadLegendBack => 'Wstecz';

  @override
  String get gamepadLegendTabs => 'Karty';

  @override
  String get gamepadLegendCycle => 'Zmień';

  @override
  String gamepadConnectedSnack(String name) {
    return 'Kontroler połączony: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'Tryb sieci';

  @override
  String get settingsOfflineModeSubtitle => 'Offline: graj od razu z botem, bez stawek i nagród, bez czatów i znajomych. Zakupy są zapisywane i stosowane w trybie online. Online — gdy jest internet lub według ustawienia użytkownika.';

  @override
  String get settingsModeOnline => 'Online';

  @override
  String get settingsModeOffline => 'Offline';

  @override
  String get gamesAlternateStartsHint => 'Na przemian kto zaczyna partię';

  @override
  String get rulesAlternateStarts => 'Kto zaczyna zmienia się z partii na partię.';

  @override
  String get offlineBadgeTooltip => 'Tryb offline';

  @override
  String get offlineBadgeNoLink => 'Brak połączenia';

  @override
  String get offlineBadgeCanGoOnline => 'Jest połączenie — można przejść online';

  @override
  String get offlineModePopupTitle => 'Tryb offline';

  @override
  String get offlineModePopupBody => 'Tryb offline jest włączony. Graj z botem bez stawek i nagród. Czaty, znajomi i lobby są ukryte. Zakupy zostaną zastosowane w trybie online.';

  @override
  String get offlineModePopupSettings => 'Ustawienia';

  @override
  String get offlineModeOfferBody => 'Brak internetu albo połączenie jest bardzo wolne. Możesz włączyć tryb offline i zagrać z botem.';

  @override
  String get offlineModeOfferAction => 'Włącz offline';

  @override
  String get serverUnreachableTitle => 'Brak połączenia z serwerem';

  @override
  String get serverUnreachableBody => 'Nie można połączyć się z serwerem. Sprawdź internet i spróbuj ponownie albo przejdź do trybu offline.';

  @override
  String get serverUnreachableGoOffline => 'Przejdź do offline';

  @override
  String get serverUnreachableStillDown => 'Nadal brak połączenia.';

  @override
  String get serverReachableAgain => 'Połączenie z serwerem przywrócone.';

  @override
  String get offlineOnlineOnlyHint => 'Dostępne w trybie online';

  @override
  String get gamesPlay => 'Graj';

  @override
  String get offlineGameTitle => 'Gra z botem';

  @override
  String get offlineGameHint => 'Bez stawek i nagród · tylko offline';

  @override
  String get offlineBotWon => 'Bot wygrał';

  @override
  String get offlineBotThinking => 'Bot myśli…';

  @override
  String get offlinePlayAgain => 'Nowa gra';

  @override
  String offlineBotName(int n) {
    return 'Bot $n';
  }

  @override
  String get durakActionTake => 'Weź';

  @override
  String get durakActionAll => 'Wszystkie';

  @override
  String get durakActionDone => 'Gotowe';

  @override
  String get durakActionBito => 'Bito';

  @override
  String get durakHintDefend => 'Broń się';

  @override
  String get durakHintDefendOrTransfer => 'Broń się lub przerzuć';

  @override
  String get durakHintOpponentDefends => 'Przeciwnik broni się';

  @override
  String get durakHintThrowInFirst => 'Dokładaj karty (maks. 5 w pierwszym zbiciu)';

  @override
  String get durakHintThrowIn => 'Dokładaj karty lub czekaj na obronę';

  @override
  String get durakHintOpponentThrows => 'Przeciwnik dorzuca';

  @override
  String get durakHintTakeFollow => 'Dorzuć po wzięciu lub dotknij «Gotowe»';

  @override
  String get durakHintOpponentTakeFollow => 'Przeciwnik może dorzucić po wzięciu';

  @override
  String get durakHintBito => 'Dorzuć kartę lub powiedz «Bito»';

  @override
  String get durakHintOpponentBito => 'Przeciwnik dorzuca lub mówi «Bito»';

  @override
  String get durakHintYourAttack => 'Twoja tura — atakuj';

  @override
  String get durakHintOpponentAttack => 'Przeciwnik atakuje';

  @override
  String get durakHintYouLost => 'Przegrałeś — jesteś durniem';

  @override
  String get durakHintDrawAllOut => 'Remis — wszyscy wyszli';

  @override
  String get durakHintYouFinished => 'Wyszedłeś — czekamy na koniec';

  @override
  String get durakFirstLeadYou => 'Ty wychodzisz';

  @override
  String get durakFirstLeadOpponent => 'Przeciwnik wychodzi';

  @override
  String get durakFirstLeadBot => 'Bot wychodzi';

  @override
  String durakFirstLeadOf(String name) {
    return 'Wychodzi $name';
  }

  @override
  String get durakFirstLeadReason => 'Najniższy atut';

  @override
  String get shopPurchaseQueued => 'Zakup zapisany — zostanie zastosowany w trybie online';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — zakup zastosowany';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — zakup nie zastosowany: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'Wiadomości tylko od znajomych';

  @override
  String get settingsFriendsOnlySubtitle => 'Osoby spoza znajomych mogą wysyłać tylko emoji. Jeśli przeszkadza spam, tymczasowo zablokuj użytkownika.';

  @override
  String get settingsNotifications => 'Powiadomienia';

  @override
  String get settingsPushChat => 'Czat';

  @override
  String get settingsPushFriends => 'Znajomi';

  @override
  String get settingsPushGames => 'Gry';

  @override
  String get settingsPushRewards => 'Nagrody';

  @override
  String settingsAppVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get appUpdateTitle => 'Dostępna aktualizacja';

  @override
  String get appUpdateBody => 'Dostępna jest nowa wersja aplikacji. Zaktualizuj, aby kontynuować.';

  @override
  String get appUpdateWhatsNew => 'Co nowego';

  @override
  String get appUpdateOk => 'Aktualizuj';

  @override
  String get appUpdateLaterBanner => 'Zaktualizujemy aplikację po tej partii';

  @override
  String get loginTitle => 'Logowanie';

  @override
  String get loginSubtitle => 'Wpisz email lub nazwę użytkownika i hasło';

  @override
  String get loginEmailLabel => 'Email lub nazwa użytkownika';

  @override
  String get loginPasswordLabel => 'Hasło';

  @override
  String get loginSubmit => 'Zaloguj się';

  @override
  String get loginNoAccount => 'Nie masz konta? Zarejestruj się';

  @override
  String get loginEmailRequired => 'Wpisz email lub nazwę użytkownika';

  @override
  String get loginPasswordRequired => 'Wpisz hasło';

  @override
  String get loginTooltip => 'Zaloguj się';

  @override
  String get logoutTooltip => 'Wyloguj się';

  @override
  String get registerTitle => 'Rejestracja';

  @override
  String get registerSubtitle => 'Utwórz konto, aby grać';

  @override
  String get registerNameLabel => 'Nazwa (login)';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'Hasło';

  @override
  String get registerSubmit => 'Zarejestruj się';

  @override
  String get registerHaveAccount => 'Masz już konto? Zaloguj się';

  @override
  String get registerNameRequired => 'Wpisz nazwę';

  @override
  String get registerNameNoSpaces => 'Nazwa nie może zawierać spacji';

  @override
  String get registerNameMax => 'Maksymalnie 20 znaków';

  @override
  String get registerNameHint => 'Do 20 znaków';

  @override
  String get registerEmailRequired => 'Wpisz email';

  @override
  String get registerEmailInvalid => 'Nieprawidłowy email';

  @override
  String get registerPasswordHint => 'Minimum 6 znaków';

  @override
  String get registerPasswordMin => 'Hasło musi mieć co najmniej 6 znaków';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get commonSave => 'Zapisz';

  @override
  String get commonDelete => 'Usuń';

  @override
  String get commonEdit => 'Edytuj';

  @override
  String get commonReply => 'Odpowiedz';

  @override
  String get commonSend => 'Wyślij';

  @override
  String get commonClose => 'Zamknij';

  @override
  String get openInApp => 'Otwórz w aplikacji';

  @override
  String get commonRetry => 'Ponów';

  @override
  String get commonLoading => 'Ładowanie…';

  @override
  String get commonError => 'Błąd';

  @override
  String get commonOnline => 'online';

  @override
  String get commonOffline => 'offline';

  @override
  String get commonOnlineCap => 'Online';

  @override
  String get commonUser => 'Użytkownik';

  @override
  String get commonPlayer => 'Gracz';

  @override
  String get commonAboutMe => 'O mnie';

  @override
  String get commonBack => 'Wstecz';

  @override
  String get commonAccept => 'Akceptuj';

  @override
  String get commonDecline => 'Odrzuć';

  @override
  String get commonCreating => 'Tworzenie…';

  @override
  String get commonSearching => 'Szukanie…';

  @override
  String get commonInsufficientCoins => 'Za mało monet';

  @override
  String get commonNotFound => 'Nie znaleziono';

  @override
  String get commonServerErrorShort => 'Błąd serwera';

  @override
  String get commonForbidden => 'Brak dostępu';

  @override
  String get commonUserBlocked => 'Użytkownik zablokowany';

  @override
  String get commonUserNotFound => 'Nie znaleziono użytkownika';

  @override
  String get commonGenericError => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get apiErrWrongGameType => 'Nieprawidłowy typ gry';

  @override
  String get apiErrWrongGameTypeOrState => 'Nieprawidłowy typ lub stan gry';

  @override
  String get apiErrLobbyFull => 'Lobby jest pełne';

  @override
  String get apiErrBadState => 'Nieprawidłowy stan gry';

  @override
  String get apiErrIllegalMove => 'Niedozwolony ruch';

  @override
  String get apiErrUnknownMoveType => 'Nieznany typ ruchu';

  @override
  String get apiErrNoOpponents => 'Brak przeciwników';

  @override
  String get apiErrNoOpponentsRematch => 'Brak przeciwników do rewanżu';

  @override
  String get apiErrAlreadyInLobby => 'Już jesteś w tym lobby';

  @override
  String get apiErrGameNotActive => 'Gra nie jest aktywna';

  @override
  String get apiErrNotInBattle => 'To nie jest faza walki';

  @override
  String get apiErrNotInSetup => 'To nie jest faza ustawiania';

  @override
  String get apiErrAlreadyReady => 'Już jesteś gotowy';

  @override
  String get apiErrAlreadyForfeited => 'Już się poddałeś';

  @override
  String get apiErrYouHaveForfeited => 'Poddałeś się';

  @override
  String get apiErrNoDrawOffer => 'Brak oferty remisu';

  @override
  String get apiErrDrawOnlyPvp => 'Remis tylko przeciwko graczowi';

  @override
  String get apiErrDrawOnly1v1 => 'Remis tylko w 1 na 1';

  @override
  String get apiErrDrawVsBot => 'Remis niedostępny przeciwko botowi';

  @override
  String get apiErrDrawMultiplayer => 'Remis niedostępny w trybie wielu graczy';

  @override
  String get apiErrDeck24TwoPlayers => 'Talia 24 jest tylko dla 2 graczy';

  @override
  String get apiErrDeck52ThreeOrFour => 'Talia 52 jest dla 3 lub 4 graczy';

  @override
  String get apiErrAccountFrozen => 'Konto jest zamrożone';

  @override
  String get apiErrTurnTimeInvalid => 'Czas na ruch musi wynosić 0, 20, 60 lub 600 sekund';

  @override
  String get timeJustNow => 'przed chwilą';

  @override
  String get timeYesterday => 'wczoraj';

  @override
  String timeMinutesAgo(int count) {
    return '$count min temu';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count godz. temu';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count dn. temu';
  }

  @override
  String get timeWeekAgo => 'tydzień temu';

  @override
  String timeWeeksAgo(int count) {
    return '$count tyg. temu';
  }

  @override
  String get timeMonthAgo => 'miesiąc temu';

  @override
  String timeMonthsAgo(int count) {
    return '$count mies. temu';
  }

  @override
  String get timeYearAgo => 'rok temu';

  @override
  String timeYearsAgo(int count) {
    return '$count lat temu';
  }

  @override
  String get weekdaySun => 'niedz.';

  @override
  String get weekdayMon => 'pon.';

  @override
  String get weekdayTue => 'wt.';

  @override
  String get weekdayWed => 'śr.';

  @override
  String get weekdayThu => 'czw.';

  @override
  String get weekdayFri => 'pt.';

  @override
  String get weekdaySat => 'sob.';

  @override
  String get monthJan => 'sty';

  @override
  String get monthFeb => 'lut';

  @override
  String get monthMar => 'mar';

  @override
  String get monthApr => 'kwi';

  @override
  String get monthMay => 'maj';

  @override
  String get monthJun => 'cze';

  @override
  String get monthJul => 'lip';

  @override
  String get monthAug => 'sie';

  @override
  String get monthSep => 'wrz';

  @override
  String get monthOct => 'paź';

  @override
  String get monthNov => 'lis';

  @override
  String get monthDec => 'gru';

  @override
  String get homeAchievements => 'Osiągnięcia';

  @override
  String get homeAchievementsSubtitle => 'Twoje wyniki w grach';

  @override
  String get homeAchievementsRewards => 'Dostępne nagrody do odebrania';

  @override
  String get homeCoins => 'Monety';

  @override
  String get homeCoinsSubtitle => 'Saldo i nagrody';

  @override
  String get homeCoinsDailyReward => 'Dostępna nagroda za logowanie';

  @override
  String get homeItems => 'Przedmioty';

  @override
  String get homeItemsInventory => 'Twój ekwipunek';

  @override
  String get homeItemsGifted => 'Ktoś podarował Ci kolekcję';

  @override
  String get homeItemsIncome => 'Dochód z kolekcji gotowy do odebrania';

  @override
  String get homeShop => 'Sklep';

  @override
  String get homeShopSubtitle => 'Emotki, stawki, kolekcje, motywy';

  @override
  String get gamesTitle => 'Gry';

  @override
  String get gamesFindMatch => 'Znajdź grę';

  @override
  String get gamesMyTurn => 'Twoja tura';

  @override
  String get gamesWaiting => 'Oczekiwanie';

  @override
  String get gamesLobbyTab => 'Lobby';

  @override
  String get gamesTicTacToe => 'Kółko i krzyżyk';

  @override
  String get gamesDurak => 'Durak';

  @override
  String get gamesBattleship => 'Battleship';

  @override
  String get gamesBattleshipRandomPlace => 'Place randomly';

  @override
  String get gamesBattleshipConfirmPlace => 'Ready';

  @override
  String get gamesBattleshipRotate => 'Obróć';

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
    return '$name: $sunk zatopione, $left zostało';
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
  String get gamesPoker => 'Poker';

  @override
  String get gamesUno => 'Uno';

  @override
  String get gamesNardy => 'Nardy';

  @override
  String get gamesNardyModeShort => 'Krótkie';

  @override
  String get gamesNardyModeLong => 'Długie';

  @override
  String get gamesCheckers => 'Warcaby';

  @override
  String get gamesCheckersModeRussian => 'Rosyjskie';

  @override
  String get gamesCheckersModeEnglish => 'Angielskie';

  @override
  String get gamesCheckersModeGiveaway => 'Poddawki';

  @override
  String get gamesCheckersModeCorners => 'Kąciki';

  @override
  String get gamesChess => 'Szachy';

  @override
  String get gamesDomino => 'Domino';

  @override
  String get gamesDominoModeKozel => 'Kozioł';

  @override
  String get gamesDominoModeClassic => 'Klasyka';

  @override
  String get gamesDominoModeSea => 'Morski';

  @override
  String get rulesDominoDeal => 'Każdy dostaje 7 kamieni. Przy 2 i 3 reszta leży na kupce, przy 4 kupka jest pusta.';

  @override
  String get rulesDominoOpen => 'Pierwszą kolejkę zaczyna najmniejszy dubel od 1-1 do 6-6, potem 0-0. Bez dubli zaczyna najwyższy kamień i trzeba go położyć.';

  @override
  String get rulesDominoPlay => 'Kamień dokłada się do otwartego końca z tą samą liczbą. Dubel na końcu nie zmienia tej liczby.';

  @override
  String get rulesDominoDraw => 'Jeśli nie możesz zagrać, dobieraj po jednym, aż będzie ruch albo kupka się skończy. Ostatni kamień można wziąć. Jeśli nadal nie ma ruchu — pas.';

  @override
  String get rulesDominoScore => 'Na końcu kolejki każdy zapisuje sumę swoich kamieni. Kto wyszedł — 0. Partia do 101: kto osiągnie, jest kozłem i przegrywa.';

  @override
  String get rulesDominoFish => 'Ryba: kupka pusta i nikt nie może dołożyć. Jedyna najmniejsza suma to 0, reszta zapisuje swoją. Jeśli minimum jest wspólne, zapisują wszyscy.';

  @override
  String get rulesDominoMatch => 'Jeśli kilku przekroczy 101 w jednej kolejce, kozłem jest najwyższy wynik. Wygrywają z najniższym. Jeśli wszyscy są równi — remis.';

  @override
  String get rulesDominoOffline => 'Offline: ty i boty. Bot liczy oczka i nie zagląda w cudze ręce.';

  @override
  String rulesDominoMode(String mode) {
    return 'Tryb: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'Przy dwóch i trzech graczach po 7 kamieni, przy czterech po 5. Reszta to bazar.';

  @override
  String get rulesDominoClassicOpen => 'Pierwszy rozdanie otwiera dubel 6-6, potem 0-0 i niższe duble. Bez dubla kładzie się najwyższy kamień.';

  @override
  String get rulesDominoClassicScore => 'Kto wyjdzie, zapisuje sumę kamieni rywali. Partia do 100: kto pierwszy uzbiera, wygrywa.';

  @override
  String get rulesDominoClassicFish => 'Ryba: kto ma ściśle najmniej, zapisuje różnicę z każdą obcą ręką. Przy remisie minimum nikt nie zapisuje.';

  @override
  String get rulesDominoClassicMatch => 'Ten sam najwyższy wynik dzieli wygraną. Gdy wszyscy mają równo — remis.';

  @override
  String get rulesDominoSeaSame => 'Rozdanie, pierwsze zagranie i dobieranie jak w Koziołku. Łańcuch ma dwa końce.';

  @override
  String get rulesDominoSeaScore => 'Punkty zapisuje tylko przegrany rozdania — ten, komu zostało najwięcej oczek. Jeśli jest ich dwóch, nikt nie zapisuje. Poniżej 25 się nie zapisuje.';

  @override
  String get rulesDominoSeaWipe => 'Jeśli dwóch ma 25 lub więcej, tego rozdania nikt nie zapisuje.';

  @override
  String get rulesDominoSeaBlank => 'Wyjście na 0-0 od razu kończy partię: kozłem zostaje ten, komu zostało najwięcej oczek, bez względu na wynik.';

  @override
  String get rulesDominoSeaSix => 'Wyjście na 6-6 zapisuje przegranemu 100, a zamykającemu zeruje wynik partii.';

  @override
  String get rulesDominoSeaMatch => 'Partia do 125. Kto uzbiera — przegrywa.';

  @override
  String get dominoBoneyard => 'Kupka';

  @override
  String get dominoChooseEnd => 'Wybierz koniec';

  @override
  String get dominoFish => 'Ryba';

  @override
  String get dominoYouGoat => 'Jesteś kozłem';

  @override
  String dominoGoatNamed(String name) {
    return 'Kozioł — $name';
  }

  @override
  String get dominoLeft => 'Lewo';

  @override
  String get dominoRight => 'Prawo';

  @override
  String get gamesChessModeClassic => 'Klasyka';

  @override
  String get gamesChessModeRapid => 'Szybkie';

  @override
  String get gamesChessModeBlitz => 'Błyskawiczne';

  @override
  String get gamesChessModeBullet => 'Kula';

  @override
  String get chessPieceQueen => 'Hetman';

  @override
  String get chessPieceRook => 'Wieża';

  @override
  String get chessPieceBishop => 'Goniec';

  @override
  String get chessPieceKnight => 'Skoczek';

  @override
  String get chessPromotionTitle => 'Promocja pionka';

  @override
  String get chessDrawStalemate => 'Remis: pat';

  @override
  String get chessDrawInsufficient => 'Remis: niewystarczający materiał';

  @override
  String get chessDrawRepetition => 'Remis: trzykrotne powtórzenie pozycji';

  @override
  String get chessDrawFiftyMove => 'Remis: reguła 50 posunięć';

  @override
  String get chessCheck => 'Szach';

  @override
  String get rulesCheckersPlayers => 'Gracze: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'Tryb: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'Plansza 8×8. Dwóch graczy.';

  @override
  String get rulesCheckersPlay => 'Bicie jest obowiązkowe. Damka i pion muszą kontynuować bój, dopóki z pola lądowania można bić dalej — nie wolno stanąć w połowie. Przy kilku kierunkach można wybrać dowolny, niekoniecznie najdłuższy. Pion na ostatniej linii staje się damką.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'Warcaby rosyjskie: po 12 pionów na ciemnych polach. Piony chodzą po skosie do przodu, a bicie jest do przodu i do tyłu. Damki latają na dowolną liczbę pól. Bicie jest obowiązkowe: nie wolno przerwać, jeśli można kontynuować, ale przy kilku kierunkach wybierasz dowolny, niekoniecznie najdłuższy. Wygrywa ten, kto zbije wszystkie piony albo pozbawi przeciwnika ruchów.';

  @override
  String get rulesCheckersPlayEnglish => 'Warcaby angielskie: po 12 pionów. Piony chodzą i biją tylko do przodu po skosie. Damki chodzą o jedno pole w dowolną stronę. Bicie jest obowiązkowe. Wygrywa ten, kto zbije wszystkie piony albo pozbawi przeciwnika ruchów.';

  @override
  String get rulesCheckersPlayGiveaway => 'Poddawki: te same ruchy co w warcabach rosyjskich, ale cel jest odwrotny — oddać wszystkie piony albo zostać bez ruchu. Bicie nadal jest obowiązkowe.';

  @override
  String get rulesCheckersPlayCorners => 'Kąciki: piony stoją w przeciwległych rogach. Chodzą na sąsiednie puste pole w poziomie lub pionie albo przeskakują dowolny pion, nie zbijając go. Cel to przenieść wszystkie swoje piony do rogu przeciwnika.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'Pion, który opuścił swój róg startowy, nie może do niego wrócić.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'Piony, które jeszcze nie wyszły z domu, muszą go opuścić w ciągu pierwszych 25 ruchów gracza.';

  @override
  String get rulesCheckersDrawRussian => 'Remis, gdy pozycja powtórzy się trzykrotnie albo 15 ruchów każdej strony nie da postępu: bez bicia, ruchu pionka i promocji.';

  @override
  String get rulesCheckersDrawEnglish => 'Remis, gdy pozycja powtórzy się trzykrotnie, gdy 40 ruchów każdej strony minie bez bicia i ruchu pionka, albo zostanie po jednej damce.';

  @override
  String get rulesCheckersDrawGiveaway => 'Remis, gdy pozycja powtórzy się trzykrotnie albo 15 ruchów każdej strony w poddawce nie da postępu: bez bicia, ruchu pionka i promocji.';

  @override
  String get rulesCheckersDrawCorners => 'Remis, gdy pozycja powtórzy się trzykrotnie albo 25 ruchów każdej strony nie doda pionka do narożnika docelowego.';

  @override
  String get rulesChessPlayers => 'Gracze: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'Tryb: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'Szachownica 8×8. Każda strona ma króla, hetmana, dwie wieże, dwa gońce, dwa skoczki i osiem pionów. Białe zaczynają. Zwykłe ruchy, bicie w przelocie, przemiana i roszada. Wygrana matem lub poddaniem.';

  @override
  String get rulesChessDrawClassic => 'Remis przy patu, trzykrotnym powtórzeniu, regule 50 posunięć, braku materiału lub porozumieniu.';

  @override
  String get rulesChessClockClassic => 'Zegar: 60+0 — 60 minut na całą partię, bez dodawania.';

  @override
  String get rulesChessClockRapid => 'Zegar: 10+0 — 10 minut na całą partię, bez dodawania.';

  @override
  String get rulesChessClockBlitz => 'Zegar: 5+0 — 5 minut na całą partię, bez dodawania.';

  @override
  String get rulesChessClockBullet => 'Zegar: 3+2 — 3 minuty plus 2 sekundy za ruch.';

  @override
  String get checkersDrawRepetition => 'Remis — pozycja powtórzyła się trzykrotnie';

  @override
  String get checkersDrawNoProgress => 'Remis — ruchy nie prowadzą do zwycięstwa';

  @override
  String get checkersDrawInsufficient => 'Remis — za mało sił do zwycięstwa';

  @override
  String get rulesNardyTitle => 'Nardy — zasady';

  @override
  String get rulesNardyPlayers => 'Gracze: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'Tryb: $mode.';
  }

  @override
  String get rulesNardyIntro => 'Plansza z 24 pól, po 15 pionków. Dwie kości: wszystkie oczka jednym pionkiem albo każdą kością osobno.';

  @override
  String get rulesNardyPlayShort => 'Krótkie nardy: idziecie naprzeciw i możecie zbijać samotne pionki. zbity idzie na bar i musi wejść ponownie. Gdy wszystkie są w domu, zdejmujecie je.';

  @override
  String get rulesNardyPlayLong => 'Długie nardy: obaj startują z jednej głowy i idą w tę samą stronę. Z głowy w turze wychodzi najwyżej jeden pionek. Zbijać nie wolno. Gdy wszystkie są w domu, zdejmujecie je.';

  @override
  String get rulesNardyWin => 'Wygrywa ten, kto pierwszy zdejmie wszystkie pionki.';

  @override
  String get rulesNardySixPrime => 'Nie możesz zamknąć sześciu pól z rzędu, dopóki nie minie ich żaden pionek przeciwnika.';

  @override
  String get nardyRoll => 'Rzuć';

  @override
  String get nardySkipTurn => 'Pomiń turę';

  @override
  String get nardyUndoMove => 'Cofnij';

  @override
  String get nardyDoneTurn => 'Gotowe';

  @override
  String get nardyAutoConfirm => 'Autopotwierdzenie';

  @override
  String get nardyAutoConfirmHint => 'Po wszystkich ruchach tura przechodzi automatycznie';

  @override
  String get nardyLayoutToggle => 'Zmień układ';

  @override
  String get nardyNoMoves => 'Brak ruchów';

  @override
  String get nardyYourRoll => 'Twój rzut';

  @override
  String get nardyPipsShort => 'Zostało:';

  @override
  String get nardyYouWonMars => 'Wygrana — gammon!';

  @override
  String get nardyYouLostMars => 'Porażka — gammon';

  @override
  String get rulesNardyOfflineBot => 'Offline: gra z botem.';

  @override
  String rulesUnoPlayers(int players) {
    return 'Gracze: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'Gra przeciwko botowi, bez limitu czasu na ruch.';

  @override
  String get rulesUnoIntro => 'Każdy dostaje 7 kart. Zagraj kartę tego samego koloru lub tej samej wartości (cyfra albo ta sama akcja).';

  @override
  String get rulesUnoPlay => 'Pominięcie — następny traci turę. Zmiana kierunku we dwójkę działa jak pominięcie. +2 kładzie się tylko na +2, a +4 tylko na +4: kara się sumuje (dwa +2 — następny dobiera 4). +2 na +4 kłaść nie wolno. Kto nie odpowie, dobiera cały stos i traci turę. Dwie takie same niedzika karty (np. dwie żółte 8) zrzuca się razem: zagraj jedną — druga leci automatycznie.';

  @override
  String get rulesUnoWild => 'Czarna karta ustala nowy kolor. Po +4 następny dobiera 4 karty albo zagrywa kolejne +4.';

  @override
  String get rulesUnoDraw => 'W swojej turze możesz dobrać kartę, nawet gdy masz pasującą. Jeśli dobrana pasuje, zagraj ją od razu albo zatrzymaj i oddaj turę.';

  @override
  String get rulesUnoWin => 'We dwóch do 100 punktów, przy 3+ graczach do 200. Rundę wygrywa gracz, który zrzuci wszystkie karty.';

  @override
  String get rulesUnoCall => 'Gdy zostaje jedna karta, od razu naciśnij „Uno!”. Przeciwnicy mogą złapać cię za zapomniane Uno dopiero po sekundzie — wtedy dobierasz 2 karty.';

  @override
  String get rulesUnoScoring => 'Kto pierwszy zrzuci wszystkie karty, wygrywa rundę i dostaje punkty za ręce przeciwników: cyfry według wartości, akcje 20, czarne 50. We dwóch do 100, przy 3+ graczach do 200.';

  @override
  String get unoColorRed => 'Czerwony';

  @override
  String get unoColorYellow => 'Żółty';

  @override
  String get unoColorGreen => 'Zielony';

  @override
  String get unoColorBlue => 'Niebieski';

  @override
  String get unoDraw => 'Dobierz';

  @override
  String get unoKeep => 'Zatrzymaj';

  @override
  String get unoSayUno => 'Uno!';

  @override
  String get unoChallengeUno => 'Rzuć wyzwanie Uno';

  @override
  String get unoChallengeWd4 => 'Rzuć wyzwanie +4';

  @override
  String get unoChooseColor => 'Wybierz kolor';

  @override
  String get unoDrawPile => 'Stos dobierania';

  @override
  String get unoDiscardPile => 'Stos kart';

  @override
  String unoCardsCount(int count) {
    return 'Karty: $count';
  }

  @override
  String unoScore(int score) {
    return 'Punkty: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return 'Runda $round · do $target';
  }

  @override
  String get unoYourTurn => 'Twój ruch';

  @override
  String get unoWaitingTurn => 'Ruch przeciwnika';

  @override
  String get unoChooseColorHint => 'Wybierz kolor dla jokera';

  @override
  String get unoWd4Hint => 'Dobierz karty kary albo zagraj taką samą';

  @override
  String get unoDrawnHint => 'Zagraj dobraną kartę albo ją zatrzymaj';

  @override
  String get unoPlayHint => 'Zagraj kartę albo dobierz ze stosu';

  @override
  String get unoDrawHint => 'Możesz dobrać kartę ze stosu';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count kart',
      many: '+$count kart',
      few: '+$count karty',
      one: '+$count karta',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'Wygrywasz mecz!';

  @override
  String get unoYouLost => 'Mecz zakończony';

  @override
  String get unoYouLostTimeout => 'Przegrałeś przez czas';

  @override
  String unoWinner(String name) {
    return 'Zwycięzca: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name wygrywa rundę';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'Dalej';

  @override
  String get unoRoundScoresTitle => 'Punkty rundy';

  @override
  String get unoDirectionClockwise => 'Zgodnie z ruchem wskazówek';

  @override
  String get unoDirectionCounterclockwise => 'Przeciwnie do ruchu wskazówek';

  @override
  String get unoErrStackSameOnly => 'Na +2 można położyć tylko +2, na +4 tylko +4. +2 na +4 jest zabronione.';

  @override
  String get unoErrCatchTooEarly => 'Poczekaj sekundę — wciąż mogą powiedzieć „Uno”.';

  @override
  String get unoErrCallTooLate => 'Nie można już powiedzieć „Uno”. Następny gracz już wykonał ruch.';

  @override
  String get gamesInDevelopment => 'W trakcie tworzenia';

  @override
  String rulesPokerPlayers(int players) {
    return 'Gracze: $players.';
  }

  @override
  String get rulesPokerIntro => 'Texas Hold’em. Każdy dostaje 2 karty własne; na stół wychodzi 5 kart wspólnych.';

  @override
  String get rulesPokerPlay => 'Rundy obstawiania: preflop, flop, turn i river. Fold, call, bet lub raise.';

  @override
  String get rulesPokerWin => 'Wygrywa najlepszy układ z pięciu kart (własne + wspólne) albo ostatni po foldach.';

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
  String get pokerCombinationsTitle => 'Układy';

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
  String get rulesPokerTable => 'Stół gra się do zwycięzcy — kto zbierze wszystkie żetony. Blindów przybywa co 6–8 rozdań (heads-up 8, 3-max 7, 4-max 6). Zwycięzca zabiera całą pulę stawki, pozostali tracą swoją stawkę.';

  @override
  String get gamesRules => 'Zasady';

  @override
  String get gamesRulesTitle => 'Zasady gry';

  @override
  String get gamesCreate => 'Utwórz grę';

  @override
  String get gamesJoin => 'Dołącz';

  @override
  String get gamesOpponentTurn => 'Tura przeciwnika';

  @override
  String get gamesCurrentGame => 'Bieżąca gra';

  @override
  String get gamesInvitedYou => 'Zaproszono Cię';

  @override
  String get gamesTurnTime => 'Czas na ruch';

  @override
  String get gamesGridSize => 'Rozmiar planszy';

  @override
  String get gamesSwapSides => 'Zmiana stron';

  @override
  String get gamesNoCenter => 'Bez startu na środku';

  @override
  String get gamesObservation => 'Obserwacja';

  @override
  String get gamesObservationHint => 'Możesz oglądać do końca partii';

  @override
  String get gamesFinishCurrentFirst => 'Najpierw dokończ bieżącą grę';

  @override
  String get gamesVariantClassic => 'Klasyczny';

  @override
  String get gamesVariantGomoku => 'Gomoku';

  @override
  String get gamesVariantUltimate => 'Ultimate';

  @override
  String get gamesVariantMulti3 => '3 graczy';

  @override
  String get gamesVariantMulti4 => '4 graczy';

  @override
  String get gamesDurakModePodkidnoi => 'Dokładany';

  @override
  String get gamesDurakModePerevodnoi => 'Przerzutowy';

  @override
  String get gamesDurakDeck24 => '24 karty';

  @override
  String get gamesDurakDeck36 => '36 kart';

  @override
  String get gamesDurakDeck52 => '52 karty';

  @override
  String rulesDurakMode(String mode) {
    return 'Tryb: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'Gracze: $players. Talia: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'Gra przeciwko botowi, bez stawek i limitu czasu.';

  @override
  String get rulesDurakAttack => 'Atakujący kładzie karty; obrońca je bije (tym samym kolorem wyższą lub atutem). Atut bije tylko wyższy atut.';

  @override
  String get rulesDurakBeat => 'Gdy wszystkie karty są bite, atakujący mówi «Bito», a karty idą na stos. W przeciwnym razie obrońca bierze wszystko ze stołu.';

  @override
  String get rulesDurakLoser => 'Przegrywa ten, kto na końcu ma karty — «dureń». Zwycięzca jest jeden i zabiera pulę pozostałych. Jeśli ktoś opuści partię, jego stawka jest dzielona równo między pozostałych. Na starcie wszyscy stawiają tyle samo.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'Gracze $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Lobby $name';
  }

  @override
  String get lobbyMatchmake => 'Lobby';

  @override
  String get lobbyPrivateGame => 'Gra prywatna';

  @override
  String get lobbySearchingOpponent => 'Szukanie przeciwnika…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'Szukają tej gry: $count';
  }

  @override
  String get lobbyWaitingJoin => 'Czekamy, aż ktoś naciśnie „Znajdź grę” lub „Dołącz”';

  @override
  String get lobbyInviteTitle => 'Zaproszenie do gry';

  @override
  String get lobbyInvitedToPlay => 'Zaproszono Cię do gry';

  @override
  String get lobbyEnterGame => 'Wejdź do gry';

  @override
  String get lobbyGone => 'Lobby już niedostępne';

  @override
  String get lobbyInvite => 'Zaproś';

  @override
  String get lobbyInviteSent => 'Zaproszenie wysłane';

  @override
  String get lobbyCopyLink => 'Udostępnij link do gry';

  @override
  String get lobbyLinkCopied => 'Link skopiowany';

  @override
  String get lobbyNoFriendsOnline => 'Brak znajomych online. Udostępnij link do gry powyżej lub poczekaj, aż znajomi będą w sieci.';

  @override
  String get gameBot => 'Bot';

  @override
  String get gameOpponent => 'Przeciwnik';

  @override
  String get gameYou => 'Ty';

  @override
  String get gameYouWon => 'Wygrana!';

  @override
  String get gameYouWonShort => 'Wygrana';

  @override
  String get gameYouLost => 'Przegrałeś';

  @override
  String get gameYouWonOpponentLeft => 'Wygrana — przeciwnik wyszedł';

  @override
  String get gameYouWonOpponentTimeout => 'Wygrana — przeciwnikowi skończył się czas';

  @override
  String get gameDraw => 'Remis';

  @override
  String get gameExitTitle => 'Wyjdź z gry';

  @override
  String get gameExitConfirm => 'Jeśli wyjdziesz, przegrasz. Wyjść mimo to?';

  @override
  String get gameStay => 'Zostań';

  @override
  String get gameLeave => 'Wyjdź';

  @override
  String get gameSurrender => 'Poddaj się';

  @override
  String get gameSurrenderTitle => 'Poddać się?';

  @override
  String get gameSurrenderConfirm => 'Przegrasz partię i monety stawki.';

  @override
  String get gameOfferDraw => 'Zaproponuj remis';

  @override
  String get gameFlipBoard => 'Obróć szachownicę';

  @override
  String get gameReviewStart => 'Na początek partii';

  @override
  String get gameReviewPrev => 'Ruch wstecz';

  @override
  String get gameReviewNext => 'Ruch naprzód';

  @override
  String get gameReviewEnd => 'Do bieżącej pozycji';

  @override
  String get gameOfferDrawTitle => 'Zaproponować remis?';

  @override
  String get gameOfferDrawConfirm => 'Przeciwnik może przyjąć lub odrzucić remis.';

  @override
  String get gameAcceptDrawTitle => 'Przyjąć remis?';

  @override
  String get gameAcceptDrawConfirm => 'Partia zakończy się remisem.';

  @override
  String get gameDrawOffered => 'Przeciwnik proponuje remis';

  @override
  String get gameConnecting => 'Łączenie z grą…';

  @override
  String get gameWaitingOpponent => 'Oczekiwanie na przeciwnika';

  @override
  String get gameRematchOffer => 'Przeciwnik proponuje rewanż';

  @override
  String get gameRematchDeclined => 'Przeciwnik odrzucił rewanż';

  @override
  String get gameRematch => 'Nowa gra';

  @override
  String get gameOtherOpponent => 'Inny przeciwnik';

  @override
  String get gameSwapSidesAction => 'Zmień strony';

  @override
  String get gameWriteMessage => 'Napisz wiadomość';

  @override
  String get chatsTitle => 'Czaty';

  @override
  String get chatsEmpty => 'Brak czatów.\nNaciśnij ikonę u góry po prawej, aby wybrać znajomego i rozpocząć rozmowę.';

  @override
  String get chatsNewChat => 'Nowy czat';

  @override
  String get chatsNoMessages => 'Brak wiadomości';

  @override
  String get chatsClearTitle => 'Wyczyścić rozmowę?';

  @override
  String get chatsClearDesc => 'Czat zostanie trwale usunięty.';

  @override
  String get chatsClearConfirm => 'Wyczyść';

  @override
  String get chatsBlockTitle => 'Zablokować tego użytkownika?';

  @override
  String get chatsBlockDesc => 'Nie będziecie już mogli pisać do siebie. Czat i znajomość zostaną usunięte.';

  @override
  String get chatsBlockConfirm => 'Zablokuj';

  @override
  String get chatsBlockedUsers => 'Zablokowani użytkownicy';

  @override
  String get chatsUnblock => 'Odblokuj';

  @override
  String get chatDialog => 'Czat';

  @override
  String get chatEmpty => 'Brak wiadomości.\nWyślij pierwszą.';

  @override
  String get chatMessageHint => 'Wiadomość';

  @override
  String get chatPaste => 'Wklej';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatBuyEmojiHint => 'Kup emoji w sklepie na ekranie głównym';

  @override
  String get chatEditing => 'Edycja';

  @override
  String get chatToday => 'Dzisiaj';

  @override
  String get chatYesterday => 'Wczoraj';

  @override
  String get chatFriendsOnly => 'Tekst tylko dla znajomych';

  @override
  String get emojiGroupEmotions => 'Emocje';

  @override
  String get emojiGroupGame => 'Gry';

  @override
  String get emojiGroupFlags => 'Flagi';

  @override
  String get emojiGroupAnimals => 'Zwierzęta';

  @override
  String get emojiGroupFood => 'Jedzenie';

  @override
  String get emojiGroupTravel => 'Podróże';

  @override
  String get emojiGroupParty => 'Świętowanie';

  @override
  String get emojiGroupObjects => 'Przedmioty';

  @override
  String get friendsTitle => 'Znajomi';

  @override
  String get friendsTabFriends => 'Znajomi';

  @override
  String get friendsTabIncoming => 'Przychodzące';

  @override
  String get friendsTabOutgoing => 'Wychodzące';

  @override
  String get friendsAdd => 'Dodaj znajomego';

  @override
  String get friendsRequestSent => 'Zaproszenie wysłane';

  @override
  String get friendsFindTab => 'Znajdź znajomego';

  @override
  String get friendsSearchHint => 'Szukaj po nazwie użytkownika';

  @override
  String get friendsSearchPrompt => 'Użyj wyszukiwania, aby znaleźć nowych znajomych';

  @override
  String get friendsNothingFound => 'Nic nie znaleziono';

  @override
  String get friendsEmpty => 'Nie masz jeszcze znajomych';

  @override
  String get friendsSearchNoMatches => 'Brak znajomych pasujących do wyszukiwania';

  @override
  String get friendsIncomingSearchNoMatches => 'Brak zaproszeń przychodzących dla zapytania';

  @override
  String get friendsOutgoingSearchNoMatches => 'Brak zaproszeń wychodzących dla zapytania';

  @override
  String get friendsNoIncoming => 'Brak przychodzących zaproszeń';

  @override
  String get friendsNoOutgoing => 'Brak wychodzących zaproszeń';

  @override
  String get friendsAlreadyFriends => 'Już jesteście znajomymi';

  @override
  String get friendsRemoveTitle => 'Usunąć ze znajomych?';

  @override
  String get friendsRemoved => 'Usunięto ze znajomych';

  @override
  String get friendsRequestAccepted => 'Zaproszenie zaakceptowane';

  @override
  String get friendsRequestDeclined => 'Zaproszenie odrzucone';

  @override
  String get friendsRequestCancelled => 'Zaproszenie anulowane';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSignInPrompt => 'Zaloguj się na konto';

  @override
  String get profileSignInHint => 'Aby skonfigurować profil osobisty';

  @override
  String get profileEdit => 'Edytuj';

  @override
  String get profileCollections => 'Kolekcje';

  @override
  String get profileAge => 'Wiek';

  @override
  String get profileGender => 'Płeć';

  @override
  String get profileGenderUnset => 'Nie ustawiono';

  @override
  String get profileGenderMale => 'Mężczyzna';

  @override
  String get profileGenderFemale => 'Kobieta';

  @override
  String get profileAvatar => 'Awatar';

  @override
  String get profileUploadPhoto => 'Prześlij zdjęcie';

  @override
  String get profileChangePhoto => 'Zmień avatar';

  @override
  String get shopTitle => 'Sklep';

  @override
  String get shopEmojis => 'Emoji';

  @override
  String get shopEmojisSubtitle => 'Animowane emoji do czatu';

  @override
  String get shopCollections => 'Kolekcje';

  @override
  String get shopCollectionsSubtitle => 'Witryna profilu, prezenty i dochód';

  @override
  String get shopStakes => 'Stawki';

  @override
  String get shopStakesSubtitle => 'Odblokuj wyższe stawki';

  @override
  String get shopThemes => 'Motywy';

  @override
  String get shopThemesSubtitle => 'Płatny wygląd aplikacji';

  @override
  String get shopEmojisHelp => 'Animowane emotikony do czatu. Kup zestaw i wysyłaj je znajomym.';

  @override
  String get shopCollectionsHelp => 'Sprzedać można tylko nową lub vintage kolekcję: 80% wartości, gdy jest nowa, i 300% wartości, gdy jest vintage. Znoszonej, zmęczonej i zniszczonej sprzedać nie można.\n\nZbierz zestaw przedmiotów: pojawiają się w witrynie profilu, można je dawać. Każdy przedmiot codziennie przynosi monety, a kompletny zestaw — jeszcze osobny bonus.\n\nDzienny dochód przedmiotu zależy od stanu i liczy się od zwykłej kwoty. Nowa przynosi 100%. Znoszona — 60%. Zmęczona — 40%. Zniszczona — 100%. Przedmiot vintage przynosi 200%, czyli dwa razy więcej niż zwykle.\n\nBonus kompletnego zestawu nie zmienia się, dopóki zestaw nie stanie się vintage. Zestaw jest vintage, gdy vintage jest każdy jego przedmiot: bonus wynosi wtedy 300%, trzy razy więcej niż zwykle.\n\nStan zależy od tego, jak długo przedmiot jest u ciebie. Nowa — pierwsze 7 dni. Znoszona — od 8. dnia do 2 miesięcy. Zmęczona — od 2 do 6 miesięcy. Zniszczona — od 6 miesięcy do roku. Vintage — od roku.';

  @override
  String get shopStakesHelp => 'Odblokuj wyższe stawki. Im wyższa stawka, tym większa pula i wygrana.';

  @override
  String get shopThemesHelp => 'Motyw Neon kupujesz raz i zostaje na koncie. Potem możesz włączyć go w ustawieniach. Bez zakupu motyw się nie włączy, także na innym urządzeniu. Offline wcześniej kupiony motyw pozostaje dostępny.';

  @override
  String get inventoryTitle => 'Przedmioty';

  @override
  String get inventoryEmpty => 'Na razie pusto — zajrzyj do sklepu';

  @override
  String get inventoryFrames => 'Ramki';

  @override
  String get inventoryThemes => 'Motywy';

  @override
  String get inventoryClaim => 'Odbierz';

  @override
  String get inventorySell => 'Sprzedaj';

  @override
  String get inventoryGift => 'Podaruj';

  @override
  String get messageEdited => 'edytowano';

  @override
  String get messageDeleted => 'Wiadomość usunięta';

  @override
  String get photo => 'Zdjęcie';

  @override
  String get camera => 'Aparat';

  @override
  String get gallery => 'Galeria';

  @override
  String get connectionError => 'Nie udało się połączyć z serwerem.';

  @override
  String get serverError => 'Błąd serwera. Spróbuj ponownie później.';

  @override
  String get sessionExpired => 'Sesja wygasła. Zaloguj się ponownie.';

  @override
  String get errNoInternet => 'Brak połączenia z internetem.';

  @override
  String get errTimeout => 'Przekroczono limit czasu. Spróbuj ponownie.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'Serwer nie odpowiedział w ciągu $seconds s. Sprawdź internet i naciśnij «Ponów».';
  }

  @override
  String get loadErrorTimeoutUnknown => 'Serwer nie odpowiedział na czas. Sprawdź internet i naciśnij «Ponów».';

  @override
  String get loadErrorNoConnection => 'Brak połączenia z serwerem. Sprawdź internet i naciśnij «Ponów».';

  @override
  String get loadErrorUnavailable => 'Serwer jest teraz niedostępny. Poczekaj chwilę i naciśnij «Ponów».';

  @override
  String get loadErrorGeneric => 'Żądanie nie zostało wykonane. Naciśnij «Ponów». Jeśli błąd zostanie, sprawdź internet.';

  @override
  String get errGamesUnavailable => 'Gry są chwilowo niedostępne';

  @override
  String get errSettingsSaveFailed => 'Nie udało się zapisać ustawienia';

  @override
  String get errPushPermission => 'Zezwól na powiadomienia w ustawieniach przeglądarki lub systemu.';

  @override
  String get balanceTitle => 'Saldo';

  @override
  String get coinBronze => 'Brąz';

  @override
  String get coinSilver => 'Srebro';

  @override
  String get coinGold => 'Złoto';

  @override
  String get coinDiamond => 'Diament';

  @override
  String get balanceZeroBronze => '0 brązowych';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brązowych',
      many: '$count brązowych',
      few: '$count brązowe',
      one: '$count brązowa',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count srebrnych',
      many: '$count srebrnych',
      few: '$count srebrne',
      one: '$count srebrna',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count złotych',
      many: '$count złotych',
      few: '$count złote',
      one: '$count złota',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diamentów',
      many: '$count diamentów',
      few: '$count diamenty',
      one: '$count diament',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/dzień';
  }

  @override
  String get balanceAbbrBronze => 'br';

  @override
  String get balanceAbbrSilver => 'sr.';

  @override
  String get balanceAbbrGold => 'zł.';

  @override
  String get commonBackHome => 'Wróć do strony głównej';

  @override
  String get commonCopied => 'Skopiowano';

  @override
  String get commonClear => 'Wyczyść';

  @override
  String get commonTryLater => 'Spróbuj ponownie później.';

  @override
  String get commonTryRefresh => 'Spróbuj odświeżyć stronę.';

  @override
  String get coinsTitle => 'Monety';

  @override
  String get coinsLoginReward => 'Nagroda za logowanie';

  @override
  String get coinsLoginAvailableToday => 'Dzisiejsza nagroda dostępna';

  @override
  String get coinsLoginStreak => 'Codzienna seria logowań';

  @override
  String get coinsFriendReward => 'Nagroda za znajomego';

  @override
  String get coinsTasks => 'Zadania';

  @override
  String get coinsTasksSubtitle => 'Nagrody za profil, znajomych i gry';

  @override
  String get coinsTasksRewards => 'Dostępne nagrody do odebrania';

  @override
  String coinsFriendRewardHint(String amount) {
    return '+$amount za rejestrację przez Twój link';
  }

  @override
  String get coinsLoadRewardsFailed => 'Nie udało się wczytać nagród';

  @override
  String get coinsClaimReward => 'Odbierz nagrodę';

  @override
  String get coinsAlreadyClaimed => 'Już odebrano';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · dziś';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · jeszcze 1 dzień';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · jeszcze $remaining';
  }

  @override
  String get coinsInviteFriend => 'Zaproś znajomego';

  @override
  String coinsInviteHint(String amount) {
    return '+$amount za każdego, kto zarejestruje się przez Twój link';
  }

  @override
  String get coinsCopyLink => 'Kopiuj link';

  @override
  String get coinsHowItWorks => 'Jak to działa';

  @override
  String get coinsHowStep1 => 'Skopiuj link i wyślij znajomemu';

  @override
  String get coinsHowStep2 => 'Znajomy rejestruje się przez ten link';

  @override
  String coinsHowStep3(String amount) {
    return 'Otrzymujesz $amount';
  }

  @override
  String get achievementsTitle => 'Osiągnięcia';

  @override
  String achievementsProgress(String progress) {
    return 'Postęp: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'Ramka otrzymana';

  @override
  String get achievementsClaimed => 'Otrzymano';

  @override
  String get achievementsOpenFrame => 'Otwórz ramkę';

  @override
  String friendsRemoveConfirm(String name) {
    return 'Czy na pewno chcesz usunąć $name ze znajomych?';
  }

  @override
  String get friendsRemoveConfirmAction => 'Usuń';

  @override
  String get friendsRemove => 'Usuń ze znajomych';

  @override
  String get friendsAcceptRequest => 'Zaakceptuj zaproszenie';

  @override
  String get friendsDeclineRequest => 'Odrzuć zaproszenie';

  @override
  String get friendsCancelRequest => 'Anuluj zaproszenie';

  @override
  String get friendsSendRequest => 'Wyślij zaproszenie do znajomych';

  @override
  String get friendsRequestAlreadySent => 'Zaproszenie już wysłane';

  @override
  String get friendsIncomingStatus => 'Zaproszenie przychodzące';

  @override
  String get friendsOutgoingStatus => 'Zaproszenie wychodzące';

  @override
  String get friendsNotFriends => 'Nie jesteście znajomymi';

  @override
  String get friendsCollapseSearch => 'Zwiń wyszukiwanie';

  @override
  String get friendsExpandSearch => 'Pokaż wyszukiwanie';

  @override
  String get friendsLoadFailed => 'Nie udało się wczytać znajomych';

  @override
  String friendsSince(String date) {
    return 'Znajomi od: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'Zaproszenie przychodzące: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'Zaproszenie wychodzące: $date';
  }

  @override
  String get userInfoTitle => 'Informacje o użytkowniku';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age lat',
      many: '$age lat',
      few: '$age lata',
      one: '$age rok',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'Kup';

  @override
  String get shopBuyTitle => 'Kupić?';

  @override
  String get shopBuyStakeTitle => 'Kupić stawkę?';

  @override
  String get shopBuyEmojiTitle => 'Kupić emoji?';

  @override
  String get shopBuyCollectionTitle => 'Kupić kolekcję?';

  @override
  String shopPrice(String price) {
    return 'Cena: $price';
  }

  @override
  String get shopOwned => 'Kupione';

  @override
  String get shopHave => 'Masz';

  @override
  String get shopEmpty => 'Na razie pusto';

  @override
  String shopPurchased(String title) {
    return 'Kupiono $title';
  }

  @override
  String get shopEmojiUses => 'Otrzymasz: 10 użyć';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 użyć';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 użyć';
  }

  @override
  String get shopBuyTen => 'Kup · 10 szt.';

  @override
  String shopDailyIncome(String amount) {
    return 'Dochód: $amount';
  }

  @override
  String get shopBuyOnce => 'Zakup jednorazowy';

  @override
  String get shopSellRefund => 'Sprzedaż zależy od stanu kolekcji';

  @override
  String get collectionConditionNew => 'Nowa';

  @override
  String get collectionConditionWorn => 'Znoszona';

  @override
  String get collectionConditionTired => 'Zmęczona';

  @override
  String get collectionConditionShabby => 'Zniszczona';

  @override
  String get collectionConditionVintage => 'Vintage';

  @override
  String shopCollectionAdded(String title) {
    return '$title dodano do profilu';
  }

  @override
  String shopSetBonus(int percent) {
    return 'bonus zestawu +$percent%';
  }

  @override
  String get shopSetComplete => 'Ukończono';

  @override
  String shopSetProgress(int owned, int total) {
    return 'Zebrano · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'Sprzedać?';

  @override
  String inventorySellDesc(String amount) {
    return 'Otrzymasz $amount';
  }

  @override
  String get inventoryCollectionNotSellable => 'Sprzedać można tylko nową lub vintage kolekcję.';

  @override
  String get inventoryCollectionNotSellableTitle => 'Nie można sprzedać';

  @override
  String get inventoryCollectionNotSellableHint => 'Sprzedać można tylko nowy lub vintage przedmiot. Użyj eliksiru, aby zmienić stan.';

  @override
  String inventorySold(String amount) {
    return 'Sprzedano: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'Najpierw dodaj znajomych';

  @override
  String get inventoryGiftTitle => 'Podarować kolekcję?';

  @override
  String inventoryGiftDesc(String title, String name) {
    return 'Podarować „$title” użytkownikowi $name?';
  }

  @override
  String inventoryGifted(String title) {
    return 'Podarowano: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'Gracz już posiada ten przedmiot';

  @override
  String get inventoryGiftSelf => 'Nie możesz podarować sobie';

  @override
  String get inventoryGiftNotOwned => 'Tego przedmiotu nie ma w twoim ekwipunku';

  @override
  String get inventoryLoadFailed => 'Nie udało się wczytać przedmiotów';

  @override
  String get inventoryNoCollections => 'Brak kolekcji — kup w sklepie';

  @override
  String get inventoryNoEmojis => 'Brak emoji — kup w sklepie';

  @override
  String get inventoryNoFrames => 'Brak ramek — wygraj 10 gier w lidze (osiągnięcia)';

  @override
  String get inventoryNoThemes => 'Brak kupionych motywów — zajrzyj do sklepu';

  @override
  String get inventoryNoStakes => 'Brak kupionych stawek';

  @override
  String inventoryEmojiLeft(int count) {
    return 'Pozostało $count';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'Dochód: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'Dochód jutro: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'Gotowe';

  @override
  String get inventoryIncomeTomorrowLabel => 'Jutro';

  @override
  String inventoryStakeGold(String amount) {
    return 'Możesz stawiać $amount złota';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return 'Możesz stawiać $amount srebra';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return 'Otrzymano +$amount';
  }

  @override
  String get chatsLoadFailed => 'Nie udało się wczytać czatów';

  @override
  String get chatsLoadListFailed => 'Nie udało się wczytać listy';

  @override
  String get chatsBlockedEmpty => 'Lista jest pusta';

  @override
  String chatsBlockedAt(String date) {
    return 'Zablokowano: $date';
  }

  @override
  String get chatsCreateFailed => 'Nie udało się utworzyć czatu';

  @override
  String get chatsNeedFriendsFirst => 'Najpierw dodaj znajomych, potem możesz otworzyć czat.';

  @override
  String get chatsFriendsNotFound => 'Nie znaleziono znajomych';

  @override
  String get chatsFindFriendHint => 'Znajdź znajomego po nicku';

  @override
  String get chatsSelectChat => 'Wybierz czat';

  @override
  String get chatsSelectHint => 'Wybierz rozmowę z listy po lewej';

  @override
  String get chatEditFailed => 'Nie udało się edytować wiadomości';

  @override
  String get chatSendFailed => 'Nie udało się wysłać wiadomości';

  @override
  String get chatDeleteFailed => 'Nie udało się usunąć wiadomości';

  @override
  String get chatEmojiSendFailed => 'Nie udało się wysłać emoji';

  @override
  String get chatLoadFailed => 'Nie udało się wczytać wiadomości';

  @override
  String get chatBackToGame => 'Wróć do gry';

  @override
  String get chatBackToChats => 'Wróć do czatów';

  @override
  String get chatActions => 'Akcje czatu';

  @override
  String get chatAutoTranslate => 'Auto-tłumaczenie';

  @override
  String get chatScrollToEnd => 'Do końca rozmowy';

  @override
  String chatReplyingTo(String name) {
    return 'Odpowiedź do $name';
  }

  @override
  String get chatGift => 'Prezent';

  @override
  String get chatCollection => 'Kolekcja';

  @override
  String get chatGiftCollection => 'Prezent · kolekcja';

  @override
  String get chatThisUser => 'tego użytkownika';

  @override
  String get gamesLobbyLoadFailed => 'Nie udało się wczytać lobby.';

  @override
  String get gamesTapChangeStake => 'Dotknij, aby zmienić stawkę';

  @override
  String get gamesTapChangeTurnTime => 'Dotknij, aby zmienić czas na ruch';

  @override
  String get gamesTapChangeGrid => 'Dotknij, aby zmienić rozmiar siatki';

  @override
  String get gamesSwapSidesHint => 'O może stać się X po 1. ruchu';

  @override
  String get gamesNoCenterHint => 'Pierwszy ruch nie może być na środku';

  @override
  String get lobbyInviteSentShort => 'Wysłano';

  @override
  String get lobbySearchShort => 'Szukaj';

  @override
  String get lobbySearchPlayers => 'Szukaj graczy';

  @override
  String get lobbyInviteDeclinedShort => 'Odrzucono';

  @override
  String get lobbyInvitesSentWaiting => 'Zaproszenia wysłane. Czekaj na odpowiedź.';

  @override
  String get lobbyLinkCopiedHint => 'Wklej go na czacie lub w wiadomości do znajomego';

  @override
  String get lobbyCopyLinkHint => 'Kopiuj link do schowka';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name zaprasza Cię do gry w $game';
  }

  @override
  String gameOpponentWon(String name) {
    return 'Wygrał $name';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'Czas minął. Wygrał $name';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get adminTitle => 'Panel admina';

  @override
  String get tournamentsTitle => 'Turnieje';

  @override
  String get profileAgeInvalid => 'Podaj wiek od 1 do 111';

  @override
  String get profileSaveFailed => 'Nie udało się zapisać profilu';

  @override
  String get profileNameHint => 'Litery łacińskie, cyfry, _ do 10 znaków';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => 'Od 1 do 111';

  @override
  String get profileAboutHint => 'Do 100 znaków (opcjonalnie)';

  @override
  String get profileProcessingPhoto => 'Przetwarzanie zdjęcia…';

  @override
  String get profileCropTitle => 'Wybierz obszar awatara';

  @override
  String get profileCropHint => 'Powiększ i przesuń zdjęcie';

  @override
  String get profileApply => 'Zastosuj';

  @override
  String get profilePreparing => 'Przygotowanie…';

  @override
  String get profileGalleryTitle => 'Zdjęcia';

  @override
  String get profileGalleryAdd => 'Dodaj zdjęcie';

  @override
  String get profileMakePrimary => 'Ustaw jako główne';

  @override
  String get profilePhotoDelete => 'Usuń zdjęcie';

  @override
  String get profilePhotosLimit => 'Można dodać maksymalnie 3 zdjęcia';

  @override
  String get profilePhotosEmpty => 'Brak zdjęć';

  @override
  String get profilePhotoUploadFailed => 'Nie udało się dodać zdjęcia';

  @override
  String get profilePhotoDeleteFailed => 'Nie udało się usunąć zdjęcia';

  @override
  String get profilePhotoTooLarge => 'Zdjęcie jest za duże';

  @override
  String get profileSetPrimaryFailed => 'Nie udało się ustawić jako główne';

  @override
  String timeSecondsShort(int seconds) {
    return '$seconds s';
  }

  @override
  String get timeOneMin => '1 min';

  @override
  String get timeTenMin => '10 min';

  @override
  String rulesIntro(String grid) {
    return 'Kółko i krzyżyk na planszy $grid. Na przemian; zaczyna X.';
  }

  @override
  String rulesWin(int n) {
    return 'Wygrana: ułóż $n w rzędzie w poziomie, pionie lub po przekątnej.';
  }

  @override
  String get rulesNoTimeLimit => 'Bez limitu czasu na ruch.';

  @override
  String rulesTurnTime(String time) {
    return 'Czas na ruch: $time. Koniec czasu oznacza przegraną.';
  }

  @override
  String rulesStake(String stake) {
    return 'Stawka: $stake.';
  }

  @override
  String get lossReasonTimeout => 'Czas minął';

  @override
  String get lossReasonSurrender => 'Poddałeś się';

  @override
  String get lossReasonCheckmate => 'Mat';

  @override
  String get lossReasonNoMoves => 'Brak ruchów';

  @override
  String get lossReasonGiveaway => 'Zostały warcaby';

  @override
  String get lossReasonCorners => 'Puste rogi';

  @override
  String get lossReasonOpponentOut => 'Przeciwnik wyszedł';

  @override
  String get lossReasonFool => 'Jesteś głupcem';

  @override
  String get lossReasonShips => 'Statki zatopione';

  @override
  String get lossReasonLine => 'Trzy w rzędzie';

  @override
  String get lossReasonNardy => 'Przeciwnik wyprowadził pionki';

  @override
  String get lossReasonChips => 'Żetony się skończyły';

  @override
  String get rulesSwap => 'Zmiana stron: O może zamienić się z X po pierwszym ruchu X.';

  @override
  String get rulesNoCenter => 'Zakaz środka: X nie może zagrać w środek pierwszym ruchem.';

  @override
  String get collectionSetLegends => 'Legendy';

  @override
  String get collectionSetSpace => 'Kosmos';

  @override
  String get collectionSetGems => 'Klejnoty';

  @override
  String get collectionSetParty => 'Święto';

  @override
  String get collectionSetNature => 'Natura';

  @override
  String get collectionSetAdventures => 'Przygody';

  @override
  String collectionCardMeta(String amount) {
    return 'Kolekcja · wystawa · prezent · sprzedaż · +$amount';
  }

  @override
  String get coinsDayOne => 'dzień';

  @override
  String get coinsDayFew => 'dni';

  @override
  String get coinsDayMany => 'dni';

  @override
  String get giftFriendTitle => 'Podaruj przyjacielowi';

  @override
  String photoCount(int count) {
    return 'Zdjęcie ($count)';
  }

  @override
  String photoCountWithText(int count, String text) {
    return 'Zdjęcie ($count): $text';
  }

  @override
  String photoWithText(String text) {
    return 'Zdjęcie: $text';
  }

  @override
  String shopEmojiGroupMeta(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count emotek · po $price',
      many: '$count emotek · po $price',
      few: '$count emotki · po $price',
      one: '$count emotka · po $price',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'Rozwiń panel';

  @override
  String get chatsCollapsePanel => 'Zwiń panel';

  @override
  String get chatReplySourceMissing => 'Nie znaleziono oryginalnej wiadomości';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Stake $n silver',
      one: 'Stake $n silver',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Stake $n gold',
      one: 'Stake $n gold',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Right to stake $n silver in games',
      one: 'Right to stake $n silver in games',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Right to stake $n gold in games',
      one: 'Right to stake $n gold in games',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'sobie';

  @override
  String get chatReplyPeer => 'rozmówcy';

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
  String get statsTitle => 'Statystyki';

  @override
  String get statsLoadFailed => 'Nie udało się wczytać statystyk';

  @override
  String get statsAllGames => 'Wszystkie gry';

  @override
  String get statsEmptyTitle => 'Brak rozegranych partii';

  @override
  String get statsEmptyHint => 'Zagraj pierwszą grę, aby zobaczyć tu statystyki.';

  @override
  String get statsWins => 'Zwycięstwa';

  @override
  String get statsDraws => 'Remisy';

  @override
  String get statsLosses => 'Porażki';

  @override
  String get statsWinRate => 'Procent zwycięstw';

  @override
  String get statsTopWon => 'Najwięcej wygranych z';

  @override
  String get statsTopDrawn => 'Najwięcej remisów z';

  @override
  String get statsTopLost => 'Najwięcej przegranych z';

  @override
  String get statsTimePlayed => 'Czas w grze';

  @override
  String get statsYourScore => 'Twój wynik';

  @override
  String get profileShowStats => 'Pokaż statystyki';

  @override
  String get statsDurationZeroMinutes => '0 min';

  @override
  String get gameYouWonOpponentForfeit => 'Przeciwnik się poddał. Wygrałeś!';

  @override
  String get lobbyLeaveTitle => 'Opuścić lobby?';

  @override
  String get lobbyLeaveConfirm => 'Lobby zostanie usunięte po wyjściu. Zaproszeni znajomi dostaną odmowę.';

  @override
  String get lobbyLeave => 'Opuść';

  @override
  String statsDurationHours(int hours) {
    return '$hours godz.';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours godz. $minutes min';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'Poddałeś się. $name wygrał';
  }

  @override
  String get supportTitle => 'Wsparcie';

  @override
  String get supportUnavailable => 'Wsparcie jest niedostępne';

  @override
  String get supportOpenFailed => 'Nie udało się otworzyć czatu wsparcia';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Przyznano $amount monet',
      many: 'Przyznano $amount monet',
      few: 'Przyznano $amount monety',
      one: 'Przyznano $amount monetę',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Potrącono $amount monet',
      many: 'Potrącono $amount monet',
      few: 'Potrącono $amount monety',
      one: 'Potrącono $amount monetę',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'Przyznano Ci monety';

  @override
  String get coinsClaim => 'Odbierz';

  @override
  String get durakActionPass => 'Pas';

  @override
  String get durakRoleTook => 'Bierze';

  @override
  String get durakRoleBeats => 'Bije';

  @override
  String get durakRoleThrowIn => 'Dokładka';

  @override
  String get durakRoleTurn => 'Tura';

  @override
  String get durakRoleDefends => 'Broni';

  @override
  String get durakStatusTaking => 'Bierze';

  @override
  String get durakHintDefenderTurn => 'Tura obrońcy';

  @override
  String get gameYouEliminated => 'Odpadasz';

  @override
  String gameYouPlaced(int place) {
    return 'Zająłeś $place. miejsce';
  }

  @override
  String get gameOverNeutral => 'Gra zakończona';

  @override
  String gameTurnOf(String name) {
    return 'Tura: $name';
  }

  @override
  String get chatGroupTooltip => 'Czat grupowy';

  @override
  String get lobbyChatNotReady => 'Czat lobby nie jest jeszcze gotowy';

  @override
  String get chatsGroupChat => 'Czat grupowy';

  @override
  String chatsMembersCount(int count) {
    return 'Uczestnicy: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count os.';
  }

  @override
  String get chatsYouSuffix => '(ty)';

  @override
  String get chatTitleDurak3 => 'Durak · 3 graczy';

  @override
  String get chatTitleDurak4 => 'Durak · 4 graczy';

  @override
  String get rulesTttUltimate => 'Ultimate: dziewięć mini-plansz 3×3. Ruch wysyła przeciwnika na daną mini-planszę. Wygrywa linia na meta-planszy.';

  @override
  String get rulesTttMulti3 => '3 graczy: plansza 3×3, trzej gracze (X, O, △). Ułóż linię ze swoich znaków, aby wygrać.';

  @override
  String get rulesTttMulti4 => '4 graczy: plansza 4×4, czterej gracze (X, O, △, □). Ułóż linię ze swoich znaków, aby wygrać.';

  @override
  String get adminUsersTab => 'Użytkownicy';

  @override
  String get adminSupportTab => 'Wsparcie';

  @override
  String get adminSearchHint => 'Szukaj po e-mailu lub nicku';

  @override
  String get adminRoleAdmins => 'Admini';

  @override
  String get adminRoleUsers => 'Użytkownicy';

  @override
  String get adminRoleAll => 'Wszystkie role';

  @override
  String get adminStatusFrozen => 'Zamrożeni';

  @override
  String get adminStatusActive => 'Aktywni';

  @override
  String get adminStatusAny => 'Dowolny status';

  @override
  String get adminOrderDesc => 'Malejąco';

  @override
  String get adminOrderAsc => 'Rosnąco';

  @override
  String adminLoadFailed(String error) {
    return 'Błąd wczytywania: $error';
  }

  @override
  String get adminUsersEmpty => 'Nie znaleziono użytkowników';

  @override
  String get adminSortLastSeen => 'Według ostatniej wizyty';

  @override
  String get adminSortEmail => 'Według e-maila';

  @override
  String get adminSortCreated => 'Według daty rejestracji';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount br.';
  }

  @override
  String get adminRevokeAdmin => 'Usuń admina';

  @override
  String get adminGrantAdmin => 'Nadaj admina';

  @override
  String get adminAdminRevoked => 'Uprawnienia admina odebrane';

  @override
  String get adminAdminGranted => 'Uprawnienia admina nadane';

  @override
  String get adminGrantCoins => 'Przyznaj monety';

  @override
  String get adminWriteSupport => 'Napisz jako wsparcie';

  @override
  String get adminUnfreeze => 'Odmroź';

  @override
  String get adminFreeze => 'Zamroź';

  @override
  String get adminUnfrozen => 'Odmrożono';

  @override
  String get adminFrozenDone => 'Zamrożono';

  @override
  String get adminResetPassword => 'Resetuj hasło';

  @override
  String get adminCoinsAmountHint => 'Kwota (ujemna = odjęcie)';

  @override
  String get adminReasonOptional => 'Powód (opcjonalnie)';

  @override
  String get adminGrantSent => 'Karta wysłana na czat wsparcia';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Debited $amount bronze',
      one: 'Debited $amount bronze',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'Przyznaj';

  @override
  String get adminNewPasswordHint => 'Nowe hasło (min. 6)';

  @override
  String get adminPasswordReset => 'Hasło zresetowane';

  @override
  String get adminResetVerb => 'Resetuj';

  @override
  String adminShortError(String error) {
    return 'Błąd: $error';
  }

  @override
  String get adminSupportEmpty => 'Brak zgłoszeń do wsparcia';

  @override
  String get adminUserFallback => 'Użytkownik';

  @override
  String get apiErrTooManyRequests => 'Zbyt wiele żądań. Spróbuj później.';

  @override
  String get apiErrMoveConflict => 'Konflikt ruchu. Spróbuj ponownie.';

  @override
  String get shopElixirs => 'Eliksiry';

  @override
  String get shopElixirsSubtitle => 'Odmładzanie, starzenie i przyspieszanie kolekcji';

  @override
  String get shopElixirsHelp => 'Trzy półki: odmłodzenie, starzenie i przyspieszenie. Na każdej sześć eliksirów, po jednym na zestaw. Eliksir działa tylko na swój zestaw.\n\nOdmłodzenie cofa stan o krok, nie dalej niż do nowego. Starzenie posuwa o krok, nie dalej niż do zniszczonego. Przyspieszenie tylko dla zniszczonego: do vintage zostają 3 miesiące, raz. Eliksir nie daje vintage.\n\nKupiony eliksir leży w przedmiotach. Używa się go z karty kolekcji albo z karty eliksiru. Każde użycie zużywa jedną sztukę.';

  @override
  String get elixirGroupRejuvenate => 'Odmłodzenie';

  @override
  String get elixirGroupAge => 'Starzenie';

  @override
  String get elixirGroupAccelerate => 'Przyspieszenie';

  @override
  String get elixirEffectRejuvenate => 'odmłodzenia';

  @override
  String get elixirEffectAge => 'starzenia';

  @override
  String get elixirEffectAccelerate => 'przyspieszenia';

  @override
  String get elixirAdjCelebration => 'Świąteczny';

  @override
  String get elixirAdjNature => 'Naturalny';

  @override
  String get elixirAdjLegends => 'Legendarny';

  @override
  String get elixirAdjCosmic => 'Kosmiczny';

  @override
  String get elixirAdjAdventure => 'Przygodowy';

  @override
  String get elixirAdjJewels => 'Drogocenny';

  @override
  String elixirName(String adjective, String effect) {
    return '$adjective eliksir $effect';
  }

  @override
  String get elixirHelpRejuvenate => 'Cofa kolekcję o jeden stan. Nie nowszą niż nowa.';

  @override
  String get elixirHelpAge => 'Posuwa kolekcję o jeden stan. Nie starszą niż zniszczona.';

  @override
  String get elixirHelpAccelerate => 'Tylko dla zniszczonej. Do vintage zostają 3 miesiące, raz.';

  @override
  String get elixirUseRejuvenate => 'Odmłodzić';

  @override
  String get elixirUseAge => 'Postarzyć';

  @override
  String get elixirUseAccelerate => 'Przyspieszyć';

  @override
  String get elixirUse => 'Użyj';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godzin',
      many: '$count godzin',
      few: '$count godziny',
      one: '$count godzina',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minut',
      many: '$count minut',
      few: '$count minuty',
      one: '$count minuta',
    );
    return '$_temp0';
  }

  @override
  String elixirSetOnly(String set) {
    return 'Tylko zestaw «$set».';
  }

  @override
  String get elixirPickCollection => 'Wybierz kolekcję';

  @override
  String get elixirNoTarget => 'Żadna kolekcja tego zestawu nie przyjmie eliksiru';

  @override
  String get elixirApplied => 'Eliksir użyty';

  @override
  String get elixirConfirmTitle => 'Użyć eliksiru?';

  @override
  String elixirConfirmBody(String elixir, String collection) {
    return '$elixir\n$collection';
  }

  @override
  String get inventoryNoElixirs => 'Brak eliksirów — kup w sklepie';

  @override
  String get elixirNotApplicable => 'Ten eliksir teraz nie zadziała na kolekcję';

  @override
  String get elixirWrongSet => 'Eliksir z innego zestawu';

  @override
  String get elixirNotOwned => 'Nie masz tego eliksiru';

  @override
  String collectionUntil(String state, String left) {
    return 'Do $state $left';
  }

  @override
  String get collectionLeftSoon => 'mniej niż minuta';

  @override
  String get collectionCondGenNew => 'nowego';

  @override
  String get collectionCondGenWorn => 'zużytego';

  @override
  String get collectionCondGenTired => 'zmęczonego';

  @override
  String get collectionCondGenShabby => 'zniszczonego';

  @override
  String get collectionCondGenVintage => 'vintage';

  @override
  String get statsRecentTitle => 'Ostatnie partie';

  @override
  String get statsOutcomeWin => 'Wygrana';

  @override
  String get statsOutcomeLoss => 'Przegrana';

  @override
  String get statsOutcomeDraw => 'Remis';

  @override
  String get statsAllModes => 'Wszystkie tryby';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'Gra';

  @override
  String get statsSelectMode => 'Tryb';

  @override
  String get statsRecentEmpty => 'Nie ma jeszcze partii';

  @override
  String rulesPlayers(int players) {
    return 'Gracze: $players.';
  }

  @override
  String rulesMode(String mode) {
    return 'Tryb: $mode.';
  }

  @override
  String get gamesModeClassic => 'Klasyka';

  @override
  String rulesDeck(String deck) {
    return 'Talia: $deck.';
  }

  @override
  String get gamesPokerModeHoldem => 'Texas Hold’em';

  @override
  String get rulesStakeNone => 'Bez stawki.';

  @override
  String get rulesDominoSeaPair => 'Dwa duble w jednym ruchu: jeśli masz duble obu otwartych końców, możesz dołożyć je razem — po jednym na każdy koniec.';

  @override
  String get rulesDominoSeaLone => 'Został na ręce sam kamień 0-0 — zapisuje się 25, sam 6-6 — 50. Zostały tylko 0-0 i 6-6 razem — zapisuje się 12.';

  @override
  String get rulesDominoSeaFast => 'Szybkie rozdanie: jeśli rozdanie zaczyna 6-6, przegrany dostaje dokładnie 50, jeśli 0-0 — 75. Zacząć od 6-6 lub 0-0 można tylko wtedy, gdy wszyscy przeciwnicy mają już zapis. Ryba w szybkim rozdaniu się nie liczy.';

  @override
  String get dominoPlayPair => 'Dwa duble';

  @override
  String get btEnableTitle => 'Bluetooth w pobliżu';

  @override
  String get btIntroText => 'Graj i pisz z osobami w pobliżu bez internetu. Telefony same się odnajdują.';

  @override
  String get btEnable => 'Włącz Bluetooth';

  @override
  String get btDisable => 'Wyłącz Bluetooth';

  @override
  String get btStarting => 'Włączanie Bluetooth…';

  @override
  String get btBlockedPermission => 'Potrzebny jest dostęp do Bluetooth. Pozwól aplikacji znajdować urządzenia w pobliżu, a na Androidzie także lokalizację: bez niej system nie pozwala szukać sąsiadów.';

  @override
  String get btBlockedOff => 'Bluetooth jest wyłączony. Włącz go w telefonie.';

  @override
  String get btBlockedUnsupported => 'Bluetooth jest niedostępny na tym urządzeniu.';

  @override
  String get btOpenSettings => 'Otwórz ustawienia';

  @override
  String get btSearching => 'Szukamy osób w pobliżu…';

  @override
  String get btSearchingHint => 'Poproś znajomego, aby otworzył aplikację i włączył tryb offline oraz Bluetooth.';

  @override
  String get btNearby => 'W pobliżu';

  @override
  String get btAway => 'Nie w pobliżu';

  @override
  String get btRoomEmpty => 'Wiadomości idą bezpośrednio z telefonu na telefon i są zapisywane tylko na nich.';

  @override
  String get btRoomAway => 'Tej osoby nie ma w pobliżu. Wiadomość zostanie wysłana, gdy się pojawi.';

  @override
  String get btOnLink => 'Na łączu';

  @override
  String get btRadioOffRoom => 'Bluetooth jest wyłączony. Włącz go na urządzeniu.';

  @override
  String get btRoomQueued => 'Ta osoba jest w pobliżu. Wiadomość wyjdzie, gdy otworzy się kanał.';

  @override
  String get btFriendWhenOnline => 'Zaproszenie wyjdzie, gdy połączysz się z internetem.';

  @override
  String get btDeleteChat => 'Usuń rozmowę';

  @override
  String get btPlay => 'Przez Bluetooth';

  @override
  String get btPlayBot => 'Z botem';

  @override
  String get btLobbyTitle => 'Gra przez Bluetooth';

  @override
  String get btLobbySearching => 'Szukamy przeciwnika w pobliżu…';

  @override
  String get btLobbyHint => 'Przeciwnik musi otworzyć tę samą grę i dotknąć „Przez Bluetooth”.';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'Gracze: $count z $max';
  }

  @override
  String get btLobbyStart => 'Rozpocznij grę';

  @override
  String btLobbyWaitHost(String name) {
    return 'Grę rozpocznie $name';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name szuka przeciwnika w innej grze';
  }

  @override
  String get btLobbyFailed => 'Nie udało się rozpocząć gry. Spróbuj ponownie.';

  @override
  String get btYou => 'Ty';

  @override
  String btPlayerLeft(String name) {
    return '$name opuszcza grę';
  }

  @override
  String btPlayerWaiting(String name) {
    return 'Utracono połączenie z $name. Czekamy…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name znów jest na łączach';
  }

  @override
  String btHostLeft(String name) {
    return 'Gra zamknięta: $name opuszcza grę';
  }

  @override
  String get btOfflineHint => 'Ze znajomymi w pobliżu możesz grać i pisać przez Bluetooth.';

  @override
  String get gameNewGame => 'Nowa gra';

  @override
  String get onlineOfferTitle => 'Tryb offline';

  @override
  String get onlineOfferBody => 'Włączony jest tryb offline: bez internetu dostępne są tylko Bluetooth i gry z botami.';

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
  String get onlineGoOnlineNoServer => 'Brak połączenia z serwerem.';

  @override
  String get petTitle => 'Pupil';

  @override
  String get petClassBase => 'Podstawowy';

  @override
  String get petClassSmart => 'Bystry';

  @override
  String get petClassCheerful => 'Wesoły';

  @override
  String get petClassCunning => 'Przebiegły';

  @override
  String get petClassBold => 'Śmiały';

  @override
  String get petStageChick => 'Pisklę';

  @override
  String get petStageAdult => 'Dorosły';

  @override
  String get petStageWise => 'Mądry';

  @override
  String petHealthValue(int health) {
    return 'Zdrowie: $health';
  }

  @override
  String get petMoodHealthy => 'Pupil jest żwawy i najedzony';

  @override
  String get petMoodTired => 'Pupil jest zmęczony';

  @override
  String get petMoodWeak => 'Pupil słabnie bez opieki';

  @override
  String get petBonusTitle => 'Bonus za wygraną';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'Partie: $progress ze 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'Złoto: $progress ze 100 ($gold)';
  }

  @override
  String get petClassHint => 'Klasa zależy od ulubionych gier: szachy i warcaby — bystry; kółko i krzyżyk oraz UNO — wesoły; dureń i poker — przebiegły; statki, nardy i domino — śmiały.';

  @override
  String get petFeedTitle => 'Karmienie';

  @override
  String get petFeedBronze => 'Brąz';

  @override
  String get petFeedSilver => 'Srebro';

  @override
  String get petFeedGold => 'Złoto';

  @override
  String get petFeedAction => 'Nakarm';

  @override
  String get petFeedConfirmTitle => 'Nakarmić pupila?';

  @override
  String get petFeedConfirmBronze => 'Wydać 1 brąz i trochę podnieść zdrowie?';

  @override
  String get petFeedConfirmSilver => 'Wydać 1 srebro i przywrócić zdrowie?';

  @override
  String get petFeedConfirmGold => 'Wydać 1 złoto: pauza głodu i wzrost bonusu?';

  @override
  String get petFeedSuccess => 'Pupil został nakarmiony';

  @override
  String get petFeedOffline => 'Bez sieci nie można karmić';

  @override
  String get petPeerHint => 'Klasa, etap i wygląd pupila tego gracza';

  @override
  String petFindBronze(String amount) {
    return 'Pupil znalazł $amount';
  }

  @override
  String petFindSilver(String amount) {
    return 'Pupil znalazł $amount';
  }

  @override
  String petFindGold(String amount) {
    return 'Pupil znalazł $amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'Pupil: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Sezonowe efekty tła';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => 'Uproszczona grafika';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'Włącz, aby ukryć śnieg, cząsteczki, lupę i ciężkie efekty. Wyłącz, aby znów pokazać sezonowe tło. Na słabszych urządzeniach włącza się sama';

  @override
  String get homeSeasonTitle => 'Sezon';

  @override
  String get homeSeasonSubtitle => 'Month wins and the seasonal reward';

  @override
  String get homeSeasonRewards => 'Season rewards ready to claim';

  @override
  String get seasonScreenTitle => 'Sezon';

  @override
  String get seasonWinter => 'Zima';

  @override
  String get seasonSpring => 'Wiosna';

  @override
  String get seasonSummer => 'Lato';

  @override
  String get seasonAutumn => 'Jesień';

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
  String get seasonClaimForWins => 'Odbierz za zwycięstwa';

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
  String get collectionSetSeasonal => 'Nagrody sezonowe';

  @override
  String collectionCardMetaSeasonal(String amount) {
    return 'Seasonal reward · showcase · +$amount';
  }

  @override
  String profileSeasonalBadge(int owned, int total) {
    return 'Nagrody sezonowe · $owned z $total';
  }

  @override
  String get seasonLoadFailed => 'Nie udało się wczytać sezonu';
}
