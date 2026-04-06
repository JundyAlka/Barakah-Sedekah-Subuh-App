import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

// ═══════════════════════════════════════
//  CONTEXT EXTENSIONS — Theme & Media shortcuts
// ═══════════════════════════════════════
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  double get statusBarHeight => MediaQuery.of(this).padding.top;
  double get bottomInset => MediaQuery.of(this).padding.bottom;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  bool get isLandscape => MediaQuery.of(this).orientation == Orientation.landscape;

  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.primaryGreenLight,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppSizes.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  void hideKeyboard() => FocusScope.of(this).unfocus();
}

// ═══════════════════════════════════════
//  DATE EXTENSIONS
// ═══════════════════════════════════════
extension DateExtensions on DateTime {
  String get dateKey => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  String get displayDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '$day ${months[month - 1]} $year';
  }

  String get displayMonthYear {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${months[month - 1]} $year';
  }

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  String get relativeTime {
    final now = DateTime.now();
    final diff = now.difference(this);
    if (diff.inSeconds < 60) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return displayDate;
  }
}

// ═══════════════════════════════════════
//  NUM EXTENSIONS — Currency Formatting
// ═══════════════════════════════════════
extension NumExtensions on num {
  String get toRupiah {
    final abs = this.abs().toInt();
    final str = abs.toString();
    final result = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) result.write('.');
      result.write(str[i]);
    }
    return 'Rp ${result.toString()}';
  }

  String get toShortRupiah {
    if (this >= 1000000000) return 'Rp ${(this / 1000000000).toStringAsFixed(1)}M';
    if (this >= 1000000) return 'Rp ${(this / 1000000).toStringAsFixed(1)}Jt';
    if (this >= 1000) return 'Rp ${(this / 1000).toStringAsFixed(0)}Rb';
    return toRupiah;
  }
}

// ═══════════════════════════════════════
//  STRING EXTENSIONS
// ═══════════════════════════════════════
extension StringExtensions on String {
  bool get isValidEmail => RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  ).hasMatch(this);

  bool get isValidPassword => length >= 8;

  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  String get titleCase => split(' ').map((w) => w.capitalize).join(' ');

  bool get isBlank => trim().isEmpty;
}
