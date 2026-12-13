import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:point_hue/features/color/color_model.dart';

final colorLibraryProvider =
    AsyncNotifierProvider.autoDispose<ColorLibraryNotifier, List<ColorModel>>(
      ColorLibraryNotifier.new,
    );

class ColorLibraryNotifier extends AsyncNotifier<List<ColorModel>> {
  static const _key = 'color_library';
  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<List<ColorModel>> build() async {
    final prefs = await _getPrefs();
    final data = prefs.getStringList(_key) ?? [];
    return _decodeColorList(data);
  }

  Future<void> saveColor(ColorModel color) async {
    final colors = await future;
    if (colors.any((c) => c.hex == color.hex)) return; // Avoid duplicates

    final newList = [color.copyWith(timestamp: DateTime.now()), ...colors];
    state = AsyncData(newList);

    final prefs = await _getPrefs();
    await prefs.setStringList(
      _key,
      newList.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> removeColor(String hex) async {
    final colors = await future;
    final newList = colors.where((c) => c.hex != hex).toList();
    state = AsyncData(newList);

    final prefs = await _getPrefs();
    await prefs.setStringList(
      _key,
      newList.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}

final colorHistoryProvider =
    AsyncNotifierProvider.autoDispose<ColorHistoryNotifier, List<ColorModel>>(
      ColorHistoryNotifier.new,
    );

class ColorHistoryNotifier extends AsyncNotifier<List<ColorModel>> {
  static const _key = 'color_history';
  static const _maxItems = 20;
  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<List<ColorModel>> build() async {
    final prefs = await _getPrefs();
    final data = prefs.getStringList(_key) ?? [];
    return _decodeColorList(data);
  }

  Future<void> addRecord(ColorModel color) async {
    final history = await future;
    // Don't add if it's the same as the last one
    if (history.isNotEmpty && history.first.hex == color.hex) return;

    final newList = [color.copyWith(timestamp: DateTime.now()), ...history];
    if (newList.length > _maxItems) newList.removeLast();

    state = AsyncData(newList);

    final prefs = await _getPrefs();
    await prefs.setStringList(
      _key,
      newList.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<void> clearHistory() async {
    state = const AsyncData([]);
    final prefs = await _getPrefs();
    await prefs.remove(_key);
  }
}

List<ColorModel> _decodeColorList(List<String> rawItems) {
  final colors = <ColorModel>[];
  for (final item in rawItems) {
    try {
      final decoded = jsonDecode(item);
      if (decoded is Map<String, dynamic>) {
        colors.add(ColorModel.fromJson(decoded));
      }
    } catch (e, s) {
      developer.log(
        'Skipping corrupted color entry in SharedPreferences',
        name: 'point_hue.color_repository',
        error: e,
        stackTrace: s,
      );
    }
  }
  return colors;
}
