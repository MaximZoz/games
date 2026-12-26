import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Zozu Games';

  @override
  String get navHome => 'Beranda';

  @override
  String get navProfile => 'Profil';

  @override
  String get navFriends => 'Teman';

  @override
  String get navChats => 'Obrolan';

  @override
  String get navGames => 'Game';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsLanguageSystem => 'Default sistem';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeLight => 'Terang';

  @override
  String get settingsThemeDusk => 'Senja';

  @override
  String get settingsThemeNight => 'Malam';

  @override
  String get settingsThemeLightHint => 'Latar terang, teks hitam';

  @override
  String get settingsThemeDuskHint => 'Latar gelap hangat';

  @override
  String get settingsThemeNightHint => 'Latar gelap dingin';

  @override
  String get settingsThemeNeon => 'Neon';

  @override
  String get settingsThemeNeonHint => 'Cyberpunk: cyan dan magenta';

  @override
  String get settingsThemeLocked => 'Terkunci — beli tema dulu';

  @override
  String get settingsThemeNeedPurchase => 'Beli tema Neon dulu';

  @override
  String get settingsThemeBuyOffline => 'Tema hanya bisa dibeli saat online';

  @override
  String get settingsSoundTitle => 'Suara';

  @override
  String get settingsSoundSubtitle => 'Game dan notifikasi';

  @override
  String get settingsSoundGames => 'Game';

  @override
  String get settingsSoundNotifications => 'Notifikasi';

  @override
  String get settingsSoundTurn => 'Giliran';

  @override
  String get settingsHapticsTitle => 'Getar';

  @override
  String get settingsHapticsSubtitle => 'Ketukan, kemenangan, pembagian, dan notifikasi';

  @override
  String get settingsGamepadTitle => 'Kontroler';

  @override
  String get settingsGamepadSubtitle => 'Gamepad untuk menu dan pertandingan';

  @override
  String settingsGamepadConnected(String name) {
    return 'Terhubung: $name';
  }

  @override
  String get settingsGamepadDisconnected => 'Gamepad tidak ditemukan. Sambungkan kontroler dan tekan tombol apa saja.';

  @override
  String get settingsGamepadGenericName => 'Kontroler';

  @override
  String get settingsGamepadHelpNavigate => 'Navigasi';

  @override
  String get settingsGamepadHelpConfirm => 'Pilih';

  @override
  String get settingsGamepadHelpBack => 'Kembali';

  @override
  String get settingsGamepadHelpTabs => 'Tab';

  @override
  String get settingsGamepadHelpPlay => 'Kursor papan dan kartu di tangan: dam, tic-tac-toe, kapal perang, durak, uno, poker, dan backgammon';

  @override
  String get settingsGamepadHelpCards => 'Kartu';

  @override
  String get settingsGamepadHelpKeyboard => 'Papan ketik';

  @override
  String get settingsGamepadHelpBalance => 'Saldo';

  @override
  String get settingsGamepadHelpLogout => 'Keluar';

  @override
  String get settingsGamepadHelpPage => 'Halaman';

  @override
  String get settingsGamepadLayoutXbox => 'Tata letak Xbox';

  @override
  String get settingsGamepadLayoutPlayStation => 'Tata letak PlayStation';

  @override
  String get settingsGamepadLayoutNintendo => 'Tata letak Nintendo';

  @override
  String get gamepadKeyboardTitle => 'Papan ketik';

  @override
  String get gamepadKeyboardSpace => 'Spasi';

  @override
  String get gamepadLegendConfirm => 'Pilih';

  @override
  String get gamepadLegendBack => 'Kembali';

  @override
  String get gamepadLegendTabs => 'Tab';

  @override
  String get gamepadLegendCycle => 'Ubah';

  @override
  String gamepadConnectedSnack(String name) {
    return 'Kontroler terhubung: $name';
  }

  @override
  String get settingsOfflineModeTitle => 'Mode jaringan';

  @override
  String get settingsOfflineModeSubtitle => 'Offline: main bot segera, tanpa taruhan dan hadiah, tanpa obrolan dan teman. Pembelian disimpan dan diterapkan di mode online. Online — saat ada internet atau sesuai pengaturan pengguna.';

  @override
  String get settingsModeOnline => 'Online';

  @override
  String get settingsModeOffline => 'Offline';

  @override
  String get gamesAlternateStartsHint => 'Bergiliran siapa yang memulai partai';

  @override
  String get rulesAlternateStarts => 'Siapa yang jalan duluan bergantian tiap partai.';

  @override
  String get offlineBadgeTooltip => 'Mode offline';

  @override
  String get offlineBadgeNoLink => 'Tidak ada koneksi';

  @override
  String get offlineBadgeCanGoOnline => 'Terhubung — bisa kembali online';

  @override
  String get offlineModePopupTitle => 'Mode offline';

  @override
  String get offlineModePopupBody => 'Mode offline aktif. Main bot tanpa taruhan dan hadiah. Obrolan, teman, dan lobi disembunyikan. Pembelian diterapkan di mode online.';

  @override
  String get offlineModePopupSettings => 'Pengaturan';

  @override
  String get offlineModeOfferBody => 'Tidak ada internet atau koneksi sangat lambat. Anda bisa mengaktifkan mode offline dan bermain lawan bot.';

  @override
  String get offlineModeOfferAction => 'Aktifkan offline';

  @override
  String get serverUnreachableTitle => 'Tidak ada koneksi ke server';

  @override
  String get serverUnreachableBody => 'Server tidak dapat dihubungi. Periksa internet lalu coba lagi, atau beralih ke mode offline.';

  @override
  String get serverUnreachableGoOffline => 'Beralih ke offline';

  @override
  String get serverUnreachableStillDown => 'Koneksi masih belum ada.';

  @override
  String get serverReachableAgain => 'Koneksi ke server pulih.';

  @override
  String get offlineOnlineOnlyHint => 'Tersedia dalam mode online';

  @override
  String get gamesPlay => 'Main';

  @override
  String get offlineGameTitle => 'Main lawan bot';

  @override
  String get offlineGameHint => 'Tanpa taruhan dan hadiah · hanya offline';

  @override
  String get offlineBotWon => 'Bot menang';

  @override
  String get offlineBotThinking => 'Bot berpikir…';

  @override
  String get offlinePlayAgain => 'Game baru';

  @override
  String offlineBotName(int n) {
    return 'Bot $n';
  }

  @override
  String get durakActionTake => 'Ambil';

  @override
  String get durakActionAll => 'Semua';

  @override
  String get durakActionDone => 'Selesai';

  @override
  String get durakActionBito => 'Beat';

  @override
  String get durakHintDefend => 'Bertahan';

  @override
  String get durakHintDefendOrTransfer => 'Bertahan atau alihkan';

  @override
  String get durakHintOpponentDefends => 'Lawan bertahan';

  @override
  String get durakHintThrowInFirst => 'Tambah kartu (maks. 5 di pukulan pertama)';

  @override
  String get durakHintThrowIn => 'Tambah kartu atau tunggu pertahanan';

  @override
  String get durakHintOpponentThrows => 'Lawan membuang';

  @override
  String get durakHintTakeFollow => 'Buang setelah ambil atau ketuk «Selesai»';

  @override
  String get durakHintOpponentTakeFollow => 'Lawan bisa membuang setelah ambil';

  @override
  String get durakHintBito => 'Buang kartu atau katakan «Bito»';

  @override
  String get durakHintOpponentBito => 'Lawan membuang atau bilang «Bito»';

  @override
  String get durakHintYourAttack => 'Giliran Anda — serang';

  @override
  String get durakHintOpponentAttack => 'Lawan menyerang';

  @override
  String get durakHintYouLost => 'Anda kalah — Anda durak';

  @override
  String get durakHintDrawAllOut => 'Seri — semua keluar';

  @override
  String get durakHintYouFinished => 'Anda keluar — menunggu akhir';

  @override
  String get durakFirstLeadYou => 'Anda jalan dulu';

  @override
  String get durakFirstLeadOpponent => 'Lawan jalan dulu';

  @override
  String get durakFirstLeadBot => 'Bot jalan dulu';

  @override
  String durakFirstLeadOf(String name) {
    return '$name jalan dulu';
  }

  @override
  String get durakFirstLeadReason => 'Truf terendah';

  @override
  String get shopPurchaseQueued => 'Pembelian disimpan — akan diterapkan di mode online';

  @override
  String shopPurchaseApplied(String title) {
    return '$title — pembelian diterapkan';
  }

  @override
  String shopPurchaseRejected(String title, String reason) {
    return '$title — pembelian tidak diterapkan: $reason';
  }

  @override
  String get settingsFriendsOnlyTitle => 'Pesan hanya dari teman';

  @override
  String get settingsFriendsOnlySubtitle => 'Non-teman hanya bisa mengirim emoji. Jika spam jadi masalah, blokir pengguna sementara.';

  @override
  String get settingsNotifications => 'Notifikasi';

  @override
  String get settingsPushChat => 'Obrolan';

  @override
  String get settingsPushFriends => 'Teman';

  @override
  String get settingsPushGames => 'Game';

  @override
  String get settingsPushRewards => 'Hadiah';

  @override
  String settingsAppVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get appUpdateTitle => 'Pembaruan tersedia';

  @override
  String get appUpdateBody => 'Versi baru aplikasi tersedia. Perbarui untuk melanjutkan.';

  @override
  String get appUpdateWhatsNew => 'Yang baru';

  @override
  String get appUpdateOk => 'Perbarui';

  @override
  String get appUpdateLaterBanner => 'Kami akan memperbarui aplikasi setelah game ini';

  @override
  String get loginTitle => 'Masuk';

  @override
  String get loginSubtitle => 'Masukkan email atau nama pengguna dan kata sandi';

  @override
  String get loginEmailLabel => 'Email atau nama pengguna';

  @override
  String get loginPasswordLabel => 'Kata sandi';

  @override
  String get loginSubmit => 'Masuk';

  @override
  String get loginNoAccount => 'Belum punya akun? Daftar';

  @override
  String get loginEmailRequired => 'Masukkan email atau nama pengguna';

  @override
  String get loginPasswordRequired => 'Masukkan kata sandi';

  @override
  String get loginTooltip => 'Masuk';

  @override
  String get logoutTooltip => 'Keluar';

  @override
  String get registerTitle => 'Daftar';

  @override
  String get registerSubtitle => 'Buat akun untuk bermain';

  @override
  String get registerNameLabel => 'Nama (nama pengguna)';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'Kata sandi';

  @override
  String get registerSubmit => 'Daftar';

  @override
  String get registerHaveAccount => 'Sudah punya akun? Masuk';

  @override
  String get registerNameRequired => 'Masukkan nama';

  @override
  String get registerNameNoSpaces => 'Nama tidak boleh berisi spasi';

  @override
  String get registerNameMax => 'Maksimal 20 karakter';

  @override
  String get registerNameHint => 'Hingga 20 karakter';

  @override
  String get registerEmailRequired => 'Masukkan email';

  @override
  String get registerEmailInvalid => 'Email tidak valid';

  @override
  String get registerPasswordHint => 'Minimal 6 karakter';

  @override
  String get registerPasswordMin => 'Kata sandi minimal 6 karakter';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonEdit => 'Ubah';

  @override
  String get commonReply => 'Balas';

  @override
  String get commonSend => 'Kirim';

  @override
  String get commonClose => 'Tutup';

  @override
  String get openInApp => 'Buka di aplikasi';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonLoading => 'Memuat…';

  @override
  String get commonError => 'Kesalahan';

  @override
  String get commonOnline => 'daring';

  @override
  String get commonOffline => 'luring';

  @override
  String get commonOnlineCap => 'Daring';

  @override
  String get commonUser => 'Pengguna';

  @override
  String get commonPlayer => 'Pemain';

  @override
  String get commonAboutMe => 'Tentang saya';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonAccept => 'Terima';

  @override
  String get commonDecline => 'Tolak';

  @override
  String get commonCreating => 'Membuat…';

  @override
  String get commonSearching => 'Mencari…';

  @override
  String get commonInsufficientCoins => 'Koin tidak cukup';

  @override
  String get commonNotFound => 'Tidak ditemukan';

  @override
  String get commonServerErrorShort => 'Error server';

  @override
  String get commonForbidden => 'Akses ditolak';

  @override
  String get commonUserBlocked => 'Pengguna diblokir';

  @override
  String get commonUserNotFound => 'Pengguna tidak ditemukan';

  @override
  String get commonGenericError => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get apiErrWrongGameType => 'Jenis permainan salah';

  @override
  String get apiErrWrongGameTypeOrState => 'Jenis atau status permainan salah';

  @override
  String get apiErrLobbyFull => 'Lobi penuh';

  @override
  String get apiErrBadState => 'Status permainan tidak valid';

  @override
  String get apiErrIllegalMove => 'Gerakan tidak sah';

  @override
  String get apiErrUnknownMoveType => 'Jenis gerakan tidak dikenal';

  @override
  String get apiErrNoOpponents => 'Tidak ada lawan';

  @override
  String get apiErrNoOpponentsRematch => 'Tidak ada lawan untuk rematch';

  @override
  String get apiErrAlreadyInLobby => 'Anda sudah di lobi ini';

  @override
  String get apiErrGameNotActive => 'Permainan tidak aktif';

  @override
  String get apiErrNotInBattle => 'Bukan fase pertempuran';

  @override
  String get apiErrNotInSetup => 'Bukan fase penempatan';

  @override
  String get apiErrAlreadyReady => 'Anda sudah siap';

  @override
  String get apiErrAlreadyForfeited => 'Anda sudah menyerah';

  @override
  String get apiErrYouHaveForfeited => 'Anda telah menyerah';

  @override
  String get apiErrNoDrawOffer => 'Tidak ada tawaran seri';

  @override
  String get apiErrDrawOnlyPvp => 'Seri hanya lawan pemain';

  @override
  String get apiErrDrawOnly1v1 => 'Seri hanya di 1 lawan 1';

  @override
  String get apiErrDrawVsBot => 'Seri tidak tersedia lawan bot';

  @override
  String get apiErrDrawMultiplayer => 'Seri tidak tersedia di multipemain';

  @override
  String get apiErrDeck24TwoPlayers => 'Dek 24 hanya untuk 2 pemain';

  @override
  String get apiErrDeck52ThreeOrFour => 'Dek 52 memerlukan 3 atau 4 pemain';

  @override
  String get apiErrAccountFrozen => 'Akun dibekukan';

  @override
  String get apiErrTurnTimeInvalid => 'Waktu giliran harus 0, 20, 60, atau 600 detik';

  @override
  String get timeJustNow => 'baru saja';

  @override
  String get timeYesterday => 'kemarin';

  @override
  String timeMinutesAgo(int count) {
    return '$count mnt lalu';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count jam lalu';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count hr lalu';
  }

  @override
  String get timeWeekAgo => 'seminggu lalu';

  @override
  String timeWeeksAgo(int count) {
    return '$count mgg lalu';
  }

  @override
  String get timeMonthAgo => 'sebulan lalu';

  @override
  String timeMonthsAgo(int count) {
    return '$count bln lalu';
  }

  @override
  String get timeYearAgo => 'setahun lalu';

  @override
  String timeYearsAgo(int count) {
    return '$count thn lalu';
  }

  @override
  String get weekdaySun => 'Min';

  @override
  String get weekdayMon => 'Sen';

  @override
  String get weekdayTue => 'Sel';

  @override
  String get weekdayWed => 'Rab';

  @override
  String get weekdayThu => 'Kam';

  @override
  String get weekdayFri => 'Jum';

  @override
  String get weekdaySat => 'Sab';

  @override
  String get monthJan => 'Jan';

  @override
  String get monthFeb => 'Feb';

  @override
  String get monthMar => 'Mar';

  @override
  String get monthApr => 'Apr';

  @override
  String get monthMay => 'Mei';

  @override
  String get monthJun => 'Jun';

  @override
  String get monthJul => 'Jul';

  @override
  String get monthAug => 'Agu';

  @override
  String get monthSep => 'Sep';

  @override
  String get monthOct => 'Okt';

  @override
  String get monthNov => 'Nov';

  @override
  String get monthDec => 'Des';

  @override
  String get homeAchievements => 'Pencapaian';

  @override
  String get homeAchievementsSubtitle => 'Hasil game Anda';

  @override
  String get homeAchievementsRewards => 'Ada hadiah yang bisa diklaim';

  @override
  String get homeCoins => 'Koin';

  @override
  String get homeCoinsSubtitle => 'Saldo dan hadiah';

  @override
  String get homeCoinsDailyReward => 'Hadiah login harian tersedia';

  @override
  String get homeItems => 'Item';

  @override
  String get homeItemsInventory => 'Inventaris Anda';

  @override
  String get homeItemsGifted => 'Seseorang memberi Anda koleksi';

  @override
  String get homeItemsIncome => 'Pendapatan koleksi siap diklaim';

  @override
  String get homeShop => 'Toko';

  @override
  String get homeShopSubtitle => 'Emoji, taruhan, koleksi, tema';

  @override
  String get gamesTitle => 'Game';

  @override
  String get gamesFindMatch => 'Cari game';

  @override
  String get gamesMyTurn => 'Giliran Anda';

  @override
  String get gamesWaiting => 'Menunggu';

  @override
  String get gamesLobbyTab => 'Lobi';

  @override
  String get gamesTicTacToe => 'XOX';

  @override
  String get gamesDurak => 'Durak';

  @override
  String get gamesBattleship => 'Battleship';

  @override
  String get gamesBattleshipRandomPlace => 'Place randomly';

  @override
  String get gamesBattleshipConfirmPlace => 'Ready';

  @override
  String get gamesBattleshipRotate => 'Putar';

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
    return '$name: tenggelam $sunk, sisa $left';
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
  String get gamesNardyModeShort => 'Pendek';

  @override
  String get gamesNardyModeLong => 'Panjang';

  @override
  String get gamesCheckers => 'Dam';

  @override
  String get gamesCheckersModeRussian => 'Rusia';

  @override
  String get gamesCheckersModeEnglish => 'Inggris';

  @override
  String get gamesCheckersModeGiveaway => 'Giveaway';

  @override
  String get gamesCheckersModeCorners => 'Sudut';

  @override
  String get gamesChess => 'Catur';

  @override
  String get gamesDomino => 'Domino';

  @override
  String get gamesDominoModeKozel => 'Kambing';

  @override
  String get gamesDominoModeClassic => 'Klasik';

  @override
  String get gamesDominoModeSea => 'Laut';

  @override
  String get rulesDominoDeal => 'Setiap pemain mendapat 7 kartu. Untuk 2 atau 3 pemain sisanya di tumpukan; untuk 4 tumpukan kosong.';

  @override
  String get rulesDominoOpen => 'Ronde pertama dibuka dobel terkecil dari 1-1 sampai 6-6, lalu 0-0. Jika tidak ada dobel, kartu tertinggi yang membuka dan harus dimainkan.';

  @override
  String get rulesDominoPlay => 'Letakkan kartu di ujung terbuka dengan angka yang sama. Dobel di ujung tidak mengubah angka itu.';

  @override
  String get rulesDominoDraw => 'Jika tidak bisa main, ambil satu per satu sampai bisa atau tumpukan habis. Kartu terakhir boleh diambil. Jika tetap tidak bisa, lewat.';

  @override
  String get rulesDominoScore => 'Akhir ronde setiap orang mencatat jumlah mata kartunya. Yang habis mencatat 0. Sampai 101: yang mencapai adalah kambing dan kalah.';

  @override
  String get rulesDominoFish => 'Ikan: tumpukan kosong dan tidak ada yang bisa meletakkan. Jumlah terendah yang unik mencatat 0, yang lain mencatat jumlahnya. Jika minimum sama, semua mencatat.';

  @override
  String get rulesDominoMatch => 'Jika beberapa orang melewati 101 dalam satu ronde, kambing adalah skor tertinggi. Pemenang adalah skor terendah. Jika semua seri, hasilnya seri.';

  @override
  String get rulesDominoOffline => 'Offline: kamu dan bot. Bot menghitung angka dan tidak mengintip kartu tersembunyi.';

  @override
  String rulesDominoMode(String mode) {
    return 'Mode: $mode';
  }

  @override
  String get rulesDominoClassicDeal => 'Dua atau tiga pemain dapat 7, empat dapat 5. Sisanya di bazar.';

  @override
  String get rulesDominoClassicOpen => 'Tangan pertama dibuka dobel 6, lalu 0-0, lalu dobel lebih kecil. Tanpa dobel, batu tertinggi wajib dimainkan.';

  @override
  String get rulesDominoClassicScore => 'Yang habis mencatat jumlah lawan. Yang pertama mencapai 100 menang.';

  @override
  String get rulesDominoClassicFish => 'Saat macet, tangan teringan yang tunggal mencatat selisih tiap tangan lain. Seri minimum tidak mencatat.';

  @override
  String get rulesDominoClassicMatch => 'Skor tertinggi yang sama berbagi menang. Jika semua sama, seri.';

  @override
  String get rulesDominoSeaSame => 'Bagi, buka, dan ambil seperti Kambing. Rantai punya dua ujung.';

  @override
  String get rulesDominoSeaScore => 'Hanya yang kalah di tangan itu yang mencatat — pemain dengan sisa angka terbanyak. Jika ada dua, tidak ada yang mencatat. Di bawah 25 tidak dicatat.';

  @override
  String get rulesDominoSeaWipe => 'Jika dua pemain sama-sama 25 atau lebih, tangan itu tidak dicatat siapa pun.';

  @override
  String get rulesDominoSeaBlank => 'Menutup dengan 0-0 langsung mengakhiri pertandingan: kambingnya adalah pemain dengan sisa angka terbanyak, berapa pun skornya.';

  @override
  String get rulesDominoSeaSix => 'Menutup dengan 6-6 terakhir mengenakan 100 pada yang kalah dan mengosongkan skor pertandingan penutup.';

  @override
  String get rulesDominoSeaMatch => 'Pertandingan sampai 125. Yang mencapai kalah.';

  @override
  String get dominoBoneyard => 'Tumpukan';

  @override
  String get dominoChooseEnd => 'Pilih ujung';

  @override
  String get dominoFish => 'Ikan';

  @override
  String get dominoYouGoat => 'Kamu kambingnya';

  @override
  String dominoGoatNamed(String name) {
    return 'Kambing — $name';
  }

  @override
  String get dominoLeft => 'Kiri';

  @override
  String get dominoRight => 'Kanan';

  @override
  String get gamesChessModeClassic => 'Klasik';

  @override
  String get gamesChessModeRapid => 'Cepat';

  @override
  String get gamesChessModeBlitz => 'Kilat';

  @override
  String get gamesChessModeBullet => 'Peluru';

  @override
  String get chessPieceQueen => 'Menteri';

  @override
  String get chessPieceRook => 'Benteng';

  @override
  String get chessPieceBishop => 'Gajah';

  @override
  String get chessPieceKnight => 'Kuda';

  @override
  String get chessPromotionTitle => 'Promosi pion';

  @override
  String get chessDrawStalemate => 'Seri: pat';

  @override
  String get chessDrawInsufficient => 'Seri: materi tidak cukup';

  @override
  String get chessDrawRepetition => 'Seri: pengulangan tiga kali';

  @override
  String get chessDrawFiftyMove => 'Seri: aturan 50 langkah';

  @override
  String get chessCheck => 'Sekak';

  @override
  String get rulesCheckersPlayers => 'Pemain: 2.';

  @override
  String rulesCheckersMode(String mode) {
    return 'Mode: $mode.';
  }

  @override
  String rulesCheckersTime(String time) {
    return 'Время на ход: $time. Если время вышло — проигрыш.';
  }

  @override
  String get rulesCheckersIntro => 'Papan 8×8. Dua pemain.';

  @override
  String get rulesCheckersPlay => 'Makan wajib. Damka dan bidak harus lanjut selama dari petak mendarat masih bisa makan — tidak boleh berhenti di tengah. Jika ada beberapa arah, pilih yang mana saja, tidak wajib yang terpanjang. Bidak di baris terakhir menjadi damka.';

  @override
  String get rulesCheckersWin => 'В русских шашках побеждает тот, кто съел все шашки соперника или лишил его хода. В поддавках наоборот: кто не может ходить — выигрывает.';

  @override
  String get rulesCheckersOfflineBot => 'Офлайн: партия против бота.';

  @override
  String get rulesCheckersPlayRussian => 'Dam Rusia: masing-masing 12 buah di petak gelap. Bidak maju diagonal dan makan maju atau mundur. Raja terbang berapa petak saja. Makan wajib: lanjut jika masih bisa, tetapi jika ada beberapa arah pilih yang mana saja, tidak wajib yang terpanjang. Menang dengan memakan semua buah atau membuat lawan kehabisan langkah.';

  @override
  String get rulesCheckersPlayEnglish => 'Dam Inggris: masing-masing 12 buah. Bidak hanya maju dan makan diagonal ke depan. Raja maju satu petak diagonal. Makan wajib. Menang dengan memakan semua buah atau membuat lawan kehabisan langkah.';

  @override
  String get rulesCheckersPlayGiveaway => 'Giveaway: langkahnya sama seperti dam Rusia, tetapi tujuannya terbalik — kehilangan semua buah atau kehabisan langkah. Makan tetap wajib.';

  @override
  String get rulesCheckersPlayCorners => 'Sudut: buah mulai di sudut berlawanan. Bergerak ke petak kosong di samping secara horizontal atau vertikal, atau melompati buah apa pun tanpa mengambilnya. Tujuannya membawa semua buah ke sudut lawan.';

  @override
  String get rulesCheckersPlayCornersNoReturn => 'Buah yang sudah meninggalkan sudut awalnya tidak boleh kembali ke sana.';

  @override
  String get rulesCheckersPlayCornersLeaveHome => 'Buah yang masih di rumah harus keluar dalam 25 langkah pertama pemain.';

  @override
  String get rulesCheckersDrawRussian => 'Seri jika posisi berulang tiga kali, atau 15 langkah tiap pihak tanpa kemajuan: tanpa makan, langkah pion, atau promosi.';

  @override
  String get rulesCheckersDrawEnglish => 'Seri jika posisi berulang tiga kali, jika 40 langkah tiap pihak tanpa makan dan langkah pion, atau tersisa satu ratu tiap pihak.';

  @override
  String get rulesCheckersDrawGiveaway => 'Seri jika posisi berulang tiga kali, atau 15 langkah tiap pihak di giveaway tanpa kemajuan: tanpa makan, langkah pion, atau promosi.';

  @override
  String get rulesCheckersDrawCorners => 'Seri jika posisi berulang tiga kali, atau 25 langkah tiap pihak tidak menambah bidak di sudut target.';

  @override
  String get rulesChessPlayers => 'Pemain: 2.';

  @override
  String rulesChessMode(String mode) {
    return 'Mode: $mode.';
  }

  @override
  String get rulesChessPlayClassic => 'Papan 8×8. Setiap sisi punya raja, menteri, dua benteng, dua gajah, dua kuda, dan delapan pion. Putih jalan dulu. Langkah biasa, en passant, promosi, dan rokade. Menang dengan skakmat atau lawan menyerah.';

  @override
  String get rulesChessDrawClassic => 'Seri karena pat, pengulangan tiga kali, aturan 50 langkah, material kurang, atau kesepakatan.';

  @override
  String get rulesChessClockClassic => 'Jam: 60+0 — 60 menit untuk seluruh partai, tanpa tambahan.';

  @override
  String get rulesChessClockRapid => 'Jam: 10+0 — 10 menit untuk seluruh partai, tanpa tambahan.';

  @override
  String get rulesChessClockBlitz => 'Jam: 5+0 — 5 menit untuk seluruh partai, tanpa tambahan.';

  @override
  String get rulesChessClockBullet => 'Jam: 3+2 — 3 menit plus 2 detik per langkah.';

  @override
  String get checkersDrawRepetition => 'Seri — posisi terulang tiga kali';

  @override
  String get checkersDrawNoProgress => 'Seri — langkah tidak menuju kemenangan';

  @override
  String get checkersDrawInsufficient => 'Seri — material tidak cukup untuk menang';

  @override
  String get rulesNardyTitle => 'Backgammon — aturan';

  @override
  String get rulesNardyPlayers => 'Pemain: 2.';

  @override
  String rulesNardyMode(String mode) {
    return 'Mode: $mode.';
  }

  @override
  String get rulesNardyIntro => 'Papan 24 titik, masing-masing 15 bidak. Dua dadu: satu bidak jumlah atau dua bidak mata dadu.';

  @override
  String get rulesNardyPlayShort => 'Pendek: saling mendekat dan boleh memukul bidak tunggal. Bidak yang dipukul ke bar dan harus masuk lagi. Jika semua di rumah, turunkan dari papan.';

  @override
  String get rulesNardyPlayLong => 'Panjang: keduanya mulai dari kepala yang sama dan searah. Dari kepala hanya satu bidak per giliran. Memukul tidak boleh. Jika semua di rumah, turunkan.';

  @override
  String get rulesNardyWin => 'Yang pertama menurunkan semua bidak menang.';

  @override
  String get rulesNardySixPrime => 'Anda tidak boleh menutup enam titik berturut-turut selama belum ada bidak lawan yang melewatinya.';

  @override
  String get nardyRoll => 'Lempar dadu';

  @override
  String get nardySkipTurn => 'Lewati giliran';

  @override
  String get nardyUndoMove => 'Batalkan';

  @override
  String get nardyDoneTurn => 'Selesai';

  @override
  String get nardyAutoConfirm => 'Konfirmasi otomatis';

  @override
  String get nardyAutoConfirmHint => 'Setelah semua langkah, giliran langsung berpindah';

  @override
  String get nardyLayoutToggle => 'Ubah susunan';

  @override
  String get nardyNoMoves => 'Tidak ada langkah';

  @override
  String get nardyYourRoll => 'Lemparan Anda';

  @override
  String get nardyPipsShort => 'Sisa:';

  @override
  String get nardyYouWonMars => 'Anda menang — gammon!';

  @override
  String get nardyYouLostMars => 'Kalah — gammon';

  @override
  String get rulesNardyOfflineBot => 'Offline: bermain melawan bot.';

  @override
  String rulesUnoPlayers(int players) {
    return 'Pemain: $players.';
  }

  @override
  String get rulesUnoOfflineBot => 'Main lawan bot, tanpa batas waktu giliran.';

  @override
  String get rulesUnoIntro => 'Setiap pemain mendapat 7 kartu. Mainkan kartu warna sama atau peringkat sama (angka atau aksi yang sama).';

  @override
  String get rulesUnoPlay => 'Lewati — pemain berikutnya kehilangan giliran. Balik arah berdua berfungsi seperti Lewati. +2 hanya menumpuk di +2 dan +4 hanya di +4: penalti dijumlahkan (dua +2 membuat berikutnya mengambil 4). +2 tidak boleh di atas +4. Yang tidak menumpuk mengambil seluruh tumpukan dan dilewati. Dua kartu identik non-hitam (mis. dua 8 kuning) dibuang bersama: mainkan satu, kembarannya ikut otomatis.';

  @override
  String get rulesUnoWild => 'Kartu hitam menetapkan warna baru. Setelah +4, pemain berikutnya mengambil 4 kartu atau memainkan +4 lain.';

  @override
  String get rulesUnoDraw => 'Pada giliran Anda, Anda boleh mengambil satu kartu meskipun punya kartu yang sah. Jika kartu yang diambil cocok, mainkan sekarang atau simpan dan lewat.';

  @override
  String get rulesUnoWin => '1 lawan 1 sampai 100, 3+ pemain sampai 200. Ronde dimenangkan dengan menghabiskan kartu.';

  @override
  String get rulesUnoCall => 'Saat tersisa satu kartu, ketuk “Uno!” segera. Lawan baru bisa menangkap Anda karena lupa Uno setelah satu detik — maka Anda mengambil 2 kartu.';

  @override
  String get rulesUnoScoring => 'Yang pertama menghabiskan kartu memenangkan ronde dan mendapat poin dari kartu lawan: angka sesuai nilai, aksi 20, hitam 50. 1 lawan 1 sampai 100, 3+ pemain sampai 200.';

  @override
  String get unoColorRed => 'Merah';

  @override
  String get unoColorYellow => 'Kuning';

  @override
  String get unoColorGreen => 'Hijau';

  @override
  String get unoColorBlue => 'Biru';

  @override
  String get unoDraw => 'Ambil';

  @override
  String get unoKeep => 'Simpan';

  @override
  String get unoSayUno => 'Uno!';

  @override
  String get unoChallengeUno => 'Tantang Uno';

  @override
  String get unoChallengeWd4 => 'Tantang +4';

  @override
  String get unoChooseColor => 'Pilih warna';

  @override
  String get unoDrawPile => 'Tumpukan ambil';

  @override
  String get unoDiscardPile => 'Buangan';

  @override
  String unoCardsCount(int count) {
    return 'Kartu: $count';
  }

  @override
  String unoScore(int score) {
    return 'Skor: $score';
  }

  @override
  String unoRoundProgress(int round, int target) {
    return 'Ronde $round · hingga $target';
  }

  @override
  String get unoYourTurn => 'Giliran Anda';

  @override
  String get unoWaitingTurn => 'Giliran lawan';

  @override
  String get unoChooseColorHint => 'Pilih warna untuk kartu liar';

  @override
  String get unoWd4Hint => 'Ambil kartu penalti atau mainkan kartu yang sama';

  @override
  String get unoDrawnHint => 'Mainkan kartu yang diambil atau simpan';

  @override
  String get unoPlayHint => 'Mainkan kartu atau ambil dari dek';

  @override
  String get unoDrawHint => 'Anda bisa mengambil kartu dari dek';

  @override
  String unoPendingDraw(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count kartu',
      one: '+$count kartu',
    );
    return '$_temp0';
  }

  @override
  String get unoYouWon => 'Anda memenangkan pertandingan!';

  @override
  String get unoYouLost => 'Pertandingan selesai';

  @override
  String get unoYouLostTimeout => 'Anda kalah karena waktu habis';

  @override
  String unoWinner(String name) {
    return 'Pemenang: $name';
  }

  @override
  String unoRoundWonBy(String name) {
    return '$name memenangkan ronde';
  }

  @override
  String unoRoundPointsAwarded(int points) {
    return '+$points';
  }

  @override
  String get unoRoundContinue => 'Lanjut';

  @override
  String get unoRoundScoresTitle => 'Skor ronde';

  @override
  String get unoDirectionClockwise => 'Searah jarum jam';

  @override
  String get unoDirectionCounterclockwise => 'Berlawanan arah jarum jam';

  @override
  String get unoErrStackSameOnly => 'Anda hanya boleh memainkan +2 di atas +2, atau +4 di atas +4. +2 tidak boleh di atas +4.';

  @override
  String get unoErrCatchTooEarly => 'Tunggu sebentar — mereka masih bisa bilang Uno.';

  @override
  String get unoErrCallTooLate => 'Anda tidak bisa lagi bilang Uno. Pemain berikutnya sudah jalan.';

  @override
  String get gamesInDevelopment => 'Dalam pengembangan';

  @override
  String rulesPokerPlayers(int players) {
    return 'Pemain: $players.';
  }

  @override
  String get rulesPokerIntro => 'Texas Hold’em. Setiap pemain mendapat 2 hole card; 5 community card di meja.';

  @override
  String get rulesPokerPlay => 'Ronde taruhan: preflop, flop, turn, dan river. Bisa fold, call, bet, atau raise.';

  @override
  String get rulesPokerWin => 'Menang dengan kombinasi lima kartu terbaik (hole + community), atau pemain terakhir setelah fold.';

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
  String get rulesPokerTable => 'Meja dimainkan sampai satu pemain mengumpulkan semua chip. Blind naik setiap 6–8 tangan (heads-up 8, 3-max 7, 4-max 6). Pemenang mengambil seluruh pot taruhan; yang lain kehilangan taruhan mereka.';

  @override
  String get gamesRules => 'Aturan';

  @override
  String get gamesRulesTitle => 'Aturan game';

  @override
  String get gamesCreate => 'Buat game';

  @override
  String get gamesJoin => 'Gabung';

  @override
  String get gamesOpponentTurn => 'Giliran lawan';

  @override
  String get gamesCurrentGame => 'Game saat ini';

  @override
  String get gamesInvitedYou => 'Anda diundang';

  @override
  String get gamesTurnTime => 'Waktu giliran';

  @override
  String get gamesGridSize => 'Ukuran papan';

  @override
  String get gamesSwapSides => 'Tukar sisi';

  @override
  String get gamesNoCenter => 'Tanpa mulai di tengah';

  @override
  String get gamesObservation => 'Menonton';

  @override
  String get gamesObservationHint => 'Anda bisa menonton hingga game berakhir';

  @override
  String get gamesFinishCurrentFirst => 'Selesaikan game Anda terlebih dahulu';

  @override
  String get gamesVariantClassic => 'Klasik';

  @override
  String get gamesVariantGomoku => 'Gomoku';

  @override
  String get gamesVariantUltimate => 'Ultimate';

  @override
  String get gamesVariantMulti3 => '3 pemain';

  @override
  String get gamesVariantMulti4 => '4 pemain';

  @override
  String get gamesDurakModePodkidnoi => 'Tambah';

  @override
  String get gamesDurakModePerevodnoi => 'Alih';

  @override
  String get gamesDurakDeck24 => '24 kartu';

  @override
  String get gamesDurakDeck36 => '36 kartu';

  @override
  String get gamesDurakDeck52 => '52 kartu';

  @override
  String rulesDurakMode(String mode) {
    return 'Mode permainan: $mode';
  }

  @override
  String rulesDurakPlayersDeck(int players, String deck) {
    return 'Pemain: $players. Dek: $deck.';
  }

  @override
  String get rulesDurakOfflineBot => 'Main lawan bot, tanpa taruhan dan batas waktu.';

  @override
  String get rulesDurakAttack => 'Penyerang mengeluarkan kartu; bertahan mengalahkannya (warna sama lebih tinggi, atau truf). Truf hanya dikalahkan truf yang lebih tinggi.';

  @override
  String get rulesDurakBeat => 'Jika semua kartu dikalahkan, penyerang bilang «Bito» dan kartu ke buangan. Jika tidak, bertahan mengambil semua dari meja.';

  @override
  String get rulesDurakLoser => 'Yang kalah adalah yang masih punya kartu di akhir — «durak». Ada satu pemenang yang mengambil pot tersisa. Jika seseorang keluar, taruhannya dibagi rata di antara yang masih bermain. Di awal semua memasang taruhan yang sama.';

  @override
  String lobbyPlayersCount(int count, int maxPlayers) {
    return 'Pemain $count/$maxPlayers';
  }

  @override
  String lobbyNamed(String name) {
    return 'Lobby $name';
  }

  @override
  String get lobbyMatchmake => 'Lobi';

  @override
  String get lobbyPrivateGame => 'Game pribadi';

  @override
  String get lobbySearchingOpponent => 'Mencari lawan…';

  @override
  String lobbyPlayersSearching(int count) {
    return 'Mencari permainan ini: $count';
  }

  @override
  String get lobbyWaitingJoin => 'Menunggu seseorang mengetuk “Cari game” atau “Gabung”';

  @override
  String get lobbyInviteTitle => 'Undangan game';

  @override
  String get lobbyInvitedToPlay => 'Anda diundang untuk bermain';

  @override
  String get lobbyEnterGame => 'Masuk game';

  @override
  String get lobbyGone => 'Lobi tidak lagi tersedia';

  @override
  String get lobbyInvite => 'Undang';

  @override
  String get lobbyInviteSent => 'Undangan terkirim';

  @override
  String get lobbyCopyLink => 'Bagikan tautan game';

  @override
  String get lobbyLinkCopied => 'Tautan disalin';

  @override
  String get lobbyNoFriendsOnline => 'Tidak ada teman online. Bagikan tautan game di atas atau tunggu teman online.';

  @override
  String get gameBot => 'Bot';

  @override
  String get gameOpponent => 'Lawan';

  @override
  String get gameYou => 'Anda';

  @override
  String get gameYouWon => 'Anda menang!';

  @override
  String get gameYouWonShort => 'Anda menang';

  @override
  String get gameYouLost => 'Anda kalah';

  @override
  String get gameYouWonOpponentLeft => 'Anda menang — lawan keluar';

  @override
  String get gameYouWonOpponentTimeout => 'Anda menang — lawan kehabisan waktu';

  @override
  String get gameDraw => 'Seri';

  @override
  String get gameExitTitle => 'Keluar dari game';

  @override
  String get gameExitConfirm => 'Jika keluar, Anda kalah. Tetap keluar?';

  @override
  String get gameStay => 'Tetap';

  @override
  String get gameLeave => 'Keluar';

  @override
  String get gameSurrender => 'Menyerah';

  @override
  String get gameSurrenderTitle => 'Menyerah?';

  @override
  String get gameSurrenderConfirm => 'Anda akan kalah partai dan koin taruhan.';

  @override
  String get gameOfferDraw => 'Tawarkan seri';

  @override
  String get gameFlipBoard => 'Balik papan';

  @override
  String get gameReviewStart => 'Ke awal permainan';

  @override
  String get gameReviewPrev => 'Langkah mundur';

  @override
  String get gameReviewNext => 'Langkah maju';

  @override
  String get gameReviewEnd => 'Ke posisi saat ini';

  @override
  String get gameOfferDrawTitle => 'Tawarkan seri?';

  @override
  String get gameOfferDrawConfirm => 'Lawan menyerah bisa menerima atau menolak seri.';

  @override
  String get gameAcceptDrawTitle => 'Terima seri?';

  @override
  String get gameAcceptDrawConfirm => 'Partai akan berakhir seri.';

  @override
  String get gameDrawOffered => 'Lawan menawarkan seri';

  @override
  String get gameConnecting => 'Menghubungkan ke game…';

  @override
  String get gameWaitingOpponent => 'Menunggu lawan';

  @override
  String get gameRematchOffer => 'Lawan menawarkan main lagi';

  @override
  String get gameRematchDeclined => 'Lawan menolak main lagi';

  @override
  String get gameRematch => 'Game baru';

  @override
  String get gameOtherOpponent => 'Lawan lain';

  @override
  String get gameSwapSidesAction => 'Tukar sisi';

  @override
  String get gameWriteMessage => 'Tulis pesan';

  @override
  String get chatsTitle => 'Obrolan';

  @override
  String get chatsEmpty => 'Belum ada obrolan.\nKetuk ikon di kanan atas untuk memilih teman dan mulai percakapan.';

  @override
  String get chatsNewChat => 'Obrolan baru';

  @override
  String get chatsNoMessages => 'Tidak ada pesan';

  @override
  String get chatsClearTitle => 'Hapus percakapan?';

  @override
  String get chatsClearDesc => 'Obrolan akan dihapus permanen.';

  @override
  String get chatsClearConfirm => 'Hapus';

  @override
  String get chatsBlockTitle => 'Blokir pengguna ini?';

  @override
  String get chatsBlockDesc => 'Anda tidak lagi bisa saling mengirim pesan. Obrolan dan pertemanan akan dihapus.';

  @override
  String get chatsBlockConfirm => 'Blokir';

  @override
  String get chatsBlockedUsers => 'Pengguna diblokir';

  @override
  String get chatsUnblock => 'Buka blokir';

  @override
  String get chatDialog => 'Obrolan';

  @override
  String get chatEmpty => 'Belum ada pesan.\nKirim yang pertama.';

  @override
  String get chatMessageHint => 'Pesan';

  @override
  String get chatPaste => 'Tempel';

  @override
  String get chatEmoji => 'Emoji';

  @override
  String get chatBuyEmojiHint => 'Beli emoji di toko di beranda';

  @override
  String get chatEditing => 'Mengedit';

  @override
  String get chatToday => 'Hari ini';

  @override
  String get chatYesterday => 'Kemarin';

  @override
  String get chatFriendsOnly => 'Teks hanya untuk teman';

  @override
  String get emojiGroupEmotions => 'Emosi';

  @override
  String get emojiGroupGame => 'Permainan';

  @override
  String get emojiGroupFlags => 'Bendera';

  @override
  String get emojiGroupAnimals => 'Hewan';

  @override
  String get emojiGroupFood => 'Makanan';

  @override
  String get emojiGroupTravel => 'Perjalanan';

  @override
  String get emojiGroupParty => 'Perayaan';

  @override
  String get emojiGroupObjects => 'Objek';

  @override
  String get friendsTitle => 'Teman';

  @override
  String get friendsTabFriends => 'Teman';

  @override
  String get friendsTabIncoming => 'Masuk';

  @override
  String get friendsTabOutgoing => 'Keluar';

  @override
  String get friendsAdd => 'Tambah teman';

  @override
  String get friendsRequestSent => 'Permintaan terkirim';

  @override
  String get friendsFindTab => 'Cari teman';

  @override
  String get friendsSearchHint => 'Cari berdasarkan nama pengguna';

  @override
  String get friendsSearchPrompt => 'Gunakan pencarian untuk menemukan teman baru';

  @override
  String get friendsNothingFound => 'Tidak ditemukan';

  @override
  String get friendsEmpty => 'Anda belum punya teman';

  @override
  String get friendsSearchNoMatches => 'Tidak ada teman yang cocok dengan pencarian';

  @override
  String get friendsIncomingSearchNoMatches => 'Tidak ada permintaan masuk yang cocok';

  @override
  String get friendsOutgoingSearchNoMatches => 'Tidak ada permintaan terkirim yang cocok';

  @override
  String get friendsNoIncoming => 'Tidak ada permintaan masuk';

  @override
  String get friendsNoOutgoing => 'Tidak ada permintaan keluar';

  @override
  String get friendsAlreadyFriends => 'Sudah berteman';

  @override
  String get friendsRemoveTitle => 'Hapus dari teman?';

  @override
  String get friendsRemoved => 'Dihapus dari teman';

  @override
  String get friendsRequestAccepted => 'Permintaan diterima';

  @override
  String get friendsRequestDeclined => 'Permintaan ditolak';

  @override
  String get friendsRequestCancelled => 'Permintaan dibatalkan';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileSignInPrompt => 'Masuk ke akun Anda';

  @override
  String get profileSignInHint => 'Untuk mengatur profil pribadi';

  @override
  String get profileEdit => 'Ubah';

  @override
  String get profileCollections => 'Koleksi';

  @override
  String get profileAge => 'Usia';

  @override
  String get profileGender => 'Jenis kelamin';

  @override
  String get profileGenderUnset => 'Belum diatur';

  @override
  String get profileGenderMale => 'Pria';

  @override
  String get profileGenderFemale => 'Wanita';

  @override
  String get profileAvatar => 'Avatar';

  @override
  String get profileUploadPhoto => 'Unggah foto';

  @override
  String get profileChangePhoto => 'Ganti avatar';

  @override
  String get shopTitle => 'Toko';

  @override
  String get shopEmojis => 'Emoji';

  @override
  String get shopEmojisSubtitle => 'Emoji animasi untuk obrolan';

  @override
  String get shopCollections => 'Koleksi';

  @override
  String get shopCollectionsSubtitle => 'Pameran profil, hadiah, dan pendapatan';

  @override
  String get shopStakes => 'Taruhan';

  @override
  String get shopStakesSubtitle => 'Buka taruhan lebih tinggi';

  @override
  String get shopThemes => 'Tema';

  @override
  String get shopThemesSubtitle => 'Tampilan berbayar aplikasi';

  @override
  String get shopEmojisHelp => 'Emoji animasi untuk obrolan. Beli satu set dan kirim ke teman.';

  @override
  String get shopCollectionsHelp => 'Hanya koleksi baru atau vintage yang bisa dijual: 80% dari harga jika baru dan 300% dari harga jika vintage. Usang, lelah, dan lapuk tidak bisa dijual.\n\nKumpulkan set item: muncul di etalase profil, bisa dihadiahkan. Setiap item memberi koin setiap hari, dan set lengkap menambah bonus terpisah.\n\nPendapatan harian item bergantung pada kondisi dan merupakan bagian dari jumlah biasa. Baru memberi 100%. Usang memberi 60%. Lelah memberi 40%. Lapuk memberi 100%. Item vintage memberi 200%, dua kali pendapatan harian biasa.\n\nBonus set lengkap tetap sama sampai set itu sendiri vintage. Set vintage bila setiap item di dalamnya vintage: bonusnya menjadi 300%, tiga kali jumlah biasa.\n\nKondisi bergantung sudah berapa lama item ada padamu. Baru — 7 hari pertama. Usang — hari ke-8 sampai 2 bulan. Lelah — 2 sampai 6 bulan. Lapuk — 6 bulan sampai 1 tahun. Vintage — setelah 1 tahun.';

  @override
  String get shopStakesHelp => 'Buka taruhan lebih tinggi. Semakin tinggi taruhan, semakin besar pot dan kemenangan.';

  @override
  String get shopThemesHelp => 'Tema Neon dibeli sekali dan tersimpan di akun. Setelah membeli, tema bisa dinyalakan di Pengaturan. Tanpa pembelian tema tidak aktif, termasuk di perangkat lain. Saat luring, tema yang sudah dibeli tetap tersedia.';

  @override
  String get inventoryTitle => 'Item';

  @override
  String get inventoryEmpty => 'Belum ada apa pun — cek toko';

  @override
  String get inventoryFrames => 'Bingkai';

  @override
  String get inventoryThemes => 'Tema';

  @override
  String get inventoryClaim => 'Klaim';

  @override
  String get inventorySell => 'Jual';

  @override
  String get inventoryGift => 'Hadiahkan';

  @override
  String get messageEdited => 'diedit';

  @override
  String get messageDeleted => 'Pesan dihapus';

  @override
  String get photo => 'Foto';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get connectionError => 'Tidak dapat terhubung ke server.';

  @override
  String get serverError => 'Error server. Silakan coba lagi nanti.';

  @override
  String get sessionExpired => 'Sesi berakhir. Silakan masuk lagi.';

  @override
  String get errNoInternet => 'Tidak ada koneksi internet.';

  @override
  String get errTimeout => 'Permintaan habis waktu. Silakan coba lagi.';

  @override
  String loadErrorTimeout(int seconds) {
    return 'Server tidak menjawab dalam $seconds dtk. Periksa internet dan ketuk «Coba lagi».';
  }

  @override
  String get loadErrorTimeoutUnknown => 'Server tidak menjawab tepat waktu. Periksa internet dan ketuk «Coba lagi».';

  @override
  String get loadErrorNoConnection => 'Tidak dapat terhubung ke server. Periksa internet dan ketuk «Coba lagi».';

  @override
  String get loadErrorUnavailable => 'Server sedang tidak tersedia. Tunggu sebentar lalu ketuk «Coba lagi».';

  @override
  String get loadErrorGeneric => 'Permintaan tidak selesai. Ketuk «Coba lagi». Jika kesalahan berlanjut, periksa internet.';

  @override
  String get errGamesUnavailable => 'Game sementara tidak tersedia';

  @override
  String get errSettingsSaveFailed => 'Tidak dapat menyimpan pengaturan';

  @override
  String get errPushPermission => 'Izinkan notifikasi di browser atau pengaturan sistem.';

  @override
  String get balanceTitle => 'Saldo';

  @override
  String get coinBronze => 'Perunggu';

  @override
  String get coinSilver => 'Perak';

  @override
  String get coinGold => 'Emas';

  @override
  String get coinDiamond => 'Berlian';

  @override
  String get balanceZeroBronze => '0 perunggu';

  @override
  String balanceBronzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perunggu',
      one: '$count perunggu',
    );
    return '$_temp0';
  }

  @override
  String balanceSilvers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perak',
      one: '$count perak',
    );
    return '$_temp0';
  }

  @override
  String balanceGolds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count emas',
      one: '$count emas',
    );
    return '$_temp0';
  }

  @override
  String balanceDiamonds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count berlian',
      one: '$count berlian',
    );
    return '$_temp0';
  }

  @override
  String balancePerDay(String amount) {
    return '$amount/hari';
  }

  @override
  String get balanceAbbrBronze => 'pr';

  @override
  String get balanceAbbrSilver => 'pk.';

  @override
  String get balanceAbbrGold => 'em.';

  @override
  String get commonBackHome => 'Kembali ke beranda';

  @override
  String get commonCopied => 'Disalin';

  @override
  String get commonClear => 'Hapus';

  @override
  String get commonTryLater => 'Coba lagi nanti.';

  @override
  String get commonTryRefresh => 'Coba segarkan halaman.';

  @override
  String get coinsTitle => 'Koin';

  @override
  String get coinsLoginReward => 'Hadiah masuk';

  @override
  String get coinsLoginAvailableToday => 'Hadiah hari ini tersedia';

  @override
  String get coinsLoginStreak => 'Rentetan masuk harian';

  @override
  String get coinsFriendReward => 'Hadiah teman';

  @override
  String get coinsTasks => 'Tugas';

  @override
  String get coinsTasksSubtitle => 'Hadiah untuk profil, teman, dan permainan';

  @override
  String get coinsTasksRewards => 'Ada hadiah yang bisa diklaim';

  @override
  String coinsFriendRewardHint(String amount) {
    return '+$amount untuk pendaftaran lewat tautan Anda';
  }

  @override
  String get coinsLoadRewardsFailed => 'Gagal memuat hadiah';

  @override
  String get coinsClaimReward => 'Ambil hadiah';

  @override
  String get coinsAlreadyClaimed => 'Sudah diambil';

  @override
  String coinsStreakToday(int done, int target) {
    return '$done/$target · hari ini';
  }

  @override
  String coinsStreakOneDayLeft(int done, int target) {
    return '$done/$target · sisa 1 hari';
  }

  @override
  String coinsStreakDaysLeft(int done, int target, int remaining) {
    return '$done/$target · sisa $remaining';
  }

  @override
  String get coinsInviteFriend => 'Undang teman';

  @override
  String coinsInviteHint(String amount) {
    return '+$amount untuk setiap orang yang mendaftar lewat tautan Anda';
  }

  @override
  String get coinsCopyLink => 'Salin tautan';

  @override
  String get coinsHowItWorks => 'Cara kerjanya';

  @override
  String get coinsHowStep1 => 'Salin tautan dan kirim ke teman';

  @override
  String get coinsHowStep2 => 'Teman mendaftar lewat tautan itu';

  @override
  String coinsHowStep3(String amount) {
    return 'Anda menerima $amount';
  }

  @override
  String get achievementsTitle => 'Pencapaian';

  @override
  String achievementsProgress(String progress) {
    return 'Progres: $progress';
  }

  @override
  String get achievementsFrameClaimed => 'Bingkai diperoleh';

  @override
  String get achievementsClaimed => 'Diperoleh';

  @override
  String get achievementsOpenFrame => 'Buka bingkai';

  @override
  String friendsRemoveConfirm(String name) {
    return 'Yakin ingin menghapus $name dari teman?';
  }

  @override
  String get friendsRemoveConfirmAction => 'Hapus';

  @override
  String get friendsRemove => 'Hapus dari teman';

  @override
  String get friendsAcceptRequest => 'Terima permintaan';

  @override
  String get friendsDeclineRequest => 'Tolak permintaan';

  @override
  String get friendsCancelRequest => 'Batalkan permintaan';

  @override
  String get friendsSendRequest => 'Kirim permintaan pertemanan';

  @override
  String get friendsRequestAlreadySent => 'Permintaan sudah dikirim';

  @override
  String get friendsIncomingStatus => 'Permintaan masuk';

  @override
  String get friendsOutgoingStatus => 'Permintaan keluar';

  @override
  String get friendsNotFriends => 'Bukan teman';

  @override
  String get friendsCollapseSearch => 'Sembunyikan pencarian';

  @override
  String get friendsExpandSearch => 'Tampilkan pencarian';

  @override
  String get friendsLoadFailed => 'Gagal memuat teman';

  @override
  String friendsSince(String date) {
    return 'Berteman sejak: $date';
  }

  @override
  String friendsIncomingAt(String date) {
    return 'Permintaan masuk: $date';
  }

  @override
  String friendsOutgoingAt(String date) {
    return 'Permintaan keluar: $date';
  }

  @override
  String get userInfoTitle => 'Info pengguna';

  @override
  String profileAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age tahun',
    );
    return '$_temp0';
  }

  @override
  String get shopBuy => 'Beli';

  @override
  String get shopBuyTitle => 'Beli?';

  @override
  String get shopBuyStakeTitle => 'Beli taruhan?';

  @override
  String get shopBuyEmojiTitle => 'Beli emoji?';

  @override
  String get shopBuyCollectionTitle => 'Beli koleksi?';

  @override
  String shopPrice(String price) {
    return 'Harga: $price';
  }

  @override
  String get shopOwned => 'Dibeli';

  @override
  String get shopHave => 'Punya';

  @override
  String get shopEmpty => 'Masih kosong';

  @override
  String shopPurchased(String title) {
    return '$title dibeli';
  }

  @override
  String get shopEmojiUses => 'Anda mendapat: 10 penggunaan';

  @override
  String shopEmojiBought(String title) {
    return '$title: +10 penggunaan';
  }

  @override
  String shopEmojiPriceUses(String price) {
    return '$price · 10 penggunaan';
  }

  @override
  String get shopBuyTen => 'Beli · 10 pcs';

  @override
  String shopDailyIncome(String amount) {
    return 'Pendapatan: $amount';
  }

  @override
  String get shopBuyOnce => 'Pembelian sekali';

  @override
  String get shopSellRefund => 'Penjualan tergantung kondisi koleksi';

  @override
  String get collectionConditionNew => 'Baru';

  @override
  String get collectionConditionWorn => 'Usang';

  @override
  String get collectionConditionTired => 'Lelah';

  @override
  String get collectionConditionShabby => 'Lapuk';

  @override
  String get collectionConditionVintage => 'Vintage';

  @override
  String shopCollectionAdded(String title) {
    return '$title ditambahkan ke profil';
  }

  @override
  String shopSetBonus(int percent) {
    return 'bonus set +$percent%';
  }

  @override
  String get shopSetComplete => 'Lengkap';

  @override
  String shopSetProgress(int owned, int total) {
    return 'Terkumpul · $owned/$total';
  }

  @override
  String get inventorySellTitle => 'Jual?';

  @override
  String inventorySellDesc(String amount) {
    return 'Anda akan menerima $amount';
  }

  @override
  String get inventoryCollectionNotSellable => 'Hanya koleksi baru atau vintage yang bisa dijual.';

  @override
  String get inventoryCollectionNotSellableTitle => 'Tidak bisa dijual';

  @override
  String get inventoryCollectionNotSellableHint => 'Hanya item baru atau vintage yang bisa dijual. Gunakan elixir untuk mengubah kondisinya.';

  @override
  String inventorySold(String amount) {
    return 'Terjual: +$amount';
  }

  @override
  String get inventoryNeedFriends => 'Tambahkan teman dulu';

  @override
  String get inventoryGiftTitle => 'Hadiahkan koleksi?';

  @override
  String inventoryGiftDesc(String title, String name) {
    return 'Hadiahkan «$title» kepada $name?';
  }

  @override
  String inventoryGifted(String title) {
    return 'Dihadiahkan: $title';
  }

  @override
  String get inventoryGiftAlreadyOwns => 'Pemain sudah memiliki item ini';

  @override
  String get inventoryGiftSelf => 'Anda tidak bisa memberi hadiah ke diri sendiri';

  @override
  String get inventoryGiftNotOwned => 'Item ini tidak ada di inventaris Anda';

  @override
  String get inventoryLoadFailed => 'Gagal memuat item';

  @override
  String get inventoryNoCollections => 'Tidak ada koleksi — beli di toko';

  @override
  String get inventoryNoEmojis => 'Tidak ada emoji — beli di toko';

  @override
  String get inventoryNoFrames => 'Tidak ada bingkai — menangkan 10 pertandingan liga (pencapaian)';

  @override
  String get inventoryNoThemes => 'Belum ada tema yang dibeli — cek toko';

  @override
  String get inventoryNoStakes => 'Tidak ada taruhan yang dibeli';

  @override
  String inventoryEmojiLeft(int count) {
    return 'Sisa $count';
  }

  @override
  String inventoryIncomeReady(String amount) {
    return 'Pendapatan: +$amount';
  }

  @override
  String inventoryIncomeTomorrow(String amount) {
    return 'Pendapatan besok: $amount';
  }

  @override
  String get inventoryIncomeReadyLabel => 'Siap';

  @override
  String get inventoryIncomeTomorrowLabel => 'Besok';

  @override
  String inventoryStakeGold(String amount) {
    return 'Bisa bertaruh $amount emas';
  }

  @override
  String inventoryStakeSilver(String amount) {
    return 'Bisa bertaruh $amount perak';
  }

  @override
  String inventoryClaimedAmount(String amount) {
    return 'Diterima +$amount';
  }

  @override
  String get chatsLoadFailed => 'Gagal memuat obrolan';

  @override
  String get chatsLoadListFailed => 'Gagal memuat daftar';

  @override
  String get chatsBlockedEmpty => 'Daftar kosong';

  @override
  String chatsBlockedAt(String date) {
    return 'Diblokir: $date';
  }

  @override
  String get chatsCreateFailed => 'Gagal membuat obrolan';

  @override
  String get chatsNeedFriendsFirst => 'Tambahkan teman dulu, baru bisa membuka obrolan.';

  @override
  String get chatsFriendsNotFound => 'Teman tidak ditemukan';

  @override
  String get chatsFindFriendHint => 'Cari teman berdasarkan nama panggilan';

  @override
  String get chatsSelectChat => 'Pilih obrolan';

  @override
  String get chatsSelectHint => 'Pilih percakapan dari daftar di kiri';

  @override
  String get chatEditFailed => 'Gagal mengubah pesan';

  @override
  String get chatSendFailed => 'Gagal mengirim pesan';

  @override
  String get chatDeleteFailed => 'Gagal menghapus pesan';

  @override
  String get chatEmojiSendFailed => 'Gagal mengirim emoji';

  @override
  String get chatLoadFailed => 'Gagal memuat pesan';

  @override
  String get chatBackToGame => 'Kembali ke permainan';

  @override
  String get chatBackToChats => 'Kembali ke obrolan';

  @override
  String get chatActions => 'Tindakan obrolan';

  @override
  String get chatAutoTranslate => 'Auto-translate';

  @override
  String get chatScrollToEnd => 'Ke akhir percakapan';

  @override
  String chatReplyingTo(String name) {
    return 'Membalas $name';
  }

  @override
  String get chatGift => 'Hadiah';

  @override
  String get chatCollection => 'Koleksi';

  @override
  String get chatGiftCollection => 'Hadiah · koleksi';

  @override
  String get chatThisUser => 'pengguna ini';

  @override
  String get gamesLobbyLoadFailed => 'Gagal memuat lobi.';

  @override
  String get gamesTapChangeStake => 'Ketuk untuk mengubah taruhan';

  @override
  String get gamesTapChangeTurnTime => 'Ketuk untuk mengubah waktu giliran';

  @override
  String get gamesTapChangeGrid => 'Ketuk untuk mengubah ukuran grid';

  @override
  String get gamesSwapSidesHint => 'O bisa menjadi X setelah langkah pertama';

  @override
  String get gamesNoCenterHint => 'Langkah pertama tidak boleh di tengah';

  @override
  String get lobbyInviteSentShort => 'Terkirim';

  @override
  String get lobbySearchShort => 'Cari';

  @override
  String get lobbySearchPlayers => 'Cari pemain';

  @override
  String get lobbyInviteDeclinedShort => 'Ditolak';

  @override
  String get lobbyInvitesSentWaiting => 'Undangan terkirim. Menunggu respons.';

  @override
  String get lobbyLinkCopiedHint => 'Tempel di obrolan atau pesan ke teman';

  @override
  String get lobbyCopyLinkHint => 'Salin tautan ke papan klip';

  @override
  String lobbyCreatorInvites(String name, String game) {
    return '$name mengundang Anda bermain $game';
  }

  @override
  String gameOpponentWon(String name) {
    return '$name menang';
  }

  @override
  String gameOpponentWonTimeout(String name) {
    return 'Waktu habis. $name menang';
  }

  @override
  String gameSecondsLeft(int seconds) {
    return '$seconds d';
  }

  @override
  String get adminTitle => 'Admin';

  @override
  String get tournamentsTitle => 'Turnamen';

  @override
  String get profileAgeInvalid => 'Masukkan usia dari 1 hingga 111';

  @override
  String get profileSaveFailed => 'Gagal menyimpan profil';

  @override
  String get profileNameHint => 'Huruf Latin, angka, _ hingga 10 karakter';

  @override
  String get profileNameLatinOnly => 'Latin characters only';

  @override
  String get profileAgeHint => 'Dari 1 hingga 111';

  @override
  String get profileAboutHint => 'Hingga 100 karakter (opsional)';

  @override
  String get profileProcessingPhoto => 'Memproses foto…';

  @override
  String get profileCropTitle => 'Pilih area avatar';

  @override
  String get profileCropHint => 'Perbesar dan geser foto';

  @override
  String get profileApply => 'Terapkan';

  @override
  String get profilePreparing => 'Menyiapkan…';

  @override
  String get profileGalleryTitle => 'Foto';

  @override
  String get profileGalleryAdd => 'Tambah foto';

  @override
  String get profileMakePrimary => 'Jadikan utama';

  @override
  String get profilePhotoDelete => 'Hapus foto';

  @override
  String get profilePhotosLimit => 'Maksimal 3 foto';

  @override
  String get profilePhotosEmpty => 'Belum ada foto';

  @override
  String get profilePhotoUploadFailed => 'Gagal mengunggah foto';

  @override
  String get profilePhotoDeleteFailed => 'Gagal menghapus foto';

  @override
  String get profilePhotoTooLarge => 'Foto terlalu besar';

  @override
  String get profileSetPrimaryFailed => 'Gagal menjadikan utama';

  @override
  String timeSecondsShort(int seconds) {
    return '$seconds d';
  }

  @override
  String get timeOneMin => '1 mnt';

  @override
  String get timeTenMin => '10 mnt';

  @override
  String rulesIntro(String grid) {
    return 'Tic-tac-toe di papan $grid. Bergiliran; X duluan.';
  }

  @override
  String rulesWin(int n) {
    return 'Menang: susun $n beruntun horizontal, vertikal, atau diagonal.';
  }

  @override
  String get rulesNoTimeLimit => 'Tanpa batas waktu per giliran.';

  @override
  String rulesTurnTime(String time) {
    return 'Waktu per giliran: $time. Kehabisan waktu adalah kekalahan.';
  }

  @override
  String rulesStake(String stake) {
    return 'Taruhan: $stake.';
  }

  @override
  String get lossReasonTimeout => 'Waktu habis';

  @override
  String get lossReasonSurrender => 'Kamu menyerah';

  @override
  String get lossReasonCheckmate => 'Skakmat';

  @override
  String get lossReasonNoMoves => 'Tidak ada langkah';

  @override
  String get lossReasonGiveaway => 'Bidak tersisa';

  @override
  String get lossReasonCorners => 'Sudut kosong';

  @override
  String get lossReasonOpponentOut => 'Lawan habis';

  @override
  String get lossReasonFool => 'Kamu yang kalah';

  @override
  String get lossReasonShips => 'Kapal tenggelam';

  @override
  String get lossReasonLine => 'Tiga berjajar';

  @override
  String get lossReasonNardy => 'Lawan mengeluarkan bidak';

  @override
  String get lossReasonChips => 'Chip habis';

  @override
  String get rulesSwap => 'Tukar sisi: O boleh bertukar dengan X setelah langkah pertama X.';

  @override
  String get rulesNoCenter => 'Larangan tengah: X tidak boleh main di tengah pada langkah pertama.';

  @override
  String get collectionSetLegends => 'Legenda';

  @override
  String get collectionSetSpace => 'Antariksa';

  @override
  String get collectionSetGems => 'Permata';

  @override
  String get collectionSetParty => 'Pesta';

  @override
  String get collectionSetNature => 'Alam';

  @override
  String get collectionSetAdventures => 'Petualangan';

  @override
  String collectionCardMeta(String amount) {
    return 'Koleksi · etalase · hadiah · jual · +$amount';
  }

  @override
  String get coinsDayOne => 'hari';

  @override
  String get coinsDayFew => 'hari';

  @override
  String get coinsDayMany => 'hari';

  @override
  String get giftFriendTitle => 'Hadiah ke teman';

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
      other: '$count emoji · $price',
      one: '$count emoji · $price',
    );
    return '$_temp0';
  }

  @override
  String get chatsExpandPanel => 'Perluas panel';

  @override
  String get chatsCollapsePanel => 'Ciutkan panel';

  @override
  String get chatReplySourceMissing => 'Pesan asli tidak ditemukan';

  @override
  String shopStakeTitleSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Taruhan $n perak',
      one: 'Taruhan $n perak',
    );
    return '$_temp0';
  }

  @override
  String shopStakeTitleGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Taruhan $n emas',
      one: 'Taruhan $n emas',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescSilver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Buka taruhan $n perak',
      one: 'Buka taruhan $n perak',
    );
    return '$_temp0';
  }

  @override
  String shopStakeDescGold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Buka taruhan $n emas',
      one: 'Buka taruhan $n emas',
    );
    return '$_temp0';
  }

  @override
  String get chatReplySelf => 'diri sendiri';

  @override
  String get chatReplyPeer => 'lawan bicara';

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
  String get statsLoadFailed => 'Gagal memuat statistik';

  @override
  String get statsAllGames => 'Semua game';

  @override
  String get statsEmptyTitle => 'Belum ada pertandingan';

  @override
  String get statsEmptyHint => 'Mainkan game pertama agar statistik muncul di sini.';

  @override
  String get statsWins => 'Menang';

  @override
  String get statsDraws => 'Seri';

  @override
  String get statsLosses => 'Kalah';

  @override
  String get statsWinRate => 'Persentase kemenangan';

  @override
  String get statsTopWon => 'Paling sering menang melawan';

  @override
  String get statsTopDrawn => 'Paling sering seri dengan';

  @override
  String get statsTopLost => 'Paling sering kalah melawan';

  @override
  String get statsTimePlayed => 'Waktu bermain';

  @override
  String get statsYourScore => 'Skor Anda';

  @override
  String get profileShowStats => 'Tampilkan statistik';

  @override
  String get statsDurationZeroMinutes => '0 mnt';

  @override
  String get gameYouWonOpponentForfeit => 'Lawan menyerah. Anda menang!';

  @override
  String get lobbyLeaveTitle => 'Tinggalkan lobi?';

  @override
  String get lobbyLeaveConfirm => 'Lobi akan dihapus setelah Anda keluar. Teman yang diundang akan mendapat penolakan.';

  @override
  String get lobbyLeave => 'Keluar';

  @override
  String statsDurationHours(int hours) {
    return '$hours jam';
  }

  @override
  String statsDurationHoursMinutes(int hours, int minutes) {
    return '$hours jam $minutes mnt';
  }

  @override
  String statsDurationMinutes(int minutes) {
    return '$minutes mnt';
  }

  @override
  String gameYouForfeitOpponentWon(String name) {
    return 'Anda menyerah. $name menang';
  }

  @override
  String get supportTitle => 'Dukungan';

  @override
  String get supportUnavailable => 'Dukungan tidak tersedia';

  @override
  String get supportOpenFailed => 'Tidak dapat membuka chat dukungan';

  @override
  String coinsGrantedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: 'Anda menerima $amount koin',
      one: 'Anda menerima $amount koin',
    );
    return '$_temp0';
  }

  @override
  String coinsDeductedTitle(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount koin dipotong',
      one: '$amount koin dipotong',
    );
    return '$_temp0';
  }

  @override
  String get coinsCreditCardTitle => 'Anda menerima koin';

  @override
  String get coinsClaim => 'Ambil';

  @override
  String get durakActionPass => 'Pass';

  @override
  String get durakRoleTook => 'Ambil';

  @override
  String get durakRoleBeats => 'Mengalahkan';

  @override
  String get durakRoleThrowIn => 'Tambah';

  @override
  String get durakRoleTurn => 'Giliran';

  @override
  String get durakRoleDefends => 'Bertahan';

  @override
  String get durakStatusTaking => 'Mengambil';

  @override
  String get durakHintDefenderTurn => 'Giliran bertahan';

  @override
  String get gameYouEliminated => 'Anda tersingkir';

  @override
  String gameYouPlaced(int place) {
    return 'Anda finis ke-$place';
  }

  @override
  String get gameOverNeutral => 'Permainan selesai';

  @override
  String gameTurnOf(String name) {
    return 'Giliran $name';
  }

  @override
  String get chatGroupTooltip => 'Obrolan grup';

  @override
  String get lobbyChatNotReady => 'Obrolan lobi belum siap';

  @override
  String get chatsGroupChat => 'Obrolan grup';

  @override
  String chatsMembersCount(int count) {
    return 'Anggota: $count';
  }

  @override
  String chatsMembersShort(int count) {
    return '$count org';
  }

  @override
  String get chatsYouSuffix => '(Anda)';

  @override
  String get chatTitleDurak3 => 'Durak · 3 pemain';

  @override
  String get chatTitleDurak4 => 'Durak · 4 pemain';

  @override
  String get rulesTttUltimate => 'Ultimate: sembilan papan mini 3×3. Langkah mengirim lawan ke papan itu. Menang dengan garis di meta-papan.';

  @override
  String get rulesTttMulti3 => '3 pemain: papan 3×3, tiga pemain (X, O, △). Menang dengan menyelesaikan garis dari tanda Anda.';

  @override
  String get rulesTttMulti4 => '4 pemain: papan 4×4, empat pemain (X, O, △, □). Menang dengan menyelesaikan garis dari tanda Anda.';

  @override
  String get adminUsersTab => 'Pengguna';

  @override
  String get adminSupportTab => 'Dukungan';

  @override
  String get adminSearchHint => 'Cari lewat email atau nama';

  @override
  String get adminRoleAdmins => 'Admin';

  @override
  String get adminRoleUsers => 'Pengguna';

  @override
  String get adminRoleAll => 'Semua peran';

  @override
  String get adminStatusFrozen => 'Dibekukan';

  @override
  String get adminStatusActive => 'Aktif';

  @override
  String get adminStatusAny => 'Status apa pun';

  @override
  String get adminOrderDesc => 'Menurun';

  @override
  String get adminOrderAsc => 'Menaik';

  @override
  String adminLoadFailed(String error) {
    return 'Gagal memuat: $error';
  }

  @override
  String get adminUsersEmpty => 'Tidak ada pengguna';

  @override
  String get adminSortLastSeen => 'Menurut kunjungan terakhir';

  @override
  String get adminSortEmail => 'Menurut email';

  @override
  String get adminSortCreated => 'Menurut tanggal daftar';

  @override
  String adminBronzeBalance(int amount) {
    return '$amount perunggu';
  }

  @override
  String get adminRevokeAdmin => 'Cabut admin';

  @override
  String get adminGrantAdmin => 'Jadikan admin';

  @override
  String get adminAdminRevoked => 'Hak admin dicabut';

  @override
  String get adminAdminGranted => 'Hak admin diberikan';

  @override
  String get adminGrantCoins => 'Beri koin';

  @override
  String get adminWriteSupport => 'Tulis sebagai dukungan';

  @override
  String get adminUnfreeze => 'Cairkan';

  @override
  String get adminFreeze => 'Bekukan';

  @override
  String get adminUnfrozen => 'Dicairkan';

  @override
  String get adminFrozenDone => 'Dibekukan';

  @override
  String get adminResetPassword => 'Atur ulang kata sandi';

  @override
  String get adminCoinsAmountHint => 'Jumlah (negatif = potong)';

  @override
  String get adminReasonOptional => 'Alasan (opsional)';

  @override
  String get adminGrantSent => 'Kartu dikirim ke chat dukungan';

  @override
  String adminCoinsDebited(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount perunggu dipotong',
      one: '$amount perunggu dipotong',
    );
    return '$_temp0';
  }

  @override
  String get adminGrantVerb => 'Beri';

  @override
  String get adminNewPasswordHint => 'Kata sandi baru (min. 6)';

  @override
  String get adminPasswordReset => 'Kata sandi diatur ulang';

  @override
  String get adminResetVerb => 'Atur ulang';

  @override
  String adminShortError(String error) {
    return 'Kesalahan: $error';
  }

  @override
  String get adminSupportEmpty => 'Tidak ada permintaan dukungan';

  @override
  String get adminUserFallback => 'Pengguna';

  @override
  String get apiErrTooManyRequests => 'Terlalu banyak permintaan. Coba lagi nanti.';

  @override
  String get apiErrMoveConflict => 'Langkah bentrok. Coba lagi.';

  @override
  String get shopElixirs => 'Elixirs';

  @override
  String get shopElixirsSubtitle => 'Rejuvenate, age, or speed up collections';

  @override
  String get shopElixirsHelp => 'Three shelves: rejuvenation, aging, and acceleration. Each has six elixirs, one per collection set. An elixir works only on its own set.\n\nRejuvenation makes a collection one step newer, and never newer than new. Aging makes it one step older, and never older than shabby. Acceleration is only for a shabby item: three months left until vintage, once. An elixir never grants vintage by itself.\n\nA bought elixir stays in Items. Use it from the collection card or from the elixir card. Each use spends one.';

  @override
  String get elixirGroupRejuvenate => 'Peremajaan';

  @override
  String get elixirGroupAge => 'Penuaan';

  @override
  String get elixirGroupAccelerate => 'Percepatan';

  @override
  String get elixirEffectRejuvenate => 'peremajaan';

  @override
  String get elixirEffectAge => 'penuaan';

  @override
  String get elixirEffectAccelerate => 'percepatan';

  @override
  String get elixirAdjCelebration => 'Perayaan';

  @override
  String get elixirAdjNature => 'Alam';

  @override
  String get elixirAdjLegends => 'Legendaris';

  @override
  String get elixirAdjCosmic => 'Kosmik';

  @override
  String get elixirAdjAdventure => 'Petualangan';

  @override
  String get elixirAdjJewels => 'Berharga';

  @override
  String elixirName(String adjective, String effect) {
    return 'Elixir $effect $adjective';
  }

  @override
  String get elixirHelpRejuvenate => 'Makes the collection one step newer. Not newer than new.';

  @override
  String get elixirHelpAge => 'Makes the collection one step older. Not older than shabby.';

  @override
  String get elixirHelpAccelerate => 'Shabby only. Three months left until vintage, once.';

  @override
  String get elixirUseRejuvenate => 'Peremaja';

  @override
  String get elixirUseAge => 'Tuakan';

  @override
  String get elixirUseAccelerate => 'Percepat';

  @override
  String get elixirUse => 'Gunakan';

  @override
  String collectionLeftDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam',
      one: '$count jam',
    );
    return '$_temp0';
  }

  @override
  String collectionLeftMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menit',
      one: '$count menit',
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
  String get statsRecentTitle => 'Partai terbaru';

  @override
  String get statsOutcomeWin => 'Menang';

  @override
  String get statsOutcomeLoss => 'Kalah';

  @override
  String get statsOutcomeDraw => 'Seri';

  @override
  String get statsAllModes => 'Semua mode';

  @override
  String statsDurakChip(int players, String deck) {
    return '$players · $deck';
  }

  @override
  String get statsSelectGame => 'Permainan';

  @override
  String get statsSelectMode => 'Mode';

  @override
  String get statsRecentEmpty => 'Belum ada permainan';

  @override
  String rulesPlayers(int players) {
    return 'Pemain: $players.';
  }

  @override
  String rulesMode(String mode) {
    return 'Mode: $mode.';
  }

  @override
  String get gamesModeClassic => 'Klasik';

  @override
  String rulesDeck(String deck) {
    return 'Dek: $deck.';
  }

  @override
  String get gamesPokerModeHoldem => 'Texas Hold’em';

  @override
  String get rulesStakeNone => 'Tanpa taruhan.';

  @override
  String get rulesDominoSeaPair => 'Dua dobel dalam satu langkah: jika kamu memegang dobel kedua ujung terbuka, keduanya boleh diletakkan sekaligus, satu di tiap ujung.';

  @override
  String get rulesDominoSeaLone => 'Jika yang tersisa hanya 0-0, dicatat 25; hanya 6-6, dicatat 50. Jika yang tersisa tepat 0-0 dan 6-6, dicatat 12.';

  @override
  String get rulesDominoSeaFast => 'Tangan cepat: jika tangan dibuka dengan 6-6, yang kalah kena tepat 50; jika dengan 0-0, kena 75. Membuka dengan 6-6 atau 0-0 hanya boleh jika semua lawan sudah punya catatan angka. Ikan di tangan cepat tidak dihitung.';

  @override
  String get dominoPlayPair => 'Dua dobel';

  @override
  String get btEnableTitle => 'Bluetooth di sekitar';

  @override
  String get btIntroText => 'Bermain dan mengobrol dengan orang di sekitar tanpa internet. Ponsel saling menemukan sendiri.';

  @override
  String get btEnable => 'Nyalakan Bluetooth';

  @override
  String get btDisable => 'Matikan Bluetooth';

  @override
  String get btStarting => 'Menyalakan Bluetooth…';

  @override
  String get btBlockedPermission => 'Akses Bluetooth diperlukan. Izinkan aplikasi menemukan perangkat di sekitar, dan di Android juga lokasi: tanpa itu sistem tidak mengizinkan pencarian perangkat sekitar.';

  @override
  String get btBlockedOff => 'Bluetooth mati. Nyalakan di ponsel.';

  @override
  String get btBlockedUnsupported => 'Bluetooth tidak tersedia di perangkat ini.';

  @override
  String get btOpenSettings => 'Buka pengaturan';

  @override
  String get btSearching => 'Mencari orang di sekitar…';

  @override
  String get btSearchingHint => 'Minta teman membuka aplikasi lalu menyalakan mode offline dan Bluetooth.';

  @override
  String get btNearby => 'Di sekitar';

  @override
  String get btAway => 'Tidak di sekitar';

  @override
  String get btRoomEmpty => 'Pesan dikirim langsung dari ponsel ke ponsel dan hanya disimpan di keduanya.';

  @override
  String get btRoomAway => 'Orang ini tidak di sekitar. Pesan akan terkirim saat ia muncul.';

  @override
  String get btOnLink => 'Terhubung';

  @override
  String get btRadioOffRoom => 'Bluetooth mati. Nyalakan di perangkat.';

  @override
  String get btRoomQueued => 'Orang ini ada di dekat. Pesan terkirim saat saluran terbuka.';

  @override
  String get btFriendWhenOnline => 'Permintaan terkirim saat Anda kembali online.';

  @override
  String get btDeleteChat => 'Hapus percakapan';

  @override
  String get btPlay => 'Lewat Bluetooth';

  @override
  String get btPlayBot => 'Dengan bot';

  @override
  String get btLobbyTitle => 'Permainan Bluetooth';

  @override
  String get btLobbySearching => 'Mencari lawan di sekitar…';

  @override
  String get btLobbyHint => 'Lawan harus membuka permainan yang sama dan mengetuk “Lewat Bluetooth”.';

  @override
  String btLobbyPlayers(int count, int max) {
    return 'Pemain: $count dari $max';
  }

  @override
  String get btLobbyStart => 'Mulai permainan';

  @override
  String btLobbyWaitHost(String name) {
    return '$name akan memulai permainan';
  }

  @override
  String btLobbyOtherGame(String name) {
    return '$name mencari lawan di permainan lain';
  }

  @override
  String get btLobbyFailed => 'Permainan tidak dapat dimulai. Coba lagi.';

  @override
  String get btYou => 'Anda';

  @override
  String btPlayerLeft(String name) {
    return '$name keluar dari permainan';
  }

  @override
  String btPlayerWaiting(String name) {
    return 'Koneksi dengan $name terputus. Menunggu…';
  }

  @override
  String btPlayerBack(String name) {
    return '$name terhubung kembali';
  }

  @override
  String btHostLeft(String name) {
    return 'Permainan ditutup: $name keluar';
  }

  @override
  String get btOfflineHint => 'Bersama teman di sekitar, Anda bisa bermain dan mengobrol lewat Bluetooth.';

  @override
  String get gameNewGame => 'Game baru';

  @override
  String get onlineOfferTitle => 'Mode offline';

  @override
  String get onlineOfferBody => 'Mode offline aktif: tanpa internet hanya tersedia Bluetooth dan permainan melawan bot.';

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
  String get onlineGoOnlineNoServer => 'Tidak ada koneksi ke server.';

  @override
  String get petTitle => 'Peliharaan';

  @override
  String get petClassBase => 'Dasar';

  @override
  String get petClassSmart => 'Cerdas';

  @override
  String get petClassCheerful => 'Ceria';

  @override
  String get petClassCunning => 'Licik';

  @override
  String get petClassBold => 'Berani';

  @override
  String get petStageChick => 'Anak';

  @override
  String get petStageAdult => 'Dewasa';

  @override
  String get petStageWise => 'Bijak';

  @override
  String petHealthValue(int health) {
    return 'Kesehatan: $health';
  }

  @override
  String get petMoodHealthy => 'Peliharaan lincah dan kenyang';

  @override
  String get petMoodTired => 'Peliharaan lelah';

  @override
  String get petMoodWeak => 'Peliharaan lemah karena kurang perawatan';

  @override
  String get petBonusTitle => 'Bonus kemenangan';

  @override
  String petBonusValue(int percent) {
    return '+$percent%';
  }

  @override
  String petProgressGames(int progress, int games) {
    return 'Pertandingan: $progress dari 100 ($games)';
  }

  @override
  String petProgressGold(int progress, int gold) {
    return 'Emas: $progress dari 100 ($gold)';
  }

  @override
  String get petClassHint => 'Kelas mengikuti permainan favorit: catur dan dam — cerdas; tic-tac-toe dan UNO — ceria; durak dan poker — licik; kapal perang, nardy, dan domino — berani.';

  @override
  String get petFeedTitle => 'Memberi makan';

  @override
  String get petFeedBronze => 'Perunggu';

  @override
  String get petFeedSilver => 'Perak';

  @override
  String get petFeedGold => 'Emas';

  @override
  String get petFeedAction => 'Beri makan';

  @override
  String get petFeedConfirmTitle => 'Beri makan peliharaan?';

  @override
  String get petFeedConfirmBronze => 'Pakai 1 perunggu dan naikkan sedikit kesehatan?';

  @override
  String get petFeedConfirmSilver => 'Pakai 1 perak dan pulihkan kesehatan?';

  @override
  String get petFeedConfirmGold => 'Pakai 1 emas: jeda lapar dan pertumbuhan bonus?';

  @override
  String get petFeedSuccess => 'Peliharaan sudah diberi makan';

  @override
  String get petFeedOffline => 'Tidak bisa memberi makan tanpa jaringan';

  @override
  String get petPeerHint => 'Kelas, tahap, dan tampilan peliharaan pemain ini';

  @override
  String petFindBronze(String amount) {
    return 'Peliharaan menemukan $amount';
  }

  @override
  String petFindSilver(String amount) {
    return 'Peliharaan menemukan $amount';
  }

  @override
  String petFindGold(String amount) {
    return 'Peliharaan menemukan $amount';
  }

  @override
  String petWinBonusLine(String amount) {
    return 'Peliharaan: +$amount';
  }

  @override
  String get settingsSeasonalEffectsTitle => 'Seasonal background effects';

  @override
  String get settingsSeasonalEffectsSubtitle => 'Snow, petals, glints and leaves behind the interface';

  @override
  String get settingsSimplifiedGraphicsTitle => 'Grafis sederhana';

  @override
  String get settingsSimplifiedGraphicsSubtitle => 'Nyalakan untuk menyembunyikan salju, partikel, kaca pembesar, dan efek berat. Matikan agar latar musiman muncul lagi. Menyala sendiri di perangkat lemah';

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
  String get seasonLoadFailed => 'Musim gagal dimuat';
}
