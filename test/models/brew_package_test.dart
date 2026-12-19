import 'package:flutter_test/flutter_test.dart';
import 'package:mac_manager/models/brew_package.dart';

void main() {
  group('BrewPackage.fromJson', () {
    test('parses formula JSON with dependencies and installed size', () {
      final pkg = BrewPackage.fromJson({
        'name': 'ripgrep',
        'versions': {'stable': '14.1.0'},
        'desc': 'Search tool like grep and The Silver Searcher',
        'homepage': 'https://github.com/BurntSushi/ripgrep',
        'dependencies': ['pcre2'],
        'build_dependencies': ['rust'],
        'outdated': true,
        'caveats': 'Some caveat',
        'installed': [
          {'size': 4096},
        ],
        'analytics': {
          'install': {'30d': {'ripgrep': 12345}},
        },
        'token': null,
      });

      expect(pkg.name, 'ripgrep');
      expect(pkg.isCask, isFalse);
      expect(pkg.version, '14.1.0');
      expect(pkg.description, 'Search tool like grep and The Silver Searcher');
      expect(pkg.homepage, 'https://github.com/BurntSushi/ripgrep');
      expect(pkg.dependencies, ['pcre2']);
      expect(pkg.buildDependencies, ['rust']);
      expect(pkg.isOutdated, isTrue);
      expect(pkg.caveats, 'Some caveat');
      expect(pkg.installedSize, '4096');
      expect(pkg.analytics, isNotNull);
    });

    test('parses cask JSON using token as name', () {
      final pkg = BrewPackage.fromJson({
        'token': 'visual-studio-code',
        'version': '1.90.0',
        'desc': 'Open-source code editor',
        'homepage': 'https://code.visualstudio.com/',
        'outdated': false,
      });

      expect(pkg.name, 'visual-studio-code');
      expect(pkg.isCask, isTrue);
      expect(pkg.version, '1.90.0');
      expect(pkg.dependencies, isEmpty);
      expect(pkg.isOutdated, isFalse);
    });
  });

  group('OutdatedPackage.fromJson', () {
    test('parses outdated formula', () {
      final pkg = OutdatedPackage.fromJson({
        'name': 'node',
        'installed_versions': ['20.11.0'],
        'current_version': '22.0.0',
      });

      expect(pkg.name, 'node');
      expect(pkg.currentVersion, '20.11.0');
      expect(pkg.latestVersion, '22.0.0');
      expect(pkg.isCask, isFalse);
    });

    test('parses outdated cask', () {
      final pkg = OutdatedPackage.fromJson({
        'token': 'docker',
        'installed_versions': ['4.28.0'],
        'version': '4.30.0',
      }, isCask: true);

      expect(pkg.name, 'docker');
      expect(pkg.currentVersion, '4.28.0');
      expect(pkg.latestVersion, '4.30.0');
      expect(pkg.isCask, isTrue);
    });
  });

  group('BrewServiceItem.fromLine', () {
    test('parses running service line', () {
      final item = BrewServiceItem.fromLine(
        'redis started user /opt/homebrew/opt/redis/homebrew.mxcl.redis.plist',
      );

      expect(item.name, 'redis');
      expect(item.status, 'started');
      expect(item.user, 'user');
      expect(item.isRunning, isTrue);
      expect(item.isStopped, isFalse);
      expect(item.isError, isFalse);
    });

    test('handles line with status only', () {
      final item = BrewServiceItem.fromLine('postgresql none');
      expect(item.name, 'postgresql');
      expect(item.status, 'none');
      expect(item.isStopped, isTrue);
    });

    test('handles single token line gracefully', () {
      final item = BrewServiceItem.fromLine('unknown-line');
      expect(item.name, 'unknown-line');
      expect(item.status, 'unknown');
    });
  });
}
