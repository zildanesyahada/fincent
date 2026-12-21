/// App-wide constants and layout tokens for Fincent (MVP v1.0).
class AppConstants {
  const AppConstants._();

  static const String appName = 'Fincent';
  static const String appTagline = 'Offline-first personal finance tracker';

  // Database configuration
  static const String databaseName = 'fincent.db';
  static const int databaseVersion = 1;

  // Spacing scale (strict 4px / 8px multiples)
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double space2xl = 24;
  static const double space3xl = 32;

  static const double screenHorizontalPadding = 16;
  static const double sectionGap = 20;
  static const double cardGap = 12;

  // Radius scale
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radius2xl = 24;
  static const double radiusSheetTop = 28;
  static const double radiusFull = 9999;

  // Minimum interactive tap target (dp)
  static const double minTapTarget = 44;
}
