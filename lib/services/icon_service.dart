import '../models/brew_package.dart';

class IconService {
  static String getIconUrl(BrewPackage pkg) {
    if (pkg.homepage == null || pkg.homepage!.isEmpty) {
      return getIconUrlByName(pkg.name, pkg.isCask);
    }
    return _getUrlFromDomain(pkg.homepage!);
  }

  static String getIconUrlByName(String name, bool isCask) {
    // Tier 1: High-Resolution Official PNGs from curated sources
    final Map<String, String> officialLogos = {
      'node': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/nodejs/nodejs-original.png',
      'git': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/git/git-original.png',
      'pnpm': 'https://raw.githubusercontent.com/pnpm/pnpm.github.io/main/static/img/pnpm-no-name-with-frame.png',
      'yarn': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/yarn/yarn-original.png',
      'visual-studio-code': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/vscode/vscode-original.png',
      'docker': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/docker/docker-original.png',
      'flutter': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/flutter/flutter-original.png',
      'python': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/python/python-original.png',
      'postgresql': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/postgresql/postgresql-original.png',
      'go': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/go/go-original.png',
      'rust': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/rust/rust-plain.png',
      'mysql': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/mysql/mysql-original.png',
      'redis': 'https://raw.githubusercontent.com/devicons/devicon/master/icons/redis/redis-original.png',
    };

    final official = officialLogos[name.toLowerCase()];
    if (official != null) return official;

    // Tier 2: Google Favicon API (PNG fallback)
    final Map<String, String> domains = {
      'google-chrome': 'chrome.com',
      'postman': 'postman.com',
      'android-studio': 'developer.android.com/studio',
      'xcode': 'apple.com/xcode',
      'jupyter': 'jupyter.org',
      'anaconda': 'anaconda.com',
      'table-plus': 'tableplus.com',
      'insomnia': 'insomnia.rest',
      'cocoapods': 'cocoapods.org',
    };

    final domain = domains[name.toLowerCase()] ?? (isCask ? '$name.com' : '');
    if (domain.isNotEmpty) {
      return 'https://www.google.com/s2/favicons?domain=$domain&sz=128';
    }
    
    return '';
  }

  static String _getUrlFromDomain(String url) {
    try {
      final uri = Uri.parse(url);
      final domain = uri.host.replaceFirst('www.', '');
      if (domain.isEmpty) return '';
      
      return 'https://www.google.com/s2/favicons?domain=$domain&sz=128';
    } catch (e) {
      return '';
    }
  }
}
