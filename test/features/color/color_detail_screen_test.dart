import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:point_hue/features/color/color_detail_screen.dart';
import 'package:point_hue/features/color/color_model.dart';
import 'package:point_hue/features/color/color_repository.dart';
import 'package:point_hue/core/theme.dart';

void main() {
  testWidgets('ColorDetailScreen displays correct color info', (tester) async {
    const testColor = ColorModel(
      hex: '#00FF00',
      r: 0,
      g: 255,
      b: 0,
      name: 'Test Green',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(
            () => FakeLibraryNotifier([testColor]),
          ),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const ColorDetailScreen(hex: '00FF00'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Test Green'), findsOneWidget);
    expect(find.text('#00FF00'), findsWidgets);

    // Color values section
    expect(find.text('Values'), findsOneWidget);
    expect(find.text('HEX'), findsWidgets);
    expect(find.text('RGB'), findsWidgets);
    expect(find.text('HSL'), findsWidgets);
    expect(find.text('HSV'), findsOneWidget);
    expect(find.text('CMYK'), findsOneWidget);

    // Harmonies section
    expect(find.text('Harmonies & Palette'), findsOneWidget);
    expect(find.text('Complementary'), findsOneWidget);
    expect(find.text('Analogous'), findsOneWidget);
    expect(find.text('Triadic'), findsOneWidget);
    expect(find.text('Monochromatic Shades'), findsOneWidget);

    // Accessibility section
    expect(find.text('Accessibility (WCAG 2.1)'), findsOneWidget);
    expect(find.text('White Text'), findsOneWidget);
    expect(find.text('Black Text'), findsOneWidget);
    expect(find.text('White text sample on background'), findsOneWidget);

    // Export section
    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Copy CSS'), findsOneWidget);
    expect(find.text('Copy Swift'), findsOneWidget);
    expect(find.text('Copy Flutter'), findsOneWidget);
    expect(find.text('Copy Compose'), findsOneWidget);
    expect(find.text('Copy Tailwind'), findsOneWidget);
  });

  testWidgets('contrast badges show correct pass/fail', (tester) async {
    // Pure white has very high contrast with black and
    // 1:1 with white.
    const testColor = ColorModel(
      hex: '#FFFFFF',
      r: 255,
      g: 255,
      b: 255,
      name: 'White',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(
            () => FakeLibraryNotifier([testColor]),
          ),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const ColorDetailScreen(hex: 'FFFFFF'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // One should be AAA (on black), one should be FAIL (on white)
    expect(find.text('FAIL'), findsOneWidget);
    expect(find.text('AAA'), findsOneWidget);
    expect(find.text('AA'), findsNothing);
  });

  testWidgets(
    'ColorDetailScreen resolves unsaved live hex instead of Unknown',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            colorLibraryProvider.overrideWith(() => FakeLibraryNotifier([])),
            colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
          ],
          child: MaterialApp(
            theme: PointHueTheme.light,
            home: const ColorDetailScreen(hex: 'FF0000'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Red'), findsOneWidget);
      expect(find.text('#FF0000'), findsWidgets);
      expect(find.text('RGB(255, 0, 0)'), findsOneWidget);
      expect(find.text('Unknown'), findsNothing);
    },
  );

  testWidgets('Swift export uses floating-point division', (tester) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map<dynamic, dynamic>;
            copiedText = args['text'] as String?;
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeLibraryNotifier([])),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const ColorDetailScreen(hex: 'FF8000'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Copy Swift'));
    await tester.tap(find.text('Copy Swift'));
    await tester.pump();

    expect(
      copiedText,
      'Color(red: 255.0 / 255.0, green: 128.0 / 255.0, blue: 0.0 / 255.0)',
    );
  });

  testWidgets('contrast badges display AA Large for 3:1 to 4.5:1 ratios', (
    tester,
  ) async {
    // #888888 has ~3.54:1 contrast with white (AA Large) and ~5.92:1 with black (AA).
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeLibraryNotifier([])),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const ColorDetailScreen(hex: '888888'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('AA Large'), findsOneWidget);
    expect(find.text('AA'), findsOneWidget);
  });
}

class FakeLibraryNotifier extends ColorLibraryNotifier {
  final List<ColorModel> _colors;
  FakeLibraryNotifier(this._colors);

  @override
  Future<List<ColorModel>> build() async {
    return _colors;
  }
}

class FakeHistoryNotifier extends ColorHistoryNotifier {
  @override
  Future<List<ColorModel>> build() async {
    return [];
  }
}
