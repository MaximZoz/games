import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'Hjem';

  @override
  String get navProfile => 'Profil';

  @override
  String get navFriends => 'Venner';

  @override
  String get navChats => 'Chats';

  @override
  String get navGames => 'Spil';

  @override
  String get navSettings => 'Indstillinger';

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLanguageSystem => 'Systemstandard';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeLight => 'Lyst';

  @override
  String get settingsThemeDusk => 'Skumring';

  @override
  String get settingsThemeNight => 'Nat';

  @override
  String get settingsThemeLightHint => 'Lys baggrund, sort tekst';

  @override
  String get settingsThemeDuskHint => 'Varm mørk baggrund';

  @override
  String get settingsThemeNightHint => 'Kølig mørk baggrund';

  @override
  String get settingsThemeNeon => 'Neon';

  @override
  String get settingsThemeNeonHint => 'Cyberpunk: cyan og magenta';

  @override
  String get settingsThemeLocked => 'Låst — køb temaet først';

  @override
  String get settingsThemeNeedPurchase => 'Køb Neon-temaet først';

  @override
  String get settingsThemeBuyOffline => 'Et tema kan kun købes online';

  @override
  String get settingsSoundTitle => 'Lyd';

  @override
  String get settingsSoundSubtitle => 'Spil og notifikationer';

  @override
  String get settingsSoundGames => 'Spil';

  @override
  String get settingsSoundNotifications => 'Notifikationer';

  @override
  String get settingsSoundTurn => 'Tur';

  @override
  String get settingsHapticsTitle => 'Vibration';

  @override
  String get settingsHapticsSubtitle => 'Tryk, sejr, givning og notifikationer';

  @override
  String get settingsGamepadTitle => 'Controller';

  @override
  String get settingsGamepadSubtitle => 'Gamepad til menuer og partier';

  @override
  String settingsGamepadConnected(String name) {
    return 'Forbundet: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'Ingen gamepad. Tilslut en controller og tryk på en knap.';

  @override
  String get settingsGamepadGenericName => 'Controller';

  @override
  String get settingsGamepadHelpNavigate => 'Navigation';

  @override
  String get settingsGamepadHelpConfirm => 'Vælg';

  @override
  String get settingsGamepadHelpBack => 'Tilbage';

  @override
  String get settingsGamepadHelpTabs => 'Faner';

  @override
  String get settingsGamepadHelpPlay => 'Markør på bræt og hånd: dam, kryds og bolle, sænk skibene, durak, uno, poker og backgammon';

  @override
  String get settingsGamepadHelpCards => 'Kort';

  @override
  String get settingsGamepadHelpKeyboard => 'Tastatur';

  @override
  String get settingsGamepadHelpBalance => 'Saldo';

  @override
  String get settingsGamepadHelpLogout => 'Log ud';

  @override
  String get settingsGamepadHelpPage => 'Side';

  @override
  String get settingsGamepadLayoutXbox => 'Xbox-layout';

  @override
  String get settingsGamepadLayoutPlayStation => 'PlayStation-layout';

  @override
  String get settingsGamepadLayoutNintendo => 'Nintendo-layout';

  @override
  String get gamepadKeyboardTitle => 'Tastatur';

  @override
  String get gamepadKeyboardSpace => 'Mellemrum';

  @override
  String get gamepadLegendConfirm => 'Vælg';

  @override
  String get gamepadLegendBack => 'Tilbage';

  @override
  String get gamepadLegendTabs => 'Faner';

  @override
  String get gamepadLegendCycle => 'Skift';

  @override
  String gamepadConnectedSnack(String name) {
    return 'Controller forbundet: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'Netværkstilstand';

  @override
  String get settingsOfflineModeSubtitle => 'Offline: spil med det samme mod en bot, uden indsatser og belønninger, uden chats og venner. Køb gemmes og anvendes i online-tilstand. Online — når der er internet eller efter brugerindstilling.';

  @override
  String get settingsModeOnline => 'Online';

  @override
  String get settingsModeOffline => 'Offline';

  @override
  String get gamesAlternateStartsHint => 'På skift hvem der starter partiet';

  @override
  String get rulesAlternateStarts => 'Hvem der trækker først skifter fra parti til parti.';

  @override
  String get offlineBadgeTooltip => 'Offline-tilstand';

  @override
  String get offlineBadgeNoLink => 'Ingen forbindelse';

  @override
  String get offlineBadgeCanGoOnline => 'Der er forbindelse — du kan gå online';

  @override
  String get offlineModePopupTitle => 'Offline-tilstand';

  @override
  String get offlineModePopupBody => 'Offline-tilstand er slået til. Spil mod en bot uden indsatser og belønninger. Chats, venner og lobby er skjult. Køb anvendes i online-tilstand.';

  @override
  String get offlineModePopupSettings => 'Indstillinger';

  @override
  String get offlineModeOfferBody => 'Ingen internetforbindelse, eller den er meget langsom. Du kan slå offline-tilstand til og spille mod en bot.';

  @override
  String get offlineModeOfferAction => 'Gå offline';

  @override
  String get serverUnreachableTitle => 'Ingen forbindelse til serveren';

  @override
  String get serverUnreachableBody => 'Kan ikke få forbindelse til serveren. Tjek internettet og prøv igen, eller skift til offline-tilstand.';

  @override
  String get serverUnreachableGoOffline => 'Gå offline';

  @override
  String get serverUnreachableStillDown => 'Der er stadig ingen forbindelse.';

  @override
  String get serverReachableAgain => 'Forbindelsen til serveren er genoprettet.';

  @override
  String get offlineOnlineOnlyHint => 'Tilgængelig i online-tilstand';

  @override
  String get gamesPlay => 'Spil';

  @override
  String get offlineGameTitle => 'Spil mod bot';

  @override
  String get offlineGameHint => 'Uden indsatser og belønninger · kun offline';

  @override
  String get offlineBotWon => 'Bot vandt';

  @override
  String get offlineBotThinking => 'Bot tænker…';

  @override
  String get offlinePlayAgain => 'Nyt spil';

  @override
  String offlineBotName(int n) {
    return 'Bot $n';
  }

  @override
  String get durakActionTake => 'Tag';

  @override
  String get durakActionAll => 'Alle';

  @override
  String get durakActionDone => 'Færdig';

  @override
  String get durakActionBito => 'Slået';

  @override
  String get durakHintDefend => 'Forsvar dig';

  @override
  String get durakHintDefendOrTransfer => 'Forsvar dig eller overfør';

  @override
  String get durakHintOpponentDefends => 'Modstanderen forsvarer';

  @override
  String get durakHintThrowInFirst => 'Læg kort (maks. 5 i første slag)';

  @override
  String get durakHintThrowIn => 'Læg kort eller vent på forsvaret';

  @override
  String get durakHintOpponentThrows => 'Modstanderen lægger på';

  @override
  String get durakHintTakeFollow => 'Læg efter tag eller tryk «Færdig»';

  @override
  String get durakHintOpponentTakeFollow => 'Modstanderen kan lægge efter tag';

  @override
  String get durakHintBito => 'Læg en kort eller sig «Slået»';

  @override
  String get durakHintOpponentBito => 'Modstanderen lægger på eller siger «Slået»';

  @override
  String get durakHintYourAttack => 'Din tur — angrib';

  @override
  String get durakHintOpponentAttack => 'Modstanderen angriber';

  @override
  String get durakHintYouLost => 'Du tabte — du er narren';

  @override
  String get durakHintDrawAllOut => 'Uafgjort — alle er ude';

  @override
  String get durakHintYouFinished => 'Du er ude — venter på slutningen';

  @override
  String get durakFirstLeadYou => 'Du går først';

  @override
  String get durakFirstLeadOpponent => 'Modstanderen går først';

  @override
  String get durakFirstLeadBot => 'Botten går først';

  @override
  String durakFirstLeadOf(String name) {
    return '$name går først';
  }

  @override
  String get durakFirstLeadReason => 'Laveste trumf';

  @override
  String get shopPurchaseQueued => 'Køb gemt — anvendes i online-tilstand';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — køb anvendt';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — køb ikke anvendt: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'Beskeder kun fra venner';

  @override
  String get settingsFriendsOnlySubtitle => 'Ikke-venner kan kun sende emojis. Ved spam, bloker brugeren midlertidigt.';

  @override
  String get settingsNotifications => 'Notifikationer';

  @override
  String get settingsPushChat => 'Chat';

  @override
  String get settingsPushFriends => 'Venner';

  @override
  String get settingsPushGames => 'Spil';

  @override
  String get settingsPushRewards => 'Belønninger';

  @override
  String settingsAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appUpdateTitle => 'Opdatering tilgængelig';

  @override
  String get appUpdateBody => 'En ny version af appen er tilgængelig. Opdater for at fortsætte.';

  @override
  String get appUpdateWhatsNew => 'Nyheder';

  @override
  String get appUpdateOk => 'Opdater';

  @override
  String get appUpdateLaterBanner => 'Vi opdaterer appen efter dette spil';

  @override
  String get loginTitle => 'Log ind';

  @override
  String get loginSubtitle => 'Indtast e-mail eller brugernavn og adgangskode';

  @override
  String get loginEmailLabel => 'E-mail eller brugernavn';

  @override
  String get loginPasswordLabel => 'Adgangskode';

  @override
  String get loginSubmit => 'Log ind';

  @override
  String get loginNoAccount => 'Ingen konto? Tilmeld dig';

  @override
  String get loginEmailRequired => 'Indtast e-mail eller brugernavn';

  @override
  String get loginPasswordRequired => 'Indtast adgangskode';

  @override
  String get loginTooltip => 'Log ind';

  @override
  String get logoutTooltip => 'Log ud';

  @override
  String get registerTitle => 'Tilmeld dig';

  @override
  String get registerSubtitle => 'Opret en konto for at spille';

  @override
  String get registerNameLabel => 'Navn (brugernavn)';

  @override
  String get registerEmailLabel => 'E-mail';

  @override
  String get registerPasswordLabel => 'Adgangskode';

  @override
  String get registerSubmit => 'Tilmeld dig';

  @override
  String get registerHaveAccount => 'Har du allerede en konto? Log ind';

  @override
  String get registerNameRequired => 'Indtast et navn';

  @override
  String get registerNameNoSpaces => 'Navnet må ikke indeholde mellemrum';

  @override
  String get registerNameMax => 'Maks. 20 tegn';

  @override
  String get registerNameHint => 'Op til 20 tegn';

  @override
  String get registerEmailRequired => 'Indtast e-mail';

  @override
  String get registerEmailInvalid => 'Ugyldig e-mail';

  @override
  String get registerPasswordHint => 'Mindst 6 tegn';

  @override
  String get registerPasswordMin => 'Adgangskoden skal være mindst 6 tegn';

  @override
  String get commonCancel => 'Annuller';

  @override
  String get commonSave => 'Gem';

  @override
  String get commonDelete => 'Slet';

  @override
  String get commonEdit => 'Rediger';

  @override
  String get commonReply => 'Svar';

  @override
  String get commonSend => 'Send';

  @override
  String get commonClose => 'Luk';

  @override
  String get openInApp => 'Åbn i appen';

  @override
  String get commonRetry => 'Prøv igen';

  @override
  String get commonLoading => 'Indlæser…';

  @override
  String get commonError => 'Fejl';

  @override
  String get commonOnline => 'online';

  @override
  String get commonOffline => 'offline';

  @override
  String get commonOnlineCap => 'Online';

  @override
  String get commonUser => 'Bruger';

  @override
  String get commonPlayer => 'Spiller';

  @override
  String get commonAboutMe => 'Om mig';

  @override
  String get commonBack => 'Tilbage';

  @override
  String get commonAccept => 'Accepter';

  @override
  String get commonDecline => 'Afvis';

  @override
  String get commonCreating => 'Opretter…';

  @override
  String get commonSearching => 'Søger…';

  @override
  String get commonInsufficientCoins => 'Ikke nok mønter';

  @override
  String get commonNotFound => 'Ikke fundet';

  @override
  String get commonServerErrorShort => 'Serverfejl';

  @override
  String get commonForbidden => 'Adgang nægtet';

  @override
  String get commonUserBlocked => 'Brugeren er blokeret';

  @override
  String get commonUserNotFound => 'Brugeren blev ikke fundet';

  @override
  String get commonGenericError => 'Noget gik galt. Prøv igen.';

  @override
  String get apiErrWrongGameType => 'Forkert spiltype';

  @override
  String get apiErrWrongGameTypeOrState => 'Forkert spiltype eller tilstand';

  @override
  String get apiErrLobbyFull => 'Lobbyen er fuld';

  @override
  String get apiErrBadState => 'Ugyldig spillestatus';

  @override
  String get apiErrIllegalMove => 'Ulovligt træk';

  @override
  String get apiErrUnknownMoveType => 'Ukendt træktype';

  @override
  String get apiErrNoOpponents => 'Ingen modstandere';

  @override
  String get apiErrNoOpponentsRematch => 'Ingen modstandere til revanche';

  @override
  String get apiErrAlreadyInLobby => 'Du er allerede i denne lobby';

  @override
  String get apiErrGameNotActive => 'Spillet er ikke aktivt';

  @override
  String get apiErrNotInBattle => 'Ikke i kampfasen';

  @override
  String get apiErrNotInSetup => 'Ikke i opstillingsfasen';

  @override
  String get apiErrAlreadyReady => 'Du er allerede klar';

  @override
  String get apiErrAlreadyForfeited => 'Du har allerede givet op';

  @override
  String get apiErrYouHaveForfeited => 'Du har givet op';

  @override
  String get apiErrNoDrawOffer => 'Der er intet uafgjort-tilbud';

  @override
  String get apiErrDrawOnlyPvp => 'Uafgjort er kun mod en spiller';

  @override
  String get apiErrDrawOnly1v1 => 'Uafgjort er kun i 1 mod 1';

  @override
  String get apiErrDrawVsBot => 'Uafgjort er ikke tilgængeligt mod en bot';

  @override
  String get apiErrDrawMultiplayer => 'Uafgjort er ikke tilgængeligt i multiplayer';

  @override
  String get apiErrDeck24TwoPlayers => 'Kortspil med 24 kort er kun til 2 spillere';

  @override
  String get apiErrDeck52ThreeOrFour => 'Kortspil med 52 kort kræver 3 eller 4 spillere';

  @override
  String get apiErrAccountFrozen => 'Kontoen er frosset';

  @override
  String get apiErrTurnTimeInvalid => 'Træktiden skal være 0, 20, 60 eller 600 sekunder';

  @override
  String get timeJustNow => 'lige nu';

  @override
  String get timeYesterday => 'i går';

  @override
  String timeMinutesAgo(int count) {
    return '$count min. siden';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count t. siden';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count d. siden';
  }

  @override
  String get timeWeekAgo => 'en uge siden';

  @override
  String timeWeeksAgo(int count) {
    return '$count ug. siden';
  }

  @override
  String get timeMonthAgo => 'en måned siden';

  @override
  String timeMonthsAgo(int count) {
    return '$count md. siden';
  }

  @override
  String get timeYearAgo => 'et år siden';

  @override
  String timeYearsAgo(int count) {
    return '$count år siden';
  }

  @override
  String get weekdaySun => 'Søn';

  @override
  String get weekdayMon => 'Man';

  @override
  String get weekdayTue => 'Tir';

  @override
  String get weekdayWed => 'Ons';

  @override
  String get weekdayThu => 'Tor';

  @override
  String get weekdayFri => 'Fre';

  @override
  String get weekdaySat => 'Lør';

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'Maj';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Aug';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Okt';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dec';

  @override
  String get homeAchievements => 'Præstationer';

  @override
  String get homeAchievementsSubtitle => 'Dine spilleresultater';

  @override
  String get homeAchievementsRewards => 'Belønninger klar til at hente';

  @override
  String get homeCoins => 'Mønter';

  @override
  String get homeCoinsSubtitle => 'Saldo og belønninger';

  @override
  String get homeCoinsDailyReward => 'Daglig loginbelønning tilgængelig';

  @override
  String get homeItems => 'Genstande';

  @override
  String get homeItemsInventory => 'Dit inventar';

  @override
  String get homeItemsGifted => 'Nogen har givet dig en samling';

  @override
  String get homeItemsIncome => 'Samlingsindtægt klar til at hente';

  @override
  String get homeShop => 'Butik';

  @override
  String get homeShopSubtitle => 'Emoji, indsatser, samlinger, temaer';

  @override
  String get gamesTitle => 'Spil';

  @override
  String get gamesFindMatch => 'Find et spil';

  @override
  String get gamesMyTurn => 'Din tur';

  @override
  String get gamesWaiting => 'Venter';

  @override
  String get gamesLobbyTab => 'Lobby';

  @override
  String get gamesTicTacToe => 'Kryds og bolle';

  @override
  String get gamesDurak => 'Durak';

  @override
  String get gamesBattleship => 'Battleship';

  @override
  String get gamesBattleshipRandomPlace => 'Place randomly';

  @override
  String get gamesBattleshipConfirmPlace => 'Ready';

  @override
  String get gamesBattleshipRotate => 'Roter';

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
    return '$name: $sunk sænket, $left tilbage';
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
  String get gamesNardy => 'Backgammon';

  @override
  String get gamesNardyModeShort => 'Kort';

  @override
  String get gamesNardyModeLong => 'Lang';

  @override
  String get gamesCheckers => 'Dam';

  @override
  String get gamesCheckersModeRussian => 'Russisk';

  @override
  String get gamesCheckersModeEnglish => 'Engelsk';

  @override
  String get gamesCheckersModeGiveaway => 'Givspil';

  @override
  String get gamesCheckersModeCorners => 'Hjørner';

  @override
  String get gamesChess => 'Skak';

  @override
  String get gamesDomino => 'Domino';

  @override
  String get gamesDominoModeKozel => 'Geden';

  @override
  String get gamesDominoModeClassic => 'Klassisk';

  @override
  String get gamesDominoModeSea => 'Hav';

  @override
  String get rulesDominoDeal => 'Alle får 7 brikker. Ved 2 eller 3 ligger resten i bunken; ved 4 er bunken tom.';

  @override
  String get rulesDominoOpen => 'Første runde starter med laveste dobbelt fra 1-1 til 6-6, derefter 0-0. Uden dobbelt starter højeste brik, og den skal lægges.';

  @override
  String get rulesDominoPlay => 'Læg en brik mod en åben ende med samme tal. En dobbelt i enden ændrer ikke tallet.';

  @override
  String get rulesDominoDraw => 'Kan du ikke lægge, træk én ad gangen, til du kan, eller bunken er tom. Sidste brik må tages. Kan du stadig ikke, pas.';

  @override
  String get rulesDominoScore => 'Ved rundens slut skriver hver summen af de brikker, der er tilbage. Den der går ud skriver 0. Til 101: den der når det, er geden og taber.';

  @override
  String get rulesDominoFish => 'Fisk: bunken er tom, og ingen kan lægge. Den unikt laveste sum er 0, de andre skriver deres. Er minimum fælles, skriver alle.';

  @override
  String get rulesDominoMatch => 'Krydser flere 101 i samme runde, er højeste score geden. Vindere har laveste score. Er alle lige, er det uafgjort.';

  @override
  String get rulesDominoOffline => 'Offline: dig og bots. Botten tæller tal og kigger ikke i skjulte hænder.';

  @override
  String rulesDominoMode(String mode) {
    return 'Tilstand: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'To eller tre spillere får 7 brikker, fire får 5. Resten er bunken.';

  @override
  String get rulesDominoClassicOpen => 'Første runde åbnes med dobbelt 6, så blank, så lavere dobler. Uden dobbelt skal den højeste brik.';

  @override
  String get rulesDominoClassicScore => 'Den der går ud skriver modstandernes øjne. Først til 100 vinder.';

  @override
  String get rulesDominoClassicFish => 'Ved fisk skriver den unikt letteste hånd forskellen mod hver anden. Delt minimum giver intet.';

  @override
  String get rulesDominoClassicMatch => 'Delt højeste score deler sejren. Er alle lige, er det uafgjort.';

  @override
  String get rulesDominoSeaSame => 'Deling, åbning og træk som i Geden. Kæden har to ender.';

  @override
  String get rulesDominoSeaScore => 'Kun rundens taber skriver point – den, der har flest øjne tilbage. Er de to, skriver ingen. Under 25 skrives intet.';

  @override
  String get rulesDominoSeaWipe => 'Har to spillere 25 eller mere, skriver ingen den runde.';

  @override
  String get rulesDominoSeaBlank => 'At gå ud med 0-0 afslutter kampen med det samme: geden er den, der har flest øjne tilbage, uanset stillingen.';

  @override
  String get rulesDominoSeaSix => 'At gå ud med 6-6 giver taberen 100 og nulstiller lukkerens kamppoint.';

  @override
  String get rulesDominoSeaMatch => 'Kampen går til 125. Den der når det taber.';

  @override
  String get dominoBoneyard => 'Bunke';

  @override
  String get dominoChooseEnd => 'Vælg en ende';

  @override
  String get dominoFish => 'Fisk';

  @override
  String get dominoYouGoat => 'Du er geden';

  @override
  String dominoGoatNamed(String name) {
    return 'Geden — $name';
  }

  @override
  String get dominoLeft => 'Venstre';

  @override
  String get dominoRight => 'Højre';

  @override
  String get gamesChessModeClassic => 'Klassisk';

  @override
  String get gamesChessModeRapid => 'Hurtig';

  @override
  String get gamesChessModeBlitz => 'Lyn';

  @override
  String get gamesChessModeBullet => 'Kugle';

  @override
  String get chessPieceQueen => 'Dronning';

  @override
  String get chessPieceRook => 'Tårn';

  @override
  String get chessPieceBishop => 'Løber';

  @override
  String get chessPieceKnight => 'Springer';

  @override
  String get chessPromotionTitle => 'Bondeforvandling';

  @override
  String get chessDrawStalemate => 'Remis: pat';

  @override
  String get chessDrawInsufficient => 'Remis: utilstrækkeligt materiale';

  @override
  String get chessDrawRepetition => 'Remis: tredobbelt stillingsgentagelse';

  @override
  String get chessDrawFiftyMove => 'Remis: 50-træks-reglen';

  @override
  String get chessCheck => 'Skak';

  @override
  String get rulesCheckersPlayers => 'Spillere: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'Tilstand: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'Bræt 8×8. To spillere.';

  @override
  String get rulesCheckersPlay => 'Slag er pligt. Dame og brik skal fortsætte, så længe et nyt hop er muligt fra landingsfeltet — man må ikke stoppe midt i. Er der flere retninger, må du vælge en hvilken som helst, ikke nødvendigvis den længste. En brik på sidste række bliver dame.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'Russisk dam: 12 brikker hver på mørke felter. Bønder går skråt frem og slår frem og tilbage. Damer flyver frit. Slag er pligt: du skal fortsætte hvis det kan, men må vælge en hvilken som helst retning — ikke nødvendigvis den længste. Vind ved at slå alle brikker eller efterlade modstanderen uden træk.';

  @override
  String get rulesCheckersPlayEnglish => 'Engelsk dam: 12 brikker hver. Bønder går og slår kun skråt frem. Damer går ét felt skråt i alle retninger. Slag er pligt. Vind ved at slå alle brikker eller efterlade modstanderen uden træk.';

  @override
  String get rulesCheckersPlayGiveaway => 'Givspil: samme træk som russisk dam, men målet er omvendt — afgive alle brikker eller stå uden træk. Slag er stadig pligt.';

  @override
  String get rulesCheckersPlayCorners => 'Hjørner: brikkerne starter i modsatte hjørner. Gå til et ledigt nabofelt vandret eller lodret, eller hop over en hvilken som helst brik uden at fjerne den. Målet er at flytte alle sine brikker til modstanderens hjørne.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'En brik, der har forladt sit start-hjørne, må ikke vende tilbage dertil.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'Brikker, der stadig er i hjemmet, skal forlade det inden for spillerens første 25 træk.';

  @override
  String get rulesCheckersDrawRussian => 'Remis, hvis stillingen gentages tre gange, eller 15 træk fra hver side ikke giver fremgang: intet slag, intet bondetræk og ingen forvandling.';

  @override
  String get rulesCheckersDrawEnglish => 'Remis, hvis stillingen gentages tre gange, hvis 40 træk fra hver side sker uden slag og bondetræk, eller der kun er én dame på hver side.';

  @override
  String get rulesCheckersDrawGiveaway => 'Remis, hvis stillingen gentages tre gange, eller 15 træk fra hver side i giv-væk ikke giver fremgang: intet slag, intet bondetræk og ingen forvandling.';

  @override
  String get rulesCheckersDrawCorners => 'Remis, hvis stillingen gentages tre gange, eller 25 træk fra hver side ikke lægger en brik i målhjørnet.';

  @override
  String get rulesChessPlayers => 'Spillere: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'Tilstand: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'Bræt 8×8. Hver side har konge, dronning, to tårne, to løbere, to springere og otte bønder. Hvid starter. Almindelige træk, en passant, forvandling og rokade. Sejr ved mat eller opgivelse.';

  @override
  String get rulesChessDrawClassic => 'Remis ved pat, tredobbelt gentagelse, 50-træksreglen, for lidt materiale eller aftale.';

  @override
  String get rulesChessClockClassic => 'Ur: 60+0 — 60 minutter til hele partiet, uden tillæg.';

  @override
  String get rulesChessClockRapid => 'Ur: 10+0 — 10 minutter til hele partiet, uden tillæg.';

  @override
  String get rulesChessClockBlitz => 'Ur: 5+0 — 5 minutter til hele partiet, uden tillæg.';

  @override
  String get rulesChessClockBullet => 'Ur: 3+2 — 3 minutter plus 2 sekunder pr. træk.';

  @override
  String get checkersDrawRepetition => 'Remis — stillingen gentaget tre gange';

  @override
  String get checkersDrawNoProgress => 'Remis — træk fører ikke til sejr';

  @override
  String get checkersDrawInsufficient => 'Remis — ikke materiale nok til sejr';

  @override
  String get rulesNardyTitle => 'Backgammon — regler';

  @override
  String get rulesNardyPlayers => 'Spillere: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'Tilstand: $mode.';
  }

  @override
  String get rulesNardyIntro => 'Bræt med 24 punkter, 15 brikker hver. To terninger: én brik summen eller to brikker øjnene.';

  @override
  String get rulesNardyPlayShort => 'Kort backgammon: I går mod hinanden og må slå ensomme brikker. En slået brik går på barren og skal ind igen. Når alle er i hjemmet, tager I dem af.';

  @override
  String get rulesNardyPlayLong => 'Langt backgammon: begge starter fra samme hoved og går samme vej. Højst én brik forlader hovedet pr. tur. Slag er ikke tilladt. Når alle er i hjemmet, tager I dem af.';

  @override
  String get rulesNardyWin => 'Den, der først tager alle brikker af, vinder.';

  @override
  String get rulesNardySixPrime => 'Du må ikke lukke seks felter i træk, før mindst én af modstanderens brikker er kommet forbi.';

  @override
  String get nardyRoll => 'Slå';

  @override
  String get nardySkipTurn => 'Spring turen over';

  @override
  String get nardyUndoMove => 'Fortryd';

  @override
  String get nardyDoneTurn => 'Færdig';

  @override
  String get nardyAutoConfirm => 'Autobekræft';

  @override
  String get nardyAutoConfirmHint => 'Giv turen videre automatisk efter alle træk';

  @override
  String get nardyLayoutToggle => 'Skift opstilling';

  @override
  String get nardyNoMoves => 'Ingen træk';

  @override
  String get nardyYourRoll => 'Dit slag';

  @override
  String get nardyPipsShort => 'Tilbage:';

  @override
  String get nardyYouWonMars => 'Du vandt — gammon!';

  @override
  String get nardyYouLostMars => 'Nederlag — gammon';

  @override
  String get rulesNardyOfflineBot => 'Offline: parti mod botten.';

  @override
  String rulesUnoPlayers(int players) {
    return 'Spillere: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'Spil mod en bot uden tidsgrænse pr. tur.';

  @override
  String get rulesUnoIntro => 'Hver spiller får 7 kort. Spil et kort i samme farve eller samme rang (tal eller samme handling).';

  @override
  String get rulesUnoPlay => 'Spring over — den næste mister turen. Retningsskift med to spillere virker som spring over. +2 stables kun på +2 og +4 kun på +4: straffen lægges sammen (to +2 betyder, at næste trækker 4). +2 må ikke lægges på +4. Den, der ikke stabler, trækker hele bunken og mister turen. To ens ikke-sorte kort (f.eks. to gule 8) kasseres sammen: spil ét, så følger tvillingen automatisk med.';

  @override
  String get rulesUnoWild => 'Et sort kort sætter en ny farve. Efter +4 trækker den næste 4 kort eller spiller endnu et +4.';

  @override
  String get rulesUnoDraw => 'I din tur må du trække et kort, også selv om du har et, der passer. Passer det trukne, kan du spille det med det samme eller beholde det og passe.';

  @override
  String get rulesUnoWin => 'To spillere til 100, 3+ til 200. En runde vindes ved at tømme hånden.';

  @override
  String get rulesUnoCall => 'Når ét kort er tilbage, tryk straks på “Uno!”. Modstandere kan først fange dig for glemt Uno efter ét sekund — så trækker du 2 kort.';

  @override
  String get rulesUnoScoring => 'Den, der først tømmer hånden, vinder runden og får point for modstandernes kort: tal efter værdi, handlinger 20, sorte 50. To spillere til 100, 3+ til 200.';

  @override
  String get unoColorRed => 'Rød';

  @override
  String get unoColorYellow => 'Gul';

  @override
  String get unoColorGreen => 'Grøn';

  @override
  String get unoColorBlue => 'Blå';

  @override
  String get unoDraw => 'Træk';

  @override
  String get unoKeep => 'Behold';

  @override
  String get unoSayUno => 'Uno!';

  @override
  String get unoChallengeUno => 'Udfordr Uno';

  @override
  String get unoChallengeWd4 => 'Udfordr +4';

  @override
  String get unoChooseColor => 'Vælg en farve';

  @override
  String get unoDrawPile => 'Trækbunke';

  @override
  String get unoDiscardPile => 'Aflægningsbunke';

  @override
  String unoCardsCount(int count) {
    return 'Kort: $count';
  }

  @override
  String unoScore(int score) {
    return 'Point: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return 'Runde $round · til $target';
  }

  @override
  String get unoYourTurn => 'Din tur';

  @override
  String get unoWaitingTurn => 'Modstanderens tur';

  @override
  String get unoChooseColorHint => 'Vælg en farve til jokeren';

  @override
  String get unoWd4Hint => 'Træk strafkortene eller spil et magen til';

  @override
  String get unoDrawnHint => 'Spil det trukne kort eller behold det';

  @override
  String get unoPlayHint => 'Spil et kort eller træk fra bunken';

  @override
  String get unoDrawHint => 'Du kan trække et kort fra bunken';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count kort',
      one: '+$count kort',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'Du vandt kampen!';

  @override
  String get unoYouLost => 'Kampen er slut';

  @override
  String get unoYouLostTimeout => 'Du tabte på tid';

  @override
  String unoWinner(String name) {
    return 'Vinder: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name vinder runden';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'Næste';

  @override
  String get unoRoundScoresTitle => 'Rundepoint';

  @override
  String get unoDirectionClockwise => 'Med uret';

  @override
  String get unoDirectionCounterclockwise => 'Mod uret';

  @override
  String get unoErrStackSameOnly => 'På +2 må kun +2 lægges, på +4 kun +4. +2 på +4 er ikke tilladt.';

  @override
  String get unoErrCatchTooEarly => 'Vent et sekund — de kan stadig sige Uno.';

  @override
  String get unoErrCallTooLate => 'Du kan ikke længere sige Uno. Næste spiller har allerede trukket.';

  @override
  String get gamesInDevelopment => 'Under udvikling';

  @override
  String rulesPokerPlayers(int players) {
    return 'Spillere: $players.';
  }

  @override
  String get rulesPokerIntro => 'Texas Hold’em. Hver spiller får 2 hulkort; 5 fælleskort lægges på bordet.';

  @override
  String get rulesPokerPlay => 'Indsatserunder: preflop, flop, turn og river. Fold, call, bet eller raise.';

  @override
  String get rulesPokerWin => 'Den bedste femkorts-hånd (hul + fælles) vinder, eller den sidste spiller efter folds.';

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
  String get rulesPokerTable => 'Bordet spilles, indtil én spiller har alle jetoner. Blinds stiger hver 6.–8. hånd (heads-up 8, 3-max 7, 4-max 6). Vinderen tager hele indsats-potten; de andre mister deres indsats.';

  @override
  String get gamesRules => 'Regler';

  @override
  String get gamesRulesTitle => 'Spilleregler';

  @override
  String get gamesCreate => 'Opret spil';

  @override
  String get gamesJoin => 'Deltag';

  @override
  String get gamesOpponentTurn => 'Modstanderens tur';

  @override
  String get gamesCurrentGame => 'Aktuelt spil';

  @override
  String get gamesInvitedYou => 'Du blev inviteret';

  @override
  String get gamesTurnTime => 'Tid pr. tur';

  @override
  String get gamesGridSize => 'Gitterstørrelse';

  @override
  String get gamesSwapSides => 'Sideskift';

  @override
  String get gamesNoCenter => 'Ingen start i midten';

  @override
  String get gamesObservation => 'Kigger med';

  @override
  String get gamesObservationHint => 'Du kan se med til spillet er slut';

  @override
  String get gamesFinishCurrentFirst => 'Afslut dit nuværende spil først';

  @override
  String get gamesVariantClassic => 'Klassisk';

  @override
  String get gamesVariantGomoku => 'Gomoku';

  @override
  String get gamesVariantUltimate => 'Ultimate';

  @override
  String get gamesVariantMulti3 => '3 spillere';

  @override
  String get gamesVariantMulti4 => '4 spillere';

  @override
  String get gamesDurakModePodkidnoi => 'Efterslag';

  @override
  String get gamesDurakModePerevodnoi => 'Overførsel';

  @override
  String get gamesDurakDeck24 => '24 kort';

  @override
  String get gamesDurakDeck36 => '36 kort';

  @override
  String get gamesDurakDeck52 => '52 kort';

  @override
  String rulesDurakMode(String mode) {
    return 'Tilstand: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'Spillere: $players. Kortspil: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'Spil mod en bot uden indsats eller tid.';

  @override
  String get rulesDurakAttack => 'Angriberen lægger kort; forsvareren slår dem (samme farve højere, eller trumf). Trumf slås kun af højere trumf.';

  @override
  String get rulesDurakBeat => 'Når alle kort er slået, siger angriberen «Slået», og kortene går i bunken. Ellers tager forsvareren alt fra bordet.';

  @override
  String get rulesDurakLoser => 'Taberen er den, der har kort tilbage til sidst — «narren». Der er én vinder, som tager den resterende pulje. Hvis nogen forlader partiet, deles indsatsen ligeligt mellem dem, der er tilbage. Ved start satser alle det samme.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'Spillere $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Lobby $name';
  }

  @override
  String get lobbyMatchmake => 'Lobby';

  @override
  String get lobbyPrivateGame => 'Privat spil';

  @override
  String get lobbySearchingOpponent => 'Leder efter modstander…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'Søger dette spil: $count';
  }

  @override
  String get lobbyWaitingJoin => 'Venter på, at nogen trykker på »Find et spil« eller »Deltag«';

  @override
  String get lobbyInviteTitle => 'Spilinvitation';

  @override
  String get lobbyInvitedToPlay => 'Du blev inviteret til at spille';

  @override
  String get lobbyEnterGame => 'Gå ind i spillet';

  @override
  String get lobbyGone => 'Lobby er ikke længere tilgængelig';

  @override
  String get lobbyInvite => 'Inviter';

  @override
  String get lobbyInviteSent => 'Invitation sendt';

  @override
  String get lobbyCopyLink => 'Del spil-link';

  @override
  String get lobbyLinkCopied => 'Link kopieret';

  @override
  String get lobbyNoFriendsOnline => 'Ingen venner online. Del spil-linket ovenfor, eller vent til venner kommer online.';

  @override
  String get gameBot => 'Bot';

  @override
  String get gameOpponent => 'Modstander';

  @override
  String get gameYou => 'Dig';

  @override
  String get gameYouWon => 'Du vandt!';

  @override
  String get gameYouWonShort => 'Du vandt';

  @override
  String get gameYouLost => 'Du tabte';

  @override
  String get gameYouWonOpponentLeft => 'Du vandt — modstanderen forlod';

  @override
  String get gameYouWonOpponentTimeout => 'Du vandt — modstanderen løb tør for tid';

  @override
  String get gameDraw => 'Uafgjort';

  @override
  String get gameExitTitle => 'Forlad spillet';

  @override
  String get gameExitConfirm => 'Hvis du forlader, taber du. Forlad alligevel?';

  @override
  String get gameStay => 'Bliv';

  @override
  String get gameLeave => 'Forlad';

  @override
  String get gameSurrender => 'Opgiv';

  @override
  String get gameSurrenderTitle => 'Opgiv?';

  @override
  String get gameSurrenderConfirm => 'Du taber partiet og indsatsmønterne.';

  @override
  String get gameOfferDraw => 'Tilbyd remis';

  @override
  String get gameFlipBoard => 'Vend brættet';

  @override
  String get gameReviewStart => 'Til partiets start';

  @override
  String get gameReviewPrev => 'Et træk tilbage';

  @override
  String get gameReviewNext => 'Et træk frem';

  @override
  String get gameReviewEnd => 'Til nuværende stilling';

  @override
  String get gameOfferDrawTitle => 'Tilbyd remis?';

  @override
  String get gameOfferDrawConfirm => 'Din modstander kan acceptere eller afvise remis.';

  @override
  String get gameAcceptDrawTitle => 'Accepter remis?';

  @override
  String get gameAcceptDrawConfirm => 'Partiet ender uafgjort.';

  @override
  String get gameDrawOffered => 'Modstanderen tilbyder remis';

  @override
  String get gameConnecting => 'Forbinder til spillet…';

  @override
  String get gameWaitingOpponent => 'Venter på modstander';

  @override
  String get gameRematchOffer => 'Modstanderen tilbyder revanche';

  @override
  String get gameRematchDeclined => 'Modstanderen afviste revanchen';

  @override
  String get gameRematch => 'Nyt spil';

  @override
  String get gameOtherOpponent => 'Anden modstander';

  @override
  String get gameSwapSidesAction => 'Skift side';

  @override
  String get gameWriteMessage => 'Skriv en besked';

  @override
  String get chatsTitle => 'Chats';

  @override
  String get chatsEmpty => 'Ingen chats endnu.\nTryk på ikonet øverst til højre for at vælge en ven og starte en samtale.';

  @override
  String get chatsNewChat => 'Ny chat';

  @override
  String get chatsNoMessages => 'Ingen beskeder';

  @override
  String get chatsClearTitle => 'Ryd samtalen?';

  @override
  String get chatsClearDesc => 'Chatten slettes permanent.';

  @override
  String get chatsClearConfirm => 'Ryd';

  @override
  String get chatsBlockTitle => 'Blokér denne bruger?';

  @override
  String get chatsBlockDesc => 'I kan ikke længere sende beskeder til hinanden. Chat og venskab fjernes.';

  @override
  String get chatsBlockConfirm => 'Blokér';

  @override
  String get chatsBlockedUsers => 'Blokerede brugere';

  @override
  String get chatsUnblock => 'Fjern blokering';

  @override
  String get chatDialog => 'Chat';

  @override
  String get chatEmpty => 'Ingen beskeder endnu.\nSend den første.';

  @override
  String get chatMessageHint => 'Besked';

  @override
  String get chatPaste => 'Indsæt';

  @override
  String get chatEmoji => 'Emojis';

  @override
  String get chatBuyEmojiHint => 'Køb emojis i butikken på startskærmen';

  @override
  String get chatEditing => 'Redigerer';

  @override
  String get chatToday => 'I dag';

  @override
  String get chatYesterday => 'I går';

  @override
  String get chatFriendsOnly => 'Tekst kun for venner';

  @override
  String get emojiGroupEmotions => 'Følelser';

  @override
  String get emojiGroupGame => 'Spil';

  @override
  String get emojiGroupFlags => 'Flag';

  @override
  String get emojiGroupAnimals => 'Dyr';

  @override
  String get emojiGroupFood => 'Mad';

  @override
  String get emojiGroupTravel => 'Rejse';

  @override
  String get emojiGroupParty => 'Fest';

  @override
  String get emojiGroupObjects => 'Objekter';

  @override
  String get friendsTitle => 'Venner';

  @override
  String get friendsTabFriends => 'Venner';

  @override
  String get friendsTabIncoming => 'Indgående';

  @override
  String get friendsTabOutgoing => 'Udgående';

  @override
  String get friendsAdd => 'Tilføj ven';

  @override
  String get friendsRequestSent => 'Anmodning sendt';

  @override
  String get friendsFindTab => 'Find ven';

  @override
  String get friendsSearchHint => 'Søg efter brugernavn';

  @override
  String get friendsSearchPrompt => 'Brug søgning til at finde nye venner';

  @override
  String get friendsNothingFound => 'Intet fundet';

  @override
  String get friendsEmpty => 'Du har ingen venner endnu';

  @override
  String get friendsSearchNoMatches => 'Ingen venner matcher søgningen';

  @override
  String get friendsIncomingSearchNoMatches => 'Ingen indgående anmodninger matcher søgningen';

  @override
  String get friendsOutgoingSearchNoMatches => 'Ingen udgående anmodninger matcher søgningen';

  @override
  String get friendsNoIncoming => 'Ingen indgående anmodninger';

  @override
  String get friendsNoOutgoing => 'Ingen udgående anmodninger';

  @override
  String get friendsAlreadyFriends => 'Allerede venner';

  @override
  String get friendsRemoveTitle => 'Fjern fra venner?';

  @override
  String get friendsRemoved => 'Fjernet fra venner';

  @override
  String get friendsRequestAccepted => 'Anmodning accepteret';

  @override
  String get friendsRequestDeclined => 'Anmodning afvist';

  @override
  String get friendsRequestCancelled => 'Anmodning annulleret';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSignInPrompt => 'Log ind på din konto';

  @override
  String get profileSignInHint => 'For at indstille din personlige profil';

  @override
  String get profileEdit => 'Rediger';

  @override
  String get profileCollections => 'Samlinger';

  @override
  String get profileAge => 'Alder';

  @override
  String get profileGender => 'Køn';

  @override
  String get profileGenderUnset => 'Ikke angivet';

  @override
  String get profileGenderMale => 'Mand';

  @override
  String get profileGenderFemale => 'Kvinde';

  @override
  String get profileAvatar => 'Avatar';

  @override
  String get profileUploadPhoto => 'Upload foto';

  @override
  String get profileChangePhoto => 'Skift avatar';

  @override
  String get shopTitle => 'Butik';

  @override
  String get shopEmojis => 'Emojis';

  @override
  String get shopEmojisSubtitle => 'Animerede emojis til chat';

  @override
  String get shopCollections => 'Samlinger';

  @override
  String get shopCollectionsSubtitle => 'Profiludstilling, gaver og indtægt';

  @override
  String get shopStakes => 'Indsatser';

  @override
  String get shopStakesSubtitle => 'Lås op for højere indsatser';

  @override
  String get shopThemes => 'Temaer';

  @override
  String get shopThemesSubtitle => 'Betalt udseende til appen';

  @override
  String get shopEmojisHelp => 'Animerede emojis til chatten. Køb et sæt og send dem til venner.';

  @override
  String get shopCollectionsHelp => 'Kun en ny eller vintage samling kan sælges: 80 % af prisen når den er ny og 300 % af prisen når den er vintage. Slidt, træt og forfalden kan ikke sælges.\n\nSaml et sæt genstande: de vises i profilens montre og kan gives. Hver genstand giver mønter hver dag, og et komplet sæt giver også en særskilt bonus.\n\nEn genstands daglige indtægt afhænger af tilstanden og er en andel af det sædvanlige beløb. Ny giver 100 %. Slidt giver 60 %. Træt giver 40 %. Forfalden giver 100 %. En vintagegenstand giver 200 %, altså det dobbelte af den sædvanlige daglige indtægt.\n\nBonussen for et komplet sæt er uændret, indtil sættet selv er vintage. Et sæt er vintage, når hver genstand i det er vintage: bonussen er da 300 %, tre gange det sædvanlige.\n\nTilstanden afhænger af, hvor længe du har haft genstanden. Ny — de første 7 dage. Slidt — fra dag 8 til 2 måneder. Træt — fra 2 til 6 måneder. Forfalden — fra 6 måneder til 1 år. Vintage — fra 1 år.';

  @override
  String get shopStakesHelp => 'Lås op for højere indsatser. Jo højere indsats, desto større pot og gevinst.';

  @override
  String get shopThemesHelp => 'Neon-temaet købes én gang og gemmes på kontoen. Efter købet kan du slå det til i indstillingerne. Uden køb kan temaet ikke slås til, heller ikke på en anden enhed. Offline forbliver et allerede købt tema tilgængeligt.';

  @override
  String get inventoryTitle => 'Genstande';

  @override
  String get inventoryEmpty => 'Intet her endnu — tjek butikken';

  @override
  String get inventoryFrames => 'Rammer';

  @override
  String get inventoryThemes => 'Temaer';

  @override
  String get inventoryClaim => 'Hent';

  @override
  String get inventorySell => 'Sælg';

  @override
  String get inventoryGift => 'Giv';

  @override
  String get messageEdited => 'redigeret';

  @override
  String get messageDeleted => 'Besked slettet';

  @override
  String get photo => 'Foto';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galleri';

  @override
  String get connectionError => 'Kunne ikke oprette forbindelse til serveren.';

  @override
  String get serverError => 'Serverfejl. Prøv igen senere.';

  @override
  String get sessionExpired => 'Sessionen er udløbet. Log ind igen.';

  @override
  String get errNoInternet => 'Ingen internetforbindelse.';

  @override
  String get errTimeout => 'Anmodningen fik timeout. Prøv igen.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'Serveren svarede ikke inden for $seconds s. Tjek internettet og tryk på «Prøv igen».';
  }

  @override
  String get loadErrorTimeoutUnknown => 'Serveren svarede ikke i tide. Tjek internettet og tryk på «Prøv igen».';

  @override
  String get loadErrorNoConnection => 'Ingen forbindelse til serveren. Tjek internettet og tryk på «Prøv igen».';

  @override
  String get loadErrorUnavailable => 'Serveren er ikke tilgængelig lige nu. Vent lidt og tryk på «Prøv igen».';

  @override
  String get loadErrorGeneric => 'Forespørgslen blev ikke gennemført. Tryk på «Prøv igen». Hvis fejlen bliver, så tjek internettet.';

  @override
  String get errGamesUnavailable => 'Spil er midlertidigt utilgængelige';

  @override
  String get errSettingsSaveFailed => 'Kunne ikke gemme indstillingen';

  @override
  String get errPushPermission => 'Tillad notifikationer i browser- eller systemindstillingerne.';

  @override
  String get balanceTitle => 'Saldo';

  @override
  String get coinBronze => 'Bronze';

  @override
  String get coinSilver => 'Sølv';

  @override
  String get coinGold => 'Guld';

  @override
  String get coinDiamond => 'Diamant';

  @override
  String get balanceZeroBronze => '0 bronze';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bronze',
      one: '$count bronze',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sølv',
      one: '$count sølv',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guld',
      one: '$count guld',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diamanter',
      one: '$count diamanter',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/dag';
  }

  @override
  String get balanceAbbrBronze => 'br';

  @override
  String get balanceAbbrSilver => 's.';

  @override
  String get balanceAbbrGold => 'g.';

  @override
  String get commonBackHome => 'Tilbage til forsiden';

  @override
  String get commonCopied => 'Kopieret';

  @override
  String get commonClear => 'Ryd';

  @override
  String get commonTryLater => 'Prøv igen senere.';

  @override
  String get commonTryRefresh => 'Prøv at opdatere siden.';

  @override
  String get coinsTitle => 'Mønter';

  @override
  String get coinsLoginReward => 'Loginbelønning';

  @override
  String get coinsLoginAvailableToday => 'Dagens belønning er tilgængelig';

  @override
  String get coinsLoginStreak => 'Daglig loginstreak';

  @override
  String get coinsFriendReward => 'Ven-belønning';

  @override
  String get coinsTasks => 'Opgaver';

  @override
  String get coinsTasksSubtitle => 'Belønninger for profil, venner og spil';

  @override
  String get coinsTasksRewards => 'Belønninger klar til at hente';

  @override
  String coinsFriendRewardHint(String amount) {
    return '+$amount for tilmelding via dit link';
  }

  @override
  String get coinsLoadRewardsFailed => 'Kunne ikke indlæse belønninger';

  @override
  String get coinsClaimReward => 'Hent belønning';

  @override
  String get coinsAlreadyClaimed => 'Allerede hentet';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · i dag';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · 1 dag tilbage';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · $remaining tilbage';
  }

  @override
  String get coinsInviteFriend => 'Inviter en ven';

  @override
  String coinsInviteHint(String amount) {
    return '+$amount for hver, der tilmelder sig via dit link';
  }

  @override
  String get coinsCopyLink => 'Kopiér link';

  @override
  String get coinsHowItWorks => 'Sådan virker det';

  @override
  String get coinsHowStep1 => 'Kopiér linket og send det til en ven';

  @override
  String get coinsHowStep2 => 'Din ven tilmelder sig via det link';

  @override
  String coinsHowStep3(String amount) {
    return 'Du modtager $amount';
  }

  @override
  String get achievementsTitle => 'Præstationer';

  @override
  String achievementsProgress(String progress) {
    return 'Fremskridt: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'Ramme hentet';

  @override
  String get achievementsClaimed => 'Hentet';

  @override
  String get achievementsOpenFrame => 'Åbn ramme';

  @override
  String friendsRemoveConfirm(String name) {
    return 'Er du sikker på, at du vil fjerne $name fra venner?';
  }

  @override
  String get friendsRemoveConfirmAction => 'Fjern';

  @override
  String get friendsRemove => 'Fjern fra venner';

  @override
  String get friendsAcceptRequest => 'Acceptér anmodning';

  @override
  String get friendsDeclineRequest => 'Afvis anmodning';

  @override
  String get friendsCancelRequest => 'Annuller anmodning';

  @override
  String get friendsSendRequest => 'Send venneanmodning';

  @override
  String get friendsRequestAlreadySent => 'Anmodning allerede sendt';

  @override
  String get friendsIncomingStatus => 'Indgående anmodning';

  @override
  String get friendsOutgoingStatus => 'Udgående anmodning';

  @override
  String get friendsNotFriends => 'Ikke venner';

  @override
  String get friendsCollapseSearch => 'Skjul søgning';

  @override
  String get friendsExpandSearch => 'Vis søgning';

  @override
  String get friendsLoadFailed => 'Kunne ikke indlæse venner';

  @override
  String friendsSince(String date) {
    return 'Venner siden: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'Indgående anmodning: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'Udgående anmodning: $date';
  }

  @override
  String get userInfoTitle => 'Brugerinfo';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age år',
      one: '$age år',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'Køb';

  @override
  String get shopBuyTitle => 'Køb?';

  @override
  String get shopBuyStakeTitle => 'Køb indsats?';

  @override
  String get shopBuyEmojiTitle => 'Køb emoji?';

  @override
  String get shopBuyCollectionTitle => 'Køb samling?';

  @override
  String shopPrice(String price) {
    return 'Pris: $price';
  }

  @override
  String get shopOwned => 'Købt';

  @override
  String get shopHave => 'Har';

  @override
  String get shopEmpty => 'Tomt indtil videre';

  @override
  String shopPurchased(String title) {
    return '$title købt';
  }

  @override
  String get shopEmojiUses => 'Du får: 10 brug';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 brug';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 brug';
  }

  @override
  String get shopBuyTen => 'Køb · 10 stk.';

  @override
  String shopDailyIncome(String amount) {
    return 'Indkomst: $amount';
  }

  @override
  String get shopBuyOnce => 'Engangskøb';

  @override
  String get shopSellRefund => 'Salget afhænger af samlingens tilstand';

  @override
  String get collectionConditionNew => 'Ny';

  @override
  String get collectionConditionWorn => 'Slidt';

  @override
  String get collectionConditionTired => 'Træt';

  @override
  String get collectionConditionShabby => 'Forfalden';

  @override
  String get collectionConditionVintage => 'Vintage';

  @override
  String shopCollectionAdded(String title) {
    return '$title tilføjet til profilen';
  }

  @override
  String shopSetBonus(int percent) {
    return 'sætbonus +$percent%';
  }

  @override
  String get shopSetComplete => 'Fuldført';

  @override
  String shopSetProgress(int owned, int total) {
    return 'Samlet · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'Sælg?';

  @override
  String inventorySellDesc(String amount) {
    return 'Du får $amount';
  }

  @override
  String get inventoryCollectionNotSellable => 'Kun en ny eller vintage samling kan sælges.';

  @override
  String get inventoryCollectionNotSellableTitle => 'Kan ikke sælges';

  @override
  String get inventoryCollectionNotSellableHint => 'Kun en ny eller vintage genstand kan sælges. Brug en eliksir for at ændre tilstanden.';

  @override
  String inventorySold(String amount) {
    return 'Solgt: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'Tilføj venner først';

  @override
  String get inventoryGiftTitle => 'Giv samling i gave?';

  @override
  String inventoryGiftDesc(String title, String name) {
    return 'Giv «$title» til $name?';
  }

  @override
  String inventoryGifted(String title) {
    return 'Givet: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'Spilleren ejer allerede denne genstand';

  @override
  String get inventoryGiftSelf => 'Du kan ikke give dig selv en gave';

  @override
  String get inventoryGiftNotOwned => 'Denne genstand er ikke i din beholdning';

  @override
  String get inventoryLoadFailed => 'Kunne ikke indlæse genstande';

  @override
  String get inventoryNoCollections => 'Ingen samlinger — køb i butikken';

  @override
  String get inventoryNoEmojis => 'Ingen emojis — køb i butikken';

  @override
  String get inventoryNoFrames => 'Ingen rammer — vind 10 ligakampe (præstationer)';

  @override
  String get inventoryNoThemes => 'Ingen købte temaer — se butikken';

  @override
  String get inventoryNoStakes => 'Ingen købte indsatser';

  @override
  String inventoryEmojiLeft(int count) {
    return '$count tilbage';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'Indkomst: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'Indkomst i morgen: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'Klar';

  @override
  String get inventoryIncomeTomorrowLabel => 'I morgen';

  @override
  String inventoryStakeGold(String amount) {
    return 'Du kan satse $amount guld';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return 'Du kan satse $amount sølv';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return 'Hentet +$amount';
  }

  @override
  String get chatsLoadFailed => 'Kunne ikke indlæse chats';

  @override
  String get chatsLoadListFailed => 'Kunne ikke indlæse listen';

  @override
  String get chatsBlockedEmpty => 'Listen er tom';

  @override
  String chatsBlockedAt(String date) {
    return 'Blokeret: $date';
  }

  @override
  String get chatsCreateFailed => 'Kunne ikke oprette chat';

  @override
  String get chatsNeedFriendsFirst => 'Tilføj venner først, så kan du åbne en chat.';

  @override
  String get chatsFriendsNotFound => 'Ingen venner fundet';

  @override
  String get chatsFindFriendHint => 'Find ven efter kaldenavn';

  @override
  String get chatsSelectChat => 'Vælg en chat';

  @override
  String get chatsSelectHint => 'Vælg en samtale fra listen til venstre';

  @override
  String get chatEditFailed => 'Kunne ikke redigere beskeden';

  @override
  String get chatSendFailed => 'Kunne ikke sende beskeden';

  @override
  String get chatDeleteFailed => 'Kunne ikke slette beskeden';

  @override
  String get chatEmojiSendFailed => 'Kunne ikke sende emoji';

  @override
  String get chatLoadFailed => 'Kunne ikke indlæse beskeder';

  @override
  String get chatBackToGame => 'Tilbage til spillet';

  @override
  String get chatBackToChats => 'Tilbage til chats';

  @override
  String get chatActions => 'Chathandlinger';

  @override
  String get chatAutoTranslate => 'Auto-translate';

  @override
  String get chatScrollToEnd => 'Til slutningen af samtalen';

  @override
  String chatReplyingTo(String name) {
    return 'Svar til $name';
  }

  @override
  String get chatGift => 'Gave';

  @override
  String get chatCollection => 'Samling';

  @override
  String get chatGiftCollection => 'Gave · samling';

  @override
  String get chatThisUser => 'denne bruger';

  @override
  String get gamesLobbyLoadFailed => 'Kunne ikke indlæse lobbyen.';

  @override
  String get gamesTapChangeStake => 'Tryk for at ændre indsats';

  @override
  String get gamesTapChangeTurnTime => 'Tryk for at ændre tid pr. træk';

  @override
  String get gamesTapChangeGrid => 'Tryk for at ændre gitterstørrelse';

  @override
  String get gamesSwapSidesHint => 'O kan blive X efter 1. træk';

  @override
  String get gamesNoCenterHint => 'Første træk må ikke være i midten';

  @override
  String get lobbyInviteSentShort => 'Sendt';

  @override
  String get lobbySearchShort => 'Søg';

  @override
  String get lobbySearchPlayers => 'Find spillere';

  @override
  String get lobbyInviteDeclinedShort => 'Afvist';

  @override
  String get lobbyInvitesSentWaiting => 'Invitationer sendt. Venter på svar.';

  @override
  String get lobbyLinkCopiedHint => 'Indsæt den i en chat eller besked til en ven';

  @override
  String get lobbyCopyLinkHint => 'Kopiér link til udklipsholder';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name inviterer dig til at spille $game';
  }

  @override
  String gameOpponentWon(String name) {
    return '$name vandt';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'Tiden er gået. $name vandt';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get adminTitle => 'Admin';

  @override
  String get tournamentsTitle => 'Turneringer';

  @override
  String get profileAgeInvalid => 'Indtast en alder fra 1 til 111';

  @override
  String get profileSaveFailed => 'Kunne ikke gemme profilen';

  @override
  String get profileNameHint => 'Latinske bogstaver, cifre, _ op til 10 tegn';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => 'Fra 1 til 111';

  @override
  String get profileAboutHint => 'Op til 100 tegn (valgfrit)';

  @override
  String get profileProcessingPhoto => 'Behandler foto…';

  @override
  String get profileCropTitle => 'Vælg avatarområde';

  @override
  String get profileCropHint => 'Zoom og flyt fotoet';

  @override
  String get profileApply => 'Anvend';

  @override
  String get profilePreparing => 'Forbereder…';

  @override
  String get profileGalleryTitle => 'Billeder';

  @override
  String get profileGalleryAdd => 'Tilføj billede';

  @override
  String get profileMakePrimary => 'Gør til primær';

  @override
  String get profilePhotoDelete => 'Slet billede';

  @override
  String get profilePhotosLimit => 'Du kan uploade op til 3 billeder';

  @override
  String get profilePhotosEmpty => 'Ingen billeder endnu';

  @override
  String get profilePhotoUploadFailed => 'Kunne ikke uploade billedet';

  @override
  String get profilePhotoDeleteFailed => 'Kunne ikke slette billedet';

  @override
  String get profilePhotoTooLarge => 'Billedet er for stort';

  @override
  String get profileSetPrimaryFailed => 'Kunne ikke indstille som primær';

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
    return 'Kryds og bolle på $grid-bræt. På skift; X starter.';
  }

  @override
  String rulesWin(int n) {
    return 'Sejr: få $n på række vandret, lodret eller diagonalt.';
  }

  @override
  String get rulesNoTimeLimit => 'Ingen tidsgrænse pr. træk.';

  @override
  String rulesTurnTime(String time) {
    return 'Tid pr. træk: $time. Tiden ude er et nederlag.';
  }

  @override
  String rulesStake(String stake) {
    return 'Indsats: $stake.';
  }

  @override
  String get lossReasonTimeout => 'Tiden er gået';

  @override
  String get lossReasonSurrender => 'Du gav op';

  @override
  String get lossReasonCheckmate => 'Skakmat';

  @override
  String get lossReasonNoMoves => 'Ingen træk';

  @override
  String get lossReasonGiveaway => 'Brikker tilbage';

  @override
  String get lossReasonCorners => 'Hjørner tomme';

  @override
  String get lossReasonOpponentOut => 'Modstanderen gik ud';

  @override
  String get lossReasonFool => 'Du er tosset';

  @override
  String get lossReasonShips => 'Skibe sænket';

  @override
  String get lossReasonLine => 'Tre på stribe';

  @override
  String get lossReasonNardy => 'Modstanderen bar ud';

  @override
  String get lossReasonChips => 'Ingen jetoner tilbage';

  @override
  String get rulesSwap => 'Sidebyt: O kan bytte med X efter X’s første træk.';

  @override
  String get rulesNoCenter => 'Ingen midte: X må ikke spille i midten på første træk.';

  @override
  String get collectionSetLegends => 'Legender';

  @override
  String get collectionSetSpace => 'Rummet';

  @override
  String get collectionSetGems => 'Ædelsten';

  @override
  String get collectionSetParty => 'Fest';

  @override
  String get collectionSetNature => 'Natur';

  @override
  String get collectionSetAdventures => 'Eventyr';

  @override
  String collectionCardMeta(String amount) {
    return 'Samling · udstilling · gave · salg · +$amount';
  }

  @override
  String get coinsDayOne => 'dag';

  @override
  String get coinsDayFew => 'dage';

  @override
  String get coinsDayMany => 'dage';

  @override
  String get giftFriendTitle => 'Giv til en ven';

  @override
  String photoCount(int count) {
    return 'Foto ($count)';
  }

  @override
  String photoCountWithText(int count, String text) {
    return 'Foto ($count): $text';
  }

  @override
  String photoWithText(String text) {
    return 'Foto: $text';
  }

  @override
  String shopEmojiGroupMeta(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count emojis · $price pr.',
      one: '$count emojis · $price pr.',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'Udvid panel';

  @override
  String get chatsCollapsePanel => 'Skjul panel';

  @override
  String get chatReplySourceMissing => 'Originalbesked ikke fundet';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Indsats $n sølv',
      one: 'Indsats $n sølv',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Indsats $n guld',
      one: 'Indsats $n guld',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Låser op for indsats på $n sølv',
      one: 'Låser op for indsats på $n sølv',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Låser op for indsats på $n guld',
      one: 'Låser op for indsats på $n guld',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'dig selv';

  @override
  String get chatReplyPeer => 'modparten';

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
  String get statsTitle => 'Statistik';

  @override
  String get statsLoadFailed => 'Kunne ikke indlæse statistik';

  @override
  String get statsAllGames => 'Alle spil';

  @override
  String get statsEmptyTitle => 'Ingen spil endnu';

  @override
  String get statsEmptyHint => 'Spil dit første spil for at se statistik her.';

  @override
  String get statsWins => 'Sejre';

  @override
  String get statsDraws => 'Uafgjorte';

  @override
  String get statsLosses => 'Nederlag';

  @override
  String get statsWinRate => 'Sejrsprocent';

  @override
  String get statsTopWon => 'Flest sejre mod';

  @override
  String get statsTopDrawn => 'Flest uafgjorte med';

  @override
  String get statsTopLost => 'Flest nederlag til';

  @override
  String get statsTimePlayed => 'Spilletid';

  @override
  String get statsYourScore => 'Din stilling';

  @override
  String get profileShowStats => 'Vis statistik';

  @override
  String get statsDurationZeroMinutes => '0 min';

  @override
  String get gameYouWonOpponentForfeit => 'Modstanderen opgav. Du vandt!';

  @override
  String get lobbyLeaveTitle => 'Forlad lobby?';

  @override
  String get lobbyLeaveConfirm => 'Lobbyen slettes, når du går. Inviterede venner får et afslag.';

  @override
  String get lobbyLeave => 'Forlad';

  @override
  String statsDurationHours(int hours) {
    return '$hours t';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours t $minutes min';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'Du opgav. $name vandt';
  }

  @override
  String get supportTitle => 'Support';

  @override
  String get supportUnavailable => 'Support er utilgængelig';

  @override
  String get supportOpenFailed => 'Kunne ikke åbne supportchat';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Du har fået $amount mønter',
      one: 'Du har fået $amount mønter',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount mønter er trukket',
      one: '$amount mønter er trukket',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'Du har fået mønter';

  @override
  String get coinsClaim => 'Hent';

  @override
  String get durakActionPass => 'Pas';

  @override
  String get durakRoleTook => 'Tog';

  @override
  String get durakRoleBeats => 'Slår';

  @override
  String get durakRoleThrowIn => 'Efterslag';

  @override
  String get durakRoleTurn => 'Tur';

  @override
  String get durakRoleDefends => 'Forsvarer';

  @override
  String get durakStatusTaking => 'Tager';

  @override
  String get durakHintDefenderTurn => 'Forsvarerens tur';

  @override
  String get gameYouEliminated => 'Du er ude';

  @override
  String gameYouPlaced(int place) {
    return 'Du blev nr. $place';
  }

  @override
  String get gameOverNeutral => 'Spillet er slut';

  @override
  String gameTurnOf(String name) {
    return '${name}s tur';
  }

  @override
  String get chatGroupTooltip => 'Gruppechat';

  @override
  String get lobbyChatNotReady => 'Lobbychat er ikke klar endnu';

  @override
  String get chatsGroupChat => 'Gruppechat';

  @override
  String chatsMembersCount(int count) {
    return 'Medlemmer: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count pers.';
  }

  @override
  String get chatsYouSuffix => '(dig)';

  @override
  String get chatTitleDurak3 => 'Durak · 3 spillere';

  @override
  String get chatTitleDurak4 => 'Durak · 4 spillere';

  @override
  String get rulesTttUltimate => 'Ultimate: ni 3×3-minibrætter. Et træk sender modstanderen til det minibræt. Vind med en linje på meta-brættet.';

  @override
  String get rulesTttMulti3 => '3 spillere: 3×3-bræt, tre spillere (X, O, △). Lav en linje med dine tegn for at vinde.';

  @override
  String get rulesTttMulti4 => '4 spillere: 4×4-bræt, fire spillere (X, O, △, □). Lav en linje med dine tegn for at vinde.';

  @override
  String get adminUsersTab => 'Brugere';

  @override
  String get adminSupportTab => 'Support';

  @override
  String get adminSearchHint => 'Søg på e-mail eller navn';

  @override
  String get adminRoleAdmins => 'Admins';

  @override
  String get adminRoleUsers => 'Brugere';

  @override
  String get adminRoleAll => 'Alle roller';

  @override
  String get adminStatusFrozen => 'Frosne';

  @override
  String get adminStatusActive => 'Aktive';

  @override
  String get adminStatusAny => 'Enhver status';

  @override
  String get adminOrderDesc => 'Faldende';

  @override
  String get adminOrderAsc => 'Stigende';

  @override
  String adminLoadFailed(String error) {
    return 'Kunne ikke indlæse: $error';
  }

  @override
  String get adminUsersEmpty => 'Ingen brugere';

  @override
  String get adminSortLastSeen => 'Efter seneste besøg';

  @override
  String get adminSortEmail => 'Efter e-mail';

  @override
  String get adminSortCreated => 'Efter tilmelding';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount br.';
  }

  @override
  String get adminRevokeAdmin => 'Fjern admin';

  @override
  String get adminGrantAdmin => 'Gør til admin';

  @override
  String get adminAdminRevoked => 'Adminrettigheder fjernet';

  @override
  String get adminAdminGranted => 'Adminrettigheder givet';

  @override
  String get adminGrantCoins => 'Giv mønter';

  @override
  String get adminWriteSupport => 'Skriv som support';

  @override
  String get adminUnfreeze => 'Optø';

  @override
  String get adminFreeze => 'Frys';

  @override
  String get adminUnfrozen => 'Optøet';

  @override
  String get adminFrozenDone => 'Frosset';

  @override
  String get adminResetPassword => 'Nulstil adgangskode';

  @override
  String get adminCoinsAmountHint => 'Antal (negativt = træk fra)';

  @override
  String get adminReasonOptional => 'Årsag (valgfri)';

  @override
  String get adminGrantSent => 'Kortet blev sendt til supportchatten';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Trak $amount bronze',
      one: 'Trak $amount bronze',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'Giv';

  @override
  String get adminNewPasswordHint => 'Ny adgangskode (min. 6)';

  @override
  String get adminPasswordReset => 'Adgangskoden er nulstillet';

  @override
  String get adminResetVerb => 'Nulstil';

  @override
  String adminShortError(String error) {
    return 'Fejl: $error';
  }

  @override
  String get adminSupportEmpty => 'Ingen supporthenvendelser';

  @override
  String get adminUserFallback => 'Bruger';

  @override
  String get apiErrTooManyRequests => 'For mange forespørgsler. Prøv igen senere.';

  @override
  String get apiErrMoveConflict => 'Trækkonflikt. Prøv igen.';

  @override
  String get shopElixirs => 'Elixirs';

  @override
  String get shopElixirsSubtitle => 'Rejuvenate, age, or speed up collections';

  @override
  String get shopElixirsHelp => 'Three shelves: rejuvenation, aging, and acceleration. Each has six elixirs, one per collection set. An elixir works only on its own set.\n\nRejuvenation makes a collection one step newer, and never newer than new. Aging makes it one step older, and never older than shabby. Acceleration is only for a shabby item: three months left until vintage, once. An elixir never grants vintage by itself.\n\nA bought elixir stays in Items. Use it from the collection card or from the elixir card. Each use spends one.';

  @override
  String get elixirGroupRejuvenate => 'Foryngelse';

  @override
  String get elixirGroupAge => 'Aldring';

  @override
  String get elixirGroupAccelerate => 'Acceleration';

  @override
  String get elixirEffectRejuvenate => 'foryngelses';

  @override
  String get elixirEffectAge => 'aldrings';

  @override
  String get elixirEffectAccelerate => 'accelerations';

  @override
  String get elixirAdjCelebration => 'Festlig';

  @override
  String get elixirAdjNature => 'Naturlig';

  @override
  String get elixirAdjLegends => 'Legendarisk';

  @override
  String get elixirAdjCosmic => 'Kosmisk';

  @override
  String get elixirAdjAdventure => 'Eventyr';

  @override
  String get elixirAdjJewels => 'Ædel';

  @override
  String elixirName(String adjective, String effect) {
    return '$adjective ${effect}eliksir';
  }

  @override
  String get elixirHelpRejuvenate => 'Makes the collection one step newer. Not newer than new.';

  @override
  String get elixirHelpAge => 'Makes the collection one step older. Not older than shabby.';

  @override
  String get elixirHelpAccelerate => 'Shabby only. Three months left until vintage, once.';

  @override
  String get elixirUseRejuvenate => 'Foryng';

  @override
  String get elixirUseAge => 'Æld';

  @override
  String get elixirUseAccelerate => 'Sæt farten op';

  @override
  String get elixirUse => 'Brug';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count timer',
      one: '$count time',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutter',
      one: '$count minut',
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
  String get statsRecentTitle => 'Seneste partier';

  @override
  String get statsOutcomeWin => 'Sejr';

  @override
  String get statsOutcomeLoss => 'Nederlag';

  @override
  String get statsOutcomeDraw => 'Uafgjort';

  @override
  String get statsAllModes => 'Alle tilstande';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'Spil';

  @override
  String get statsSelectMode => 'Tilstand';

  @override
  String get statsRecentEmpty => 'Ingen partier endnu';

  @override
  String rulesPlayers(int players) {
    return 'Spillere: $players.';
  }

  @override
  String rulesMode(String mode) {
    return 'Tilstand: $mode.';
  }

  @override
  String get gamesModeClassic => 'Klassisk';

  @override
  String rulesDeck(String deck) {
    return 'Kortspil: $deck.';
  }

  @override
  String get gamesPokerModeHoldem => 'Texas Hold’em';

  @override
  String get rulesStakeNone => 'Ingen indsats.';

  @override
  String get rulesDominoSeaPair => 'To dobbelte i ét træk: har du dobbeltbrikkerne til begge åbne ender, må du lægge dem sammen, én i hver ende.';

  @override
  String get rulesDominoSeaLone => 'Står du tilbage med kun 0-0, skrives 25; kun 6-6 giver 50. Har du netop 0-0 og 6-6 tilbage, skrives 12.';

  @override
  String get rulesDominoSeaFast => 'Hurtig runde: åbner runden med 6-6, får taberen præcis 50; med 0-0 er det 75. Du må kun åbne med 6-6 eller 0-0, når alle modstandere allerede har point skrevet. En fisk i en hurtig runde tæller ikke.';

  @override
  String get dominoPlayPair => 'To dobbelte';

  @override
  String get btEnableTitle => 'Bluetooth i nærheden';

  @override
  String get btIntroText => 'Spil og chat uden internet med dem, der er i nærheden. Telefonerne finder selv hinanden.';

  @override
  String get btEnable => 'Slå Bluetooth til';

  @override
  String get btDisable => 'Slå Bluetooth fra';

  @override
  String get btStarting => 'Slår Bluetooth til…';

  @override
  String get btBlockedPermission => 'Adgang til Bluetooth er nødvendig. Giv appen lov til at finde enheder i nærheden, og på Android også placering: uden den tillader systemet ikke søgning efter naboer.';

  @override
  String get btBlockedOff => 'Bluetooth er slået fra. Slå det til på telefonen.';

  @override
  String get btBlockedUnsupported => 'Bluetooth er ikke tilgængeligt på denne enhed.';

  @override
  String get btOpenSettings => 'Åbn indstillinger';

  @override
  String get btSearching => 'Søger efter personer i nærheden…';

  @override
  String get btSearchingHint => 'Bed en ven om at åbne appen og slå offlinetilstand og Bluetooth til.';

  @override
  String get btNearby => 'I nærheden';

  @override
  String get btAway => 'Ikke i nærheden';

  @override
  String get btRoomEmpty => 'Beskeder går direkte fra telefon til telefon og gemmes kun på dem.';

  @override
  String get btRoomAway => 'Personen er ikke i nærheden. Beskeden sendes, når vedkommende dukker op.';

  @override
  String get btOnLink => 'Forbundet';

  @override
  String get btRadioOffRoom => 'Bluetooth er slået fra. Tænd det på enheden.';

  @override
  String get btRoomQueued => 'Personen er i nærheden. Beskeden sendes, når en kanal åbner.';

  @override
  String get btFriendWhenOnline => 'Anmodningen sendes, når du er online igen.';

  @override
  String get btDeleteChat => 'Slet samtale';

  @override
  String get btPlay => 'Via Bluetooth';

  @override
  String get btPlayBot => 'Mod en bot';

  @override
  String get btLobbyTitle => 'Bluetooth-spil';

  @override
  String get btLobbySearching => 'Søger efter en modstander i nærheden…';

  @override
  String get btLobbyHint => 'Din modstander skal åbne det samme spil og trykke på »Via Bluetooth«.';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'Spillere: $count af $max';
  }

  @override
  String get btLobbyStart => 'Start spillet';

  @override
  String btLobbyWaitHost(String name) {
    return '$name starter spillet';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name søger en modstander i et andet spil';
  }

  @override
  String get btLobbyFailed => 'Spillet kunne ikke startes. Prøv igen.';

  @override
  String get btYou => 'Dig';

  @override
  String btPlayerLeft(String name) {
    return '$name forlod spillet';
  }

  @override
  String btPlayerWaiting(String name) {
    return 'Forbindelsen til $name blev afbrudt. Vi venter…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name er tilbage';
  }

  @override
  String btHostLeft(String name) {
    return 'Spillet er lukket: $name forlod';
  }

  @override
  String get btOfflineHint => 'Med venner i nærheden kan du spille og chatte via Bluetooth.';

  @override
  String get gameNewGame => 'Nyt spil';

  @override
  String get onlineOfferTitle => 'Offline-tilstand';

  @override
  String get onlineOfferBody => 'Offline-tilstand er slået til: uden internet er kun Bluetooth og spil mod bots tilgængelige.';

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
  String get onlineGoOnlineNoServer => 'Ingen forbindelse til serveren.';

  @override
  String get petTitle => 'Kæledyr';

  @override
  String get petClassBase => 'Basis';

  @override
  String get petClassSmart => 'Klog';

  @override
  String get petClassCheerful => 'Glad';

  @override
  String get petClassCunning => 'Snedig';

  @override
  String get petClassBold => 'Modig';

  @override
  String get petStageChick => 'Kylling';

  @override
  String get petStageAdult => 'Voksen';

  @override
  String get petStageWise => 'Vis';

  @override
  String petHealthValue(int health) {
    return 'Helbred: $health';
  }

  @override
  String get petMoodHealthy => 'Kæledyret er frisk og mæt';

  @override
  String get petMoodTired => 'Kæledyret er træt';

  @override
  String get petMoodWeak => 'Kæledyret svækkes uden pasning';

  @override
  String get petBonusTitle => 'Sejrsbonus';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'Partier: $progress af 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'Guld: $progress af 100 ($gold)';
  }

  @override
  String get petClassHint => 'Klassen følger favoritspillene: skak og dam — klog; kryds og bolle og UNO — glad; durak og poker — snedig; sænke slagskibe, nardy og domino — modig.';

  @override
  String get petFeedTitle => 'Fodring';

  @override
  String get petFeedBronze => 'Bronze';

  @override
  String get petFeedSilver => 'Sølv';

  @override
  String get petFeedGold => 'Guld';

  @override
  String get petFeedAction => 'Fodr';

  @override
  String get petFeedConfirmTitle => 'Fodre kæledyret?';

  @override
  String get petFeedConfirmBronze => 'Brug 1 bronze og hæv helbredet lidt?';

  @override
  String get petFeedConfirmSilver => 'Brug 1 sølv og gendan helbredet?';

  @override
  String get petFeedConfirmGold => 'Brug 1 guld: sultepause og bonusvækst?';

  @override
  String get petFeedSuccess => 'Kæledyret er fodret';

  @override
  String get petFeedOffline => 'Uden netværk kan der ikke fodres';

  @override
  String get petPeerHint => 'Klasse, stadie og udseende for denne spillers kæledyr';

  @override
  String petFindBronze(String amount) {
    return 'Kæledyret fandt $amount';
  }

  @override
  String petFindSilver(String amount) {
    return 'Kæledyret fandt $amount';
  }

  @override
  String petFindGold(String amount) {
    return 'Kæledyret fandt $amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'Kæledyr: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Seasonal background effects';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => 'Forenklet grafik';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'Slå til for at skjule sne, partikler, lup og tunge effekter. Slå fra, så sæsonbaggrunden vises igen. Slås automatisk til på svage enheder';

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
  String get seasonLoadFailed => 'Kunne ikke indlæse sæsonen';
}
