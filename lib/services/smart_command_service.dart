import '../models/stack_definition.dart';

enum SmartActionType { installStack, openScreen, searchPackage, unknown }

class SmartAction {
  final SmartActionType type;
  final String title;
  final String description;
  final dynamic data;

  SmartAction({
    required this.type,
    required this.title,
    required this.description,
    this.data,
  });
}

class SmartCommandService {
  static List<SmartAction> getSuggestions(String query) {
    if (query.isEmpty) return [];
    
    final normalizedQuery = query.toLowerCase();
    final List<SmartAction> suggestions = [];

    // 1. Check for Stack Matches
    for (var stack in StackDefinition.defaultStacks) {
      bool titleMatch = stack.title.toLowerCase().contains(normalizedQuery);
      bool descMatch = stack.description.toLowerCase().contains(normalizedQuery);
      bool formulaMatch = stack.formulae.any((f) => normalizedQuery.contains(f.toLowerCase()));
      bool caskMatch = stack.casks.any((c) => normalizedQuery.contains(c.toLowerCase()));
      
      bool isIntentMatch = normalizedQuery.contains('setup') || 
                          normalizedQuery.contains('install') ||
                          normalizedQuery.contains('environment') ||
                          normalizedQuery.contains('stack');

      // If they mention a specific tool like "node" or "docker", suggest the relevant stack
      if (titleMatch || descMatch || formulaMatch || caskMatch || (isIntentMatch && normalizedQuery.length > 5)) {
        suggestions.add(SmartAction(
          type: SmartActionType.installStack,
          title: 'Setup ${stack.title}',
          description: stack.description,
          data: stack,
        ));
      }
    }

    // 2. Check for Screen Navigation
    final screens = {
      'dashboard': 'Environment Overview',
      'tools': 'Installed Tools',
      'installed': 'Installed Tools',
      'discover': 'Discover & Install',
      'search': 'Discover & Install',
      'maintenance': 'Maintenance Hub',
      'services': 'System Services',
      'stacks': 'Developer Stacks',
    };

    screens.forEach((key, title) {
      if (normalizedQuery.contains(key)) {
        suggestions.add(SmartAction(
          type: SmartActionType.openScreen,
          title: 'Go to $title',
          description: 'Navigate to the $title section.',
          data: key,
        ));
      }
    });

    // 3. Fallback: Search Homebrew
    if (suggestions.isEmpty || normalizedQuery.length > 2) {
      suggestions.add(SmartAction(
        type: SmartActionType.searchPackage,
        title: 'Search Homebrew for "$query"',
        description: 'Lookup and install packages matching this name.',
        data: query,
      ));
    }

    // Sort to prioritize exact title matches
    suggestions.sort((a, b) {
      bool aExact = a.title.toLowerCase().contains(normalizedQuery);
      bool bExact = b.title.toLowerCase().contains(normalizedQuery);
      if (aExact && !bExact) return -1;
      if (!aExact && bExact) return 1;
      return 0;
    });

    return suggestions.take(5).toList();
  }
}
