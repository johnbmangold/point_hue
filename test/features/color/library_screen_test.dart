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

  testWidgets(
    'LibraryScreen avoids Hero tag collisions across tabs and duplicates',
    (tester) async {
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
    },
  );

  testWidgets('History tab shows history-specific empty state', (tester) async {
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

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('No scan history yet'), findsOneWidget);
  });

  testWidgets('Swipe to delete shows Undo action that restores color', (
    tester,
  ) async {
    final notifier = FakeMutableLibraryNotifier([
      const ColorModel(hex: '#FF0000', r: 255, g: 0, b: 0, name: 'Test Red'),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => notifier),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Test Red'), findsOneWidget);

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Test Red'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.text('Test Red'), findsOneWidget);
  });

  testWidgets('Saved item has accessible delete button with Undo', (
    tester,
  ) async {
    final notifier = FakeMutableLibraryNotifier([
      const ColorModel(hex: '#FF0000', r: 255, g: 0, b: 0, name: 'Test Red'),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => notifier),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from library'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from library'));
    await tester.pumpAndSettle();

    expect(find.text('Test Red'), findsNothing);
    expect(find.text('Undo'), findsOneWidget);
  });

  testWidgets('Search filters colors by name and hex', (tester) async {
    final notifier = FakeMutableLibraryNotifier([
      const ColorModel(hex: '#FF0000', r: 255, g: 0, b: 0, name: 'Test Red'),
      const ColorModel(hex: '#0000FF', r: 0, g: 0, b: 255, name: 'Ocean Blue'),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => notifier),
          colorHistoryProvider.overrideWith(() => FakeHistoryNotifier()),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ocean');
    await tester.pumpAndSettle();

    expect(find.text('Ocean Blue'), findsOneWidget);
    expect(find.text('Test Red'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pumpAndSettle();

    expect(find.text('No colors match "nonexistent"'), findsOneWidget);
  });

  testWidgets('Clear history menu confirms and clears history', (tester) async {
    final historyNotifier = FakeMutableHistoryNotifier([
      const ColorModel(hex: '#00FF00', r: 0, g: 255, b: 0, name: 'Green'),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          colorLibraryProvider.overrideWith(() => FakeEmptyLibraryNotifier()),
          colorHistoryProvider.overrideWith(() => historyNotifier),
        ],
        child: MaterialApp(
          theme: PointHueTheme.light,
          home: const LibraryScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Green'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(find.text('Green'), findsNothing);
    expect(find.text('No scan history yet'), findsOneWidget);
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

class FakeMutableLibraryNotifier extends ColorLibraryNotifier {
  List<ColorModel> _items;
  FakeMutableLibraryNotifier(List<ColorModel> initial)
    : _items = List<ColorModel>.from(initial);

  @override
  Future<List<ColorModel>> build() async => _items;

  @override
  Future<void> removeColor(String hex) async {
    _items = _items.where((c) => c.hex != hex).toList();
    state = AsyncData(_items);
  }

  @override
  Future<void> saveColor(ColorModel color) async {
    _items = [color, ..._items];
    state = AsyncData(_items);
  }
}

class FakeMutableHistoryNotifier extends ColorHistoryNotifier {
  List<ColorModel> _items;
  FakeMutableHistoryNotifier(List<ColorModel> initial)
    : _items = List<ColorModel>.from(initial);

  @override
  Future<List<ColorModel>> build() async => _items;

  @override
  Future<void> clearHistory() async {
    _items = [];
    state = const AsyncData([]);
  }
}
