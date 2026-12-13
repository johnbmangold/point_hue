import 'package:flutter_test/flutter_test.dart';
import 'package:point_hue/shared/extensions/time_extensions.dart';

void main() {
  group('formatRelativeTime', () {
    test('formats seconds as Just now', () {
      final now = DateTime.now();
      expect(
        formatRelativeTime(now.subtract(const Duration(seconds: 20))),
        'Just now',
      );
    });

    test('formats minutes ago', () {
      final now = DateTime.now();
      expect(
        formatRelativeTime(now.subtract(const Duration(minutes: 5))),
        '5 min ago',
      );
    });

    test('formats singular and plural hours ago', () {
      final now = DateTime.now();
      expect(
        formatRelativeTime(now.subtract(const Duration(hours: 1))),
        '1 hour ago',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(hours: 3))),
        '3 hours ago',
      );
    });

    test('formats Yesterday and days ago', () {
      final now = DateTime.now();
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 1))),
        'Yesterday',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 4))),
        '4 days ago',
      );
    });

    test('formats singular and plural weeks ago', () {
      final now = DateTime.now();
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 7))),
        '1 week ago',
      );
      expect(
        formatRelativeTime(now.subtract(const Duration(days: 21))),
        '3 weeks ago',
      );
    });
  });
}
