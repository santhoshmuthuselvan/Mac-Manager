import 'package:flutter_test/flutter_test.dart';
import 'package:mac_manager/models/brew_package.dart';
import 'package:mac_manager/services/icon_service.dart';

void main() {
  group('IconService', () {
    test('returns curated logo URL for known formula name', () {
      final url = IconService.getIconUrlByName('node', false);
      expect(url, contains('devicons/devicon'));
    });

    test('returns favicon URL when package has homepage', () {
      final pkg = BrewPackage(
        name: 'custom-tool',
        homepage: 'https://www.example.com/docs',
      );
      final url = IconService.getIconUrl(pkg);
      expect(url, 'https://www.google.com/s2/favicons?domain=example.com&sz=128');
    });

    test('falls back to name lookup when homepage is empty', () {
      final pkg = BrewPackage(name: 'git', homepage: '');
      final url = IconService.getIconUrl(pkg);
      expect(url, contains('git-original.png'));
    });

    test('returns empty string for unknown formula without homepage', () {
      expect(IconService.getIconUrlByName('nonexistent-formula', false), isEmpty);
    });
  });
}
