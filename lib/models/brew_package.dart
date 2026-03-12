class BrewPackage {
  final String name;
  final String? version;
  final String? description;
  final String? homepage;
  final String? iconUrl;
  final bool isCask;
  
  // Rich Metadata for Detail View
  final List<String> dependencies;
  final List<String> buildDependencies;
  final Map<String, dynamic>? analytics;
  final String? caveats;
  final bool isOutdated;
  final String? installedSize;

  BrewPackage({
    required this.name,
    this.version,
    this.description,
    this.homepage,
    this.iconUrl,
    this.isCask = false,
    this.dependencies = const [],
    this.buildDependencies = const [],
    this.analytics,
    this.caveats,
    this.isOutdated = false,
    this.installedSize,
  });

  factory BrewPackage.fromJson(Map<String, dynamic> json) {
    String parsedName = '';
    bool isCask = json['token'] != null;

    if (isCask) {
      parsedName = json['token'];
    } else if (json['name'] is List) {
      parsedName = (json['name'] as List).isNotEmpty ? json['name'][0] : '';
    } else if (json['name'] is String) {
      parsedName = json['name'];
    }

    String parsedVersion = '';
    if (json['version'] is String) {
      parsedVersion = json['version'];
    } else if (json['versions'] is Map && json['versions']['stable'] != null) {
      parsedVersion = json['versions']['stable'].toString();
    }

    // Extract Dependencies
    List<String> deps = [];
    List<String> bDeps = [];
    if (!isCask) {
      final List<dynamic>? dependencies = json['dependencies'];
      if (dependencies != null) {
        deps = dependencies.map((e) => e.toString()).toList();
      }
      final List<dynamic>? buildDeps = json['build_dependencies'];
      if (buildDeps != null) {
        bDeps = buildDeps.map((e) => e.toString()).toList();
      }
    }

    // Analytics
    Map<String, dynamic>? analytics;
    final analyticsJson = json['analytics'];
    if (analyticsJson is Map && analyticsJson['install'] is Map) {
      analytics = Map<String, dynamic>.from(analyticsJson['install']);
    }

    // Caveats
    String? caveats;
    if (json['caveats'] is String) {
      caveats = json['caveats'];
    } else if (isCask && json['caveats'] != null) {
      caveats = json['caveats'].toString();
    }

    // Outdated
    final outdated = json['outdated'] ?? false;

    // Installed Size (Formula only)
    String? installedSize;
    if (!isCask && json['installed'] is List && (json['installed'] as List).isNotEmpty) {
      final installedData = json['installed'][0];
      if (installedData is Map) {
        installedSize = installedData['size']?.toString();
      }
    }

    return BrewPackage(
      name: parsedName,
      version: parsedVersion,
      description: json['desc']?.toString() ?? '',
      homepage: json['homepage']?.toString(),
      isCask: isCask,
      dependencies: deps,
      buildDependencies: bDeps,
      analytics: analytics,
      caveats: caveats,
      isOutdated: outdated is bool ? outdated : false,
      installedSize: installedSize,
    );
  }
}

class OutdatedPackage {
  final String name;
  final String currentVersion;
  final String latestVersion;
  final bool isCask;

  OutdatedPackage({
    required this.name,
    required this.currentVersion,
    required this.latestVersion,
    this.isCask = false,
  });

  factory OutdatedPackage.fromJson(Map<String, dynamic> json, {bool isCask = false}) {
    String name = json['name'] ?? json['token'] ?? '';
    
    String currentVersion = 'Unknown';
    if (json['installed_versions'] is List && (json['installed_versions'] as List).isNotEmpty) {
      currentVersion = (json['installed_versions'] as List).first.toString();
    }

    String latestVersion = (isCask ? json['version'] : json['current_version'])?.toString() ?? 'Unknown';

    return OutdatedPackage(
      name: name,
      currentVersion: currentVersion,
      latestVersion: latestVersion,
      isCask: isCask,
    );
  }
}

class BrewServiceItem {
  final String name;
  final String status;
  final String? user;
  final String? file;

  BrewServiceItem({
    required this.name,
    required this.status,
    this.user,
    this.file,
  });

  bool get isRunning => status == 'started' || status == 'running';
  bool get isStopped => status == 'stopped' || status == 'none';
  bool get isError => status == 'error' || status == 'failed';

  factory BrewServiceItem.fromLine(String line) {
    // Expected format from `brew services list`: 
    // Name       Status  User File
    // mysql      started sant /usr/local/opt/mysql/homebrew.mxcl.mysql.plist
    final parts = line.split(RegExp(r'\s+'));
    if (parts.length < 2) return BrewServiceItem(name: line, status: 'unknown');
    
    return BrewServiceItem(
      name: parts[0],
      status: parts[1],
      user: parts.length > 2 ? parts[2] : null,
      file: parts.length > 3 ? parts[3] : null,
    );
  }
}
