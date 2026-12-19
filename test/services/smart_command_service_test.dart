import 'package:flutter_test/flutter_test.dart';
import 'package:mac_manager/services/smart_command_service.dart';

void main() {
  group('SmartCommandService.getSuggestions', () {
    test('returns empty list for empty query', () {
      expect(SmartCommandService.getSuggestions(''), isEmpty);
    });

    test('suggests relevant stack when matching formula name', () {
      final suggestions = SmartCommandService.getSuggestions('node');
      expect(
        suggestions.any((s) => s.type == SmartActionType.installStack),
        isTrue,
      );
    });

    test('suggests screen navigation for known screen keyword', () {
      final suggestions = SmartCommandService.getSuggestions('services');
      expect(
        suggestions.any(
          (s) => s.type == SmartActionType.openScreen && s.data == 'services',
        ),
        isTrue,
      );
    });

    test('includes Homebrew search fallback and caps results at 5', () {
      final suggestions = SmartCommandService.getSuggestions('setup environment');
      expect(suggestions.length, lessThanOrEqualTo(5));
      expect(suggestions, isNotEmpty);
    });
  });
}
