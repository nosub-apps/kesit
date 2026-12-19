import 'package:material_ui/material_ui.dart';

/// Uygulamadaki bütün renkler burada tanımlanır.
abstract final class AppTheme {
  static const _seed = Color(0xFF2E5E8C);

  static final light = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
    ),
    extensions: const [
      SourceColors([
        Color(0xFF2E5E8C),
        Color(0xFFB4532A),
        Color(0xFF2F7D4F),
        Color(0xFF7B4BA0),
        Color(0xFFA0336B),
        Color(0xFF8A6D12),
      ]),
    ],
  );

  static final dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    ),
    extensions: const [
      SourceColors([
        Color(0xFF8FB8E6),
        Color(0xFFF0A27E),
        Color(0xFF86CFA0),
        Color(0xFFC6A2E8),
        Color(0xFFEE9AC4),
        Color(0xFFE3C567),
      ]),
    ],
  );
}

/// Her kaynak dosyaya bir renk: sayfanın hangi dosyadan geldiği bir bakışta görülsün.
class SourceColors extends ThemeExtension<SourceColors> {
  const SourceColors(this.colors);

  final List<Color> colors;

  Color of(int sourceId) => colors[sourceId % colors.length];

  @override
  SourceColors copyWith({List<Color>? colors}) =>
      SourceColors(colors ?? this.colors);

  @override
  SourceColors lerp(SourceColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
