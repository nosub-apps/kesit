import 'package:material_ui/material_ui.dart';

/// Uygulamadaki bütün renkler burada tanımlanır.
abstract final class AppTheme {
  static const _seed = Color(0xFF2E5E8C);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
    ),
  );

  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
  );
}
