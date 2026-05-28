import 'package:flutter/material.dart';

class AppTheme {
  // Theme Colors
  static const Color darkBackground = Color(0xFF0F111A);
  static const Color darkSurface = Color(0xFF181B2B);
  static const Color darkCard = Color(0xFF22263F);
  
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color secondary = Color(0xFF8B5CF6); // Violet

  static const Color incomeGreen = Color(0xFF10B981); // Emerald
  static const Color expenseRed = Color(0xFFEF4444); // Coral

  // Wallet Accent Colors
  static const Color cashColor = Color(0xFFF59E0B); // Amber
  static const Color bankColor = Color(0xFF3B82F6); // Blue
  static const Color eWalletColor = Color(0xFF10B981); // Emerald / Teal/Purple (let's use 0xFF8B5CF6 Purple/Indigo)
  static const Color cliqColor = Color(0xFFEC4899); // Pink

  // Dark Theme Settings
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        background: darkBackground,
        surface: darkSurface,
        onBackground: Colors.white,
        onSurface: Colors.white,
        error: expenseRed,
      ),
      cardTheme: CardTheme(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkSurface,
        selectedItemColor: primary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: CircleBorder(),
        elevation: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: expenseRed, width: 1.5),
        ),
        labelStyle: const TextStyle(color: Colors.grey),
        hintStyle: const TextStyle(color: Colors.grey),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: darkSurface,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
        headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.white70),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.white60),
      ),
    );
  }

  // Get Wallet Accent Color Helper
  static Color getWalletColor(String walletId) {
    switch (walletId) {
      case 'cash':
        return cashColor;
      case 'bank':
        return bankColor;
      case 'ewallet':
        return const Color(0xFF8B5CF6); // Purple for Electronic Wallet
      default:
        return primary;
    }
  }

  // Get Wallet Icon Helper
  static IconData getWalletIcon(String walletId) {
    switch (walletId) {
      case 'cash':
        return Icons.payments_outlined;
      case 'bank':
        return Icons.account_balance_outlined;
      case 'ewallet':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.wallet;
    }
  }

  // Get Wallet Translated Type Name
  static String getWalletTypeName(String walletId) {
    switch (walletId) {
      case 'cash':
        return 'كاش';
      case 'bank':
        return 'حساب بنكي';
      case 'ewallet':
        return 'محفظة إلكترونية';
      default:
        return 'محفظة';
    }
  }

  // Get Category Icon Helper
  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'طعام':
        return Icons.restaurant_outlined;
      case 'مواصلات':
        return Icons.directions_car_outlined;
      case 'فواتير':
        return Icons.receipt_long_outlined;
      case 'راتب':
        return Icons.work_outline;
      case 'عمل حر':
        return Icons.laptop_chromebook_outlined;
      case 'تسوق':
        return Icons.shopping_bag_outlined;
      case 'أخرى':
      default:
        return Icons.category_outlined;
    }
  }
}
