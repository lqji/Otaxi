import 'package:flutter/cupertino.dart';

class AppTheme {
  // Apple System Colors
  static const Color systemBlue = CupertinoColors.systemBlue;
  static const Color systemBackground = CupertinoColors.systemGroupedBackground;
  static const Color secondaryBackground = CupertinoColors.secondarySystemGroupedBackground;
  static const Color textDark = CupertinoColors.black;
  static const Color textMuted = CupertinoColors.systemGrey;
  
  static const CupertinoThemeData cupertinoTheme = CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: systemBlue,
    scaffoldBackgroundColor: systemBackground,
    barBackgroundColor: CupertinoDynamicColor.withBrightness(
      color: Color(0xCCF8F8F8),
      darkColor: Color(0xCC1D1D1D),
    ),
  );
}
