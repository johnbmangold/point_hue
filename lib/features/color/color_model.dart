import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Represents a detected or saved color with both the raw
/// sampled values and the closest named-color match.
@immutable
class ColorModel {
  final String hex;
  final int r;
  final int g;
  final int b;
  final String name;
  final bool isLocked;
  final DateTime? timestamp;

  const ColorModel({
    required this.hex,
    required this.r,
    required this.g,
    required this.b,
    required this.name,
    this.isLocked = false,
    this.timestamp,
  });

  factory ColorModel.fromJson(Map<String, dynamic> json) => ColorModel(
    hex: json['hex'] as String,
    r: (json['r'] as num).toInt(),
    g: (json['g'] as num).toInt(),
    b: (json['b'] as num).toInt(),
    name: json['name'] as String,
    isLocked: json['isLocked'] as bool? ?? false,
    timestamp: json['timestamp'] == null
        ? null
        : DateTime.parse(json['timestamp'] as String),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'hex': hex,
    'r': r,
    'g': g,
    'b': b,
    'name': name,
    'isLocked': isLocked,
    'timestamp': timestamp?.toIso8601String(),
  };

  ColorModel copyWith({
    String? hex,
    int? r,
    int? g,
    int? b,
    String? name,
    bool? isLocked,
    DateTime? timestamp,
  }) => ColorModel(
    hex: hex ?? this.hex,
    r: r ?? this.r,
    g: g ?? this.g,
    b: b ?? this.b,
    name: name ?? this.name,
    isLocked: isLocked ?? this.isLocked,
    timestamp: timestamp ?? this.timestamp,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ColorModel &&
          hex == other.hex &&
          r == other.r &&
          g == other.g &&
          b == other.b &&
          name == other.name &&
          isLocked == other.isLocked &&
          timestamp == other.timestamp;

  @override
  int get hashCode => Object.hash(hex, r, g, b, name, isLocked, timestamp);

  @override
  String toString() =>
      'ColorModel(hex: $hex, r: $r, g: $g, b: $b, name: $name, '
      'isLocked: $isLocked, timestamp: $timestamp)';

  /// Reconstructs a [Color] from the stored RGB values.
  Color toColor() => Color.fromARGB(255, r, g, b);

  /// Formatted RGB string for display.
  String get rgbString => 'RGB($r, $g, $b)';

  /// Converts to HSL and returns a formatted string.
  String get hslString {
    final hsl = HSLColor.fromColor(toColor());
    return 'HSL('
        '${hsl.hue.round()}°, '
        '${(hsl.saturation * 100).round()}%, '
        '${(hsl.lightness * 100).round()}%)';
  }

  /// Converts to HSV and returns a formatted string.
  String get hsvString {
    final hsv = HSVColor.fromColor(toColor());
    return 'HSV('
        '${hsv.hue.round()}°, '
        '${(hsv.saturation * 100).round()}%, '
        '${(hsv.value * 100).round()}%)';
  }

  /// Returns the HSL hue (0–360).
  double get hue => HSLColor.fromColor(toColor()).hue;

  /// Returns the HSL saturation (0.0–1.0).
  double get saturation => HSLColor.fromColor(toColor()).saturation;

  /// Returns the HSL lightness (0.0–1.0).
  double get lightness => HSLColor.fromColor(toColor()).lightness;

  /// Converts to CMYK and returns a formatted string.
  String get cmykString {
    final rNorm = r / 255.0;
    final gNorm = g / 255.0;
    final bNorm = b / 255.0;
    final k = 1.0 - math.max(rNorm, math.max(gNorm, bNorm));
    if (k >= 1.0) return 'CMYK(0%, 0%, 0%, 100%)';
    final c = (1.0 - rNorm - k) / (1.0 - k);
    final m = (1.0 - gNorm - k) / (1.0 - k);
    final y = (1.0 - bNorm - k) / (1.0 - k);
    return 'CMYK('
        '${(c * 100).round()}%, '
        '${(m * 100).round()}%, '
        '${(y * 100).round()}%, '
        '${(k * 100).round()}%)';
  }

  /// Generates a complementary color.
  Color get complementary {
    final hsl = HSLColor.fromColor(toColor());
    return hsl.withHue((hsl.hue + 180) % 360).toColor();
  }

  /// Generates two analogous colors (-30° and +30°).
  List<Color> get analogous {
    final hsl = HSLColor.fromColor(toColor());
    return [
      hsl.withHue((hsl.hue - 30 + 360) % 360).toColor(),
      hsl.withHue((hsl.hue + 30) % 360).toColor(),
    ];
  }

  /// Generates two triadic colors (+120° and +240°).
  List<Color> get triadic {
    final hsl = HSLColor.fromColor(toColor());
    return [
      hsl.withHue((hsl.hue + 120) % 360).toColor(),
      hsl.withHue((hsl.hue + 240) % 360).toColor(),
    ];
  }

  /// Generates lighter and darker monochromatic shades.
  List<Color> get shades {
    final hsl = HSLColor.fromColor(toColor());
    return [
      hsl.withLightness((hsl.lightness - 0.25).clamp(0.05, 0.95)).toColor(),
      hsl.withLightness((hsl.lightness - 0.12).clamp(0.05, 0.95)).toColor(),
      toColor(),
      hsl.withLightness((hsl.lightness + 0.12).clamp(0.05, 0.95)).toColor(),
      hsl.withLightness((hsl.lightness + 0.25).clamp(0.05, 0.95)).toColor(),
    ];
  }

  /// Estimated luminance — useful for choosing
  /// contrasting text.
  double get relativeLuminance => toColor().computeLuminance();

  /// Returns [Colors.white] or [Colors.black] depending
  /// on which provides better WCAG 2.1 contrast.
  Color get contrastForeground =>
      relativeLuminance > 0.179 ? Colors.black : Colors.white;

  /// Euclidean distance to [other] in RGB space.
  double distanceTo(ColorModel other) {
    final dr = r - other.r;
    final dg = g - other.g;
    final db = b - other.b;
    return math.sqrt(dr * dr + dg * dg + db * db);
  }
}
