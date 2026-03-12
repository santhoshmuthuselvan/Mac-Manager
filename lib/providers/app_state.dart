import 'dart:async';
import 'package:flutter/material.dart';
import '../models/brew_package.dart';
import '../models/stack_definition.dart';
import '../models/brew_operation.dart';
import '../services/brew_service.dart';
import '../services/ai_service.dart';
import '../services/smart_command_service.dart';

class AppState extends ChangeNotifier {
  final BrewService _brewService = BrewService();

  List<BrewPackage> installedPackages = [];
  bool isLoadingInstalled = true;
  int selectedIndex = 0;

  List<BrewPackage> searchResults = [];
  bool isSearching = false;

  List<OutdatedPackage> outdatedPackages = [];
  List<String> cleanupCandidates = [];
  bool isLoadingMaintenance = false;
  String? doctorOutput;

  List<BrewServiceItem> services = [];
  bool isLoadingServices = false;

  List<StackDefinition> developerStacks = StackDefinition.defaultStacks;

  // Multi-operation tracking
  final List<BrewOperation> operations = [];
  bool showActivity = false;
  bool isSidebarCollapsed = false;
  bool hasSeenWelcome = false;
  bool showCommandPalette = false;

  // Rich Tool Details
  BrewPackage? selectedPackage;
  bool isFetchingDetails = false;

  // Sudo Password Handling
  bool needsPassword = false;
  Completer<String>? _passwordCompleter;

  String? openRouterApiKey;
  bool isAiEnabled = false;
  late AiService _aiService;

  AppState() {
    _brewService.onPasswordRequired = requestPassword;
    _aiService = AiService(apiKey: openRouterApiKey);
    loadInitialData();
  }

  void toggleCommandPalette() {
    showCommandPalette = !showCommandPalette;
    notifyListeners();
  }

  void closeCommandPalette() {
    showCommandPalette = false;
    notifyListeners();
  }

  void saveAiSettings(String? key, bool enabled) {
    openRouterApiKey = key;
    isAiEnabled = enabled;
    _aiService = AiService(apiKey: key);
    notifyListeners();
  }

  Future<List<SmartAction>> resolveAiIntent(String query) async {
    if (!isAiEnabled) return [];
    return await _aiService.resolveIntent(query);
  }

  void toggleActivity() {
    showActivity = !showActivity;
    notifyListeners();
  }

  void toggleSidebar() {
    isSidebarCollapsed = !isSidebarCollapsed;
    notifyListeners();
  }

  void dismissWelcome() {
    hasSeenWelcome = true;
    notifyListeners();
  }

  Future<String> requestPassword() async {
    needsPassword = true;
    notifyListeners();
    _passwordCompleter = Completer<String>();
    final password = await _passwordCompleter!.future;
    needsPassword = false;
    notifyListeners();
    return password;
  }

  void providePassword(String password) {
    _passwordCompleter?.complete(password);
  }

  Future<void> loadInitialData() async {
    await loadInstalledPackages();
    await loadMaintenanceData();
    await loadServices();
  }

  Future<void> loadInstalledPackages() async {
    isLoadingInstalled = true;
    notifyListeners();
    installedPackages = await _brewService.getInstalledPackages();
    isLoadingInstalled = false;
    notifyListeners();
  }

  Future<void> loadMaintenanceData() async {
    isLoadingMaintenance = true;
    notifyListeners();
    outdatedPackages = await _brewService.getOutdatedPackages();
    cleanupCandidates = await _brewService.getCleanupCandidates();
    isLoadingMaintenance = false;
    notifyListeners();
  }

  Future<void> loadServices() async {
    isLoadingServices = true;
    notifyListeners();
    services = await _brewService.getServices();
    isLoadingServices = false;
    notifyListeners();
  }

  Future<void> manageService(String name, String action) async {
    final op = BrewOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      packageName: name,
      type: action,
      isCask: false,
    );
    _addOperation(op);

    final result = await _brewService.manageService(name, action);
    
    op.status = result.success ? OperationStatus.success : OperationStatus.error;
    op.message = result.success ? 'Success' : (result.error ?? 'Service operation failed');
    notifyListeners();

