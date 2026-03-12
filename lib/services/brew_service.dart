import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

import '../models/brew_package.dart';

class BrewResult {
  final bool success;
  final String? error;
  final String stdout;

  BrewResult({required this.success, this.error, this.stdout = ''});
}

class BrewService {
  Future<String> Function()? onPasswordRequired;

  Future<BrewResult> _runBrewCommand(List<String> args, {bool interactive = false}) async {
    if (interactive && onPasswordRequired != null) {
      return await _runInteractiveCommand('brew', args);
    }
    
    try {
      final result = await Process.run(
        'brew', 
        args,
        environment: {
          'PATH': '/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin',
          'HOMEBREW_NO_ENV_HINTS': '1',
        },
      );
      if (result.exitCode == 0) {
        return BrewResult(success: true, stdout: result.stdout.toString());
      } else {
        return BrewResult(
          success: false, 
          error: result.stderr.toString().isNotEmpty ? result.stderr.toString() : 'Command failed with exit code ${result.exitCode}',
          stdout: result.stdout.toString()
        );
      }
    } catch (e) {
      return BrewResult(success: false, error: e.toString());
    }
  }

  Future<BrewResult> _runInteractiveCommand(String executable, List<String> args) async {
    try {
      // On macOS, we wrap with 'script -q /dev/null' to force a PTY.
      // This allows us to capture 'Password:' prompts that would otherwise go directly to /dev/tty
      // and bypass our piped stdout/stderr.
      final wrappedExecutable = 'script';
      final wrappedArgs = ['-q', '/dev/null', executable, ...args];

      final process = await Process.start(
        wrappedExecutable, 
        wrappedArgs,
        environment: {
          'PATH': '/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin',
          'HOMEBREW_NO_ENV_HINTS': '1',
          'SUDO_ASKPASS': '/usr/bin/true', // Discourage sudo from using TTY if possible
        },
      );
      
      final stdoutBuffer = StringBuffer();
      final stderrBuffer = StringBuffer();

      bool isWaitingForPassword = false;

      void handleData(String data) async {
        if (isWaitingForPassword) return;

        final lower = data.toLowerCase();
        if ((lower.contains('password:') || lower.contains('password for ')) && onPasswordRequired != null) {
          isWaitingForPassword = true;
          // Add a small delay to ensure the prompt is fully written out of the buffer
          await Future.delayed(const Duration(milliseconds: 150));
          
          final password = await onPasswordRequired!();
          process.stdin.writeln(password);
          await process.stdin.flush();
          
          isWaitingForPassword = false;
        }
      }

      process.stdout.transform(utf8.decoder).listen((data) {
        stdoutBuffer.write(data);
        handleData(data);
      });

      process.stderr.transform(utf8.decoder).listen((data) {
        stderrBuffer.write(data);
        handleData(data);
      });

      final exitCode = await process.exitCode;
      
      return BrewResult(
        success: exitCode == 0,
        stdout: stdoutBuffer.toString(),
        error: stderrBuffer.toString(),
      );
    } catch (e) {
      return BrewResult(success: false, error: e.toString());
    }
  }

  Future<BrewPackage?> getDetailedInfo(String name, bool isCask) async {
    try {
      final result = await _runBrewCommand(['info', '--json=v2', name]);
      if (result.success) {
        final Map<String, dynamic> data = jsonDecode(result.stdout);
        
        final List<dynamic> formulae = data['formulae'] ?? [];
        final List<dynamic> casks = data['casks'] ?? [];

        if (isCask && casks.isNotEmpty) {
          return BrewPackage.fromJson(casks[0]);
        } else if (!isCask && formulae.isNotEmpty) {
          return BrewPackage.fromJson({...formulae[0], 'token': null});
        }
      }
    } catch (e) {
      debugPrint('Error getting detailed info for $name: $e');
    }
    return null;
  }

  Future<List<BrewPackage>> getInstalledPackages() async {
    try {
      final result = await _runBrewCommand(['info', '--installed', '--json=v2']);
      if (result.success) {
        final Map<String, dynamic> data = jsonDecode(result.stdout);
        
        final List<dynamic> formulae = data['formulae'] ?? [];
        final List<dynamic> casks = data['casks'] ?? [];

        List<BrewPackage> packages = [];
        for (var f in formulae) {
          packages.add(BrewPackage.fromJson({...f, 'token': null})); 
        }
        for (var c in casks) {
          packages.add(BrewPackage.fromJson(c));
        }
        return packages;
      }
    } catch (e) {
      debugPrint('Error getting installed packages: $e');
    }
    return [];
  }

