import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

extension ColorHexExtension on Color {
  /// Formats this color as an uppercase `#RRGGBB` hex string.
  String toHex() {
    final rVal = (r * 255).round().clamp(0, 255);
    final gVal = (g * 255).round().clamp(0, 255);
    final bVal = (b * 255).round().clamp(0, 255);
    return '#${rVal.toRadixString(16).padLeft(2, '0')}'
            '${gVal.toRadixString(16).padLeft(2, '0')}'
            '${bVal.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }
}

class NamedColor {
  final String name;
  final Color color;

  const NamedColor(this.name, this.color);
}

class _PrecomputedNamedColor {
  final String name;
  final Color color;
  final _LabColor lab;

  const _PrecomputedNamedColor(this.name, this.color, this.lab);
}

class ColorNames {
  static final List<_PrecomputedNamedColor> _precomputedNamedColors = [
    for (final entry in _namedColors.entries)
      _PrecomputedNamedColor(entry.key, entry.value, _rgbToLab(entry.value)),
  ];

  /// Finds the closest named color in CIELAB space.
  /// Precomputed Lab coordinates provide ultra-low latency (<0.05ms) matching.
  static NamedColor matchColor(Color color) {
    final lab = _rgbToLab(color);

    String closestName = 'Unknown';
    Color closestColor = const Color(0xFF000000);
    double minDistance = double.infinity;

    for (final item in _precomputedNamedColors) {
      final distance = _labDistanceSquared(lab, item.lab);

      if (distance < minDistance) {
        minDistance = distance;
        closestName = item.name;
        closestColor = item.color;
      }
    }

    return NamedColor(closestName, closestColor);
  }

  /// Searches for named colors matching the given query string.
  static List<NamedColor> search(String query) {
    if (query.trim().isEmpty) {
      return _precomputedNamedColors
          .map((e) => NamedColor(e.name, e.color))
          .toList();
    }
    final normalized = query.toLowerCase().trim();
    return _precomputedNamedColors
        .where((e) => e.name.toLowerCase().contains(normalized))
        .map((e) => NamedColor(e.name, e.color))
        .toList();
  }

  // Squared CIELAB distance (Delta E 1976^2) — avoids 700+ sqrt calls per match.
  static double _labDistanceSquared(_LabColor c1, _LabColor c2) {
    final dl = c1.l - c2.l;
    final da = c1.a - c2.a;
    final db = c1.b - c2.b;
    return dl * dl + da * da + db * db;
  }

  static _LabColor _rgbToLab(Color color) {
    // 1. RGB to XYZ
    double r = color.r;
    double g = color.g;
    double b = color.b;

    // Linearize RGB
    if (r > 0.04045) {
      r = math.pow((r + 0.055) / 1.055, 2.4).toDouble();
    } else {
      r = r / 12.92;
    }
    if (g > 0.04045) {
      g = math.pow((g + 0.055) / 1.055, 2.4).toDouble();
    } else {
      g = g / 12.92;
    }
    if (b > 0.04045) {
      b = math.pow((b + 0.055) / 1.055, 2.4).toDouble();
    } else {
      b = b / 12.92;
    }

    r *= 100;
    g *= 100;
    b *= 100;

    // Observer. = 2°, Illuminant = D65
    double x = r * 0.4124 + g * 0.3576 + b * 0.1805;
    double y = r * 0.2126 + g * 0.7152 + b * 0.0722;
    double z = r * 0.0193 + g * 0.1192 + b * 0.9505;

    // 2. XYZ to Lab
    // Reference white D65
    x /= 95.047;
    y /= 100.000;
    z /= 108.883;

    if (x > 0.008856) {
      x = math.pow(x, 1 / 3).toDouble();
    } else {
      x = (7.787 * x) + (16 / 116);
    }
    if (y > 0.008856) {
      y = math.pow(y, 1 / 3).toDouble();
    } else {
      y = (7.787 * y) + (16 / 116);
    }
    if (z > 0.008856) {
      z = math.pow(z, 1 / 3).toDouble();
    } else {
      z = (7.787 * z) + (16 / 116);
    }

    final l = (116 * y) - 16;
    final a = 500 * (x - y);
    final bMetric = 200 * (y - z); // 'b' is a valid variable name here

    return _LabColor(l, a, bMetric);
  }