    await loadServices();
  }

  Future<void> installStack(StackDefinition stack, {List<String>? selectedFormulae, List<String>? selectedCasks}) async {
    final List<String> formulae = selectedFormulae ?? stack.formulae;
    final List<String> casks = selectedCasks ?? stack.casks;
    final allPackages = [...formulae, ...casks];
    
    for (var i = 0; i < allPackages.length; i++) {
      final name = allPackages[i];
      final isCask = casks.contains(name);
      
      final op = BrewOperation(
        id: '${DateTime.now().millisecondsSinceEpoch}-$name',
        packageName: name,
        type: 'install',
        isCask: isCask,
      );
      _addOperation(op);
      
      final result = await _brewService.installPackage(name, isCask: isCask, interactive: true);
      
      op.status = result.success ? OperationStatus.success : OperationStatus.error;
      op.message = result.success ? 'Installed' : (result.error ?? 'Install failed');
      notifyListeners();
    }

    await loadInitialData();
  }

  Future<void> runUpgradeAll() async {
    _performOperation(
      'upgrade_all',
      'All Packages',
      false,
      () => _brewService.upgradeAll(),
    );
    await loadMaintenanceData();
  }

  Future<void> runUpgradeSelected(List<String> names) async {
    _performOperation(
      'upgrade_selected',
      'Selected Packages',
      false,
      () => _brewService.upgradeSelectedPackages(names),
    );
    await loadMaintenanceData();
  }

  Future<void> runCleanup() async {
    _performOperation(
      'cleanup',
      'System Cleanup',
      false,
      () => _brewService.cleanup(),
    );
    await loadMaintenanceData();
  }

  Future<void> runCleanupSelected(List<String> paths) async {
    _performOperation(
      'cleanup_selected',
      'Selected Items',
      false,
      () => _brewService.cleanupSelected(paths),
    );
    await loadMaintenanceData();
  }

  Future<void> runDoctor() async {
    isLoadingMaintenance = true;
    doctorOutput = 'Running brew doctor...';
    notifyListeners();

    final result = await _brewService.runBrewDoctor();
    doctorOutput = result.success 
        ? (result.stdout.isEmpty ? 'Your system is ready to brew! ✅' : result.stdout)
        : (result.error ?? 'Doctor found some issues.');
    
    isLoadingMaintenance = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();

    searchResults = await _brewService.searchPackages(query);

    isSearching = false;
    notifyListeners();
  }

  Future<void> showToolDetails(BrewPackage package) async {
    selectedPackage = package;
    isFetchingDetails = true;
    notifyListeners();

    final detailedInfo = await _brewService.getDetailedInfo(package.name, package.isCask);
    if (detailedInfo != null) {
      selectedPackage = detailedInfo;
    }
    
    isFetchingDetails = false;
    notifyListeners();
  }

  void clearSelectedPackage() {
    selectedPackage = null;
    isFetchingDetails = false;
    notifyListeners();
  }

  Future<void> install(BrewPackage package) async {
    _performOperation(
      'install',
      package.name,
      package.isCask,
      () => _brewService.installPackage(package.name, isCask: package.isCask, interactive: true),
    );
  }

  Future<void> uninstall(BrewPackage package) async {
    _performOperation(
      'uninstall',
      package.name,
      package.isCask,
      () => _brewService.uninstallPackage(package.name, isCask: package.isCask, interactive: true),
    );
  }

  Future<void> upgrade(BrewPackage package) async {
    _performOperation(
      'upgrade',
      package.name,
      package.isCask,
      () => _brewService.updatePackage(package.name, isCask: package.isCask, interactive: true),
    );
  }

  void navigateTo(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  void _addOperation(BrewOperation op) {
    // Keep only last 10 operations for memory
    if (operations.length >= 10) {
      operations.removeAt(0);
    }
    operations.add(op);
    op.status = OperationStatus.running;
    notifyListeners();
  }

  Future<void> _performOperation(String type, String name, bool isCask, Future<BrewResult> Function() operation) async {
    final op = BrewOperation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      packageName: name,
      type: type,
      isCask: isCask,
    );
    _addOperation(op);

    final result = await operation();

    if (result.success) {
      op.status = OperationStatus.success;
      op.message = 'Success';
    } else {
      op.status = OperationStatus.error;
      op.message = result.error ?? 'Operation failed';
    }
    notifyListeners();

    // Refresh list after operation
    loadInstalledPackages();
  }

  void removeCompletedOperation(String id) {
    operations.removeWhere((op) => op.id == id && op.isDone);
    notifyListeners();
  }

  void clearCompletedOperations() {
    operations.removeWhere((op) => op.isDone);
    notifyListeners();
  }
}