  Future<List<BrewPackage>> searchPackages(String query) async {
    try {
      final searchResult = await _runBrewCommand(['search', query]);
      if (searchResult.success) {
        final output = searchResult.stdout.trim();
        if (output.isEmpty) return [];

        final lines = output.split('\n');
        List<String> validNames = [];
        
        for (var line in lines) {
          line = line.trim();
          if (line.isEmpty || line.startsWith('==>') || line.contains('Error:')) {
            continue;
          }
          final names = line.split(RegExp(r'\s+'));
          for (var name in names) {
            String cleanName = name.replaceAll(RegExp(r'\x1B\[[0-9;]*m'), '').trim();
            cleanName = cleanName.replaceAll('✔', '').trim();
            if (cleanName.isNotEmpty) {
              validNames.add(cleanName);
            }
          }
        }
        
        if (validNames.length > 10) validNames = validNames.sublist(0, 10);
        if (validNames.isEmpty) return [];

        final infoResult = await _runBrewCommand(['info', '--json=v2', ...validNames]);
        if (infoResult.success) {
          final Map<String, dynamic> data = jsonDecode(infoResult.stdout);
          final List<dynamic> formulae = data['formulae'] ?? [];
          final List<dynamic> casks = data['casks'] ?? [];

          List<BrewPackage> packages = [];
          for (var f in formulae) {
             packages.add(BrewPackage.fromJson({...f, 'token': null}));
          }
          for (var c in casks) {
             packages.add(BrewPackage.fromJson(c));
          }
          return packages;
        }
      }
    } catch (e) {
      debugPrint('Error searching packages: $e');
    }
    return [];
  }

  Future<BrewResult> installPackage(String name, {bool isCask = false, bool interactive = false}) async {
    List<String> args = ['install'];
    if (isCask) args.add('--cask');
    args.add(name);
    return await _runBrewCommand(args, interactive: interactive);
  }

  Future<BrewResult> uninstallPackage(String name, {bool isCask = false, bool interactive = false}) async {
    List<String> args = ['uninstall'];
    if (isCask) args.add('--cask');
    args.add(name);
    return await _runBrewCommand(args, interactive: interactive);
  }

  Future<BrewResult> updatePackage(String name, {bool isCask = false, bool interactive = false}) async {
    List<String> args = ['upgrade'];
    if (isCask) args.add('--cask');
    args.add(name);
    return await _runBrewCommand(args, interactive: interactive);
  }

  Future<List<OutdatedPackage>> getOutdatedPackages() async {
    try {
      final result = await _runBrewCommand(['outdated', '--json=v2']);
      if (result.success) {
        final Map<String, dynamic> data = jsonDecode(result.stdout);
        final List<dynamic> formulae = data['formulae'] ?? [];
        final List<dynamic> casks = data['casks'] ?? [];
        
        List<OutdatedPackage> packages = [];
        for (var f in formulae) {
          packages.add(OutdatedPackage.fromJson(f, isCask: false));
        }
        for (var c in casks) {
          packages.add(OutdatedPackage.fromJson(c, isCask: true));
        }
        return packages;
      }
    } catch (e) {
      debugPrint('Error getting outdated packages: $e');
    }
    return [];
  }

  Future<BrewResult> upgradeSelectedPackages(List<String> names, {bool interactive = false}) async {
    if (names.isEmpty) return BrewResult(success: true, stdout: 'No packages selected');
    return await _runBrewCommand(['upgrade', ...names], interactive: interactive);
  }

  Future<List<String>> getCleanupCandidates() async {
    try {
      final result = await _runBrewCommand(['cleanup', '--dry-run']);
      if (result.success) {
        final List<String> lines = result.stdout.split('\n');
        List<String> candidates = [];
        for (var line in lines) {
          if (line.startsWith('Would remove:')) {
            // "Would remove: /path/to/formula/version"
            // Extract formula name from path if possible, or just the path
            candidates.add(line.replaceFirst('Would remove: ', '').trim());
          }
        }
        return candidates;
      }
    } catch (e) {
      debugPrint('Error getting cleanup candidates: $e');
    }
    return [];
  }

  Future<BrewResult> cleanupSelected(List<String> paths, {bool interactive = false}) async {
    // Note: brew cleanup doesn't easily take specific paths, 
    // it takes formula names. We'll stick to full cleanup or 
    // try to extract names from paths.
    // For simplicity, if we provide names, we can do selective.
    return await _runBrewCommand(['cleanup', ...paths], interactive: interactive);
  }

  Future<BrewResult> upgradeAll({bool interactive = false}) async {
    return await _runBrewCommand(['upgrade'], interactive: interactive);
  }

  Future<BrewResult> cleanup({bool interactive = false}) async {
    return await _runBrewCommand(['cleanup', '--prune=all'], interactive: interactive);
  }

  Future<BrewResult> runBrewDoctor({bool interactive = false}) async {
    return await _runBrewCommand(['doctor'], interactive: interactive);
  }

  Future<List<BrewServiceItem>> getServices() async {
    try {
      final result = await _runBrewCommand(['services', 'list']);
      if (result.success) {
        final List<String> lines = result.stdout.trim().split('\n');
        if (lines.isEmpty) return [];
        
        // Skip header
        List<BrewServiceItem> services = [];
        for (var i = 1; i < lines.length; i++) {
          if (lines[i].trim().isNotEmpty) {
            services.add(BrewServiceItem.fromLine(lines[i]));
          }
        }
        return services;
      }
    } catch (e) {
      debugPrint('Error getting services: $e');
    }
    return [];
  }

  Future<BrewResult> manageService(String name, String action) async {
    return await _runBrewCommand(['services', action, name]);
  }
}
