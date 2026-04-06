// ═══════════════════════════════════════
//  APP STRINGS — All Static Text (Bahasa Indonesia)
// ═══════════════════════════════════════
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Barakah Fajar';
  static const String appTagline = 'Istiqomah Sedekah, Raih Berkah Subuh';

  // Greetings
  static const String greetingSubuh = 'Assalamu\'alaikum! 🌙';
  static const String greetingMorning = 'Selamat Pagi! ☀️';
  static const String greetingAfternoon = 'Selamat Siang! 🌤';
  static const String greetingEvening = 'Selamat Sore! 🌅';
  static const String greetingNight = 'Selamat Malam! 🌙';

  // Auth
  static const String login = 'Masuk';
  static const String register = 'Daftar';
  static const String logout = 'Keluar';
  static const String email = 'Email';
  static const String password = 'Kata Sandi';
  static const String confirmPassword = 'Konfirmasi Kata Sandi';
  static const String name = 'Nama Lengkap';
  static const String loginWithGoogle = 'Masuk dengan Google';
  static const String forgotPassword = 'Lupa Kata Sandi?';
  static const String noAccount = 'Belum punya akun? ';
  static const String hasAccount = 'Sudah punya akun? ';

  // Dashboard
  static const String todaysSedekah = 'Sedekah Hari Ini';
  static const String yourStreak = 'Streak Kamu';
  static const String days = 'Hari';
  static const String done = 'Sudah! 🎉';
  static const String notYet = 'Belum nih...';
  static const String doSedekah = 'Catat Sedekah Sekarang';
  static const String circleActivity = 'Aktivitas Circle';
  static const String motivationQuote = 'Kata Motivasi Hari Ini';

  // Tracker
  static const String recordSedekah = 'Catat Sedekah';
  static const String amount = 'Jumlah (Rp)';
  static const String addNote = 'Tambah Catatan';
  static const String addPhoto = 'Tambah Foto Bukti';
  static const String save = 'Simpan';
  static const String cancel = 'Batal';
  static const String history = 'Riwayat';
  static const String totalSedekah = 'Total Sedekah';
  static const String thisMonth = 'Bulan Ini';
  static const String thisYear = 'Tahun Ini';
  static const String allTime = 'Sepanjang Waktu';

  // Goals
  static const String myMissions = 'Misi Saya';
  static const String createMission = 'Buat Misi Baru';
  static const String missionTitle = 'Judul Misi';
  static const String missionMotivation = 'Motivasi (Kenapa misi ini penting?)';
  static const String targetAmount = 'Target (Rp)';
  static const String deadline = 'Batas Waktu';
  static const String missionProgress = 'Progress Misi';
  static const String completed = 'Selesai! 🎊';
  static const String inProgress = 'Sedang Berjalan';

  // Circles
  static const String myCircles = 'Circle Saya';
  static const String createCircle = 'Buat Circle';
  static const String joinCircle = 'Gabung Circle';
  static const String inviteCode = 'Kode Undangan';
  static const String inviteFriends = 'Undang Teman';
  static const String members = 'Anggota';
  static const String leaderboard = 'Papan Peringkat';
  static const String spiritBoost = 'Kirim Semangat 💪';
  static const String nudgeFriend = 'Ingatkan Teman';

  // Reminders
  static const String reminders = 'Pengingat';
  static const String setReminder = 'Atur Pengingat';
  static const String subuhTime = 'Waktu Subuh';
  static const String customTime = 'Waktu Kustom';
  static const String everyday = 'Setiap Hari';

  // Achievements
  static const String achievements = 'Pencapaian';
  static const String level = 'Level';
  static const String xpPoints = 'XP';
  static const String badges = 'Lencana';
  static const String dailyChallenge = 'Tantangan Hari Ini';
  static const String weeklyChallenge = 'Tantangan Minggu Ini';

  // Profile
  static const String profile = 'Profil';
  static const String settings = 'Pengaturan';
  static const String theme = 'Tema';
  static const String language = 'Bahasa';
  static const String security = 'Keamanan';
  static const String biometric = 'Kunci Biometrik';
  static const String notifications = 'Notifikasi';
  static const String privacy = 'Privasi';
  static const String deleteAccount = 'Hapus Akun';
  static const String exportData = 'Ekspor Data';

  // Islamic Level Titles
  static const List<String> levelTitles = [
    'Mubtadi',     // 1-5: Beginner
    'Mutawassit',  // 6-15: Intermediate
    'Mutaqadim',   // 16-30: Advanced
    'Muhsin',      // 31-50: Excellence
    'Muttaqin',    // 51-75: God-conscious
    'Mukhlis',     // 76-90: Sincere
    'Muhsin Aala', // 91-99: Top Excellence
    'Muttaqin Aala', // 100: Master
  ];

  // Motivational Quotes
  static const List<String> motivationalQuotes = [
    '"Sedekahlah, karena sedekah itu dapat menolak bala." — HR. Tirmidzi',
    '"Tangan di atas lebih baik daripada tangan di bawah." — HR. Bukhari',
    '"Sedekah tidak akan mengurangi harta." — HR. Muslim',
    '"Orang yang dermawan dekat dengan Allah, dekat dengan manusia, dan jauh dari neraka." — HR. Tirmidzi',
    '"Berlomba-lombalah dalam kebaikan." — QS. Al-Baqarah: 148',
    '"Sesungguhnya Allah menyukai orang-orang yang berbuat ihsan." — QS. Al-Baqarah: 195',
    '"Dan apa saja kebaikan yang kamu perbuat, maka sesungguhnya Allah Maha Mengetahuinya." — QS. Al-Baqarah: 215',
  ];

  // Error Messages
  static const String errorGeneral = 'Terjadi kesalahan. Coba lagi.';
  static const String errorNoInternet = 'Tidak ada koneksi internet.';
  static const String errorInvalidEmail = 'Email tidak valid.';
  static const String errorWeakPassword = 'Kata sandi terlalu lemah (minimal 8 karakter).';
  static const String errorPasswordMismatch = 'Kata sandi tidak cocok.';
  static const String errorUserNotFound = 'Akun tidak ditemukan.';
  static const String errorWrongPassword = 'Kata sandi salah.';
}
