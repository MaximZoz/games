import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'Inizio';

  @override
  String get navProfile => 'Profilo';

  @override
  String get navFriends => 'Amici';

  @override
  String get navChats => 'Chat';

  @override
  String get navGames => 'Giochi';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLanguageSystem => 'Predefinita di sistema';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeLight => 'Chiara';

  @override
  String get settingsThemeDusk => 'Crepuscolo';

  @override
  String get settingsThemeNight => 'Notte';

  @override
  String get settingsThemeLightHint => 'Sfondo chiaro, testo nero';

  @override
  String get settingsThemeDuskHint => 'Sfondo scuro caldo';

  @override
  String get settingsThemeNightHint => 'Sfondo scuro freddo';

  @override
  String get settingsThemeNeon => 'Neon';

  @override
  String get settingsThemeNeonHint => 'Cyberpunk: ciano e magenta';

  @override
  String get settingsThemeLocked => 'Bloccato: acquista prima il tema';

  @override
  String get settingsThemeNeedPurchase => 'Acquista prima il tema Neon';

  @override
  String get settingsThemeBuyOffline => 'Puoi acquistare un tema solo online';

  @override
  String get settingsSoundTitle => 'Suono';

  @override
  String get settingsSoundSubtitle => 'Giochi e notifiche';

  @override
  String get settingsSoundGames => 'Giochi';

  @override
  String get settingsSoundNotifications => 'Notifiche';

  @override
  String get settingsSoundTurn => 'Turno';

  @override
  String get settingsHapticsTitle => 'Vibrazione';

  @override
  String get settingsHapticsSubtitle => 'Tocchi, vittoria, distribuzione e avvisi';

  @override
  String get settingsGamepadTitle => 'Controller';

  @override
  String get settingsGamepadSubtitle => 'Gamepad per menu e partite';

  @override
  String settingsGamepadConnected(String name) {
    return 'Collegato: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'Nessun gamepad. Collega un controller e premi un pulsante.';

  @override
  String get settingsGamepadGenericName => 'Controller';

  @override
  String get settingsGamepadHelpNavigate => 'Navigazione';

  @override
  String get settingsGamepadHelpConfirm => 'Scegli';

  @override
  String get settingsGamepadHelpBack => 'Indietro';

  @override
  String get settingsGamepadHelpTabs => 'Schede';

  @override
  String get settingsGamepadHelpPlay => 'Cursore su scacchiera e mano: dama, tris, battaglia navale, durak, uno, poker e backgammon';

  @override
  String get settingsGamepadHelpCards => 'Carte';

  @override
  String get settingsGamepadHelpKeyboard => 'Tastiera';

  @override
  String get settingsGamepadHelpBalance => 'Saldo';

  @override
  String get settingsGamepadHelpLogout => 'Esci';

  @override
  String get settingsGamepadHelpPage => 'Pagina';

  @override
  String get settingsGamepadLayoutXbox => 'Schema Xbox';

  @override
  String get settingsGamepadLayoutPlayStation => 'Schema PlayStation';

  @override
  String get settingsGamepadLayoutNintendo => 'Schema Nintendo';

  @override
  String get gamepadKeyboardTitle => 'Tastiera';

  @override
  String get gamepadKeyboardSpace => 'Spazio';

  @override
  String get gamepadLegendConfirm => 'Scegli';

  @override
  String get gamepadLegendBack => 'Indietro';

  @override
  String get gamepadLegendTabs => 'Schede';

  @override
  String get gamepadLegendCycle => 'Cambia';

  @override
  String gamepadConnectedSnack(String name) {
    return 'Controller collegato: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'Modalità di rete';

  @override
  String get settingsOfflineModeSubtitle => 'Offline: gioca subito contro un bot, senza puntate né ricompense, senza chat né amici. Gli acquisti vengono salvati e applicati in modalità online. Online — quando c’è Internet o secondo l’impostazione dell’utente.';

  @override
  String get settingsModeOnline => 'Online';

  @override
  String get settingsModeOffline => 'Offline';

  @override
  String get gamesAlternateStartsHint => 'A turno chi inizia la partita';

  @override
  String get rulesAlternateStarts => 'Chi muove per primo si alterna di partita in partita.';

  @override
  String get offlineBadgeTooltip => 'Modalità offline';

  @override
  String get offlineBadgeNoLink => 'Nessuna connessione';

  @override
  String get offlineBadgeCanGoOnline => 'Connessione presente: puoi passare online';

  @override
  String get offlineModePopupTitle => 'Modalità offline';

  @override
  String get offlineModePopupBody => 'La modalità offline è attiva. Gioca contro un bot senza puntate né ricompense. Chat, amici e lobby sono nascosti. Gli acquisti si applicano in modalità online.';

  @override
  String get offlineModePopupSettings => 'Impostazioni';

  @override
  String get offlineModeOfferBody => 'Niente internet o connessione molto lenta. Puoi attivare la modalità offline e giocare contro un bot.';

  @override
  String get offlineModeOfferAction => 'Attiva offline';

  @override
  String get serverUnreachableTitle => 'Nessuna connessione al server';

  @override
  String get serverUnreachableBody => 'Impossibile contattare il server. Controlla internet e riprova, oppure passa alla modalità offline.';

  @override
  String get serverUnreachableGoOffline => 'Passa a offline';

  @override
  String get serverUnreachableStillDown => 'Ancora nessuna connessione.';

  @override
  String get serverReachableAgain => 'Connessione al server ripristinata.';

  @override
  String get offlineOnlineOnlyHint => 'Disponibile in modalità online';

  @override
  String get gamesPlay => 'Gioca';

  @override
  String get offlineGameTitle => 'Partita contro un bot';

  @override
  String get offlineGameHint => 'Senza puntate né ricompense · solo offline';

  @override
  String get offlineBotWon => 'Il bot ha vinto';

  @override
  String get offlineBotThinking => 'Il bot sta pensando…';

  @override
  String get offlinePlayAgain => 'Nuova partita';

  @override
  String offlineBotName(int n) {
    return 'Bot $n';
  }

  @override
  String get durakActionTake => 'Prendi';

  @override
  String get durakActionAll => 'Tutte';

  @override
  String get durakActionDone => 'Fatto';

  @override
  String get durakActionBito => 'Beat';

  @override
  String get durakHintDefend => 'Difendi';

  @override
  String get durakHintDefendOrTransfer => 'Difendi o trasferisci';

  @override
  String get durakHintOpponentDefends => 'L\'avversario difende';

  @override
  String get durakHintThrowInFirst => 'Aggiungi carte (max 5 nel primo scarto)';

  @override
  String get durakHintThrowIn => 'Aggiungi carte o attendi la difesa';

  @override
  String get durakHintOpponentThrows => 'L\'avversario lancia';

  @override
  String get durakHintTakeFollow => 'Lancia dopo il prendi o tocca «Fatto»';

  @override
  String get durakHintOpponentTakeFollow => 'L\'avversario può lanciare dopo il prendi';

  @override
  String get durakHintBito => 'Lancia una carta o di\' «Battuto»';

  @override
  String get durakHintOpponentBito => 'L\'avversario lancia o dice «Battuto»';

  @override
  String get durakHintYourAttack => 'Il tuo turno — attacca';

  @override
  String get durakHintOpponentAttack => 'L\'avversario attacca';

  @override
  String get durakHintYouLost => 'Hai perso — sei il durello';

  @override
  String get durakHintDrawAllOut => 'Patta — tutti sono fuori';

  @override
  String get durakHintYouFinished => 'Sei fuori — in attesa del fine';

  @override
  String get durakFirstLeadYou => 'Tocca a te';

  @override
  String get durakFirstLeadOpponent => 'Tocca all’avversario';

  @override
  String get durakFirstLeadBot => 'Tocca al bot';

  @override
  String durakFirstLeadOf(String name) {
    return 'Tocca a $name';
  }

  @override
  String get durakFirstLeadReason => 'Briscola più bassa';

  @override
  String get shopPurchaseQueued => 'Acquisto salvato — verrà applicato in modalità online';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — acquisto applicato';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — acquisto non applicato: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'Messaggi solo dagli amici';

  @override
  String get settingsFriendsOnlySubtitle => 'Chi non è amico può inviare solo emoji. Se c’è spam, blocca temporaneamente l’utente.';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsPushChat => 'Chat';

  @override
  String get settingsPushFriends => 'Amici';

  @override
  String get settingsPushGames => 'Giochi';

  @override
  String get settingsPushRewards => 'Ricompense';

  @override
  String settingsAppVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get appUpdateTitle => 'Aggiornamento disponibile';

  @override
  String get appUpdateBody => 'È disponibile una nuova versione dell\'app. Aggiorna per continuare.';

  @override
  String get appUpdateWhatsNew => 'Novità';

  @override
  String get appUpdateOk => 'Aggiorna';

  @override
  String get appUpdateLaterBanner => 'Aggiorneremo l\'app dopo questa partita';

  @override
  String get loginTitle => 'Accedi';

  @override
  String get loginSubtitle => 'Inserisci e-mail o nome utente e password';

  @override
  String get loginEmailLabel => 'E-mail o nome utente';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginSubmit => 'Accedi';

  @override
  String get loginNoAccount => 'Non hai un account? Registrati';

  @override
  String get loginEmailRequired => 'Inserisci e-mail o nome utente';

  @override
  String get loginPasswordRequired => 'Inserisci la password';

  @override
  String get loginTooltip => 'Accedi';

  @override
  String get logoutTooltip => 'Esci';

  @override
  String get registerTitle => 'Registrati';

  @override
  String get registerSubtitle => 'Crea un account per giocare';

  @override
  String get registerNameLabel => 'Nome (username)';

  @override
  String get registerEmailLabel => 'E-mail';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerSubmit => 'Registrati';

  @override
  String get registerHaveAccount => 'Hai già un account? Accedi';

  @override
  String get registerNameRequired => 'Inserisci un nome';

  @override
  String get registerNameNoSpaces => 'Il nome non può contenere spazi';

  @override
  String get registerNameMax => 'Massimo 20 caratteri';

  @override
  String get registerNameHint => 'Fino a 20 caratteri';

  @override
  String get registerEmailRequired => 'Inserisci l’e-mail';

  @override
  String get registerEmailInvalid => 'E-mail non valida';

  @override
  String get registerPasswordHint => 'Almeno 6 caratteri';

  @override
  String get registerPasswordMin => 'La password deve avere almeno 6 caratteri';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonReply => 'Rispondi';

  @override
  String get commonSend => 'Invia';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get openInApp => 'Apri nell\'app';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get commonLoading => 'Caricamento…';

  @override
  String get commonError => 'Errore';

  @override
  String get commonOnline => 'in linea';

  @override
  String get commonOffline => 'non in linea';

  @override
  String get commonOnlineCap => 'In linea';

  @override
  String get commonUser => 'Utente';

  @override
  String get commonPlayer => 'Giocatore';

  @override
  String get commonAboutMe => 'Su di me';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonAccept => 'Accetta';

  @override
  String get commonDecline => 'Rifiuta';

  @override
  String get commonCreating => 'Creazione…';

  @override
  String get commonSearching => 'Ricerca…';

  @override
  String get commonInsufficientCoins => 'Monete insufficienti';

  @override
  String get commonNotFound => 'Non trovato';

  @override
  String get commonServerErrorShort => 'Errore del server';

  @override
  String get commonForbidden => 'Accesso negato';

  @override
  String get commonUserBlocked => 'Utente bloccato';

  @override
  String get commonUserNotFound => 'Utente non trovato';

  @override
  String get commonGenericError => 'Qualcosa è andato storto. Riprova.';

  @override
  String get apiErrWrongGameType => 'Tipo di gioco errato';

  @override
  String get apiErrWrongGameTypeOrState => 'Tipo o stato di gioco errato';

  @override
  String get apiErrLobbyFull => 'La lobby è piena';

  @override
  String get apiErrBadState => 'Stato di gioco non valido';

  @override
  String get apiErrIllegalMove => 'Mossa non valida';

  @override
  String get apiErrUnknownMoveType => 'Tipo di mossa sconosciuto';

  @override
  String get apiErrNoOpponents => 'Nessun avversario';

  @override
  String get apiErrNoOpponentsRematch => 'Nessun avversario per il rematch';

  @override
  String get apiErrAlreadyInLobby => 'Sei già in questa lobby';

  @override
  String get apiErrGameNotActive => 'La partita non è attiva';

  @override
  String get apiErrNotInBattle => 'Non sei in fase di combattimento';

  @override
  String get apiErrNotInSetup => 'Non sei in fase di schieramento';

  @override
  String get apiErrAlreadyReady => 'Sei già pronto';

  @override
  String get apiErrAlreadyForfeited => 'Hai già abbandonato';

  @override
  String get apiErrYouHaveForfeited => 'Hai abbandonato';

  @override
  String get apiErrNoDrawOffer => 'Nessuna proposta di patta';

  @override
  String get apiErrDrawOnlyPvp => 'La patta è solo contro un giocatore';

  @override
  String get apiErrDrawOnly1v1 => 'La patta è solo in 1 contro 1';

  @override
  String get apiErrDrawVsBot => 'La patta non è disponibile contro un bot';

  @override
  String get apiErrDrawMultiplayer => 'La patta non è disponibile in multiplayer';

  @override
  String get apiErrDeck24TwoPlayers => 'Il mazzo da 24 è solo per 2 giocatori';

  @override
  String get apiErrDeck52ThreeOrFour => 'Il mazzo da 52 richiede 3 o 4 giocatori';

  @override
  String get apiErrAccountFrozen => 'L\'account è bloccato';

  @override
  String get apiErrTurnTimeInvalid => 'Il tempo di turno deve essere 0, 20, 60 o 600 secondi';

  @override
  String get timeJustNow => 'adesso';

  @override
  String get timeYesterday => 'ieri';

  @override
  String timeMinutesAgo(int count) {
    return '$count min fa';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h fa';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count g fa';
  }

  @override
  String get timeWeekAgo => 'una settimana fa';

  @override
  String timeWeeksAgo(int count) {
    return '$count sett. fa';
  }

  @override
  String get timeMonthAgo => 'un mese fa';

  @override
  String timeMonthsAgo(int count) {
    return '$count mesi fa';
  }

  @override
  String get timeYearAgo => 'un anno fa';

  @override
  String timeYearsAgo(int count) {
    return '$count anni fa';
  }

  @override
  String get weekdaySun => 'Dom';

  @override
  String get weekdayMon => 'Lun';

  @override
  String get weekdayTue => 'Mar';

  @override
  String get weekdayWed => 'Mer';

  @override
  String get weekdayThu => 'Gio';

  @override
  String get weekdayFri => 'Ven';

  @override
  String get weekdaySat => 'Sab';

  @override
  String get monthJan => 'Gen';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'Mag';

  @override
  String get monthJun => 'Giu';

  @override
  String get monthJul => 'Lug';

  @override
  String get monthAug => 'Ago';

  @override
  String get monthSep => 'Set';

  @override
  String get monthOct => 'Ott';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Dic';

  @override
  String get homeAchievements => 'Obiettivi';

  @override
  String get homeAchievementsSubtitle => 'I tuoi risultati di gioco';

  @override
  String get homeAchievementsRewards => 'Ricompense da riscattare';

  @override
  String get homeCoins => 'Monete';

  @override
  String get homeCoinsSubtitle => 'Saldo e ricompense';

  @override
  String get homeCoinsDailyReward => 'Ricompensa giornaliera di accesso disponibile';

  @override
  String get homeItems => 'Oggetti';

  @override
  String get homeItemsInventory => 'Il tuo inventario';

  @override
  String get homeItemsGifted => 'Qualcuno ti ha regalato una collezione';

  @override
  String get homeItemsIncome => 'Entrate della collezione da riscattare';

  @override
  String get homeShop => 'Negozio';

  @override
  String get homeShopSubtitle => 'Emoji, puntate, collezioni, temi';

  @override
  String get gamesTitle => 'Giochi';

  @override
  String get gamesFindMatch => 'Trova una partita';

  @override
  String get gamesMyTurn => 'Il tuo turno';

  @override
  String get gamesWaiting => 'In attesa';

  @override
  String get gamesLobbyTab => 'Lobby';

  @override
  String get gamesTicTacToe => 'Tris';

  @override
  String get gamesDurak => 'Durak';

  @override
  String get gamesBattleship => 'Battleship';

  @override
  String get gamesBattleshipRandomPlace => 'Place randomly';

  @override
  String get gamesBattleshipConfirmPlace => 'Ready';

  @override
  String get gamesBattleshipRotate => 'Ruota';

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
    return '$name: $sunk affondate, $left rimaste';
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
  String get gamesNardyModeShort => 'Corto';

  @override
  String get gamesNardyModeLong => 'Lungo';

  @override
  String get gamesCheckers => 'Dama';

  @override
  String get gamesCheckersModeRussian => 'Russe';

  @override
  String get gamesCheckersModeEnglish => 'Inglesi';

  @override
  String get gamesCheckersModeGiveaway => 'Dama pazza';

  @override
  String get gamesCheckersModeCorners => 'Angoli';

  @override
  String get gamesChess => 'Scacchi';

  @override
  String get gamesDomino => 'Domino';

  @override
  String get gamesDominoModeKozel => 'La Capra';

  @override
  String get gamesDominoModeClassic => 'Classica';

  @override
  String get gamesDominoModeSea => 'Marino';

  @override
  String get rulesDominoDeal => 'Ognuno riceve 7 tessere. In 2 o 3 il resto è la riserva; in 4 la riserva è vuota.';

  @override
  String get rulesDominoOpen => 'La prima mano inizia dal doppio più basso, da 1-1 a 6-6, poi 0-0. Senza doppi parte la tessera più alta, e va giocata.';

  @override
  String get rulesDominoPlay => 'Si gioca una tessera su un’estremità con lo stesso numero. Un doppio in cima non cambia quel numero.';

  @override
  String get rulesDominoDraw => 'Se non puoi giocare, pesca una tessera alla volta finché puoi o finché la riserva è vuota. Si può prendere l’ultima. Se ancora non giochi, passi.';

  @override
  String get rulesDominoScore => 'A fine mano ognuno segna la somma delle tessere rimaste. Chi esce segna 0. Si arriva a 101: chi la raggiunge è la capra e perde.';

  @override
  String get rulesDominoFish => 'Pesce: riserva vuota e nessuno può giocare. La somma strettamente più bassa segna 0; gli altri segnano la propria. Se il minimo è di tutti, segnano tutti.';

  @override
  String get rulesDominoMatch => 'Se più giocatori superano 101 nella stessa mano, la capra è il punteggio più alto. Vincono quelli col punteggio più basso. Se sono tutti pari, è patta.';

  @override
  String get rulesDominoOffline => 'Offline: tu e i bot. Il bot conta i numeri e non guarda le mani nascoste.';

  @override
  String rulesDominoMode(String mode) {
    return 'Modalità: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'In due o tre si danno 7 tessere, in quattro 5. Il resto è il tallone.';

  @override
  String get rulesDominoClassicOpen => 'La prima mano apre col doppio 6, poi lo zero, poi i doppi minori. Senza doppi si gioca la tessera più alta.';

  @override
  String get rulesDominoClassicScore => 'Chi esce segna la somma delle tessere avversarie. Il primo a 100 vince la partita.';

  @override
  String get rulesDominoClassicFish => 'Al blocco, la mano più leggera, se è unica, segna la differenza con ogni altra. In parità non si segna.';

  @override
  String get rulesDominoClassicMatch => 'Chi condivide il punteggio più alto vince insieme. Se tutti sono pari, è patta.';

  @override
  String get rulesDominoSeaSame => 'Distribuzione, apertura e pesca come ne La Capra. La catena ha due estremità.';

  @override
  String get rulesDominoSeaScore => 'Segna solo chi perde la mano: chi resta con più punti. Se sono in due, non segna nessuno. Sotto 25 non si scrive.';

  @override
  String get rulesDominoSeaWipe => 'Se due giocatori hanno 25 o più, nessuno segna quella mano.';

  @override
  String get rulesDominoSeaBlank => 'Uscire con lo 0-0 chiude subito la partita: la capra è chi resta con più punti, qualunque sia il punteggio.';

  @override
  String get rulesDominoSeaSix => 'Uscire con 6-6 assegna 100 al perdente e azzera il punteggio di partita di chi chiude.';

  @override
  String get rulesDominoSeaMatch => 'La partita arriva a 125. Chi li raggiunge perde.';

  @override
  String get dominoBoneyard => 'Riserva';

  @override
  String get dominoChooseEnd => 'Scegli un’estremità';

  @override
  String get dominoFish => 'Pesce';

  @override
  String get dominoYouGoat => 'Sei la capra';

  @override
  String dominoGoatNamed(String name) {
    return 'La capra — $name';
  }

  @override
  String get dominoLeft => 'Sinistra';

  @override
  String get dominoRight => 'Destra';

  @override
  String get gamesChessModeClassic => 'Classico';

  @override
  String get gamesChessModeRapid => 'Rapid';

  @override
  String get gamesChessModeBlitz => 'Blitz';

  @override
  String get gamesChessModeBullet => 'Bullet';

  @override
  String get chessPieceQueen => 'Donna';

  @override
  String get chessPieceRook => 'Torre';

  @override
  String get chessPieceBishop => 'Alfiere';

  @override
  String get chessPieceKnight => 'Cavallo';

  @override
  String get chessPromotionTitle => 'Promozione del pedone';

  @override
  String get chessDrawStalemate => 'Patta: stallo';

  @override
  String get chessDrawInsufficient => 'Patta: materiale insufficiente';

  @override
  String get chessDrawRepetition => 'Patta: tripla ripetizione';

  @override
  String get chessDrawFiftyMove => 'Patta: regola delle 50 mosse';

  @override
  String get chessCheck => 'Scacco';

  @override
  String get rulesCheckersPlayers => 'Giocatori: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'Modalità: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'Scacchiera 8×8. Due giocatori.';

  @override
  String get rulesCheckersPlay => 'La cattura è obbligatoria. Dama e pedina devono continuare finché dalla casa di arrivo si può catturare ancora: non ci si ferma a metà. Se ci sono più direzioni si può sceglierne una qualsiasi, non per forza la più lunga. Una pedina sull’ultima riga diventa dama.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'Dama russa: 12 pedine ciascuno sulle case scure. Le pedine avanzano in diagonale e catturano avanti e indietro. Le dame volano di quante case vogliono. La cattura è obbligatoria: si continua se possibile, ma si può scegliere qualsiasi direzione, non per forza la più lunga. Vince chi cattura tutte le pedine o lascia l’avversario senza mosse.';

  @override
  String get rulesCheckersPlayEnglish => 'Dama inglese: 12 pedine ciascuno. Le pedine avanzano e catturano solo in diagonale in avanti. Le dame si muovono di una casa in diagonale. La cattura è obbligatoria. Vince chi cattura tutte le pedine o lascia l’avversario senza mosse.';

  @override
  String get rulesCheckersPlayGiveaway => 'Dama pazza: stesse mosse della dama russa, ma l’obiettivo è inverso — perdere tutte le pedine o restare senza mosse. La cattura resta obbligatoria.';

  @override
  String get rulesCheckersPlayCorners => 'Angoli: le pedine partono dagli angoli opposti. Si va in una casa libera adiacente in orizzontale o verticale, oppure si salta una pedina qualsiasi senza toglierla. L’obiettivo è portare tutte le pedine nell’angolo avversario.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'Una pedina che ha lasciato il proprio angolo di partenza non può tornarvi.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'Le pedine ancora in casa devono uscirne entro i primi 25 mosse del giocatore.';

  @override
  String get rulesCheckersDrawRussian => 'Patta se la posizione si ripete tre volte, o se 15 mosse per parte non portano progresso: nessuna presa, mossa di pedina o promozione.';

  @override
  String get rulesCheckersDrawEnglish => 'Patta se la posizione si ripete tre volte, se 40 mosse per parte passano senza presa né mossa di pedina, o resta una dama per parte.';

  @override
  String get rulesCheckersDrawGiveaway => 'Patta se la posizione si ripete tre volte, o se 15 mosse per parte nel giveaway non portano progresso: nessuna presa, mossa di pedina o promozione.';

  @override
  String get rulesCheckersDrawCorners => 'Patta se la posizione si ripete tre volte, o se 25 mosse per parte non aggiungono una pedina all\'angolo obiettivo.';

  @override
  String get rulesChessPlayers => 'Giocatori: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'Modalità: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'Scacchiera 8×8. Ogni lato ha re, donna, due torri, due alfieri, due cavalli e otto pedoni. Muovono i bianchi. Mosse abituali, en passant, promozione e arrocco. Vince lo scacco matto o l’abbandono.';

  @override
  String get rulesChessDrawClassic => 'Patta per stallo, triplice ripetizione, regola delle 50 mosse, materiale insufficiente o accordo.';

  @override
  String get rulesChessClockClassic => 'Orologio: 60+0 — 60 minuti per tutta la partita, senza incremento.';

  @override
  String get rulesChessClockRapid => 'Orologio: 10+0 — 10 minuti per tutta la partita, senza incremento.';

  @override
  String get rulesChessClockBlitz => 'Orologio: 5+0 — 5 minuti per tutta la partita, senza incremento.';

  @override
  String get rulesChessClockBullet => 'Orologio: 3+2 — 3 minuti più 2 secondi a mossa.';

  @override
  String get checkersDrawRepetition => 'Patta — posizione ripetuta tre volte';

  @override
  String get checkersDrawNoProgress => 'Patta — le mosse non portano alla vittoria';

  @override
  String get checkersDrawInsufficient => 'Patta — materiale insufficiente per vincere';

  @override
  String get rulesNardyTitle => 'Backgammon — regole';

  @override
  String get rulesNardyPlayers => 'Giocatori: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'Modalità: $mode.';
  }

  @override
  String get rulesNardyIntro => 'Tavoliere da 24 punte, 15 pedine ciascuno. Due dadi: una pedina la somma o due pedine i singoli punti.';

  @override
  String get rulesNardyPlayShort => 'Backgammon corto: andate uno verso l’altro e potete colpire le pedine isolate. La pedina colpita va sulla barra e deve rientrare. Quando tutte sono in casa, le togliete.';

  @override
  String get rulesNardyPlayLong => 'Backgammon lungo: entrambi partono dalla stessa testa e vanno nello stesso senso. Esce al massimo una pedina dalla testa per turno. Non si colpisce. Quando tutte sono in casa, le togliete.';

  @override
  String get rulesNardyWin => 'Vince chi toglie per primo tutte le pedine.';

  @override
  String get rulesNardySixPrime => 'Non puoi chiudere sei punti di fila finché nessuna pedina avversaria li ha superati.';

  @override
  String get nardyRoll => 'Lancia';

  @override
  String get nardySkipTurn => 'Salta il turno';

  @override
  String get nardyUndoMove => 'Annulla';

  @override
  String get nardyDoneTurn => 'Fatto';

  @override
  String get nardyAutoConfirm => 'Conferma auto';

  @override
  String get nardyAutoConfirmHint => 'Dopo tutte le mosse il turno passa automaticamente';

  @override
  String get nardyLayoutToggle => 'Cambia disposizione';

  @override
  String get nardyNoMoves => 'Nessuna mossa';

  @override
  String get nardyYourRoll => 'Il tuo lancio';

  @override
  String get nardyPipsShort => 'Restano:';

  @override
  String get nardyYouWonMars => 'Hai vinto — gammon!';

  @override
  String get nardyYouLostMars => 'Sconfitta — gammon';

  @override
  String get rulesNardyOfflineBot => 'Offline: partita contro il bot.';

  @override
  String rulesUnoPlayers(int players) {
    return 'Giocatori: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'Partita contro un bot, senza limite di tempo per turno.';

  @override
  String get rulesUnoIntro => 'A ciascuno vanno 7 carte. Gioca una carta dello stesso colore o dello stesso valore (numero o stessa azione).';

  @override
  String get rulesUnoPlay => 'Salta — il successivo perde il turno. Inversione in due vale come Salta. +2 si impila solo su +2 e +4 solo su +4: la penalità si somma (due +2 fanno pescare 4). Non si può mettere +2 su +4. Chi non risponde pesca tutto il mucchio e salta. Due carte identiche non nere (ad es. due 8 gialli) si scartano insieme: giocane una e la gemella va via da sola.';

  @override
  String get rulesUnoWild => 'Una carta nera imposta un nuovo colore. Dopo un +4 il prossimo pesca 4 carte o gioca un altro +4.';

  @override
  String get rulesUnoDraw => 'Nel tuo turno puoi pescare una carta anche se ne hai una valida. Se quella pescata va bene, giocala subito o tienila e passa.';

  @override
  String get rulesUnoWin => 'In due si va a 100, con 3+ giocatori a 200. Il round lo vince chi svuota la mano.';

  @override
  String get rulesUnoCall => 'Quando resta una carta, tocca subito «Uno!». Gli avversari possono beccarti per aver dimenticato Uno solo dopo un secondo: allora peschi 2 carte.';

  @override
  String get rulesUnoScoring => 'Chi svuota per primo la mano vince il round e prende i punti delle mani avversarie: numeri a valore, azioni 20, nere 50. In due si va a 100, con 3+ giocatori a 200.';

  @override
  String get unoColorRed => 'Rosso';

  @override
  String get unoColorYellow => 'Giallo';

  @override
  String get unoColorGreen => 'Verde';

  @override
  String get unoColorBlue => 'Blu';

  @override
  String get unoDraw => 'Pesca';

  @override
  String get unoKeep => 'Tieni';

  @override
  String get unoSayUno => 'Uno!';

  @override
  String get unoChallengeUno => 'Sfida Uno';

  @override
  String get unoChallengeWd4 => 'Sfida +4';

  @override
  String get unoChooseColor => 'Scegli un colore';

  @override
  String get unoDrawPile => 'Mazzo';

  @override
  String get unoDiscardPile => 'Scarti';

  @override
  String unoCardsCount(int count) {
    return 'Carte: $count';
  }

  @override
  String unoScore(int score) {
    return 'Punti: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return 'Round $round · fino a $target';
  }

  @override
  String get unoYourTurn => 'Tocca a te';

  @override
  String get unoWaitingTurn => 'Turno dell’avversario';

  @override
  String get unoChooseColorHint => 'Scegli un colore per il jolly';

  @override
  String get unoWd4Hint => 'Pesca la penalità o gioca un’altra uguale';

  @override
  String get unoDrawnHint => 'Gioca la carta pescata o tienila';

  @override
  String get unoPlayHint => 'Gioca una carta o pesca dal mazzo';

  @override
  String get unoDrawHint => 'Puoi pescare una carta dal mazzo';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count carte',
      one: '+$count carte',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'Hai vinto la partita!';

  @override
  String get unoYouLost => 'Partita terminata';

  @override
  String get unoYouLostTimeout => 'Hai perso per tempo';

  @override
  String unoWinner(String name) {
    return 'Vincitore: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name vince il round';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'Avanti';

  @override
  String get unoRoundScoresTitle => 'Punteggio del round';

  @override
  String get unoDirectionClockwise => 'Senso orario';

  @override
  String get unoDirectionCounterclockwise => 'Senso antiorario';

  @override
  String get unoErrStackSameOnly => 'Puoi giocare +2 solo su +2 e +4 solo su +4. Non puoi mettere +2 su +4.';

  @override
  String get unoErrCatchTooEarly => 'Aspetta un secondo: possono ancora dire Uno.';

  @override
  String get unoErrCallTooLate => 'Non puoi più dire Uno. Il giocatore successivo ha già giocato.';

  @override
  String get gamesInDevelopment => 'In sviluppo';

  @override
  String rulesPokerPlayers(int players) {
    return 'Giocatori: $players.';
  }

  @override
  String get rulesPokerIntro => 'Texas Hold’em. Ognuno riceve 2 carte private; sul tavolo escono 5 carte comuni.';

  @override
  String get rulesPokerPlay => 'Giri di puntate: preflop, flop, turn e river. Puoi foldare, chiamare, puntare o rilanciare.';

  @override
  String get rulesPokerWin => 'Vince la migliore mano di cinque carte (private + comuni), oppure l’ultimo dopo i fold.';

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
  String get pokerCombinationsTitle => 'Combinazioni';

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
  String get rulesPokerTable => 'Il tavolo si gioca finché un giocatore ha tutte le chip. I bui salgono ogni 6–8 mani (heads-up 8, 3-max 7, 4-max 6). Il vincitore prende l’intero piatto della posta; gli altri perdono la propria posta.';

  @override
  String get gamesRules => 'Regole';

  @override
  String get gamesRulesTitle => 'Regole del gioco';

  @override
  String get gamesCreate => 'Crea partita';

  @override
  String get gamesJoin => 'Unisciti';

  @override
  String get gamesOpponentTurn => 'Turno dell’avversario';

  @override
  String get gamesCurrentGame => 'Partita in corso';

  @override
  String get gamesInvitedYou => 'Sei stato invitato';

  @override
  String get gamesTurnTime => 'Tempo per turno';

  @override
  String get gamesGridSize => 'Dimensione griglia';

  @override
  String get gamesSwapSides => 'Scambio di lato';

  @override
  String get gamesNoCenter => 'Niente partenza al centro';

  @override
  String get gamesObservation => 'Osservazione';

  @override
  String get gamesObservationHint => 'Puoi guardare fino alla fine della partita';

  @override
  String get gamesFinishCurrentFirst => 'Finisci prima la partita attuale';

  @override
  String get gamesVariantClassic => 'Classico';

  @override
  String get gamesVariantGomoku => 'Gomoku';

  @override
  String get gamesVariantUltimate => 'Ultimate';

  @override
  String get gamesVariantMulti3 => '3 giocatori';

  @override
  String get gamesVariantMulti4 => '4 giocatori';

  @override
  String get gamesDurakModePodkidnoi => 'Rinforzo';

  @override
  String get gamesDurakModePerevodnoi => 'Trasferimento';

  @override
  String get gamesDurakDeck24 => '24 carte';

  @override
  String get gamesDurakDeck36 => '36 carte';

  @override
  String get gamesDurakDeck52 => '52 carte';

  @override
  String rulesDurakMode(String mode) {
    return 'Modalità: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'Giocatori: $players. Mazzo: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'Gioca contro un bot, senza puntate né limite di tempo.';

  @override
  String get rulesDurakAttack => 'L’attaccante gioca le carte; il difensore le batte (stesso seme più alto, oppure un briscola). Una briscola si batte solo con una briscola più alta.';

  @override
  String get rulesDurakBeat => 'Quando tutte le carte sono battute, l’attaccante dice «Bito» e le carte vanno nello scarto. Altrimenti il difensore prende tutto dal tavolo.';

  @override
  String get rulesDurakLoser => 'Perde chi resta con le carte alla fine — il «durak». C’è un solo vincitore, che prende il piatto rimasto. Se qualcuno lascia la partita, la sua posta si divide in parti uguali tra chi resta. All’inizio tutti puntano la stessa posta.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'Giocatori $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Lobby $name';
  }

  @override
  String get lobbyMatchmake => 'Lobby';

  @override
  String get lobbyPrivateGame => 'Partita privata';

  @override
  String get lobbySearchingOpponent => 'Ricerca di un avversario…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'Cercano questa partita: $count';
  }

  @override
  String get lobbyWaitingJoin => 'In attesa che qualcuno tocchi «Trova una partita» o «Unisciti»';

  @override
  String get lobbyInviteTitle => 'Invito a giocare';

  @override
  String get lobbyInvitedToPlay => 'Sei stato invitato a giocare';

  @override
  String get lobbyEnterGame => 'Entra nella partita';

  @override
  String get lobbyGone => 'Lobby non più disponibile';

  @override
  String get lobbyInvite => 'Invita';

  @override
  String get lobbyInviteSent => 'Invito inviato';

  @override
  String get lobbyCopyLink => 'Condividi link della partita';

  @override
  String get lobbyLinkCopied => 'Link copiato';

  @override
  String get lobbyNoFriendsOnline => 'Nessun amico online. Condividi il link sopra o aspetta che gli amici si colleghino.';

  @override
  String get gameBot => 'Bot';

  @override
  String get gameOpponent => 'Avversario';

  @override
  String get gameYou => 'Tu';

  @override
  String get gameYouWon => 'Hai vinto!';

  @override
  String get gameYouWonShort => 'Hai vinto';

  @override
  String get gameYouLost => 'Hai perso';

  @override
  String get gameYouWonOpponentLeft => 'Hai vinto — l’avversario ha lasciato';

  @override
  String get gameYouWonOpponentTimeout => 'Hai vinto — all’avversario è scaduto il tempo';

  @override
  String get gameDraw => 'Pareggio';

  @override
  String get gameExitTitle => 'Lascia la partita';

  @override
  String get gameExitConfirm => 'Se esci, perderai. Uscire comunque?';

  @override
  String get gameStay => 'Resta';

  @override
  String get gameLeave => 'Esci';

  @override
  String get gameSurrender => 'Arrendersi';

  @override
  String get gameSurrenderTitle => 'Arrendersi?';

  @override
  String get gameSurrenderConfirm => 'Perderai la partita e le monete della puntata.';

  @override
  String get gameOfferDraw => 'Offri patta';

  @override
  String get gameFlipBoard => 'Gira la scacchiera';

  @override
  String get gameReviewStart => 'All\'inizio della partita';

  @override
  String get gameReviewPrev => 'Mossa indietro';

  @override
  String get gameReviewNext => 'Mossa avanti';

  @override
  String get gameReviewEnd => 'Alla posizione attuale';

  @override
  String get gameOfferDrawTitle => 'Offrire patta?';

  @override
  String get gameOfferDrawConfirm => 'Il tuo avversario può accettare o rifiutare la patta.';

  @override
  String get gameAcceptDrawTitle => 'Accettare la patta?';

  @override
  String get gameAcceptDrawConfirm => 'La partita finirà in patta.';

  @override
  String get gameDrawOffered => 'L’avversario offre patta';

  @override
  String get gameConnecting => 'Connessione alla partita…';

  @override
  String get gameWaitingOpponent => 'In attesa dell’avversario';

  @override
  String get gameRematchOffer => 'L’avversario propone una rivincita';

  @override
  String get gameRematchDeclined => 'L’avversario ha rifiutato la rivincita';

  @override
  String get gameRematch => 'Nuova partita';

  @override
  String get gameOtherOpponent => 'Altro avversario';

  @override
  String get gameSwapSidesAction => 'Cambia lato';

  @override
  String get gameWriteMessage => 'Scrivi un messaggio';

  @override
  String get chatsTitle => 'Chat';

  @override
  String get chatsEmpty => 'Nessuna chat ancora.\nTocca l’icona in alto a destra per scegliere un amico e iniziare a chattare.';

  @override
  String get chatsNewChat => 'Nuova chat';

  @override
  String get chatsNoMessages => 'Nessun messaggio';

  @override
  String get chatsClearTitle => 'Cancellare la conversazione?';

  @override
  String get chatsClearDesc => 'La chat verrà eliminata definitivamente.';

  @override
  String get chatsClearConfirm => 'Cancella';

  @override
  String get chatsBlockTitle => 'Bloccare questo utente?';

  @override
  String get chatsBlockDesc => 'Non potrete più scrivervi. Chat e amicizia verranno rimosse.';

  @override
  String get chatsBlockConfirm => 'Blocca';

  @override
  String get chatsBlockedUsers => 'Utenti bloccati';

  @override
  String get chatsUnblock => 'Sblocca';

  @override
  String get chatDialog => 'Chat';

  @override
  String get chatEmpty => 'Nessun messaggio ancora.\nInvia il primo.';

  @override
  String get chatMessageHint => 'Messaggio';

  @override
  String get chatPaste => 'Incolla';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatBuyEmojiHint => 'Compra emoji nel negozio nella schermata iniziale';

  @override
  String get chatEditing => 'Modifica';

  @override
  String get chatToday => 'Oggi';

  @override
  String get chatYesterday => 'Ieri';

  @override
  String get chatFriendsOnly => 'Testo solo per gli amici';

  @override
  String get emojiGroupEmotions => 'Emozioni';

  @override
  String get emojiGroupGame => 'Giochi';

  @override
  String get emojiGroupFlags => 'Bandiere';

  @override
  String get emojiGroupAnimals => 'Animali';

  @override
  String get emojiGroupFood => 'Cibo';

  @override
  String get emojiGroupTravel => 'Viaggi';

  @override
  String get emojiGroupParty => 'Festa';

  @override
  String get emojiGroupObjects => 'Oggetti';

  @override
  String get friendsTitle => 'Amici';

  @override
  String get friendsTabFriends => 'Amici';

  @override
  String get friendsTabIncoming => 'In arrivo';

  @override
  String get friendsTabOutgoing => 'In uscita';

  @override
  String get friendsAdd => 'Aggiungi amico';

  @override
  String get friendsRequestSent => 'Richiesta inviata';

  @override
  String get friendsFindTab => 'Trova amico';

  @override
  String get friendsSearchHint => 'Cerca per nome utente';

  @override
  String get friendsSearchPrompt => 'Usa la ricerca per trovare nuovi amici';

  @override
  String get friendsNothingFound => 'Nessun risultato';

  @override
  String get friendsEmpty => 'Non hai ancora amici';

  @override
  String get friendsSearchNoMatches => 'Nessun amico corrisponde alla ricerca';

  @override
  String get friendsIncomingSearchNoMatches => 'Nessuna richiesta in arrivo corrisponde';

  @override
  String get friendsOutgoingSearchNoMatches => 'Nessuna richiesta inviata corrisponde';

  @override
  String get friendsNoIncoming => 'Nessuna richiesta in arrivo';

  @override
  String get friendsNoOutgoing => 'Nessuna richiesta in uscita';

  @override
  String get friendsAlreadyFriends => 'Già amici';

  @override
  String get friendsRemoveTitle => 'Rimuovere dagli amici?';

  @override
  String get friendsRemoved => 'Rimosso dagli amici';

  @override
  String get friendsRequestAccepted => 'Richiesta accettata';

  @override
  String get friendsRequestDeclined => 'Richiesta rifiutata';

  @override
  String get friendsRequestCancelled => 'Richiesta annullata';

  @override
  String get profileTitle => 'Profilo';

  @override
  String get profileSignInPrompt => 'Accedi al tuo account';

  @override
  String get profileSignInHint => 'Per configurare il tuo profilo personale';

  @override
  String get profileEdit => 'Modifica';

  @override
  String get profileCollections => 'Collezioni';

  @override
  String get profileAge => 'Età';

  @override
  String get profileGender => 'Genere';

  @override
  String get profileGenderUnset => 'Non impostato';

  @override
  String get profileGenderMale => 'Uomo';

  @override
  String get profileGenderFemale => 'Donna';

  @override
  String get profileAvatar => 'Avatar';

  @override
  String get profileUploadPhoto => 'Carica foto';

  @override
  String get profileChangePhoto => 'Cambia avatar';

  @override
  String get shopTitle => 'Negozio';

  @override
  String get shopEmojis => 'Emoji';

  @override
  String get shopEmojisSubtitle => 'Emoji animate per la chat';

  @override
  String get shopCollections => 'Collezioni';

  @override
  String get shopCollectionsSubtitle => 'Vetrina del profilo, regali e entrate';

  @override
  String get shopStakes => 'Puntate';

  @override
  String get shopStakesSubtitle => 'Sblocca le puntate più alte';

  @override
  String get shopThemes => 'Temi';

  @override
  String get shopThemesSubtitle => 'Aspetto a pagamento dell’app';

  @override
  String get shopEmojisHelp => 'Emoji animate per la chat. Compra un set e inviale agli amici.';

  @override
  String get shopCollectionsHelp => 'Si può vendere solo una collezione nuova o vintage: l’80% del prezzo se è nuova e il 300% del prezzo se è vintage. Logora, stanca e consunta non si possono vendere.\n\nRaccogli un set di oggetti: compaiono in vetrina sul profilo e si possono regalare. Ogni oggetto dà monete ogni giorno, e un set completo aggiunge un bonus a parte.\n\nIl reddito giornaliero di un oggetto dipende dallo stato ed è una quota della somma abituale. Nuovo dà il 100%. Logoro dà il 60%. Stanco dà il 40%. Consunto dà il 100%. Un oggetto vintage dà il 200%, il doppio del reddito abituale.\n\nIl bonus del set completo resta uguale finché il set non è vintage. Un set è vintage quando lo è ogni oggetto: il bonus diventa allora il 300%, il triplo del solito.\n\nLo stato dipende da quanto tempo hai l’oggetto. Nuovo — i primi 7 giorni. Logoro — dall’8º giorno a 2 mesi. Stanco — da 2 a 6 mesi. Consunto — da 6 mesi a 1 anno. Vintage — da 1 anno.';

  @override
  String get shopStakesHelp => 'Sblocca puntate più alte. Più alta è la puntata, più grandi sono il piatto e la vincita.';

  @override
  String get shopThemesHelp => 'Il tema Neon si acquista una volta e resta sull’account. Poi puoi attivarlo nelle impostazioni. Senza acquisto il tema resta bloccato, anche su un altro dispositivo. Offline, un tema già acquistato resta disponibile.';

  @override
  String get inventoryTitle => 'Oggetti';

  @override
  String get inventoryEmpty => 'Ancora niente qui — dai un’occhiata al negozio';

  @override
  String get inventoryFrames => 'Cornici';

  @override
  String get inventoryThemes => 'Temi';

  @override
  String get inventoryClaim => 'Riscatta';

  @override
  String get inventorySell => 'Vendi';

  @override
  String get inventoryGift => 'Regala';

  @override
  String get messageEdited => 'modificato';

  @override
  String get messageDeleted => 'Messaggio eliminato';

  @override
  String get photo => 'Foto';

  @override
  String get camera => 'Fotocamera';

  @override
  String get gallery => 'Galleria';

  @override
  String get connectionError => 'Impossibile connettersi al server.';

  @override
  String get serverError => 'Errore del server. Riprova più tardi.';

  @override
  String get sessionExpired => 'Sessione scaduta. Accedi di nuovo.';

  @override
  String get errNoInternet => 'Nessuna connessione Internet.';

  @override
  String get errTimeout => 'Tempo scaduto. Riprova.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'Il server non ha risposto entro $seconds s. Controlla internet e tocca «Riprova».';
  }

  @override
  String get loadErrorTimeoutUnknown => 'Il server non ha risposto in tempo. Controlla internet e tocca «Riprova».';

  @override
  String get loadErrorNoConnection => 'Nessun collegamento al server. Controlla internet e tocca «Riprova».';

  @override
  String get loadErrorUnavailable => 'Il server non è disponibile ora. Attendi un momento e tocca «Riprova».';

  @override
  String get loadErrorGeneric => 'La richiesta non è riuscita. Tocca «Riprova». Se l’errore resta, controlla internet.';

  @override
  String get errGamesUnavailable => 'I giochi non sono temporaneamente disponibili';

  @override
  String get errSettingsSaveFailed => 'Impossibile salvare l’impostazione';

  @override
  String get errPushPermission => 'Consenti le notifiche nelle impostazioni del browser o del sistema.';

  @override
  String get balanceTitle => 'Saldo';

  @override
  String get coinBronze => 'Bronzo';

  @override
  String get coinSilver => 'Argento';

  @override
  String get coinGold => 'Oro';

  @override
  String get coinDiamond => 'Diamante';

  @override
  String get balanceZeroBronze => '0 bronzo';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bronzo',
      one: '$count bronzo',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count argento',
      one: '$count argento',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oro',
      one: '$count oro',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count diamanti',
      one: '$count diamanti',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/giorno';
  }

  @override
  String get balanceAbbrBronze => 'br';

  @override
  String get balanceAbbrSilver => 'ar.';

  @override
  String get balanceAbbrGold => 'oro';

  @override
  String get commonBackHome => 'Torna alla home';

  @override
  String get commonCopied => 'Copiato';

  @override
  String get commonClear => 'Cancella';

  @override
  String get commonTryLater => 'Riprova più tardi.';

  @override
  String get commonTryRefresh => 'Prova ad aggiornare la pagina.';

  @override
  String get coinsTitle => 'Monete';

  @override
  String get coinsLoginReward => 'Ricompensa di accesso';

  @override
  String get coinsLoginAvailableToday => 'Ricompensa di oggi disponibile';

  @override
  String get coinsLoginStreak => 'Serie di accessi giornalieri';

  @override
  String get coinsFriendReward => 'Ricompensa amico';

  @override
  String get coinsTasks => 'Missioni';

  @override
  String get coinsTasksSubtitle => 'Ricompense per profilo, amici e partite';

  @override
  String get coinsTasksRewards => 'Ricompense da riscattare';

  @override
  String coinsFriendRewardHint(String amount) {
    return '+$amount per la registrazione tramite il tuo link';
  }

  @override
  String get coinsLoadRewardsFailed => 'Impossibile caricare le ricompense';

  @override
  String get coinsClaimReward => 'Ritira ricompensa';

  @override
  String get coinsAlreadyClaimed => 'Già ritirata';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · oggi';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · ancora 1 giorno';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · ancora $remaining';
  }

  @override
  String get coinsInviteFriend => 'Invita un amico';

  @override
  String coinsInviteHint(String amount) {
    return '+$amount per ognuno che si registra con il tuo link';
  }

  @override
  String get coinsCopyLink => 'Copia link';

  @override
  String get coinsHowItWorks => 'Come funziona';

  @override
  String get coinsHowStep1 => 'Copia il link e invialo a un amico';

  @override
  String get coinsHowStep2 => 'L’amico si registra con quel link';

  @override
  String coinsHowStep3(String amount) {
    return 'Ricevi $amount';
  }

  @override
  String get achievementsTitle => 'Obiettivi';

  @override
  String achievementsProgress(String progress) {
    return 'Progresso: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'Cornice ottenuta';

  @override
  String get achievementsClaimed => 'Ottenuto';

  @override
  String get achievementsOpenFrame => 'Apri cornice';

  @override
  String friendsRemoveConfirm(String name) {
    return 'Sei sicuro di voler rimuovere $name dagli amici?';
  }

  @override
  String get friendsRemoveConfirmAction => 'Rimuovi';

  @override
  String get friendsRemove => 'Rimuovi dagli amici';

  @override
  String get friendsAcceptRequest => 'Accetta richiesta';

  @override
  String get friendsDeclineRequest => 'Rifiuta richiesta';

  @override
  String get friendsCancelRequest => 'Annulla richiesta';

  @override
  String get friendsSendRequest => 'Invia richiesta di amicizia';

  @override
  String get friendsRequestAlreadySent => 'Richiesta già inviata';

  @override
  String get friendsIncomingStatus => 'Richiesta in arrivo';

  @override
  String get friendsOutgoingStatus => 'Richiesta inviata';

  @override
  String get friendsNotFriends => 'Non amici';

  @override
  String get friendsCollapseSearch => 'Comprimi ricerca';

  @override
  String get friendsExpandSearch => 'Mostra ricerca';

  @override
  String get friendsLoadFailed => 'Impossibile caricare gli amici';

  @override
  String friendsSince(String date) {
    return 'Amici dal: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'Richiesta in arrivo: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'Richiesta inviata: $date';
  }

  @override
  String get userInfoTitle => 'Info utente';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age anni',
      one: '$age anno',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'Compra';

  @override
  String get shopBuyTitle => 'Comprare?';

  @override
  String get shopBuyStakeTitle => 'Comprare la puntata?';

  @override
  String get shopBuyEmojiTitle => 'Comprare l’emoji?';

  @override
  String get shopBuyCollectionTitle => 'Comprare la collezione?';

  @override
  String shopPrice(String price) {
    return 'Prezzo: $price';
  }

  @override
  String get shopOwned => 'Acquistato';

  @override
  String get shopHave => 'Ce l\'hai';

  @override
  String get shopEmpty => 'Ancora vuoto';

  @override
  String shopPurchased(String title) {
    return '$title acquistato';
  }

  @override
  String get shopEmojiUses => 'Ottieni: 10 utilizzi';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 utilizzi';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 utilizzi';
  }

  @override
  String get shopBuyTen => 'Compra · 10 pz';

  @override
  String shopDailyIncome(String amount) {
    return 'Rendita: $amount';
  }

  @override
  String get shopBuyOnce => 'Acquisto una tantum';

  @override
  String get shopSellRefund => 'La vendita dipende dallo stato della collezione';

  @override
  String get collectionConditionNew => 'Nuovo';

  @override
  String get collectionConditionWorn => 'Logoro';

  @override
  String get collectionConditionTired => 'Stanco';

  @override
  String get collectionConditionShabby => 'Consunto';

  @override
  String get collectionConditionVintage => 'Vintage';

  @override
  String shopCollectionAdded(String title) {
    return '$title aggiunto al profilo';
  }

  @override
  String shopSetBonus(int percent) {
    return 'bonus set +$percent%';
  }

  @override
  String get shopSetComplete => 'Completo';

  @override
  String shopSetProgress(int owned, int total) {
    return 'Raccolto · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'Vendere?';

  @override
  String inventorySellDesc(String amount) {
    return 'Riceverai $amount';
  }

  @override
  String get inventoryCollectionNotSellable => 'Si può vendere solo una collezione nuova o vintage.';

  @override
  String get inventoryCollectionNotSellableTitle => 'Non si può vendere';

  @override
  String get inventoryCollectionNotSellableHint => 'Si può vendere solo un oggetto nuovo o vintage. Usa un elisir per cambiarne lo stato.';

  @override
  String inventorySold(String amount) {
    return 'Venduto: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'Aggiungi prima degli amici';

  @override
  String get inventoryGiftTitle => 'Regalare la collezione?';

  @override
  String inventoryGiftDesc(String title, String name) {
    return 'Regalare «$title» a $name?';
  }

  @override
  String inventoryGifted(String title) {
    return 'Regalato: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'Il giocatore possiede già questo oggetto';

  @override
  String get inventoryGiftSelf => 'Non puoi regalare a te stesso';

  @override
  String get inventoryGiftNotOwned => 'Questo oggetto non è nel tuo inventario';

  @override
  String get inventoryLoadFailed => 'Impossibile caricare gli oggetti';

  @override
  String get inventoryNoCollections => 'Nessuna collezione — acquistale nel negozio';

  @override
  String get inventoryNoEmojis => 'Nessuna emoji — acquistale nel negozio';

  @override
  String get inventoryNoFrames => 'Nessuna cornice — vinci 10 partite di lega (obiettivi)';

  @override
  String get inventoryNoThemes => 'Nessun tema acquistato: apri il negozio';

  @override
  String get inventoryNoStakes => 'Nessuna puntata acquistata';

  @override
  String inventoryEmojiLeft(int count) {
    return 'Ne restano $count';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'Rendita: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'Rendita domani: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'Pronto';

  @override
  String get inventoryIncomeTomorrowLabel => 'Domani';

  @override
  String inventoryStakeGold(String amount) {
    return 'Puoi puntare $amount oro';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return 'Puoi puntare $amount argento';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return 'Ricevuto +$amount';
  }

  @override
  String get chatsLoadFailed => 'Impossibile caricare le chat';

  @override
  String get chatsLoadListFailed => 'Impossibile caricare l’elenco';

  @override
  String get chatsBlockedEmpty => 'L’elenco è vuoto';

  @override
  String chatsBlockedAt(String date) {
    return 'Bloccato: $date';
  }

  @override
  String get chatsCreateFailed => 'Impossibile creare la chat';

  @override
  String get chatsNeedFriendsFirst => 'Aggiungi prima degli amici, poi potrai aprire una chat.';

  @override
  String get chatsFriendsNotFound => 'Amici non trovati';

  @override
  String get chatsFindFriendHint => 'Trova un amico per nickname';

  @override
  String get chatsSelectChat => 'Seleziona una chat';

  @override
  String get chatsSelectHint => 'Scegli una conversazione dall’elenco a sinistra';

  @override
  String get chatEditFailed => 'Impossibile modificare il messaggio';

  @override
  String get chatSendFailed => 'Impossibile inviare il messaggio';

  @override
  String get chatDeleteFailed => 'Impossibile eliminare il messaggio';

  @override
  String get chatEmojiSendFailed => 'Impossibile inviare l’emoji';

  @override
  String get chatLoadFailed => 'Impossibile caricare i messaggi';

  @override
  String get chatBackToGame => 'Torna alla partita';

  @override
  String get chatBackToChats => 'Torna alle chat';

  @override
  String get chatActions => 'Azioni chat';

  @override
  String get chatAutoTranslate => 'Traduzione automatica';

  @override
  String get chatScrollToEnd => 'Vai alla fine';

  @override
  String chatReplyingTo(String name) {
    return 'In risposta a $name';
  }

  @override
  String get chatGift => 'Regalo';

  @override
  String get chatCollection => 'Collezione';

  @override
  String get chatGiftCollection => 'Regalo · collezione';

  @override
  String get chatThisUser => 'questo utente';

  @override
  String get gamesLobbyLoadFailed => 'Impossibile caricare la lobby.';

  @override
  String get gamesTapChangeStake => 'Tocca per cambiare la puntata';

  @override
  String get gamesTapChangeTurnTime => 'Tocca per cambiare il tempo per mossa';

  @override
  String get gamesTapChangeGrid => 'Tocca per cambiare la dimensione della griglia';

  @override
  String get gamesSwapSidesHint => 'O può diventare X dopo la 1ª mossa';

  @override
  String get gamesNoCenterHint => 'La prima mossa non può essere al centro';

  @override
  String get lobbyInviteSentShort => 'Inviato';

  @override
  String get lobbySearchShort => 'Cerca';

  @override
  String get lobbySearchPlayers => 'Cerca giocatori';

  @override
  String get lobbyInviteDeclinedShort => 'Rifiutato';

  @override
  String get lobbyInvitesSentWaiting => 'Inviti inviati. In attesa di risposta.';

  @override
  String get lobbyLinkCopiedHint => 'Incollalo in una chat o messaggio a un amico';

  @override
  String get lobbyCopyLinkHint => 'Copia il link negli appunti';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name ti invita a giocare a $game';
  }

  @override
  String gameOpponentWon(String name) {
    return 'Ha vinto $name';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'Tempo scaduto. Ha vinto $name';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String get adminTitle => 'Admin';

  @override
  String get tournamentsTitle => 'Tornei';

  @override
  String get profileAgeInvalid => 'Inserisci un’età da 1 a 111';

  @override
  String get profileSaveFailed => 'Impossibile salvare il profilo';

  @override
  String get profileNameHint => 'Lettere latine, cifre, _ fino a 10 caratteri';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => 'Da 1 a 111';

  @override
  String get profileAboutHint => 'Fino a 100 caratteri (facoltativo)';

  @override
  String get profileProcessingPhoto => 'Elaborazione foto…';

  @override
  String get profileCropTitle => 'Scegli l’area dell’avatar';

  @override
  String get profileCropHint => 'Ingrandisci e sposta la foto';

  @override
  String get profileApply => 'Applica';

  @override
  String get profilePreparing => 'Preparazione…';

  @override
  String get profileGalleryTitle => 'Foto';

  @override
  String get profileGalleryAdd => 'Aggiungi foto';

  @override
  String get profileMakePrimary => 'Imposta come principale';

  @override
  String get profilePhotoDelete => 'Elimina foto';

  @override
  String get profilePhotosLimit => 'Puoi caricare fino a 3 foto';

  @override
  String get profilePhotosEmpty => 'Nessuna foto';

  @override
  String get profilePhotoUploadFailed => 'Impossibile caricare la foto';

  @override
  String get profilePhotoDeleteFailed => 'Impossibile eliminare la foto';

  @override
  String get profilePhotoTooLarge => 'La foto è troppo grande';

  @override
  String get profileSetPrimaryFailed => 'Impossibile impostare come principale';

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
    return 'Tris su una griglia $grid. Si gioca a turno; inizia X.';
  }

  @override
  String rulesWin(int n) {
    return 'Vittoria: allinea $n in fila in orizzontale, verticale o diagonale.';
  }

  @override
  String get rulesNoTimeLimit => 'Nessun limite di tempo per mossa.';

  @override
  String rulesTurnTime(String time) {
    return 'Tempo per mossa: $time. Lo scadere del tempo è una sconfitta.';
  }

  @override
  String rulesStake(String stake) {
    return 'Puntata: $stake.';
  }

  @override
  String get lossReasonTimeout => 'Tempo scaduto';

  @override
  String get lossReasonSurrender => 'Ti sei arreso';

  @override
  String get lossReasonCheckmate => 'Scacco matto';

  @override
  String get lossReasonNoMoves => 'Nessuna mossa';

  @override
  String get lossReasonGiveaway => 'Pedine rimaste';

  @override
  String get lossReasonCorners => 'Angoli vuoti';

  @override
  String get lossReasonOpponentOut => 'L’avversario è uscito';

  @override
  String get lossReasonFool => 'Sei il durak';

  @override
  String get lossReasonShips => 'Navi affondate';

  @override
  String get lossReasonLine => 'Tre in fila';

  @override
  String get lossReasonNardy => 'L’avversario ha portato fuori';

  @override
  String get lossReasonChips => 'Fiches finite';

  @override
  String get rulesSwap => 'Scambio lati: O può scambiarsi con X dopo la prima mossa di X.';

  @override
  String get rulesNoCenter => 'Niente centro: X non può giocare al centro alla prima mossa.';

  @override
  String get collectionSetLegends => 'Leggende';

  @override
  String get collectionSetSpace => 'Spazio';

  @override
  String get collectionSetGems => 'Gemme';

  @override
  String get collectionSetParty => 'Festa';

  @override
  String get collectionSetNature => 'Natura';

  @override
  String get collectionSetAdventures => 'Avventure';

  @override
  String collectionCardMeta(String amount) {
    return 'Collezione · vetrina · regalo · vendita · +$amount';
  }

  @override
  String get coinsDayOne => 'giorno';

  @override
  String get coinsDayFew => 'giorni';

  @override
  String get coinsDayMany => 'giorni';

  @override
  String get giftFriendTitle => 'Regala a un amico';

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
      other: '$count emoji · $price cad.',
      one: '$count emoji · $price cad.',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'Espandi pannello';

  @override
  String get chatsCollapsePanel => 'Comprimi pannello';

  @override
  String get chatReplySourceMissing => 'Messaggio originale non trovato';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Puntata $n argento',
      one: 'Puntata $n argento',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Puntata $n oro',
      one: 'Puntata $n oro',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sblocca puntate da $n argento',
      one: 'Sblocca puntate da $n argento',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sblocca puntate da $n oro',
      one: 'Sblocca puntate da $n oro',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'te stesso';

  @override
  String get chatReplyPeer => 'all\'interlocutore';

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
  String get statsTitle => 'Statistiche';

  @override
  String get statsLoadFailed => 'Impossibile caricare le statistiche';

  @override
  String get statsAllGames => 'Tutti i giochi';

  @override
  String get statsEmptyTitle => 'Nessuna partita giocata ancora';

  @override
  String get statsEmptyHint => 'Gioca la tua prima partita per vedere le statistiche qui.';

  @override
  String get statsWins => 'Vittorie';

  @override
  String get statsDraws => 'Pareggi';

  @override
  String get statsLosses => 'Sconfitte';

  @override
  String get statsWinRate => 'Percentuale di vittorie';

  @override
  String get statsTopWon => 'Più vittorie contro';

  @override
  String get statsTopDrawn => 'Più pareggi con';

  @override
  String get statsTopLost => 'Più sconfitte contro';

  @override
  String get statsTimePlayed => 'Tempo di gioco';

  @override
  String get statsYourScore => 'Il tuo punteggio';

  @override
  String get profileShowStats => 'Mostra statistiche';

  @override
  String get statsDurationZeroMinutes => '0 min';

  @override
  String get gameYouWonOpponentForfeit => 'L’avversario si è arreso. Hai vinto!';

  @override
  String get lobbyLeaveTitle => 'Lasciare la lobby?';

  @override
  String get lobbyLeaveConfirm => 'La lobby verrà eliminata dopo l’uscita. Gli amici invitati riceveranno un rifiuto.';

  @override
  String get lobbyLeave => 'Esci';

  @override
  String statsDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'Ti sei arreso. $name ha vinto';
  }

  @override
  String get supportTitle => 'Supporto';

  @override
  String get supportUnavailable => 'Il supporto non è disponibile';

  @override
  String get supportOpenFailed => 'Impossibile aprire la chat di supporto';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Ti sono stati accreditati $amount monete',
      one: 'Ti sono stati accreditati $amount monete',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Sono state detratte $amount monete',
      one: 'Sono state detratte $amount monete',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'Ti sono state accreditate monete';

  @override
  String get coinsClaim => 'Riscuoti';

  @override
  String get durakActionPass => 'Passo';

  @override
  String get durakRoleTook => 'Prende';

  @override
  String get durakRoleBeats => 'Copre';

  @override
  String get durakRoleThrowIn => 'Rinforzo';

  @override
  String get durakRoleTurn => 'Turno';

  @override
  String get durakRoleDefends => 'Difende';

  @override
  String get durakStatusTaking => 'Prende';

  @override
  String get durakHintDefenderTurn => 'Turno del difensore';

  @override
  String get gameYouEliminated => 'Sei fuori';

  @override
  String gameYouPlaced(int place) {
    return 'Sei arrivato $placeº';
  }

  @override
  String get gameOverNeutral => 'Partita finita';

  @override
  String gameTurnOf(String name) {
    return 'Turno di $name';
  }

  @override
  String get chatGroupTooltip => 'Chat di gruppo';

  @override
  String get lobbyChatNotReady => 'La chat della lobby non è ancora pronta';

  @override
  String get chatsGroupChat => 'Chat di gruppo';

  @override
  String chatsMembersCount(int count) {
    return 'Membri: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count pers.';
  }

  @override
  String get chatsYouSuffix => '(tu)';

  @override
  String get chatTitleDurak3 => 'Durak · 3 giocatori';

  @override
  String get chatTitleDurak4 => 'Durak · 4 giocatori';

  @override
  String get rulesTttUltimate => 'Ultimate: nove mini-griglie 3×3. Una mossa manda l’avversario su quella mini-griglia. Vinci completando una linea sulla meta-griglia.';

  @override
  String get rulesTttMulti3 => '3 giocatori: griglia 3×3, tre giocatori (X, O, △). Completa una linea con i tuoi segni per vincere.';

  @override
  String get rulesTttMulti4 => '4 giocatori: griglia 4×4, quattro giocatori (X, O, △, □). Completa una linea con i tuoi segni per vincere.';

  @override
  String get adminUsersTab => 'Utenti';

  @override
  String get adminSupportTab => 'Supporto';

  @override
  String get adminSearchHint => 'Cerca per email o nome';

  @override
  String get adminRoleAdmins => 'Admin';

  @override
  String get adminRoleUsers => 'Utenti';

  @override
  String get adminRoleAll => 'Tutti i ruoli';

  @override
  String get adminStatusFrozen => 'Bloccati';

  @override
  String get adminStatusActive => 'Attivi';

  @override
  String get adminStatusAny => 'Qualsiasi stato';

  @override
  String get adminOrderDesc => 'Decrescente';

  @override
  String get adminOrderAsc => 'Crescente';

  @override
  String adminLoadFailed(String error) {
    return 'Errore di caricamento: $error';
  }

  @override
  String get adminUsersEmpty => 'Nessun utente';

  @override
  String get adminSortLastSeen => 'Per ultima visita';

  @override
  String get adminSortEmail => 'Per email';

  @override
  String get adminSortCreated => 'Per data di iscrizione';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount br.';
  }

  @override
  String get adminRevokeAdmin => 'Rimuovi admin';

  @override
  String get adminGrantAdmin => 'Rendi admin';

  @override
  String get adminAdminRevoked => 'Diritti admin rimossi';

  @override
  String get adminAdminGranted => 'Diritti admin concessi';

  @override
  String get adminGrantCoins => 'Accredita monete';

  @override
  String get adminWriteSupport => 'Scrivi come supporto';

  @override
  String get adminUnfreeze => 'Sblocca';

  @override
  String get adminFreeze => 'Blocca';

  @override
  String get adminUnfrozen => 'Sbloccato';

  @override
  String get adminFrozenDone => 'Bloccato';

  @override
  String get adminResetPassword => 'Reimposta password';

  @override
  String get adminCoinsAmountHint => 'Quantità (negativo = addebito)';

  @override
  String get adminReasonOptional => 'Motivo (facoltativo)';

  @override
  String get adminGrantSent => 'Scheda inviata alla chat di supporto';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Addebitati $amount bronzo',
      one: 'Addebitati $amount bronzo',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'Accredita';

  @override
  String get adminNewPasswordHint => 'Nuova password (min. 6)';

  @override
  String get adminPasswordReset => 'Password reimpostata';

  @override
  String get adminResetVerb => 'Reimposta';

  @override
  String adminShortError(String error) {
    return 'Errore: $error';
  }

  @override
  String get adminSupportEmpty => 'Nessuna richiesta di supporto';

  @override
  String get adminUserFallback => 'Utente';

  @override
  String get apiErrTooManyRequests => 'Troppe richieste. Riprova più tardi.';

  @override
  String get apiErrMoveConflict => 'Conflitto di mossa. Riprova.';

  @override
  String get shopElixirs => 'Elixirs';

  @override
  String get shopElixirsSubtitle => 'Rejuvenate, age, or speed up collections';

  @override
  String get shopElixirsHelp => 'Three shelves: rejuvenation, aging, and acceleration. Each has six elixirs, one per collection set. An elixir works only on its own set.\n\nRejuvenation makes a collection one step newer, and never newer than new. Aging makes it one step older, and never older than shabby. Acceleration is only for a shabby item: three months left until vintage, once. An elixir never grants vintage by itself.\n\nA bought elixir stays in Items. Use it from the collection card or from the elixir card. Each use spends one.';

  @override
  String get elixirGroupRejuvenate => 'Ringiovanimento';

  @override
  String get elixirGroupAge => 'Invecchiamento';

  @override
  String get elixirGroupAccelerate => 'Accelerazione';

  @override
  String get elixirEffectRejuvenate => 'ringiovanimento';

  @override
  String get elixirEffectAge => 'invecchiamento';

  @override
  String get elixirEffectAccelerate => 'accelerazione';

  @override
  String get elixirAdjCelebration => 'festoso';

  @override
  String get elixirAdjNature => 'naturale';

  @override
  String get elixirAdjLegends => 'leggendario';

  @override
  String get elixirAdjCosmic => 'cosmico';

  @override
  String get elixirAdjAdventure => 'd\'avventura';

  @override
  String get elixirAdjJewels => 'prezioso';

  @override
  String elixirName(String adjective, String effect) {
    return 'Elisir $adjective di $effect';
  }

  @override
  String get elixirHelpRejuvenate => 'Makes the collection one step newer. Not newer than new.';

  @override
  String get elixirHelpAge => 'Makes the collection one step older. Not older than shabby.';

  @override
  String get elixirHelpAccelerate => 'Shabby only. Three months left until vintage, once.';

  @override
  String get elixirUseRejuvenate => 'Ringiovanire';

  @override
  String get elixirUseAge => 'Invecchiare';

  @override
  String get elixirUseAccelerate => 'Accelerare';

  @override
  String get elixirUse => 'Usa';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '$count ora',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '$count minuto',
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
  String get statsRecentTitle => 'Ultime partite';

  @override
  String get statsOutcomeWin => 'Vittoria';

  @override
  String get statsOutcomeLoss => 'Sconfitta';

  @override
  String get statsOutcomeDraw => 'Pareggio';

  @override
  String get statsAllModes => 'Tutte le modalità';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'Gioco';

  @override
  String get statsSelectMode => 'Modalità';

  @override
  String get statsRecentEmpty => 'Ancora nessuna partita';

  @override
  String rulesPlayers(int players) {
    return 'Giocatori: $players.';
  }

  @override
  String rulesMode(String mode) {
    return 'Modalità: $mode.';
  }

  @override
  String get gamesModeClassic => 'Classico';

  @override
  String rulesDeck(String deck) {
    return 'Mazzo: $deck.';
  }

  @override
  String get gamesPokerModeHoldem => 'Texas Hold’em';

  @override
  String get rulesStakeNone => 'Senza puntata.';

  @override
  String get rulesDominoSeaPair => 'Due doppi in una mossa: se hai i doppi di entrambe le estremità, puoi giocarli insieme, uno per estremità.';

  @override
  String get rulesDominoSeaLone => 'Se ti resta solo lo 0-0 si segnano 25, solo il 6-6 si segnano 50. Se restano esattamente 0-0 e 6-6 insieme, si segnano 12.';

  @override
  String get rulesDominoSeaFast => 'Mano veloce: se la mano si apre con il 6-6, chi la perde prende esattamente 50; con lo 0-0, 75. Si può aprire con 6-6 o 0-0 solo quando tutti gli avversari hanno già punti segnati. Un pesce in una mano veloce non conta.';

  @override
  String get dominoPlayPair => 'Due doppi';

  @override
  String get btEnableTitle => 'Bluetooth nelle vicinanze';

  @override
  String get btIntroText => 'Gioca e chatta senza internet con chi è vicino. I telefoni si trovano da soli.';

  @override
  String get btEnable => 'Attiva Bluetooth';

  @override
  String get btDisable => 'Disattiva Bluetooth';

  @override
  String get btStarting => 'Attivazione del Bluetooth…';

  @override
  String get btBlockedPermission => 'Serve l’accesso al Bluetooth. Consenti all’app di trovare i dispositivi vicini e, su Android, anche la posizione: senza di essa il sistema non permette di cercare i vicini.';

  @override
  String get btBlockedOff => 'Il Bluetooth è spento. Attivalo sul telefono.';

  @override
  String get btBlockedUnsupported => 'Il Bluetooth non è disponibile su questo dispositivo.';

  @override
  String get btOpenSettings => 'Apri impostazioni';

  @override
  String get btSearching => 'Ricerca di persone vicine…';

  @override
  String get btSearchingHint => 'Chiedi a un amico di aprire l’app e attivare la modalità offline e il Bluetooth.';

  @override
  String get btNearby => 'Vicino';

  @override
  String get btAway => 'Non vicino';

  @override
  String get btRoomEmpty => 'I messaggi passano direttamente da telefono a telefono e sono salvati solo lì.';

  @override
  String get btRoomAway => 'Questa persona non è vicina. Il messaggio partirà quando comparirà.';

  @override
  String get btOnLink => 'Connesso';

  @override
  String get btRadioOffRoom => 'Bluetooth è spento. Attivalo sul dispositivo.';

  @override
  String get btRoomQueued => 'Questa persona è vicina. Il messaggio partirà all’apertura del canale.';

  @override
  String get btFriendWhenOnline => 'La richiesta partirà quando tornerai online.';

  @override
  String get btDeleteChat => 'Elimina conversazione';

  @override
  String get btPlay => 'Via Bluetooth';

  @override
  String get btPlayBot => 'Con un bot';

  @override
  String get btLobbyTitle => 'Partita via Bluetooth';

  @override
  String get btLobbySearching => 'Ricerca di un avversario vicino…';

  @override
  String get btLobbyHint => 'L’avversario deve aprire lo stesso gioco e toccare «Via Bluetooth».';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'Giocatori: $count di $max';
  }

  @override
  String get btLobbyStart => 'Inizia partita';

  @override
  String btLobbyWaitHost(String name) {
    return '$name avvierà la partita';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name cerca un avversario in un altro gioco';
  }

  @override
  String get btLobbyFailed => 'Impossibile avviare la partita. Riprova.';

  @override
  String get btYou => 'Tu';

  @override
  String btPlayerLeft(String name) {
    return '$name ha lasciato la partita';
  }

  @override
  String btPlayerWaiting(String name) {
    return 'Connessione con $name persa. In attesa…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name è di nuovo qui';
  }

  @override
  String btHostLeft(String name) {
    return 'Partita chiusa: $name è uscito';
  }

  @override
  String get btOfflineHint => 'Con gli amici vicini puoi giocare e chattare via Bluetooth.';

  @override
  String get gameNewGame => 'Nuova partita';

  @override
  String get onlineOfferTitle => 'Modalità offline';

  @override
  String get onlineOfferBody => 'La modalità offline è attiva: senza internet sono disponibili solo Bluetooth e partite contro i bot.';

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
  String get onlineGoOnlineNoServer => 'Nessuna connessione al server.';

  @override
  String get petTitle => 'Animale';

  @override
  String get petClassBase => 'Base';

  @override
  String get petClassSmart => 'Intelligente';

  @override
  String get petClassCheerful => 'Allegro';

  @override
  String get petClassCunning => 'Furbo';

  @override
  String get petClassBold => 'Audace';

  @override
  String get petStageChick => 'Pulcino';

  @override
  String get petStageAdult => 'Adulto';

  @override
  String get petStageWise => 'Saggio';

  @override
  String petHealthValue(int health) {
    return 'Salute: $health';
  }

  @override
  String get petMoodHealthy => 'L\'animale è vispo e sazio';

  @override
  String get petMoodTired => 'L\'animale è stanco';

  @override
  String get petMoodWeak => 'L\'animale si indebolisce senza cure';

  @override
  String get petBonusTitle => 'Bonus vittoria';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'Partite: $progress su 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'Oro: $progress su 100 ($gold)';
  }

  @override
  String get petClassHint => 'La classe segue i giochi preferiti: scacchi e dama — intelligente; tris e UNO — allegro; durak e poker — furbo; battaglia navale, nardy e domino — audace.';

  @override
  String get petFeedTitle => 'Nutrire';

  @override
  String get petFeedBronze => 'Bronzo';

  @override
  String get petFeedSilver => 'Argento';

  @override
  String get petFeedGold => 'Oro';

  @override
  String get petFeedAction => 'Nutrire';

  @override
  String get petFeedConfirmTitle => 'Nutrire l\'animale?';

  @override
  String get petFeedConfirmBronze => 'Spendere 1 bronzo e alzare un po\' la salute?';

  @override
  String get petFeedConfirmSilver => 'Spendere 1 argento e ripristinare la salute?';

  @override
  String get petFeedConfirmGold => 'Spendere 1 oro: pausa fame e crescita del bonus?';

  @override
  String get petFeedSuccess => 'L\'animale è stato nutrito';

  @override
  String get petFeedOffline => 'Senza rete non si può nutrire';

  @override
  String get petPeerHint => 'Classe, stadio e aspetto dell\'animale di questo giocatore';

  @override
  String petFindBronze(String amount) {
    return 'L\'animale ha trovato $amount';
  }

  @override
  String petFindSilver(String amount) {
    return 'L\'animale ha trovato $amount';
  }

  @override
  String petFindGold(String amount) {
    return 'L\'animale ha trovato $amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'Animale: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Seasonal background effects';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => 'Grafica semplificata';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'Attiva per nascondere neve, particelle, lente ed effetti pesanti. Disattiva per rivedere lo sfondo stagionale. Si attiva da sola sui dispositivi deboli';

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
  String get seasonLoadFailed => 'Impossibile caricare la stagione';
}
