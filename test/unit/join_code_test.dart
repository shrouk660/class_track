import 'package:class_track/core/utils/join_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'generateJoinCode returns 6 uppercase allowed characters without 0, O, 1, or I',
    () {
      const allowed = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      final forbidden = RegExp(r'[0O1I]');

      for (var i = 0; i < 200; i++) {
        final code = generateJoinCode();
        expect(code.length, 6);
        expect(code, code.toUpperCase());
        expect(forbidden.hasMatch(code), isFalse);
        for (final rune in code.runes) {
          expect(allowed.contains(String.fromCharCode(rune)), isTrue);
        }
      }
    },
  );
}
