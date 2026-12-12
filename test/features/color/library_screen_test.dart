import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:point_hue/features/color/color_model.dart';
import 'package:point_hue/features/color/color_repository.dart';
import 'package:point_hue/features/color/library_screen.dart';
import 'package:point_hue/core/theme.dart';

void main() {
  testWidgets('LibraryScreen displays saved colors', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeLibraryNotifier()),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify structure
    expect(find.text('Color Library'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);

    // Verify saved colors
    expect(find.text('Test Red'), findsOneWidget);
    expect(find.text('#FF0000'), findsOneWidget);
  });

  testWidgets('LibraryScreen toggles between list and grid views', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeLibraryNotifier()),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Default is list view, so grid icon is shown
    expect(find.byIcon(Icons.grid_view), findsOneWidget);

    // Tap to switch to grid view
    await tester.tap(find.byIcon(Icons.grid_view));
    await tester.pumpAndSettle();

    // Now in grid view, list icon is shown
    expect(find.byIcon(Icons.view_list), findsOneWidget);
    expect(find.text('Test Red'), findsOneWidget);
  });

  testWidgets('LibraryScreen shows empty state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeEmptyLibraryNotifier()),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify empty state message
    expect(find.text('No colors yet'), findsOneWidget);
  });

  testWidgets('LibraryScreen avoids Hero tag collisions across tabs and duplicates', (
    tester,
  ) async {
    const red = ColorModel(hex: '#FF0000', r: 255, g: 0, b: 0, name: 'Red');
    const blue = ColorModel(hex: '#0000FF', r: 0, g: 0, b: 255, name: 'Blue');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeLibraryNotifier()),
          colorHistoryProvider.overrideWith(
            () => FakeDuplicateHistoryNotifier([red, blue, red]),
          ),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Switch to History tab where #FF0000 appears twice
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    final redHeroes = tester
        .widgetList<Hero>(find.byType(Hero))
        .where((h) => h.tag == 'color-#FF0000')
        .toList();
    expect(redHeroes.length, 1);
  });
}

class FakeLibraryNotifier extends ColorLibraryNotifier {
  @override
  Future<List<ColorModel>> build() async {
    return [
      const ColorModel(hex: '#FF0000', r: 255, g: 0, b: 0, name: 'Test Red'),
    ];
  }
}

class FakeEmptyLibraryNotifier extends ColorLibraryNotifier {
  @override
  Future<List<ColorModel>> build() async {
    return [];
  }
}

class FakeHistoryNotifier extends ColorHistoryNotifier {
  @override
  Future<List<ColorModel>> build() async {
    return [];
  }
}

class FakeDuplicateHistoryNotifier extends ColorHistoryNotifier {
  final List<ColorModel> _items;
  FakeDuplicateHistoryNotifier(this._items);

  @override
  Future<List<ColorModel>> build() async => _items;
}