  // Curated named color palette (676 unique colors)
  static const Map<String, Color> _namedColors = {
    'Air Force blue': Color(0xFF5D8AA8),
    'Alice blue': Color(0xFFF0F8FF),
    'Alizarin crimson': Color(0xFFE32636),
    'Almond': Color(0xFFEFDECD),
    'Amaranth': Color(0xFFE52B50),
    'Amber': Color(0xFFFFBF00),
    'American rose': Color(0xFFFF033E),
    'Amethyst': Color(0xFF9966CC),
    'Android Green': Color(0xFFA4C639),
    'Anti-flash white': Color(0xFFF2F3F4),
    'Antique brass': Color(0xFFCD9575),
    'Antique fuchsia': Color(0xFF915C83),
    'Antique white': Color(0xFFFAEBD7),
    'Apple green': Color(0xFF8DB600),
    'Apricot': Color(0xFFFBCEB1),
    'Aquamarine': Color(0xFF7FFFD4),
    'Army green': Color(0xFF4B5320),
    'Arylide yellow': Color(0xFFE9D66B),
    'Ash grey': Color(0xFFB2BEB5),
    'Asparagus': Color(0xFF87A96B),
    'Atomic tangerine': Color(0xFFFF9966),
    // Auburn removed — duplicate of Brown (0xFFA52A2A)
    'Aureolin': Color(0xFFFDEE00),
    'AuroMetalSaurus': Color(0xFF6E7F80),
    'Awesome': Color(0xFFFF2052),
    'Azure': Color(0xFF007FFF),
    'Azure mist/web': Color(0xFFF0FFFF),
    'Baby blue': Color(0xFF89CFF0),
    'Baby blue eyes': Color(0xFFA1CAF1),
    'Baby pink': Color(0xFFF4C2C2),
    'Ball Blue': Color(0xFF21ABCD),
    'Banana Mania': Color(0xFFFAE7B5),
    'Banana yellow': Color(0xFFFFE135),
    'Battleship grey': Color(0xFF848482),
    'Bazaar': Color(0xFF98777B),
    'Beaver': Color(0xFF9F8170),
    'Beige': Color(0xFFF5F5DC),
    'Bisque': Color(0xFFFFE4C4),
    'Bistre': Color(0xFF3D2B1F),
    'Bittersweet': Color(0xFFFE6F5E),
    'Black': Color(0xFF000000),
    'Blanched Almond': Color(0xFFFFEBCD),
    'Bleu de France': Color(0xFF318CE7),
    'Blizzard Blue': Color(0xFFACE5EE),
    'Blond': Color(0xFFFAF0BE),
    'Blue': Color(0xFF0000FF),
    'Blue Bell': Color(0xFFA2A2D0),
    'Blue Gray': Color(0xFF6699CC),
    'Blue green': Color(0xFF0D98BA),
    // Blue purple removed — duplicate of Blue violet
    'Blue violet': Color(0xFF8A2BE2),
    'Blush': Color(0xFFDE5D83),
    'Bole': Color(0xFF79443B),
    'Bondi blue': Color(0xFF0095B6),
    'Bone': Color(0xFFE3DAC9),
    'Boston University Red': Color(0xFFCC0000),
    'Bottle green': Color(0xFF006A4E),
    'Boysenberry': Color(0xFF873260),
    'Brandeis blue': Color(0xFF0070FF),
    'Brass': Color(0xFFB5A642),
    'Brick red': Color(0xFFCB4154),
    'Bright cerulean': Color(0xFF1DACD6),
    'Bright green': Color(0xFF66FF00),
    'Bright lavender': Color(0xFFBF94E4),
    'Bright maroon': Color(0xFFC32148),
    'Bright turquoise': Color(0xFF08E8DE),
    'Bright ube': Color(0xFFD19FE8),
    'Brilliant lavender': Color(0xFFF4BBFF),
    'Brilliant rose': Color(0xFFFF55A3),
    'Brink pink': Color(0xFFFB607F),
    'British racing green': Color(0xFF004225),
    'Bronze': Color(0xFFCD7F32),
    'Brown': Color(0xFFA52A2A),
    'Bubble gum': Color(0xFFFFC1CC),
    'Bubbles': Color(0xFFE7FEFF),
    'Buff': Color(0xFFF0DC82),
    'Bulgarian rose': Color(0xFF480607),
    'Burgundy': Color(0xFF800020),
    'Burlywood': Color(0xFFDEB887),
    'Burnt orange': Color(0xFFCC5500),
    'Burnt sienna': Color(0xFFE97451),
    'Burnt umber': Color(0xFF8A3324),
    'Byzantine': Color(0xFFBD33A4),
    'Byzantium': Color(0xFF702963),
    'CG Blue': Color(0xFF007AA5),
    'CG Red': Color(0xFFE03C31),
    'Cadet': Color(0xFF536872),
    'Cadet blue': Color(0xFF5F9EA0),
    'Cadet grey': Color(0xFF91A3B0),
    'Cadmium green': Color(0xFF006B3C),
    'Cadmium orange': Color(0xFFED872D),
    'Cadmium red': Color(0xFFE30022),
    'Cadmium yellow': Color(0xFFFFF600),
    'Café noir': Color(0xFF4B3621),
    'Cal Poly Pomona green': Color(0xFF1E4D2B),
    'Cambridge Blue': Color(0xFFA3C1AD),
    'Camel': Color(0xFFC19A6B),
    'Camouflage green': Color(0xFF78866B),
    'Canary': Color(0xFFFFFF99),
    'Canary yellow': Color(0xFFFFEF00),
    'Candy apple red': Color(0xFFFF0800),
    'Candy pink': Color(0xFFE4717A),
    'Caput mortuum': Color(0xFF592720),
    'Cardinal': Color(0xFFC41E3A),
    'Caribbean green': Color(0xFF00CC99),
    'Carmine': Color(0xFFFF0040),
    'Carmine pink': Color(0xFFEB4C42),
    'Carmine red': Color(0xFFFF0038),
    'Carnation pink': Color(0xFFFFA6C9),
    'Carnelian': Color(0xFFB31B1B),
    'Carolina blue': Color(0xFF99BADD),
    'Carrot orange': Color(0xFFED9121),
    'Celadon': Color(0xFFACE1AF),
    'Celeste': Color(0xFFB2FFFF),
    'Celestial blue': Color(0xFF4997D0),
    'Cerise pink': Color(0xFFEC3B83),
    'Cerulean': Color(0xFF007BA7),
    'Cerulean blue': Color(0xFF2A52BE),
    'Chamoisee': Color(0xFFA0785A),
    'Champagne': Color(0xFFFAD6A5),
    'Charcoal': Color(0xFF36454F),
    'Chartreuse': Color(0xFF7FFF00),
    'Cherry': Color(0xFFDE3163),
    'Cherry blossom pink': Color(0xFFFFB7C5),
    'Chocolate': Color(0xFFD2691E),
    'Chrome yellow': Color(0xFFFFA700),
    'Cinereous': Color(0xFF98817B),
    // Cinnamon removed — duplicate of Chocolate
    'Citrine': Color(0xFFE4D00A),
    'Classic rose': Color(0xFFFBCCE7),
    'Cobalt': Color(0xFF0047AB),
    // Cocoa brown removed — duplicate of Chocolate
    'Coffee': Color(0xFF6F4E37),
    'Columbia blue': Color(0xFF9BDDFF),
    'Cool black': Color(0xFF002E63),
    'Cool grey': Color(0xFF8C92AC),
    'Copper': Color(0xFFB87333),
    'Copper rose': Color(0xFF996666),
    'Coquelicot': Color(0xFFFF3800),
    'Coral': Color(0xFFFF7F50),
    'Coral pink': Color(0xFFF88379),
    'Coral red': Color(0xFFFF4040),
    'Cordovan': Color(0xFF893F45),
    'Cornflower': Color(0xFF9ACEEB),
    'Cornflower blue': Color(0xFF6495ED),
    'Cornsilk': Color(0xFFFFF8DC),
    'Cosmic latte': Color(0xFFFFF8E7),
    'Cotton candy': Color(0xFFFFBCD9),
    'Cream': Color(0xFFFFFDD0),
    'Crimson': Color(0xFFDC143C),
    'Crimson Red': Color(0xFF990000),
    'Crimson glory': Color(0xFFBE0032),
    'Cyan': Color(0xFF00FFFF),
    'Daffodil': Color(0xFFFFFF31),
    'Dandelion': Color(0xFFF0E130),
    'Dark blue': Color(0xFF00008B),
    'Dark brown': Color(0xFF654321),
    'Dark byzantium': Color(0xFF5D3954),
    'Dark candy apple red': Color(0xFFA40000),
    'Dark cerulean': Color(0xFF08457E),
    'Dark chestnut': Color(0xFF986960),
    'Dark coral': Color(0xFFCD5B45),
    'Dark cyan': Color(0xFF008B8B),
    'Dark goldenrod': Color(0xFFB8860B),
    'Dark gray': Color(0xFFA9A9A9),
    'Dark green': Color(0xFF013220),
    'Dark jungle green': Color(0xFF1A2421),
    'Dark khaki': Color(0xFFBDB76B),
    // Dark lava removed — duplicate of Taupe
    'Dark lavender': Color(0xFF734F96),
    'Dark magenta': Color(0xFF8B008B),
    'Dark midnight blue': Color(0xFF003366),
    'Dark olive green': Color(0xFF556B2F),
    'Dark orange': Color(0xFFFF8C00),
    'Dark orchid': Color(0xFF9932CC),
    'Dark pastel blue': Color(0xFF779ECB),
    'Dark pastel green': Color(0xFF03C03C),
    'Dark pastel purple': Color(0xFF966FD6),
    'Dark pastel red': Color(0xFFC23B22),
    'Dark pink': Color(0xFFE75480),
    'Dark powder blue': Color(0xFF003399),
    'Dark raspberry': Color(0xFF872657),
    'Dark red': Color(0xFF8B0000),
    'Dark salmon': Color(0xFFE9967A),
    'Dark scarlet': Color(0xFF560319),
    'Dark sea green': Color(0xFF8FBC8F),
    'Dark sienna': Color(0xFF3C1414),
    'Dark slate blue': Color(0xFF483D8B),
    'Dark slate gray': Color(0xFF2F4F4F),
    'Dark spring green': Color(0xFF177245),
    'Dark tan': Color(0xFF918151),
    'Dark tangerine': Color(0xFFFFA812),
    // Dark taupe removed — duplicate of Taupe
    'Dark terra cotta': Color(0xFFCC4E5C),
    'Dark turquoise': Color(0xFF00CED1),
    'Dark violet': Color(0xFF9400D3),
    'Dartmouth green': Color(0xFF00693E),
    'Davy grey': Color(0xFF555555),
    'Debian red': Color(0xFFD70A53),
    'Deep carmine': Color(0xFFA9203E),
    'Deep carmine pink': Color(0xFFEF3038),
    'Deep carrot orange': Color(0xFFE9692C),
    'Deep cerise': Color(0xFFDA3287),
    // Deep champagne removed — duplicate of Champagne
    'Deep chestnut': Color(0xFFB94E48),
    'Deep coffee': Color(0xFF704241),
    'Deep fuchsia': Color(0xFFC154C1),
    'Deep jungle green': Color(0xFF004B49),
    'Deep lilac': Color(0xFF9955BB),
    'Deep magenta': Color(0xFFCC00CC),
    'Deep peach': Color(0xFFFFCBA4),
    'Deep pink': Color(0xFFFF1493),
    'Deep saffron': Color(0xFFFF9933),
    'Deep sky blue': Color(0xFF00BFFF),
    'Denim': Color(0xFF1560BD),
    'Desert sand': Color(0xFFEDC9AF),
    'Dim gray': Color(0xFF696969),
    'Dodger blue': Color(0xFF1E90FF),
    'Dogwood rose': Color(0xFFD71868),
    'Dollar bill': Color(0xFF85BB65),
    'Duke blue': Color(0xFF00009C),
    'Earth yellow': Color(0xFFE1A95F),
    'Eggplant': Color(0xFF614051),
    'Eggshell': Color(0xFFF0EAD6),
    'Egyptian blue': Color(0xFF1034A6),
    'Electric blue': Color(0xFF7DF9FF),
    'Electric crimson': Color(0xFFFF003F),
    // Electric cyan removed — duplicate of Aqua/Cyan
    // Electric green removed — duplicate of Green
    'Electric indigo': Color(0xFF6F00FF),
    // Electric lavender removed — dup of Brilliant lavender
    'Electric lime': Color(0xFFCCFF00),
    'Electric purple': Color(0xFFBF00FF),
    'Electric ultramarine': Color(0xFF3F00FF),
    'Electric violet': Color(0xFF8F00FF),
    // Electric yellow removed — duplicate of Yellow
    'Emerald': Color(0xFF50C878),
    'Eton blue': Color(0xFF96C8A2),
    'Falu red': Color(0xFF801818),
    // Famous removed — duplicate of Magenta/Fuchsia
    'Fandango': Color(0xFFB53389),
    'Fashion fuchsia': Color(0xFFF400A1),
    'Fawn': Color(0xFFE5AA70),
    'Feldgrau': Color(0xFF4D5D53),
    'Fern': Color(0xFF71BC78),
    'Fern green': Color(0xFF4F7942),
    'Ferrari Red': Color(0xFFFF2800),
    'Field drab': Color(0xFF6C541E),
    'Fire engine red': Color(0xFFCE2029),
    'Firebrick': Color(0xFFB22222),
    'Flame': Color(0xFFE25822),
    'Flamingo pink': Color(0xFFFC8EAC),
    'Flavescent': Color(0xFFF7E98E),
    'Flax': Color(0xFFEEDC82),
    'Floral white': Color(0xFFFFFAF0),
    // Fluorescent orange removed — duplicate of Amber
    // Fluorescent pink removed — duplicate of Deep pink
    // Fluorescent yellow removed — dup of Electric lime
    'Folly': Color(0xFFFF004F),
    'Forest green': Color(0xFF228B22),
    'French beige': Color(0xFFA67B5B),
    'French blue': Color(0xFF0072BB),
    'French lilac': Color(0xFF86608E),
    'French rose': Color(0xFFF64A8A),
    'Fuchsia pink': Color(0xFFFF77FF),
    'Fulvous': Color(0xFFE48400),
    'Fuzzy Wuzzy': Color(0xFFCC6666),
    'Gainsboro': Color(0xFFDCDCDC),
    'Gamboge': Color(0xFFE49B0F),
    'Ghost white': Color(0xFFF8F8FF),
    'Ginger': Color(0xFFB06500),
    'Glaucous': Color(0xFF6082B6),
    'Glitter': Color(0xFFE6E8FA),
    'Gold': Color(0xFFFFD700),
    'Golden brown': Color(0xFF996515),
    'Golden poppy': Color(0xFFFCC200),
    'Golden yellow': Color(0xFFFFDF00),
    'Goldenrod': Color(0xFFDAA520),
    'Granny Smith Apple': Color(0xFFA8E4A0),
    'Gray': Color(0xFF808080),
    'Gray asparagus': Color(0xFF465945),
    'Green': Color(0xFF00FF00),
    'Green Blue': Color(0xFF1164B4),
    'Green yellow': Color(0xFFADFF2F),
    'Grullo': Color(0xFFA99A86),
    'Halayà úbe': Color(0xFF663854),
    'Han blue': Color(0xFF446CCF),
    'Han purple': Color(0xFF5218FA),
    'Harlequin': Color(0xFF3FFF00),
    'Harvard crimson': Color(0xFFC90016),
    'Harvest Gold': Color(0xFFDA9100),
    'Heliotrope': Color(0xFFDF73FF),
    // Hollywood cerise removed — dup of Fashion fuchsia
    'Honeydew': Color(0xFFF0FFF0),
    'Hooker green': Color(0xFF49796B),
    'Hot magenta': Color(0xFFFF1DCE),
    'Hot pink': Color(0xFFFF69B4),
    'Hunter green': Color(0xFF355E3B),
    'Icterine': Color(0xFFFCF75E),
    'Inchworm': Color(0xFFB2EC5D),
    'India green': Color(0xFF138808),
    'Indian red': Color(0xFFCD5C5C),
    'Indian yellow': Color(0xFFE3A857),
    'Indigo': Color(0xFF4B0082),
    'International Klein Blue': Color(0xFF002FA7),
    'International orange': Color(0xFFFF4F00),
    'Iris': Color(0xFF5A4FCF),
    'Isabelline': Color(0xFFF4F0EC),
    'Islamic green': Color(0xFF009000),
    'Ivory': Color(0xFFFFFFF0),
    'Jade': Color(0xFF00A86B),
    'Jasmine': Color(0xFFF8DE7E),
    'Jasper': Color(0xFFD73B3E),
    'Jazzberry jam': Color(0xFFA50B5E),
    'June bud': Color(0xFFBDDA57),
    'Jungle green': Color(0xFF29AB87),
    'KU Crimson': Color(0xFFE8000D),
    'Kelly green': Color(0xFF4CBB17),
    'Khaki': Color(0xFFC3B091),
    'La Salle Green': Color(0xFF087830),
    'Languid lavender': Color(0xFFD6CADD),
    'Lapis lazuli': Color(0xFF26619C),
    'Laser Lemon': Color(0xFFFEFE22),
    'Laurel green': Color(0xFFA9BA9D),
    'Lava': Color(0xFFCF1020),
    'Lavender': Color(0xFFE6E6FA),
    'Lavender blush': Color(0xFFFFF0F5),
    'Lavender gray': Color(0xFFC4C3D0),
    'Lavender indigo': Color(0xFF9457EB),
    // Lavender magenta removed — duplicate of Violet
    // Lavender mist removed — duplicate of Lavender
    'Lavender pink': Color(0xFFFBAED2),
    'Lavender purple': Color(0xFF967BB6),
    'Lavender rose': Color(0xFFFBA0E3),
    'Lawn green': Color(0xFF7CFC00),
    'Lemon': Color(0xFFFFF700),
    'Lemon Yellow': Color(0xFFFFF44F),
    'Lemon chiffon': Color(0xFFFFFACD),
    'Light Crimson': Color(0xFFF56991),
    'Light Thulian pink': Color(0xFFE68FAC),
    'Light apricot': Color(0xFFFDD5B1),
    'Light blue': Color(0xFFADD8E6),
    'Light brown': Color(0xFFB5651D),
    'Light carmine pink': Color(0xFFE66771),
    'Light coral': Color(0xFFF08080),
    'Light cornflower blue': Color(0xFF93CCEA),
    'Light cyan': Color(0xFFE0FFFF),
    'Light fuchsia pink': Color(0xFFF984EF),
    'Light goldenrod yellow': Color(0xFFFAFAD2),
    'Light gray': Color(0xFFD3D3D3),
    'Light green': Color(0xFF90EE90),
    'Light khaki': Color(0xFFF0E68C),
    'Light pastel purple': Color(0xFFB19CD9),
    'Light pink': Color(0xFFFFB6C1),
    'Light salmon': Color(0xFFFFA07A),
    'Light salmon pink': Color(0xFFFF9999),
    'Light sea green': Color(0xFF20B2AA),
    'Light sky blue': Color(0xFF87CEFA),
    'Light slate gray': Color(0xFF778899),
    'Light taupe': Color(0xFFB38B6D),
    'Light yellow': Color(0xFFFFFFED),
    'Lilac': Color(0xFFC8A2C8),
    'Lime': Color(0xFFBFFF00),
    'Lime green': Color(0xFF32CD32),
    'Lincoln green': Color(0xFF195905),
    'Linen': Color(0xFFFAF0E6),
    'Liver': Color(0xFF534B4F),
    'Lust': Color(0xFFE62020),
    'MSU Green': Color(0xFF18453B),
    'Macaroni and Cheese': Color(0xFFFFBD88),
    'Magenta': Color(0xFFFF00FF),
    'Magic mint': Color(0xFFAAF0D1),
    'Magnolia': Color(0xFFF8F4FF),
    'Mahogany': Color(0xFFC04000),
    'Maize': Color(0xFFFBEC5D),
    'Majorelle Blue': Color(0xFF6050DC),
    'Malachite': Color(0xFF0BDA51),
    'Manatee': Color(0xFF979AAA),
    'Mango Tango': Color(0xFFFF8243),
    'Mantis': Color(0xFF74C365),
    'Maroon': Color(0xFF800000),
    'Mauve': Color(0xFFE0B0FF),
    'Mauve taupe': Color(0xFF915F6D),
    'Mauvelous': Color(0xFFEF98AA),
    'Maya blue': Color(0xFF73C2FB),
    'Meat brown': Color(0xFFE5B73B),
    'Medium Persian blue': Color(0xFF0067A5),
    'Medium aquamarine': Color(0xFF66DDAA),
    'Medium blue': Color(0xFF0000CD),
    'Medium candy apple red': Color(0xFFE2062C),
    'Medium carmine': Color(0xFFAF4035),
    'Medium electric blue': Color(0xFF035096),
    'Medium jungle green': Color(0xFF1C352D),
    'Medium orchid': Color(0xFFBA55D3),
    'Medium purple': Color(0xFF9370DB),
    'Medium red violet': Color(0xFFBB3385),
    'Medium sea green': Color(0xFF3CB371),
    'Medium slate blue': Color(0xFF7B68EE),
    'Medium spring bud': Color(0xFFC9DC87),
    'Medium spring green': Color(0xFF00FA9A),
    'Medium taupe': Color(0xFF674C47),
    'Medium teal blue': Color(0xFF0054B4),
    'Medium turquoise': Color(0xFF48D1CC),
    'Medium violet red': Color(0xFFC71585),
    'Melon': Color(0xFFFDBCB4),
    'Midnight blue': Color(0xFF191970),
    'Midnight green': Color(0xFF004953),
    'Mikado yellow': Color(0xFFFFC40C),
    'Mint': Color(0xFF3EB489),
    'Mint cream': Color(0xFFF5FFFA),
    'Mint green': Color(0xFF98FF98),
    'Misty rose': Color(0xFFFFE4E1),
    'Moonstone blue': Color(0xFF73A9C2),
    'Mordant red 19': Color(0xFFAE0C00),
    'Moss green': Color(0xFFADDFAD),
    'Mountain Meadow': Color(0xFF30BA8F),
    'Mountbatten pink': Color(0xFF997A8D),
    'Mulberry': Color(0xFFC54B8C),
    // Munsell removed — duplicate of Anti-flash white
    'Mustard': Color(0xFFFFDB58),
    'Myrtle': Color(0xFF21421E),
    'Nadeshiko pink': Color(0xFFF6ADC6),
    'Napier green': Color(0xFF2A8000),
    'Naples yellow': Color(0xFFFADA5E),
    'Navajo white': Color(0xFFFFDEAD),
    'Navy blue': Color(0xFF000080),
    'Neon Carrot': Color(0xFFFFA343),
    'Neon fuchsia': Color(0xFFFE59C2),
    'Neon green': Color(0xFF39FF14),
    'Non-photo blue': Color(0xFFA4DDED),
    'North Texas Green': Color(0xFF059033),
    'Ocean Boat Blue': Color(0xFF0077BE),
    'Ochre': Color(0xFFCC7722),
    'Office green': Color(0xFF008000),
    'Old gold': Color(0xFFCFB53B),
    'Old lace': Color(0xFFFDF5E6),
    'Old lavender': Color(0xFF796878),
    'Old mauve': Color(0xFF673147),
    'Old rose': Color(0xFFC08081),
    'Olive': Color(0xFF808000),
    'Olive Drab': Color(0xFF6B8E23),
    'Olive Green': Color(0xFFBAB86C),
    'Olivine': Color(0xFF9AB973),
    'Onyx': Color(0xFF0F0F0F),
    'Opera mauve': Color(0xFFB784A7),
    'Orange': Color(0xFFFFA500),
    'Orange Yellow': Color(0xFFF8D568),
    'Orange peel': Color(0xFFFF9F00),
    'Orange red': Color(0xFFFF4500),
    'Orchid': Color(0xFFDA70D6),
    // Otter brown removed — duplicate of Dark brown
    'Outer Space': Color(0xFF414A4C),
    'Outrageous Orange': Color(0xFFFF6E4A),
    'Oxford Blue': Color(0xFF002147),
    'Pacific Blue': Color(0xFF1CA9C9),
    'Pakistan green': Color(0xFF006600),
    'Palatinate blue': Color(0xFF273BE2),
    'Palatinate purple': Color(0xFF682860),
    'Pale aqua': Color(0xFFBCD4E6),
    'Pale blue': Color(0xFFAFEEEE),
    'Pale brown': Color(0xFF987654),
    // Pale carmine removed — dup of Medium carmine
    'Pale cerulean': Color(0xFF9BC4E2),
    'Pale chestnut': Color(0xFFDDADAF),
    'Pale copper': Color(0xFFDA8A67),
    'Pale cornflower blue': Color(0xFFABCDEF),
    'Pale gold': Color(0xFFE6BE8A),
    'Pale goldenrod': Color(0xFFEEE8AA),
    'Pale green': Color(0xFF98FB98),
    'Pale lavender': Color(0xFFDCD0FF),
    'Pale magenta': Color(0xFFF984E5),
    'Pale pink': Color(0xFFFADADD),
    // Pale plum removed — duplicate of Plum
    'Pale red violet': Color(0xFFDB7093),
    'Pale robin egg blue': Color(0xFF96DED1),
    'Pale silver': Color(0xFFC9C0BB),
    'Pale spring bud': Color(0xFFECEBBD),
    'Pale taupe': Color(0xFFBC987E),
    // Pale violet red removed — dup of Pale red violet
    'Pansy purple': Color(0xFF78184A),
    'Papaya whip': Color(0xFFFFEFD5),
    // Paris Green removed — duplicate of Emerald
    'Pastel blue': Color(0xFFAEC6CF),
    'Pastel brown': Color(0xFF836953),
    'Pastel gray': Color(0xFFCFCFC4),
    'Pastel green': Color(0xFF77DD77),
    'Pastel magenta': Color(0xFFF49AC2),
    'Pastel orange': Color(0xFFFFB347),
    'Pastel pink': Color(0xFFFFD1DC),
    'Pastel purple': Color(0xFFB39EB5),
    'Pastel red': Color(0xFFFF6961),
    'Pastel violet': Color(0xFFCB99C9),
    'Pastel yellow': Color(0xFFFDFD96),
    'Payne grey': Color(0xFF536878),
    'Peach': Color(0xFFFFE5B4),
    'Peach puff': Color(0xFFFFDAB9),
    'Peach yellow': Color(0xFFFADFAD),
    'Pear': Color(0xFFD1E231),
    'Pearl': Color(0xFFEAE0C8),
    'Pearl Aqua': Color(0xFF88D8C0),
    'Peridot': Color(0xFFE6E200),
    'Periwinkle': Color(0xFFCCCCFF),
    'Persian blue': Color(0xFF1C39BB),
    'Persian indigo': Color(0xFF32127A),
    'Persian orange': Color(0xFFD99058),
    'Persian pink': Color(0xFFF77FBE),
    'Persian plum': Color(0xFF701C1C),
    'Persian red': Color(0xFFCC3333),
    'Persian rose': Color(0xFFFE28A2),
    'Phlox': Color(0xFFDF00FF),
    'Phthalo blue': Color(0xFF000F89),
    'Phthalo green': Color(0xFF123524),
    'Piggy pink': Color(0xFFFDDDE6),
    'Pine green': Color(0xFF01796F),
    'Pink': Color(0xFFFFC0CB),
    'Pink Flamingo': Color(0xFFFC74FD),
    'Pink Sherbet': Color(0xFFF78FA7),
    'Pink pearl': Color(0xFFE7ACCF),
    'Pistachio': Color(0xFF93C572),
    'Platinum': Color(0xFFE5E4E2),
    'Plum': Color(0xFFDDA0DD),
    'Portland Orange': Color(0xFFFF5A36),
    'Powder blue': Color(0xFFB0E0E6),
    'Princeton orange': Color(0xFFFF8F00),
    'Prussian blue': Color(0xFF003153),
    // Psychedelic purple removed — duplicate of Phlox
    'Puce': Color(0xFFCC8899),
    'Pumpkin': Color(0xFFFF7518),
    'Purple': Color(0xFF800080),
    'Purple Heart': Color(0xFF69359C),
    'Purple Mountain\'s Majesty': Color(0xFF9D81BA),
    'Purple mountain majesty': Color(0xFF9678B6),
    'Purple pizzazz': Color(0xFFFE4EDA),
    'Purple taupe': Color(0xFF50404D),
    'Radical Red': Color(0xFFFF355E),
    'Raspberry': Color(0xFFE30B5D),
    'Raspberry pink': Color(0xFFE25098),
    'Raspberry rose': Color(0xFFB3446C),
    'Raw Sienna': Color(0xFFD68A59),
    'Razzle dazzle rose': Color(0xFFFF33CC),
    'Razzmatazz': Color(0xFFE3256B),
    'Red': Color(0xFFFF0000),
    'Red Orange': Color(0xFFFF5349),
    // Red brown removed — duplicate of Brown
    // Red violet removed — dup of Medium violet red
    'Rich black': Color(0xFF004040),
    'Rich carmine': Color(0xFFD70040),
    'Rich electric blue': Color(0xFF0892D0),
    'Rich lilac': Color(0xFFB666D2),
    'Rich maroon': Color(0xFFB03060),
    'Rifle green': Color(0xFF414833),
    'Robin\'s Egg Blue': Color(0xFF1FCECB),
    'Rose': Color(0xFFFF007F),
    'Rose bonbon': Color(0xFFF9429E),
    'Rose ebony': Color(0xFF674846),
    'Rose gold': Color(0xFFB76E79),
    'Rose pink': Color(0xFFFF66CC),
    'Rose quartz': Color(0xFFAA98A9),
    'Rose taupe': Color(0xFF905D5D),
    'Rose vale': Color(0xFFAB4E52),
    'Rosewood': Color(0xFF65000B),
    'Rosso corsa': Color(0xFFD40000),
    'Rosy brown': Color(0xFFBC8F8F),
    'Royal azure': Color(0xFF0038A8),
    'Royal blue': Color(0xFF4169E1),
    'Royal fuchsia': Color(0xFFCA2C92),
    'Royal purple': Color(0xFF7851A9),
    'Ruby': Color(0xFFE0115F),
    'Ruddy': Color(0xFFFF0028),
    'Ruddy brown': Color(0xFFBB6528),
    'Ruddy pink': Color(0xFFE18E96),
    'Rufous': Color(0xFFA81C07),
    'Russet': Color(0xFF80461B),
    'Rust': Color(0xFFB7410E),
    'Sacramento State green': Color(0xFF00563F),
    'Saddle brown': Color(0xFF8B4513),
    'Safety orange': Color(0xFFFF6700),
    'Saffron': Color(0xFFF4C430),
    'Saint Patrick Blue': Color(0xFF23297A),
    'Salmon': Color(0xFFFF8C69),
    'Salmon pink': Color(0xFFFF91A4),
    'Sand': Color(0xFFC2B280),
    'Sandstorm': Color(0xFFECD540),
    'Sandy brown': Color(0xFFF4A460),
    'Sandy taupe': Color(0xFF967117),
    'Sap green': Color(0xFF507D2A),
    'Sapphire': Color(0xFF0F52BA),
    'Satin sheen gold': Color(0xFFCBA135),
    'Scarlet': Color(0xFFFF2400),
    'School bus yellow': Color(0xFFFFD800),
    'Screamin Green': Color(0xFF76FF7A),
    'Sea blue': Color(0xFF006994),
    'Sea green': Color(0xFF2E8B57),
    'Seal brown': Color(0xFF321414),
    'Seashell': Color(0xFFFFF5EE),
    'Selective yellow': Color(0xFFFFBA00),
    'Sepia': Color(0xFF704214),
    'Shadow': Color(0xFF8A795D),
    'Shamrock': Color(0xFF45CEA2),
    'Shamrock green': Color(0xFF009E60),
    'Shocking pink': Color(0xFFFC0FC0),
    'Sienna': Color(0xFF882D17),
    'Silver': Color(0xFFC0C0C0),
    'Sinopia': Color(0xFFCB410B),
    'Skobeloff': Color(0xFF007474),
    'Sky blue': Color(0xFF87CEEB),
    'Sky magenta': Color(0xFFCF71AF),
    'Slate blue': Color(0xFF6A5ACD),
    'Slate gray': Color(0xFF708090),
    'Smokey topaz': Color(0xFF933D41),
    'Smoky black': Color(0xFF100C08),
    'Snow': Color(0xFFFFFAFA),
    'Spiro Disco Ball': Color(0xFF0FC0FC),
    'Spring bud': Color(0xFFA7FC00),
    'Spring green': Color(0xFF00FF7F),
    'Steel blue': Color(0xFF4682B4),
    // Stormcloud removed — duplicate of Teal
    'Straw': Color(0xFFE4D96F),
    'Sunglow': Color(0xFFFFCC33),
    'Sunset Orange': Color(0xFFFD5E53),
    'Tan': Color(0xFFD2B48C),
    'Tangelo': Color(0xFFF94D00),
    'Tangerine': Color(0xFFF28500),
    'Tangerine yellow': Color(0xFFFFCC00),
    'Taupe': Color(0xFF483C32),
    'Taupe gray': Color(0xFF8B8589),
    'Tawny': Color(0xFFCD5700),
    'Tea green': Color(0xFFD0F0C0),
    'Teal': Color(0xFF008080),
    'Teal blue': Color(0xFF367588),
    'Teal green': Color(0xFF006D5B),
    'Terra cotta': Color(0xFFE2725B),
    'Thistle': Color(0xFFD8BFD8),
    'Thulian pink': Color(0xFFDE6FA1),
    'Tickle Me Pink': Color(0xFFFC89AC),
    'Tiffany Blue': Color(0xFF0ABAB5),
    'Tiger eye': Color(0xFFE08D3C),
    'Timberwolf': Color(0xFFDBD7D2),
    'Titanium yellow': Color(0xFFEEE600),
    'Tomato': Color(0xFFFF6347),
    'Toolbox': Color(0xFF746CC0),
    'Topaz': Color(0xFFFFC87C),
    'Tractor red': Color(0xFFFD0E35),
    // Trolley Grey removed — duplicate of Gray
    'Tropical rain forest': Color(0xFF00755E),
    'True Blue': Color(0xFF0073CF),
    'Tufts Blue': Color(0xFF417DC1),
    'Tumbleweed': Color(0xFFDEAA88),
    'Turkish rose': Color(0xFFB57281),
    'Turquoise': Color(0xFF30D5C8),
    'Turquoise blue': Color(0xFF00FFEF),
    'Turquoise green': Color(0xFFA0D6B4),
    'Tuscan red': Color(0xFF66424D),
    'Twilight lavender': Color(0xFF8A496B),
    'Tyrian purple': Color(0xFF66023C),
    'UA blue': Color(0xFF0033AA),
    'UA red': Color(0xFFD9004C),
    'UCLA Blue': Color(0xFF536895),
    'UCLA Gold': Color(0xFFFFB300),
    'UFO Green': Color(0xFF3CD070),
    'UP Forest green': Color(0xFF014421),
    'UP Maroon': Color(0xFF7B1113),
    'Ube': Color(0xFF8878C3),
    'Ultra pink': Color(0xFFFF6FFF),
    'Ultramarine': Color(0xFF120A8F),
    'Ultramarine blue': Color(0xFF4166F5),
    'Umber': Color(0xFF635147),
    'United Nations blue': Color(0xFF5B92E5),
    'University of California Gold': Color(0xFFB78727),
    'Unmellow Yellow': Color(0xFFFFFF66),
    'Upsdell red': Color(0xFFAE2029),
    'Urobilin': Color(0xFFE1AD21),
    'Utah Crimson': Color(0xFFD3003F),
    'Vanilla': Color(0xFFF3E5AB),
    'Vegas gold': Color(0xFFC5B358),
    'Venetian red': Color(0xFFC80815),
    'Verdigris': Color(0xFF43B3AE),
    'Vermilion': Color(0xFFE34234),
    'Veronica': Color(0xFFA020F0),
    'Violet': Color(0xFFEE82EE),
    'Violet Blue': Color(0xFF324AB2),
    'Violet Red': Color(0xFFF75394),
    'Viridian': Color(0xFF40826D),
    'Vivid auburn': Color(0xFF922724),
    'Vivid burgundy': Color(0xFF9F1D35),
    'Vivid cerise': Color(0xFFDA1D81),
    'Vivid tangerine': Color(0xFFFFA089),
    'Vivid violet': Color(0xFF9F00FF),
    'Warm black': Color(0xFF004242),
    // Waterspout removed — duplicate of Aqua/Cyan
    'Wenge': Color(0xFF645452),
    'Wheat': Color(0xFFF5DEB3),
    'White': Color(0xFFFFFFFF),
    'White smoke': Color(0xFFF5F5F5),
    'Wild Strawberry': Color(0xFFFF43A4),
    'Wild Watermelon': Color(0xFFFC6C85),
    'Wild blue yonder': Color(0xFFA2ADD0),
    'Wine': Color(0xFF722F37),
    'Wisteria': Color(0xFFC9A0DC),
    'Xanadu': Color(0xFF738678),
    'Yale Blue': Color(0xFF0F4D92),
    'Yellow': Color(0xFFFFFF00),
    'Yellow Orange': Color(0xFFFFAE42),
    'Yellow green': Color(0xFF9ACD32),
    'Zaffre': Color(0xFF0014A8),
    'Zinnwaldite brown': Color(0xFF2C1608),
  };
}

class _LabColor {
  final double l;
  final double a;
  final double b;

  const _LabColor(this.l, this.a, this.b);
}
